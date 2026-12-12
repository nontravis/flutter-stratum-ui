import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import 'size_types.dart';

/// Reports a `<`, `<=`, `>`, or `>=` in component code whose resolved
/// operator `WindowSize` declares, or whose operand reads `.index` off one.
///
/// The rule reads the resolved operator, not the source text, since
/// `WindowSize` keeps its operators public for app code.
final class OrderComparisonRule extends AnalysisRule {
  new()
    : super(
        name: 'window_size_order_comparison',
        description: 'Component code compares window sizes by order.',
      );

  static const LintCode code = LintCode(
    'window_size_order_comparison',
    'order comparison of window sizes (order rule)',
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
    registry.addBinaryExpression(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  new(this.rule);

  static const Set<TokenType> _orderOperators = {
    TokenType.LT,
    TokenType.LT_EQ,
    TokenType.GT,
    TokenType.GT_EQ,
  };

  final OrderComparisonRule rule;

  @override
  void visitBinaryExpression(BinaryExpression node) {
    if (!_orderOperators.contains(node.operator.type)) return;
    final byOperator = isWindowSizeElement(node.element?.enclosingElement);
    if (byOperator ||
        _isWindowIndex(node.leftOperand) ||
        _isWindowIndex(node.rightOperand)) {
      rule.reportAtNode(node);
    }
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
}
