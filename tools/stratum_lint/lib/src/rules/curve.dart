import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:stratum_lint/src/stratum_file.dart';

const _curvesClass = 'Curves';
const _defaultCurve = 'easeInOutSine';
const _loopCurve = 'linear';

/// Theme files, which may use any curve but the loop one.
const Set<String> themeCurveFiles = {
  'lib/src/themes/animation.dart',
  'lib/src/themes/config/curve_convert.dart',
};

/// Files that may use `Curves.linear`: the curve table, and the typing dots
/// and chart sweep, which loop without end.
const Set<String> linearCurveFiles = {
  'lib/src/themes/config/curve_convert.dart',
  'lib/src/components/common/style/conversation_motion.dart',
  'lib/src/components/display/chart_graph/chart_loading_plot.dart',
};

/// Reports a `Curves` constant that is off the library's default.
class StratumCurve extends AnalysisRule {
  /// Creates the rule.
  StratumCurve()
    : super(
        name: 'stratum_curve',
        description: 'Animate with Curves.easeInOutSine.',
      );

  /// The only diagnostic of this rule.
  static const LintCode code = LintCode(
    'stratum_curve',
    'Curves.{0} is not a Stratum default here.',
    correctionMessage:
        'Animate with Curves.easeInOutSine; only an endless loop runs on '
        'Curves.linear, and other curves live in the theme.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final file = StratumFile.of(context);
    if (file == null || file.app != StratumApp.library || !file.isLib) return;
    final visitor = _Visitor(this, file.path);
    registry
      ..addPrefixedIdentifier(this, visitor)
      ..addPropertyAccess(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.path);

  final StratumCurve rule;
  final String path;

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) =>
      _check(node, node.identifier);

  @override
  void visitPropertyAccess(PropertyAccess node) =>
      _check(node, node.propertyName);

  void _check(AstNode node, SimpleIdentifier member) {
    // A doc comment may name a curve without using it.
    if (node.parent is CommentReference) return;
    final element = member.element;
    if (element?.enclosingElement?.name != _curvesClass) return;
    final uri = element?.library?.uri.toString();
    if (uri == null || !uri.startsWith('package:flutter/')) return;
    final name = member.name;
    if (_isAllowed(name)) return;
    rule.reportAtNode(node, arguments: [name]);
  }

  bool _isAllowed(String curve) => switch (curve) {
    _defaultCurve => true,
    _loopCurve => linearCurveFiles.contains(path),
    _ => themeCurveFiles.contains(path),
  };
}
