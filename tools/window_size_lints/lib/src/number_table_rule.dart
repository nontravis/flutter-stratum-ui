import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

import 'size_types.dart';

/// Reports a size-to-number table over `WindowSize` in component code.
///
/// - A switch expression, or a conditional whose condition tests one by `==`
///   or `!=`, whose static type is `num`, `int`, or `double`.
/// - A switch statement, or an if chain testing one, with a branch that
///   returns or assigns a number; an if chain is one hit, at its head.
/// - A map literal keyed by one with number values.
final class NumberTableRule extends AnalysisRule {
  new()
    : super(
        name: 'window_size_number_table',
        description: 'Component code maps a window size to a number.',
      );

  static const LintCode code = LintCode(
    'window_size_number_table',
    'size-to-number table over window sizes (size table rule)',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    if (!isComponentCode(context)) return;
    final visitor = _Visitor(this);
    registry
      ..addSwitchExpression(this, visitor)
      ..addSwitchStatement(this, visitor)
      ..addConditionalExpression(this, visitor)
      ..addIfStatement(this, visitor)
      ..addSetOrMapLiteral(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final NumberTableRule rule;

  @override
  void visitSwitchExpression(SwitchExpression node) {
    if (isWindowSize(node.expression.staticType) &&
        isNumeric(node.staticType)) {
      rule.reportAtToken(node.switchKeyword);
    }
  }

  @override
  void visitSwitchStatement(SwitchStatement node) {
    if (isWindowSize(node.expression.staticType) &&
        node.members.any(_yieldsNumber)) {
      rule.reportAtToken(node.switchKeyword);
    }
  }

  @override
  void visitConditionalExpression(ConditionalExpression node) {
    if (_testsWindowSize(node.condition) && isNumeric(node.staticType)) {
      rule.reportAtNode(node);
    }
  }

  @override
  void visitIfStatement(IfStatement node) {
    final parent = node.parent;
    final isChainHead =
        parent is! IfStatement || !identical(parent.elseStatement, node);
    if (!isChainHead) return;
    for (
      Statement? link = node;
      link is IfStatement;
      link = link.elseStatement
    ) {
      if (_testsWindowSize(link.expression) &&
          _yieldsNumber(link.thenStatement)) {
        rule.reportAtToken(node.ifKeyword);
        return;
      }
    }
  }

  @override
  void visitSetOrMapLiteral(SetOrMapLiteral node) {
    final type = node.staticType;
    if (node.isMap &&
        type is InterfaceType &&
        type.isDartCoreMap &&
        isWindowSize(type.typeArguments.first) &&
        isNumeric(type.typeArguments.last)) {
      rule.reportAtNode(node);
    }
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
class _NumberYieldFinder extends RecursiveAstVisitor<void> {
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
