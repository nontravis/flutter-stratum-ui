import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:stratum_lint/src/comments.dart';
import 'package:stratum_lint/src/stratum_file.dart';

/// A shaped doc ID or a private doc path fragment.
final RegExp _docReference = RegExp(
  r'\b(?:PV|US|FR|FO|CO|F|BR|SD|PG)-\d{2,}\b'
  r'|\bNFR-[A-Z][a-z]?\d{2,}\b'
  r'|docs/prds|docs/specs|docs/superpowers|memory/ROADMAP\.md'
  r'|IMPLEMENTATION\.md|FEATURE\.md|FEATURES\.md|GNFR\.md',
);

/// Reports a comment or string that names a private doc.
class NoDocReference extends AnalysisRule {
  /// Creates the rule.
  NoDocReference()
    : super(
        name: 'stratum_no_doc_reference',
        description: 'Name no private doc in a public repository.',
      );

  /// The only diagnostic of this rule.
  static const LintCode code = LintCode(
    'stratum_no_doc_reference',
    "'{0}' names a private doc.",
    correctionMessage:
        'This repository is public: describe the behavior instead; the docs '
        'trace requirements to tests.',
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
    final visitor = _Visitor(this, context);
    registry
      ..addCompilationUnit(this, visitor)
      ..addSimpleStringLiteral(this, visitor)
      ..addInterpolationString(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final NoDocReference rule;
  final RuleContext context;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final source = context.currentUnit!.content;
    for (final block in commentBlocks(node, node.lineInfo)) {
      final comment = source.substring(block.offset, block.end);
      for (final match in _docReference.allMatches(comment)) {
        rule.reportAtOffset(
          block.offset + match.start,
          match.end - match.start,
          arguments: [match[0]!],
        );
      }
    }
  }

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) =>
      _check(node, node.value);

  @override
  void visitInterpolationString(InterpolationString node) =>
      _check(node, node.value);

  void _check(AstNode node, String value) {
    for (final match in _docReference.allMatches(value)) {
      rule.reportAtNode(node, arguments: [match[0]!]);
    }
  }
}
