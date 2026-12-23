import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:stratum_lint/src/barrel.dart';
import 'package:stratum_lint/src/stratum_file.dart';

const _packagePrefix = 'package:flutter_stratum_ui/';
const _widgetbookFolder = '/apps/widgetbook';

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

  final BarrelCache _barrels = BarrelCache();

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
    final root = context.package!.root.path.replaceAll(r'\', '/');
    registry.addImportDirective(
      this,
      _Visitor(this, _barrels, _packageLibFolder(file.app, root)),
    );
  }

  /// The `lib/` folder of `flutter_stratum_ui`, as seen from an app at [root].
  static String _packageLibFolder(StratumApp app, String root) =>
      app == StratumApp.widgetbook
      ? '${root.substring(0, root.length - _widgetbookFolder.length)}'
            '/flutter_stratum_ui/lib/'
      : '$root/lib/';
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.barrels, this.libFolder);

  final NoOwnBarrelImport rule;
  final BarrelCache barrels;

  /// The `lib/` folder of `flutter_stratum_ui`, with a trailing slash.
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
    final path = source.fullName.replaceAll(r'\', '/');
    final isOwn =
        source.uri.toString().startsWith(_packagePrefix) ||
        path.startsWith(libFolder);
    if (!isOwn) return;
    if (!barrels.isBarrel(path, () => source.contents.data)) return;
    rule.reportAtNode(literal, arguments: [literal.stringValue ?? '']);
  }
}
