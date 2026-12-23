import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:stratum_lint/src/stratum_file.dart';

const _helperFile = 'test/src/leak_tracking.dart';
const _leakTestingName = 'LeakTesting';
const _enableName = 'enable';

/// Reports `LeakTesting.enable` in a test file other than the shared helper.
class LeakTrackingHelper extends AnalysisRule {
  /// Creates the rule.
  LeakTrackingHelper()
    : super(
        name: 'stratum_leak_tracking_helper',
        description: 'Enable leak testing through the shared helper.',
      );

  /// The only diagnostic of this rule.
  static const LintCode code = LintCode(
    'stratum_leak_tracking_helper',
    'Only test/src/leak_tracking.dart enables leak testing.',
    correctionMessage:
        'Call the helper in test/src/leak_tracking.dart instead of '
        'LeakTesting.enable.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final file = StratumFile.of(context);
    if (file == null || !file.isTest || file.path == _helperFile) return;
    final visitor = _Visitor(this);
    registry
      ..addMethodInvocation(this, visitor)
      ..addPrefixedIdentifier(this, visitor)
      ..addPropertyAccess(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final LeakTrackingHelper rule;

  @override
  void visitMethodInvocation(MethodInvocation node) =>
      _check(node, node.target, node.methodName);

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) =>
      _check(node, node.prefix, node.identifier);

  @override
  void visitPropertyAccess(PropertyAccess node) =>
      _check(node, node.target, node.propertyName);

  void _check(AstNode node, Expression? target, SimpleIdentifier member) {
    // A doc comment may name the method without calling it.
    if (member.name != _enableName || node.parent is CommentReference) return;
    final targetName = switch (target) {
      SimpleIdentifier(:final name) => name,
      PrefixedIdentifier(:final identifier) => identifier.name,
      _ => null,
    };
    if (targetName == _leakTestingName) rule.reportAtNode(node);
  }
}
