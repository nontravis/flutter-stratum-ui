import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:stratum_lint/src/stratum_file.dart';

/// The layers of `lib/src/`; a file imports only its own layer or an earlier
/// one.
enum StratumLayer {
  /// Themes, animations, and extensions.
  themes,

  /// `components/common/`.
  common,

  /// Every other `components/<folder>/`.
  category,

  /// `application/`.
  application,
}

const _componentsFolder = 'lib/src/components/';

/// The layer of the package-relative [path]; null for a barrel or any file
/// outside the layered folders.
StratumLayer? layerOf(String path) {
  if (path.startsWith('lib/src/themes/') ||
      path.startsWith('lib/src/animations/') ||
      path.startsWith('lib/src/extensions/')) {
    return StratumLayer.themes;
  }
  if (path.startsWith('lib/src/application/')) return StratumLayer.application;
  if (!path.startsWith(_componentsFolder)) return null;
  final rest = path.substring(_componentsFolder.length);
  if (!rest.contains('/')) return null;
  return rest.startsWith('common/')
      ? StratumLayer.common
      : StratumLayer.category;
}

/// The common files a themes-layer file may import: the declarations
/// `CLAUDE.md` Architecture names for themes.
const Set<String> themesMayImportFromCommon = {
  'lib/src/components/common/responsive/window_size_scope.dart',
  'lib/src/components/common/responsive/screen_radius_scope.dart',
  'lib/src/components/common/responsive/keyboard_visibility_scope.dart',
  'lib/src/components/common/model/widget_style.dart',
  'lib/src/components/common/model/image_blur_filter.dart',
  'lib/src/components/common/style/text_style_builder.dart',
  'lib/src/components/common/responsive/device_window.dart',
  'lib/src/components/common/layout/scrim.dart',
};

/// One import or export, as the rows of [importProblem] see it.
final class ImportEdge {
  /// Creates an edge to [uri].
  const ImportEdge({
    required this.uri,
    this.targetPath,
    this.isExport = false,
    this.shownNames,
  });

  /// The URI as written.
  final String uri;

  /// The package-relative path of the target when it is a file of the same
  /// package.
  final String? targetPath;

  /// Whether the directive is an `export`.
  final bool isExport;

  /// The `show` names; null with no `show`.
  final List<String>? shownNames;
}

const _libSrc = 'lib/src/';
const _engineFolder = 'lib/src/components/display/chart_graph/engine/';
const _markdownFolder = 'lib/src/components/control/chat/markdown/';
const _chatViewFolder = 'lib/src/components/control/chat/view/';
const _remoteThemeFolder = 'lib/src/themes/remote/';
const _publicBarrelUri = 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
const _ownPackageUri = 'package:flutter_stratum_ui/';

/// The fix text for the first row [edge] breaks when [from] holds it; null
/// when none does.
String? importProblem(StratumFile from, ImportEdge edge) =>
    _layerProblem(from, edge) ??
    _packageProblem(from, edge) ??
    _exampleProblem(from, edge);

String? _layerProblem(StratumFile from, ImportEdge edge) {
  final target = edge.targetPath;
  if (target == null || from.app != StratumApp.library) return null;
  final fromLayer = layerOf(from.path);
  final toLayer = layerOf(target);
  if (fromLayer == null || toLayer == null) return null;
  if (fromLayer.index >= toLayer.index) return null;
  if (fromLayer == StratumLayer.themes &&
      themesMayImportFromCommon.contains(target)) {
    return null;
  }
  return 'Layers build only on earlier ones (themes, common, category, '
      'application); move the shared code down a layer.';
}

