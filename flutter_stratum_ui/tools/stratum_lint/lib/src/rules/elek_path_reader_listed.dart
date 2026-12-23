import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:analyzer/file_system/file_system.dart';
import 'package:stratum_lint/src/barrel.dart';
import 'package:stratum_lint/src/elek_list.dart';
import 'package:stratum_lint/src/stratum_file.dart';

const _packagePrefix = 'package:flutter_stratum_ui/';
const _readHelper = 'exportLinesMatching';
const _readTypes = {'File', 'Directory'};

/// Folders a test reads from that elek does not fingerprint; elek does
/// fingerprint declared assets, so a read of `assets/` needs no listing.
const _readRoots = [
  'lib',
  'tools',
  'skills',
  '../tools',
  '../../flutter_stratum_ui/lib',
];
final _appRoot = RegExp(r'^\.\./apps/[^/]+(?:/.*)?$');

final _directiveLine = RegExp(
  r'''^[ \t]*(?:import|export|part)[ \t]+(['"])(.+?)\1''',
  multiLine: true,
);

/// Reports a test that reads a source by path.
///
/// The always-run list is not read here, so a list edit leaves the cached
/// diagnostics valid; the runner drops the listed files' findings afterwards.
class ElekPathReaderListed extends AnalysisRule {
  /// Creates the rule.
  ElekPathReaderListed()
    : super(
        name: elekRuleName,
        description: 'A test that reads a source by path is on the elek always-run list.',
      );

  /// The diagnostic this rule reports.
  static const LintCode code = LintCode(
    elekRuleName,
    "Reads '{0}' by path, but '{1}' is not listed in "
    'tools/elek_always_run.txt.',
    correctionMessage:
        "Add '{1}' to tools/elek_always_run.txt so elek reruns this test when "
        'that source changes.',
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
    if (file == null || file.app == StratumApp.example) return;
    if (!file.isTest || !file.path.endsWith('_test.dart')) return;
    final visitor = _Visitor(
      this,
      _Scope(
        provider: context.definingUnit.file.provider,
        packageRoot: context.package!.root.path,
        filePath: context.definingUnit.file.path,
        barrels: _barrels,
      ),
    );
    registry
      ..addInstanceCreationExpression(this, visitor)
      ..addMethodInvocation(this, visitor)
      ..addSimpleStringLiteral(this, visitor)
      ..addInterpolationString(this, visitor);
  }
}

/// What the rule knows about one test file, found on first use.
class _Scope {
  _Scope({
    required this.provider,
    required this.packageRoot,
    required this.filePath,
    required this.barrels,
  });

  final ResourceProvider provider;
  final String packageRoot;
  final String filePath;
  final BarrelCache barrels;

  late final path = provider.pathContext;

  /// The nearest ancestor of the package holding the list; null when none.
  late final String? repoRoot = _findRepoRoot();

  /// The file's list entry; null when there is no list to name.
  late final String? entry = repoRoot == null
      ? null
      : path.relative(filePath, from: repoRoot).replaceAll(r'\', '/');

  String? _findRepoRoot() {
    var folder = path.dirname(packageRoot);
    while (true) {
      if (provider.getFile(path.join(folder, elekListPath)).exists)
        return folder;
      final parent = path.dirname(folder);
      if (parent == folder) return null;
      folder = parent;
    }
  }

  /// The absolute path of the barrel that [uri] names, null when it names no
  /// barrel of this repository.
  String? barrelAt(String uri) {
    final root = repoRoot;
    if (root == null) return null;
    final String resolved;
    if (uri.startsWith(_packagePrefix)) {
      resolved = path.join(
        root,
        'flutter_stratum_ui',
        'lib',
        uri.substring(_packagePrefix.length),
      );
    } else if (uri.contains(':')) {
      return null;
    } else {
      resolved = path.join(path.dirname(filePath), uri);
    }
    final target = path.normalize(resolved);
    final file = provider.getFile(target);
    if (!file.exists) return null;
    return barrels.isBarrel(target, file.readAsStringSync) ? target : null;
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.scope);

  final ElekPathReaderListed rule;
  final _Scope scope;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (!_readTypes.contains(node.constructorName.type.name.lexeme)) return;
    final arguments = node.argumentList.arguments;
    if (arguments.isEmpty) return;
    final literal = arguments.first;
    if (literal is! StringLiteral) return;
    final read = _textOf(literal);
    if (!_isReadPath(read)) return;
    if (_importedFiles(node).contains(
      scope.path.normalize(scope.path.join(scope.packageRoot, read)),
    )) {
      return;
    }
    _report(literal, read);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == _readHelper) _report(node, _readHelper);
  }

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) =>
      _checkString(node, node.value);

  @override
  void visitInterpolationString(InterpolationString node) =>
      _checkString(node, node.value);

  void _checkString(AstNode node, String value) {
    if (!value.contains('\n')) return;
    for (final match in _directiveLine.allMatches(value)) {
      final uri = match.group(2)!;
      if (scope.barrelAt(uri) == null) continue;
      _report(node, uri);
      return;
    }
  }

  void _report(AstNode node, String read) {
    final entry = scope.entry;
    if (entry == null) return;
    rule.reportAtNode(node, arguments: [read, entry]);
  }

  /// The text of [literal], with each interpolation as `$`.
  static String _textOf(StringLiteral literal) => switch (literal) {
    SimpleStringLiteral() => literal.value,
    AdjacentStrings() => literal.strings.map(_textOf).join(),
    StringInterpolation() => [
      for (final element in literal.elements)
        element is InterpolationString ? element.value : r'$',
    ].join(),
  };

  static bool _isReadPath(String value) =>
      _readRoots.any((root) => value == root || value.startsWith('$root/')) ||
      _appRoot.hasMatch(value);

  /// The absolute paths of the files the library of [node] imports; elek
  /// fingerprints those.
  static Set<String> _importedFiles(AstNode node) {
    final unit = node.thisOrAncestorOfType<CompilationUnit>();
    return {
      for (final directive
          in unit?.directives.whereType<ImportDirective>() ??
              const <ImportDirective>[])
        if (directive.libraryImport?.uri case final DirectiveUriWithSource uri)
          uri.source.fullName,
    };
  }
}
