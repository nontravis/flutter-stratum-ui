import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';

import 'size_types.dart';

/// One rule break: its offset in the unit and its description.
final class PolicyHit {
  const new(this.offset, this.description);

  final int offset;

  /// `<kind> <source> (<rule>)`, the kind being `order comparison`,
  /// `catch-all switch`, or `size-to-number`.
  final String description;
}

/// Walks a resolved unit and records one [PolicyHit] per rule break.
///
/// (a) order rule: a `<`, `<=`, `>`, or `>=` whose resolved operator
///     `WindowSize` declares, or whose operand reads `.index` off one; a
///     switch expression over `WindowSize` or `WidgetSize`, or a switch
///     statement over `WindowSize`, with a `default` or `_` case.
/// (b) size table rule: a switch expression, or a conditional testing a
///     `WindowSize` by `==` or `!=`, typed `num`, `int`, or `double`; a switch
///     statement over one, or an if chain testing one, with a branch that
///     returns or assigns a number (one hit, at the chain's head); a map
///     literal keyed by one with number values.
final class PolicyVisitor extends RecursiveAstVisitor<void> {
  static const Set<TokenType> _orderOperators = {
    TokenType.LT,
    TokenType.LT_EQ,
    TokenType.GT,
    TokenType.GT_EQ,
  };

  final List<PolicyHit> hits = [];

  @override
  void visitBinaryExpression(BinaryExpression node) {
    if (_orderOperators.contains(node.operator.type) &&
        (isWindowSizeElement(node.element?.enclosingElement) ||
            _isWindowIndex(node.leftOperand) ||
            _isWindowIndex(node.rightOperand))) {
      _record(node, 'order comparison', 'order rule');
    }
    super.visitBinaryExpression(node);
  }

  @override
  void visitSwitchExpression(SwitchExpression node) {
    final subject = node.expression.staticType;
    final isWindow = isWindowSize(subject);
    if ((isWindow || isWidgetSize(subject)) &&
        node.cases.any(
          (switchCase) => _isCatchAllPattern(switchCase.guardedPattern.pattern),
        )) {
      _record(node, 'catch-all switch', 'order rule');
    }
    if (isWindow && isNumeric(node.staticType)) {
      _record(node, 'size-to-number', 'size table rule');
    }
    super.visitSwitchExpression(node);
  }

  @override
  void visitSwitchStatement(SwitchStatement node) {
    if (isWindowSize(node.expression.staticType)) {
      if (node.members.any(_isCatchAllMember)) {
        _record(node, 'catch-all switch', 'order rule');
      }
      if (node.members.any(_yieldsNumber)) {
        _record(node, 'size-to-number', 'size table rule');
      }
    }
    super.visitSwitchStatement(node);
  }

  @override
  void visitConditionalExpression(ConditionalExpression node) {
    if (_testsWindowSize(node.condition) && isNumeric(node.staticType)) {
      _record(node, 'size-to-number', 'size table rule');
    }
    super.visitConditionalExpression(node);
  }

  @override
  void visitIfStatement(IfStatement node) {
    if (_isChainHead(node) && _chainYieldsNumberOnSize(node)) {
      _record(node, 'size-to-number', 'size table rule');
    }
    super.visitIfStatement(node);
  }

  @override
  void visitSetOrMapLiteral(SetOrMapLiteral node) {
    final type = node.staticType;
    if (node.isMap &&
        type is InterfaceType &&
        type.isDartCoreMap &&
        isWindowSize(type.typeArguments.first) &&
        isNumeric(type.typeArguments.last)) {
      _record(node, 'size-to-number', 'size table rule');
    }
    super.visitSetOrMapLiteral(node);
  }

  void _record(AstNode node, String kind, String rule) =>
      hits.add(PolicyHit(node.offset, '$kind ${node.toSource()} ($rule)'));

  bool _isChainHead(IfStatement node) {
    final parent = node.parent;
    return parent is! IfStatement || !identical(parent.elseStatement, node);
  }

  bool _chainYieldsNumberOnSize(IfStatement head) {
    for (
      Statement? link = head;
      link is IfStatement;
      link = link.elseStatement
    ) {
      if (_testsWindowSize(link.expression) &&
          _yieldsNumber(link.thenStatement)) {
        return true;
      }
    }
    return false;
  }

  /// Whether [condition] tests a `WindowSize` by `==` or `!=`, alone or
  /// inside an `&&` or `||`.
  bool _testsWindowSize(Expression condition) {
    final test = condition.unParenthesized;
    if (test is! BinaryExpression) return false;
    final operator = test.operator.type;
    if (operator == TokenType.AMPERSAND_AMPERSAND ||
        operator == TokenType.BAR_BAR) {
      return _testsWindowSize(test.leftOperand) ||
          _testsWindowSize(test.rightOperand);
    }
    return (operator == TokenType.EQ_EQ || operator == TokenType.BANG_EQ) &&
        (isWindowSize(test.leftOperand.staticType) ||
            isWindowSize(test.rightOperand.staticType));
  }

  /// Whether [operand] reads `.index` off a `WindowSize` value.
  bool _isWindowIndex(Expression operand) {
    final (target, name) = switch (operand.unParenthesized) {
      PrefixedIdentifier(:final prefix, :final identifier) => (
        prefix,
        identifier.name,
      ),
      PropertyAccess(:final realTarget, :final propertyName) => (
        realTarget,
        propertyName.name,
      ),
      _ => (null, null),
    };
    return name == 'index' && isWindowSize(target?.staticType);
  }

  bool _isCatchAllMember(SwitchMember member) =>
      member is SwitchDefault ||
      (member is SwitchPatternCase &&
          _isCatchAllPattern(member.guardedPattern.pattern));

  /// A `_` wildcard, or a constant `_` identifier used as a pattern.
  bool _isCatchAllPattern(DartPattern pattern) =>
      pattern is WildcardPattern ||
      (pattern is ConstantPattern &&
          pattern.expression is SimpleIdentifier &&
          (pattern.expression as SimpleIdentifier).token.lexeme == '_');

  /// Whether [node] returns or assigns a number, outside any function nested
  /// in it.
  bool _yieldsNumber(AstNode node) {
    final finder = _NumberYieldFinder();
    node.accept(finder);
    return finder.found;
  }
}

/// Finds a `return` or an assignment of a number in a branch, skipping the
/// bodies of functions nested in it, which yield to their own callers.
final class _NumberYieldFinder extends RecursiveAstVisitor<void> {
  bool found = false;

  @override
  void visitReturnStatement(ReturnStatement node) {
    if (isNumeric(node.expression?.staticType)) found = true;
    super.visitReturnStatement(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    if (isNumeric(node.staticType)) found = true;
    super.visitAssignmentExpression(node);
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {}
}