String? _packageProblem(StratumFile from, ImportEdge edge) {
  if (from.app != StratumApp.library || !from.path.startsWith(_libSrc)) {
    return null;
  }
  final uri = edge.uri;
  final path = from.path;
  if (uri == 'package:flutter/material.dart') {
    return 'Import material_ui or the Flutter widgets library instead of the '
        'SDK Material library.';
  }
  if (uri.startsWith('package:octo_image/') &&
      !_showsOnly(edge.shownNames, 'OctoImage')) {
    return 'Import octo_image with show OctoImage only.';
  }
  if (uri.startsWith('package:fl_chart/') && !path.startsWith(_engineFolder)) {
    return 'Only components/display/chart_graph/engine/ talks to fl_chart; go '
        'through its adapter.';
  }
  if (uri.startsWith('package:gpt_markdown/') &&
      !path.startsWith(_markdownFolder)) {
    return 'Only components/control/chat/markdown/ talks to gpt_markdown.';
  }
  if ((uri.startsWith('package:flutter_chat_ui/') ||
          uri.startsWith('package:flutter_chat_core/')) &&
      !path.startsWith(_chatViewFolder)) {
    return 'Only components/control/chat/view/ imports or exports the chat '
        'engine packages.';
  }
  if (uri == 'dart:io' && path.startsWith(_remoteThemeFolder)) {
    return 'Remote theme code runs on the web too; keep dart:io out of '
        'themes/remote/.';
  }
  return null;
}

bool _showsOnly(List<String>? names, String name) =>
    names != null && names.length == 1 && names.single == name;

String? _exampleProblem(StratumFile from, ImportEdge edge) {
  if (from.app != StratumApp.example || !from.isLib) return null;
  if (!edge.uri.startsWith(_ownPackageUri) || edge.uri == _publicBarrelUri) {
    return null;
  }
  return 'The example app shows the public API; import '
      '$_publicBarrelUri.';
}

/// Reports an import or export that breaks the layer order or a package
/// boundary.
class RestrictedImport extends AnalysisRule {
  /// Creates the rule.
  RestrictedImport()
    : super(
        name: 'stratum_restricted_import',
        description: 'Keep imports inside the layer and package boundaries.',
      );

  /// The diagnostic this rule reports.
  static const LintCode code = LintCode(
    'stratum_restricted_import',
    "This file may not import '{0}'.",
    correctionMessage: '{1}',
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
    final visitor = _Visitor(this, file, context.package!.root.path);
    registry
      ..addImportDirective(this, visitor)
      ..addExportDirective(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.file, String packageRoot)
    : rootPrefix = '${packageRoot.replaceAll(r'\', '/')}/';

  final RestrictedImport rule;
  final StratumFile file;

  /// The package root with a trailing slash, in posix form.
  final String rootPrefix;

  @override
  void visitImportDirective(ImportDirective node) =>
      _visit(node, node.libraryImport?.uri, isExport: false);

  @override
  void visitExportDirective(ExportDirective node) =>
      _visit(node, node.libraryExport?.uri, isExport: true);

  void _visit(
    NamespaceDirective node,
    DirectiveUri? resolved, {
    required bool isExport,
  }) {
    final shown = _shownNames(node);
    _check(node.uri, resolved, shown, isExport);
    for (final configuration in node.configurations) {
      _check(configuration.uri, configuration.resolvedUri, shown, isExport);
    }
  }

  void _check(
    StringLiteral literal,
    DirectiveUri? resolved,
    List<String>? shown,
    bool isExport,
  ) {
    final uri = literal.stringValue;
    if (uri == null) return;
    final edge = ImportEdge(
      uri: uri,
      targetPath: _targetPath(resolved),
      isExport: isExport,
      shownNames: shown,
    );
    final problem = importProblem(file, edge);
    if (problem == null) return;
    rule.reportAtNode(literal, arguments: [uri, problem]);
  }

  String? _targetPath(DirectiveUri? resolved) {
    if (resolved is! DirectiveUriWithSource) return null;
    final path = resolved.source.fullName.replaceAll(r'\', '/');
    return path.startsWith(rootPrefix)
        ? path.substring(rootPrefix.length)
        : null;
  }

  static List<String>? _shownNames(NamespaceDirective node) {
    final shows = node.combinators.whereType<ShowCombinator>().toList();
    if (shows.isEmpty) return null;
    return [for (final show in shows) ...show.shownNames.map((n) => n.name)];
  }
}
