import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:stratum_lint/src/stratum_file.dart';

const _deprecatedNames = {'Deprecated', 'deprecated'};

/// Reports a `@Deprecated` alias in the library's `lib/`. Delete this rule in
/// the commit of the first release tag.
class NoDeprecatedBeforeRelease extends AnalysisRule {
  /// Creates the rule.
  NoDeprecatedBeforeRelease()
    : super(
        name: 'stratum_no_deprecated_before_release',
        description: 'Rename or remove symbols outright before a release.',
      );

  /// The only diagnostic of this rule.
  static const LintCode code = LintCode(
    'stratum_no_deprecated_before_release',
    'No @Deprecated alias before the first release tag.',
    correctionMessage:
        'Rename or remove the symbol outright and list the old and new names '
        'in the commit body.',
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
    registry.addAnnotation(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final NoDeprecatedBeforeRelease rule;

  @override
  void visitAnnotation(Annotation node) {
    // `@Deprecated.extend()` and `@core.Deprecated()` both parse as prefixed.
    final name = node.name;
    final segments = name is PrefixedIdentifier
        ? [name.prefix.name, name.identifier.name]
        : [name.name];
    if (segments.any(_deprecatedNames.contains)) rule.reportAtNode(node);
  }
}
