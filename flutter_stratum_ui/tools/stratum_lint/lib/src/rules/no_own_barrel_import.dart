import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:stratum_lint/src/barrel.dart';
import 'package:stratum_lint/src/stratum_file.dart';

const _packagePrefix = 'package:flutter_stratum_ui/';

/// Reports an import of an export-only library of `flutter_stratum_ui`.
class NoOwnBarrelImport extends AnalysisRule {
  /// Creates the rule.
  NoOwnBarrelImport()
    : super(
        name: 'stratum_no_own_barrel_import',
        description: 'Import the file that declares a symbol, not a barrel.',
      );

  /// The diagnostic this rule reports.
  static const LintCode code = LintCode(
    'stratum_no_own_barrel_import',
    "Imports the barrel '{0}' of flutter_stratum_ui.",
    correctionMessage:
        'Import the file that declares each symbol this file uses; a barrel '
        'import makes elek rerun every test on any edit.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final file = StratumFile.of(context);
    if (file == null) return;
    if (file.app == StratumApp.example) return;
    if (!file.isLib && !file.isTest) return;
    final libFolder = '${context.package!.root.path}/lib/';
    registry.addImportDirective(this, _Visitor(this, libFolder));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.libFolder);

  final NoOwnBarrelImport rule;

  /// The `lib/` folder of the analyzed package, with a trailing slash.
  final String libFolder;

  @override
  void visitImportDirective(ImportDirective node) {
    _check(node.uri, node.libraryImport?.uri);
    for (final configuration in node.configurations) {
      _check(configuration.uri, configuration.resolvedUri);
    }
  }

  void _check(StringLiteral literal, DirectiveUri? resolved) {
    if (resolved is! DirectiveUriWithSource) return;
    final source = resolved.source;
    final isOwn =
        source.uri.toString().startsWith(_packagePrefix) ||
        source.fullName.replaceAll(r'\', '/').startsWith(libFolder);
    if (!isOwn) return;
    if (!_isBarrel(source.contents.data)) return;
    rule.reportAtNode(literal, arguments: [literal.stringValue ?? '']);
  }

  /// A cheap text check first: only a file that says `export` can be one.
  bool _isBarrel(String content) {
    if (!content.contains('export')) return false;
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    return isExportOnly(unit);
  }
}
