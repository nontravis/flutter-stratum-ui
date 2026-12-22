import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:stratum_lint/src/comments.dart';
import 'package:stratum_lint/src/stratum_file.dart';

const _marker = 'WORKAROUND:';
const _condition = 'remove when';

/// Reports a `WORKAROUND:` comment that does not say when to remove it.
class WorkaroundShape extends AnalysisRule {
  /// Creates the rule.
  WorkaroundShape()
    : super(
        name: 'stratum_workaround_shape',
        description: 'Say when a workaround can go.',
      );

  /// The only diagnostic of this rule.
  static const LintCode code = LintCode(
    'stratum_workaround_shape',
    'A WORKAROUND comment needs its removal condition.',
    correctionMessage:
        "Write it as 'WORKAROUND: <root cause>; remove when <condition>'.",
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final file = StratumFile.of(context);
    if (file == null || !(file.isLib || file.isTest)) return;
    registry.addCompilationUnit(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final WorkaroundShape rule;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    for (final block in commentBlocks(node, node.lineInfo)) {
      if (block.text.contains(_marker) &&
          !block.text.toLowerCase().contains(_condition)) {
        rule.reportAtOffset(block.offset, block.end - block.offset);
      }
    }
  }
}
