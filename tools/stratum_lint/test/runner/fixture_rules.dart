import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';

/// Reports an import of `dart:io`.
class DartIoImportRule extends AnalysisRule {
  DartIoImportRule()
    : super(name: 'test_dart_io_import', description: 'Test rule.');

  static const LintCode code = LintCode(
    'test_dart_io_import',
    'Imports dart:io.',
    correctionMessage: 'Drop the import.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addImportDirective(this, _DartIoVisitor(this));
  }
}

class _DartIoVisitor extends SimpleAstVisitor<void> {
  _DartIoVisitor(this.rule);

  final DartIoImportRule rule;

  @override
  void visitImportDirective(ImportDirective node) {
    final uri = node.libraryImport?.importedLibrary?.uri;
    if (uri != null && uri.toString() == 'dart:io') {
      rule.reportAtNode(node.uri);
    }
  }
}

/// Reports an import whose target file declares no class.
class ImportOfEmptyFileRule extends AnalysisRule {
  ImportOfEmptyFileRule()
    : super(name: 'test_import_of_empty_file', description: 'Test rule.');

  static const LintCode code = LintCode(
    'test_import_of_empty_file',
    'Imports a file with no class.',
    correctionMessage: 'Import a file that declares one.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addImportDirective(this, _EmptyFileVisitor(this));
  }
}

class _EmptyFileVisitor extends SimpleAstVisitor<void> {
  _EmptyFileVisitor(this.rule);

  final ImportOfEmptyFileRule rule;

  @override
  void visitImportDirective(ImportDirective node) {
    final uri = node.libraryImport?.uri;
    if (uri is! DirectiveUriWithSource) return;
    if (!uri.source.contents.data.contains('class ')) {
      rule.reportAtNode(node.uri);
    }
  }
}

/// Throws on the first import it visits.
class ThrowingRule extends AnalysisRule {
  ThrowingRule() : super(name: 'test_throwing', description: 'Test rule.');

  static const LintCode code = LintCode(
    'test_throwing',
    'Never reported.',
    correctionMessage: 'None.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addImportDirective(this, _ThrowingVisitor());
  }
}

class _ThrowingVisitor extends SimpleAstVisitor<void> {
  @override
  void visitImportDirective(ImportDirective node) =>
      throw StateError('ThrowingRule fails');
}
