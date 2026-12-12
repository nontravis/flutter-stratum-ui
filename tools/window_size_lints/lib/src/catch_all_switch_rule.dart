import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import 'size_types.dart';

/// Reports a catch-all case (`default` or `_`) in a component-code switch:
/// a switch expression over `WindowSize` or `WidgetSize`, or a switch
/// statement over `WindowSize`.
final class CatchAllSwitchRule extends AnalysisRule {
  new()
    : super(
        name: 'window_size_catch_all_switch',
        description: 'Component code switches over a size with a catch-all.',
      );

  static const LintCode code = LintCode(
    'window_size_catch_all_switch',
    'catch-all switch over a size (order rule)',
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
      ..addSwitchStatement(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final CatchAllSwitchRule rule;

  @override
  void visitSwitchExpression(SwitchExpression node) {
    final subject = node.expression.staticType;
    if (!isWindowSize(subject) && !isWidgetSize(subject)) return;
    final hasCatchAll = node.cases.any(
      (switchCase) => _isCatchAllPattern(switchCase.guardedPattern.pattern),
    );
    if (hasCatchAll) rule.reportAtToken(node.switchKeyword);
  }

  @override
  void visitSwitchStatement(SwitchStatement node) {
    if (!isWindowSize(node.expression.staticType)) return;
    final hasCatchAll = node.members.any(
      (member) =>
          member is SwitchDefault ||
          (member is SwitchPatternCase &&
              _isCatchAllPattern(member.guardedPattern.pattern)),
    );
    if (hasCatchAll) rule.reportAtToken(node.switchKeyword);
  }

  /// A `_` wildcard, or a constant `_` identifier used as a pattern.
  bool _isCatchAllPattern(DartPattern pattern) =>
      pattern is WildcardPattern ||
      (pattern is ConstantPattern &&
          pattern.expression is SimpleIdentifier &&
          (pattern.expression as SimpleIdentifier).token.lexeme == '_');
}
