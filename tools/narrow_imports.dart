// Replaces every import of an own barrel with imports of the libraries that
// declare what the file uses, so a test reruns only when a file it reaches
// changes.
//
//   dart run tools/narrow_imports.dart [--dry-run] [--root <dir>] [<subdir> ...]
import 'dart:io';
import 'dart:math' as math;

import 'package:analyzer/dart/analysis/analysis_context.dart';
import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/doc_comment.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/diagnostic/diagnostic.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// Exit code for a command line the tool cannot read.
const usageExitCode = 64;

const _failureExitCode = 1;
const _defaultSubdirs = ['lib', 'test', 'widgetbook/lib', 'widgetbook/test'];
const _allowListPath = 'tools/own_barrel_imports_allowed.txt';
const _bundleDir = '.bundle';

Future<void> main(List<String> args) async {
  final options = _Options.parse(args);
  if (options == null) {
    stderr.writeln(
      'usage: dart run tools/narrow_imports.dart '
      '[--dry-run] [--root <dir>] [<subdir> ...]',
    );
    exit(usageExitCode);
  }
  try {
    await _run(options);
  } on _Abort catch (abort) {
    stderr.writeln(abort.message);
    exit(_failureExitCode);
  }
}

Future<void> _run(_Options options) async {
  final project = _Project.load(options.root);
  final scan = await _scan(project, options);
  if (scan.errors.isNotEmpty) {
    scan.errors.forEach(stderr.writeln);
    exit(_failureExitCode);
  }
  final names = scan.changed.keys.map(project.relative).toList()..sort();
  if (names.isNotEmpty) stdout.writeln(names.join('\n'));
  if (options.dryRun) {
    stdout.writeln('${names.length} files would change');
    return;
  }
  for (final entry in scan.changed.entries) {
    File(entry.key).writeAsStringSync(entry.value);
  }
  final problems = scan.changed.isEmpty
      ? const <String>[]
      : await _format(project, scan.changed.keys.toList());
  if (problems.isNotEmpty) {
    problems.forEach(stderr.writeln);
    exit(_failureExitCode);
  }
  stdout.writeln('${names.length} files changed');
}

/// The new text of every file to change, and every error that stops the run.
final class _Scan {
  final changed = <String, String>{};
  final errors = <String>[];
}

Future<_Scan> _scan(_Project project, _Options options) async {
  final collection = AnalysisContextCollection(
    includedPaths: [
      for (final dir in options.subdirs)
        if (Directory(p.join(options.root, dir)).existsSync())
          p.join(options.root, dir),
    ],
  );
  final scan = _Scan();
  final done = <String>{};
  for (final file in _filesIn(options.root, options.subdirs)) {
    if (done.contains(file)) continue;
    final result = await _contextFor(
      collection,
      file,
    ).currentSession.getResolvedLibrary(file);
    if (result is NotLibraryButPartResult) continue;
    if (result is! ResolvedLibraryResult) {
      scan.errors.add('${project.relative(file)}: the library did not resolve');
      continue;
    }
    for (final unit in result.units) {
      done.add(p.normalize(unit.path));
      scan.errors.addAll(_errorsOf(project, unit));
    }
    if (scan.errors.isNotEmpty || !project.isEditable(file)) continue;
    final rewritten = _Rewriter(project, result).rewrite();
    if (rewritten != null) scan.changed[file] = rewritten;
  }
  return scan;
}

Iterable<String> _errorsOf(_Project project, ResolvedUnitResult unit) => [
  for (final diagnostic in unit.diagnostics)
    if (diagnostic.severity == Severity.error)
      '${project.relative(unit.path)}: ${diagnostic.message}',
];

AnalysisContext _contextFor(AnalysisContextCollection collection, String file) {
  AnalysisContext? best;
  for (final context in collection.contexts) {
    final root = context.contextRoot.root.path;
    if (p.isWithin(root, file) &&
        (best == null || root.length > best.contextRoot.root.path.length)) {
      best = context;
    }
  }
  return best!;
}

List<String> _filesIn(String root, List<String> subdirs) {
  final files = <String>{};
  for (final dir in subdirs) {
    final directory = Directory(p.join(root, dir));
    if (!directory.existsSync()) continue;
    for (final entity in directory.listSync(recursive: true)) {
      if (entity is File &&
          entity.path.endsWith('.dart') &&
          !p.split(entity.path).contains(_bundleDir)) {
        files.add(p.normalize(entity.path));
      }
    }
  }
  return files.toList()..sort();
}

/// Formats [changed]; returns the problems to report, none when it ran clean.
Future<List<String>> _format(_Project project, List<String> changed) async {
  final format = await Process.run('dart', ['format', ...changed]);
  if (format.exitCode == 0) return const [];
  return [
    'dart format failed: ${format.stdout}${format.stderr}',
    'written but not tidied: ${changed.map(project.relative).join(', ')}',
  ];
}

final class _Abort implements Exception {
  const new(this.message);

  final String message;
}

final class _Options {
  const new(this.dryRun, this.root, this.subdirs);

  final bool dryRun;
  final String root;
  final List<String> subdirs;

  static _Options? parse(List<String> args) {
    var dryRun = false;
    var root = '.';
    final subdirs = <String>[];
    for (var i = 0; i < args.length; i++) {
      final arg = args[i];
      if (arg == '--dry-run') {
        dryRun = true;
      } else if (arg == '--root') {
        if (++i >= args.length) return null;
        root = args[i];
      } else if (arg.startsWith('-')) {
        return null;
      } else {
        subdirs.add(arg);
      }
    }
    return _Options(
      dryRun,
      p.normalize(p.absolute(root)),
      subdirs.isEmpty ? _defaultSubdirs : subdirs,
    );
  }
}

/// The own package: its name, barrels, conditional-export shims, and the
/// files the tool never edits.
final class _Project {
  new _(this.root, this.name, this.allowed);

  factory load(String root) {
    final pubspec = File(p.join(root, 'pubspec.yaml'));
    if (!pubspec.existsSync()) {
      throw _Abort('${pubspec.path}: not found');
    }
    final name = (loadYaml(pubspec.readAsStringSync()) as YamlMap)['name'];
    return _Project._(root, name as String, _readAllowList(root)).._scanLib();
  }

  final String root;
  final String name;
  final Set<String> allowed;

  /// Library paths whose unit declares nothing and exports unconditionally.
  final barrels = <String>{};

  /// Each target of a conditional export, to the library that exports it.
  final shimOf = <String, String>{};

  String get _libDir => p.join(root, 'lib');

  String relative(String path) =>
      p.posix.joinAll(p.split(p.relative(path, from: root)));

  bool isEditable(String path) =>
      !path.endsWith('.g.dart') &&
      !path.endsWith('.freezed.dart') &&
      !barrels.contains(path) &&
      !allowed.contains(path);

  /// The `package:` URI of the own library at [path].
  String uriOf(String path) =>
      'package:$name/${p.posix.joinAll(p.split(p.relative(path, from: _libDir)))}';

  /// Whether [directive], at [from], names a barrel as its URI or in a
  /// configuration.
  bool namesBarrel(String from, ImportDirective directive) => [
    directive.uri.stringValue,
    for (final configuration in directive.configurations)
      configuration.uri.stringValue,
  ].any((uri) => barrels.contains(_resolve(from, uri)));

  bool isOwn(LibraryElement library) =>
      library.uri.scheme == 'package' && library.uri.pathSegments.first == name;

  static Set<String> _readAllowList(String root) {
    final file = File(p.join(root, _allowListPath));
    if (!file.existsSync()) return {};
    return {
      for (final line in file.readAsLinesSync())
        if (line.trim().isNotEmpty && !line.trim().startsWith('#'))
          p.normalize(p.join(root, line.trim())),
    };
  }

  void _scanLib() {
    final lib = Directory(_libDir);
    if (!lib.existsSync()) return;
    for (final entity in lib.listSync(recursive: true)) {
      if (entity is! File ||
          !entity.path.endsWith('.dart') ||
          p.split(entity.path).contains(_bundleDir)) {
        continue;
      }
      final path = p.normalize(entity.path);
      final unit = parseString(
        content: entity.readAsStringSync(),
        throwIfDiagnostics: false,
      ).unit;
      final exports = unit.directives.whereType<ExportDirective>().toList();
      final conditional = exports.where((e) => e.configurations.isNotEmpty);
      for (final export in conditional) {
        for (final uri in [
          export.uri.stringValue,
          for (final c in export.configurations) c.uri.stringValue,
        ]) {
          final target = _resolve(path, uri);
          if (target != null) shimOf[target] = path;
        }
      }
      if (unit.declarations.isEmpty &&
          exports.isNotEmpty &&
          conditional.isEmpty) {
        barrels.add(path);
      }
    }
  }

  String? _resolve(String from, String? uri) {
    if (uri == null) return null;
    final prefix = 'package:$name/';
    if (uri.startsWith(prefix)) {
      return p.normalize(p.join(_libDir, uri.substring(prefix.length)));
    }
    if (uri.contains(':')) return null;
    return p.normalize(p.join(p.dirname(from), uri));
  }
}

String _pathOf(LibraryElement library) =>
    p.normalize(library.firstFragment.source.fullName);

String _baseName(String lookupName) => lookupName.endsWith('=')
    ? lookupName.substring(0, lookupName.length - 1)
    : lookupName;

/// The names a [namespace] holds once the [combinators] have narrowed it.
Map<String, Element> _applyCombinators(
  Map<String, Element> namespace,
  List<NamespaceCombinator> combinators,
) {
  var names = namespace;
  for (final combinator in combinators) {
    names = switch (combinator) {
      ShowElementCombinator() => {
        for (final e in names.entries)
          if (combinator.shownNames.contains(_baseName(e.key))) e.key: e.value,
      },
      HideElementCombinator() => {
        for (final e in names.entries)
          if (!combinator.hiddenNames.contains(_baseName(e.key)))
            e.key: e.value,
      },
    };
  }
  return names;
}

String _combinatorText(List<NamespaceCombinator> combinators) => combinators
    .map(
      (c) => switch (c) {
        ShowElementCombinator() => 'show ${c.shownNames.join(', ')}',
        HideElementCombinator() => 'hide ${c.hiddenNames.join(', ')}',
      },
    )
    .join(' ');

bool _supplies(Element? candidate, Element wanted) =>
    candidate != null && candidate.library == wanted.library;

/// Whether [import] makes [element] usable by its bare name.
bool _importSupplies(LibraryImport import, Element element) {
  final library = import.importedLibrary;
  if (library == null || import.prefix != null) return false;
  final names = _applyCombinators(
    library.exportNamespace.definedNames2,
    import.combinators,
  );
  return _supplies(names[element.lookupName], element);
}

/// The section of a directive the `directives_ordering` lint puts it in.
int _directiveGroup(String uri) {
  if (uri.startsWith('dart:')) return 0;
  if (uri.startsWith('package:')) return 1;
  return uri.contains('://') ? 2 : 3;
}

int _compareEntries(_Entry a, _Entry b) {
  final byUri = _compareDirectiveUri(a.uri, b.uri);
  return byUri != 0 ? byUri : a.position.compareTo(b.position);
}

/// The `directives_ordering` lint's order of two directive URIs: a package
/// is compared by name first, then by path.
int _compareDirectiveUri(String a, String b) {
  final bothPackages = a.startsWith('package:') && b.startsWith('package:');
  if (!bothPackages && !a.startsWith('/') && !b.startsWith('/')) {
    return a.compareTo(b);
  }
  final slashA = a.indexOf('/');
  final slashB = b.indexOf('/');
  if (slashA == -1 || slashB == -1) return a.compareTo(b);
  final byName = a.substring(0, slashA).compareTo(b.substring(0, slashB));
  return byName != 0
      ? byName
      : a.substring(slashA + 1).compareTo(b.substring(slashB + 1));
}

String _packageKey(Uri uri) => switch (uri.scheme) {
  'package' || 'dart' => '${uri.scheme}:${uri.pathSegments.first}',
  _ => uri.toString(),
};

/// Collects the top-level elements a library and its parts reference, apart
/// from its own, split into code references and documentation references.
final class _RefCollector extends GeneralizingAstVisitor<void> {
  new(this._library);

  final LibraryElement _library;
  final code = <String, Element>{};
  final docs = <String, Element>{};
  var _inDoc = false;

  void _add(Element? element) {
    final top = _importable(element);
    final library = top?.library;
    final name = top?.lookupName;
    if (top == null || library == null || name == null) return;
    if (library == _library) return;
    (_inDoc ? docs : code)['${library.uri}|$name'] = top;
  }

  /// The element an import must supply for [element] to be usable.
  Element? _importable(Element? element) {
    if (element == null ||
        element is ConstructorElement ||
        element is PrefixElement) {
      return null;
    }
    return switch (element.enclosingElement) {
      LibraryElement() => element,
      final ExtensionElement extension => extension,
      _ => null,
    };
  }

  bool _afterImportPrefix(SimpleIdentifier node) {
    final parent = node.parent;
    return switch (parent) {
      PrefixedIdentifier() =>
        parent.identifier == node && parent.prefix.element is PrefixElement,
      MethodInvocation(:final target) =>
        parent.methodName == node &&
            target is SimpleIdentifier &&
            target.element is PrefixElement,
      _ => false,
    };
  }

  @override
  void visitComment(Comment node) {
    final outer = _inDoc;
    _inDoc = true;
    super.visitComment(node);
    _inDoc = outer;
  }

  @override
  void visitDotShorthandPropertyAccess(DotShorthandPropertyAccess node) {}

  @override
  void visitDotShorthandInvocation(DotShorthandInvocation node) {
    node.typeArguments?.accept(this);
    node.argumentList.accept(this);
  }

  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) {
    node.typeArguments?.accept(this);
    node.argumentList.accept(this);
  }

  @override
  void visitNode(AstNode node) {
    switch (node) {
      case SimpleIdentifier() when !_afterImportPrefix(node):
        _add(node.element);
      case NamedType(:final element, importPrefix: null):
        _add(element);
      case Annotation():
        _addAnnotation(node);
      case MethodReferenceExpression():
        _add(node.element);
      case ExtensionOverride():
        _add(node.element);
      case FunctionExpressionInvocation():
        _add(node.element);
      case PatternField():
        _add(node.element);
      default:
    }
    if (node is CompoundAssignmentExpression) {
      _add(node.readElement);
      _add(node.writeElement);
    }
    super.visitNode(node);
  }

  void _addAnnotation(Annotation node) {
    final name = node.name;
    if (name is PrefixedIdentifier && name.prefix.element is PrefixElement) {
      return;
    }
    final element = node.element;
    _add(element is ConstructorElement ? element.enclosingElement : element);
  }
}

/// One barrel import and the directive that spells it.
final class _BarrelImport {
  new(this.element, this.directive);

  final LibraryImport element;
  final ImportDirective directive;

  bool get hasShow =>
      element.combinators.whereType<ShowElementCombinator>().isNotEmpty;

  Set<String> get hidden => {
    for (final hide in element.combinators.whereType<HideElementCombinator>())
      ...hide.hiddenNames,
  };
}

/// An import that replaces a barrel import, for the names it supplies.
final class _NewImport {
  new(this.uri, this.exportCombinators, this.namespace);

  final String uri;
  final String exportCombinators;

  /// What the target library exports once the export's combinators applied.
  final Map<String, Element> namespace;
  final supplied = <String>{};

  Set<String> get targetNames => {for (final n in namespace.keys) _baseName(n)};

  /// The names this import brings in under [barrel]'s show and hide.
  Map<String, Element> visible(_BarrelImport barrel) => {
    for (final entry in namespace.entries)
      if ((!barrel.hasShow || supplied.contains(_baseName(entry.key))) &&
          !barrel.hidden.contains(_baseName(entry.key)))
        entry.key: entry.value,
  };
}

/// Where an element can be imported from, instead of through a barrel.
final class _Target {
  new(this.library, this.uri, this.combinators, this.namespace);

  final LibraryElement library;
  final String uri;
  final String combinators;
  final Map<String, Element> namespace;
}

/// One import of the narrowed block: its text, and what it supplies.
final class _Entry {
  new(
    this.uri,
    this.text,
    this.supplies,
    this.position, {
    this.visible,
    this.leading = '',
  });

  final String uri;
  final String text;

  /// The comment lines above this import, or of a replaced barrel import it
  /// carries.
  final String leading;

  /// The comment lines of a dropped import that moved onto this one.
  String moved = '';
  final bool Function(Element) supplies;

  /// The place in the original block, to keep equal URIs in their order.
  final int position;

  /// The names a new import brings in; `null` for a kept import.
  final Map<String, Element>? visible;
}

final _ignoreLine = RegExp(r'^[ \t]*// ignore: ([^\n]*)\n', multiLine: true);
final _lintName = RegExp(r'^[a-z][a-z0-9_]*$');

/// Removes `unnecessary_import` from the `// ignore:` lines of a kept import.
///
/// The rewrite keeps an import only when it supplies a name no other import
/// does, so a suppression of the lint that flags a redundant import is stale.
/// A line left with no lint name goes away.
String _withoutStaleIgnore(String text) =>
    text.replaceAllMapped(_ignoreLine, (match) {
      final parts = match[1]!.split(',').map((part) => part.trim()).toList();
      if (!parts.contains('unnecessary_import')) return match[0]!;
      final rest = parts.where((part) => part != 'unnecessary_import').toList();
      if (!rest.any(_lintName.hasMatch)) return '';
      final indent = match[0]!.substring(0, match[0]!.indexOf('//'));
      return '$indent// ignore: ${rest.join(', ')}\n';
    });

/// A directive's source span, with the comments above it.
final class _Slice {
  new(this.start, this.bodyStart, this.end, this.leading);

  final int start;

  /// Where the directive itself begins.
  final int bodyStart;
  final int end;

  /// The comments above the directive, as they are written out again.
  final String leading;
}

final class _Edit {
  new(this.start, this.end, this.text);

  final int start;
  final int end;
  final String text;
}

/// Computes the narrowed text of one library's defining file.
final class _Rewriter {
  new(this._project, this._result)
    : _library = _result.element,
      _unit = _result.units.firstWhere(
        (u) => p.normalize(u.path) == _pathOf(_result.element),
      );

  final _Project _project;
  final ResolvedLibraryResult _result;
  final LibraryElement _library;
  final ResolvedUnitResult _unit;

  String get _where => _project.relative(_unit.path);

  /// The new file text, or `null` when no barrel import is left to narrow.
  String? rewrite() {
    final kept = <LibraryImport>[];
    final barrelImports = _splitImports(kept);
    if (barrelImports.isEmpty) return null;
    final refs = _collectRefs();
    final plan = _planImports(refs, kept, barrelImports);
    final slices = _importSlices();
    final comments = <String>[];
    final entries = _entries(barrelImports, plan, slices, comments);
    _dropUnnecessary(entries, [
      ...refs.code.values,
      ...refs.docs.values,
    ], comments);
    final edits = [_blockEdit(entries, slices, comments)];
    final docUris = _docImportUris(refs, entries, barrelImports);
    if (docUris.isNotEmpty) edits.add(_docImportEdit(docUris, slices.first));
    return _apply(edits);
  }

  _RefCollector _collectRefs() {
    final refs = _RefCollector(_library);
    for (final unit in _result.units) {
      for (final directive in unit.unit.directives) {
        for (final a in directive.metadata) {
          a.accept(refs);
        }
        directive.documentationComment?.accept(refs);
      }
      for (final d in unit.unit.declarations) {
        d.accept(refs);
      }
    }
    return refs;
  }

  /// For each barrel import, the new imports that supply what the code uses.
  Map<_BarrelImport, Map<String, _NewImport>> _planImports(
    _RefCollector refs,
    List<LibraryImport> kept,
    List<_BarrelImport> barrelImports,
  ) {
    final plan = {for (final b in barrelImports) b: <String, _NewImport>{}};
    for (final element in refs.code.values) {
      if (kept.any((i) => _importSupplies(i, element))) continue;
      final barrel = _providerOf(barrelImports, element);
      final target = _targetFor(barrel.element.importedLibrary!, element);
      plan[barrel]!
          .putIfAbsent(
            '${target.uri}|${target.combinators}',
            () => _NewImport(target.uri, target.combinators, target.namespace),
          )
          .supplied
          .add(_baseName(element.lookupName!));
    }
    return plan;
  }

  /// The source span of every import directive, in order.
  ///
  /// Throws when anything but blank space lies between two of them, since the
  /// block is written out again whole.
  List<_Slice> _importSlices() {
    final slices = <_Slice>[];
    for (final d in _unit.unit.directives.whereType<ImportDirective>()) {
      slices.add(_sliceOf(d, slices.lastOrNull?.end));
    }
    final content = _unit.content;
    for (var i = 1; i < slices.length; i++) {
      if (content
          .substring(slices[i - 1].end, slices[i].start)
          .trim()
          .isNotEmpty) {
        throw _Abort(
          '$_where: the imports are mixed with other directives or comments '
          'and cannot be rewritten',
        );
      }
    }
    return slices;
  }

  /// The span of [directive]; the comments set apart from it by a blank line
  /// join it when it follows another import that ends at [previousEnd], and
  /// they sit right above it from then on.
  _Slice _sliceOf(ImportDirective directive, int? previousEnd) {
    final content = _unit.content;
    final bodyStart = directive.beginToken.offset;
    var start = bodyStart;
    final comments = <Token>[];
    for (
      Token? c = directive.beginToken.precedingComments;
      c != null;
      c = c.next
    ) {
      comments.add(c);
    }
    var below = start;
    for (final comment in comments.reversed) {
      if (!_isDirectlyAbove(comment, below)) break;
      start = below = comment.offset;
    }
    var leading = content.substring(start, bodyStart);
    final detached = _detachedAbove(comments, previousEnd, start);
    if (detached != null) {
      start = detached.start;
      leading = detached.leading;
    }
    var end = directive.end;
    final lineEnd = content.indexOf('\n', end);
    final rest = content
        .substring(end, lineEnd == -1 ? content.length : lineEnd)
        .trimRight();
    if (rest.trimLeft().startsWith('//')) end += rest.length;
    return _Slice(start, bodyStart, end, leading);
  }

  /// The comments between two imports that a blank line sets apart from the
  /// second one, or `null` when there are none or one shares a line with code.
  ({int start, String leading})? _detachedAbove(
    List<Token> comments,
    int? previousEnd,
    int attachedStart,
  ) {
    if (previousEnd == null) return null;
    final between = [
      for (final c in comments)
        if (c.offset >= previousEnd) c,
    ];
    if (between.isEmpty || between.first.offset >= attachedStart) return null;
    final content = _unit.content;
    final first = between.first;
    final lineStart = content.lastIndexOf('\n', first.offset - 1) + 1;
    if (lineStart < previousEnd ||
        content.substring(lineStart, first.offset).trim().isNotEmpty) {
      return null;
    }
    final blankBefore =
        '\n'.allMatches(content.substring(previousEnd, lineStart)).length > 1;
    final text = content.substring(first.offset, between.last.end);
    return (start: lineStart, leading: '${blankBefore ? '\n' : ''}$text\n');
  }

  bool _isDirectlyAbove(Token comment, int below) {
    final content = _unit.content;
    final gap = content.substring(comment.end, below);
    if (gap.trim().isNotEmpty || '\n'.allMatches(gap).length > 1) return false;
    final lineStart = comment.offset == 0
        ? 0
        : content.lastIndexOf('\n', comment.offset - 1) + 1;
    return content.substring(lineStart, comment.offset).trim().isEmpty;
  }

  /// The imports of the narrowed block: kept ones as written, each barrel
  /// import replaced by its new imports.
  List<_Entry> _entries(
    List<_BarrelImport> barrelImports,
    Map<_BarrelImport, Map<String, _NewImport>> plan,
    List<_Slice> slices,
    List<String> comments,
  ) {
    final content = _unit.content;
    final imports = {
      for (final i in _library.firstFragment.libraryImports)
        i.importKeywordOffset: i,
    };
    final barrels = {
      for (final b in barrelImports) b.directive.importKeyword.offset: b,
    };
    final directives = _unit.unit.directives.whereType<ImportDirective>();
    final entries = <_Entry>[];
    final emitted = <String>{};
    for (final (index, directive) in directives.indexed) {
      final key = directive.importKeyword.offset;
      final barrel = barrels[key];
      if (barrel == null) {
        final import = imports[key]!;
        entries.add(
          _Entry(
            directive.uri.stringValue!,
            content.substring(slices[index].bodyStart, slices[index].end),
            (e) => _importSupplies(import, e),
            index,
            leading: _withoutStaleIgnore(slices[index].leading),
          ),
        );
        continue;
      }
      var leading = slices[index].leading;
      if (leading.isNotEmpty) comments.add(leading);
      final news = plan[barrel]!.values.toList()
        ..sort((a, b) => a.uri.compareTo(b.uri));
      for (final import in news) {
        final text = _importText(barrel, import);
        final carried = leading;
        leading = '';
        if (!emitted.add(text)) continue;
        final visible = import.visible(barrel);
        entries.add(
          _Entry(
            import.uri,
            text,
            (e) => _supplies(visible[e.lookupName], e),
            index,
            visible: visible,
            leading: carried,
          ),
        );
      }
    }
    return entries;
  }

  /// Drops each import whose used elements another remaining import also
  /// supplies, trying those that supply the fewest first.
  ///
  /// The comment of a dropped import moves onto the next remaining import, or
  /// into [comments] when none follows.
  void _dropUnnecessary(
    List<_Entry> entries,
    Iterable<Element> used,
    List<String> comments,
  ) {
    int count(_Entry entry) => used.where(entry.supplies).length;
    final candidates = entries.where((e) => count(e) > 0).toList()
      ..sort((a, b) => count(a).compareTo(count(b)));
    for (final candidate in candidates) {
      final others = entries.where((e) => e != candidate);
      final covered = used
          .where(candidate.supplies)
          .every((u) => others.any((o) => o.supplies(u)));
      if (!covered) continue;
      final next = entries.indexOf(candidate);
      entries.removeAt(next);
      final own = candidate.visible == null ? candidate.leading : '';
      final comment = candidate.moved + own;
      if (comment.isEmpty) continue;
      if (next < entries.length) {
        entries[next].moved = comment + entries[next].moved;
      } else {
        comments.add(comment);
      }
    }
  }

  /// The edit that writes the sorted import block over the old one.
  ///
  /// A comment of a replaced barrel import whose imports are all gone goes
  /// above the first import of the block.
  _Edit _blockEdit(
    List<_Entry> entries,
    List<_Slice> slices,
    List<String> comments,
  ) {
    final carried = {for (final e in entries) e.leading};
    final orphans = _withoutLeadingBlank(
      comments.where((c) => !carried.contains(c)).join(),
    );
    final groups = <int, List<_Entry>>{};
    for (final entry in entries) {
      groups.putIfAbsent(_directiveGroup(entry.uri), () => []).add(entry);
    }
    final blocks = [
      for (final group in (groups.keys.toList()..sort()))
        _withoutLeadingBlank(
          (groups[group]!..sort(_compareEntries))
              .map((e) => '${e.moved}${e.leading}${e.text}')
              .join('\n'),
        ),
    ];
    final text = entries.isEmpty
        ? orphans.trimRight()
        : '$orphans${blocks.join('\n\n')}';
    return _Edit(slices.first.start, slices.last.end, text);
  }

  /// The blank line a comment brings stays only between two imports.
  String _withoutLeadingBlank(String text) =>
      text.replaceFirst(RegExp(r'^\n+'), '');

  List<_BarrelImport> _splitImports(List<LibraryImport> kept) {
    final directives = {
      for (final d in _unit.unit.directives.whereType<ImportDirective>())
        d.importKeyword.offset: d,
    };
    final barrelImports = <_BarrelImport>[];
    for (final import in _library.firstFragment.libraryImports) {
      final directive = directives[import.importKeywordOffset];
      final target = import.importedLibrary;
      if (directive != null &&
          directive.configurations.isNotEmpty &&
          _project.namesBarrel(_unit.path, directive)) {
        throw _Abort(
          '$_where: an import with a configuration that names a barrel '
          'must be narrowed by hand',
        );
      }
      if (import.isSynthetic ||
          directive == null ||
          directive.configurations.isNotEmpty ||
          target == null ||
          !_project.barrels.contains(_pathOf(target))) {
        kept.add(import);
        continue;
      }
      if (import.prefix != null) {
        throw _Abort('$_where: a barrel import with a prefix cannot narrow');
      }
      barrelImports.add(_BarrelImport(import, directive));
    }
    return barrelImports;
  }

  _BarrelImport _providerOf(List<_BarrelImport> barrels, Element element) {
    for (final barrel in barrels) {
      if (_importSupplies(barrel.element, element)) return barrel;
    }
    throw _Abort(
      '$_where: no import supplies ${element.lookupName} '
      'from ${element.library?.uri}',
    );
  }

  _Target _targetFor(LibraryElement barrel, Element element) {
    final owner = element.library!;
    if (_project.isOwn(owner)) {
      final shim = _project.shimOf[_pathOf(owner)];
      final uri = shim == null ? '${owner.uri}' : _project.uriOf(shim);
      return _Target(owner, uri, '', owner.exportNamespace.definedNames2);
    }
    final candidates = <_Target>[];
    _collectTargets(barrel, element, candidates, {});
    if (candidates.isEmpty) {
      throw _Abort(
        '$_where: no export of ${barrel.uri} supplies ${element.lookupName}',
      );
    }
    final declaring = _packageKey(owner.uri);
    for (final candidate in candidates) {
      if (_packageKey(candidate.library.uri) == declaring) return candidate;
    }
    var best = candidates.first;
    for (final candidate in candidates) {
      if (candidate.namespace.length < best.namespace.length) {
        best = candidate;
      }
    }
    return best;
  }

  void _collectTargets(
    LibraryElement barrel,
    Element element,
    List<_Target> out,
    Set<LibraryElement> seen,
  ) {
    if (!seen.add(barrel)) return;
    for (final export in barrel.firstFragment.libraryExports) {
      final target = export.exportedLibrary;
      if (target == null) continue;
      if (_project.barrels.contains(_pathOf(target))) {
        if (export.combinators.isNotEmpty) {
          throw _Abort(
            '${_project.relative(_pathOf(barrel))}: an export of a barrel '
            'with a combinator cannot narrow',
          );
        }
        _collectTargets(target, element, out, seen);
      } else if (!_project.isOwn(target)) {
        final names = _applyCombinators(
          target.exportNamespace.definedNames2,
          export.combinators,
        );
        if (_supplies(names[element.lookupName], element)) {
          out.add(
            _Target(
              target,
              '${target.uri}',
              _combinatorText(export.combinators),
              names,
            ),
          );
        }
      }
    }
  }

  String _importText(_BarrelImport barrel, _NewImport import) {
    final parts = ["import '${import.uri}'"];
    if (import.exportCombinators.isNotEmpty) {
      parts.add(import.exportCombinators);
    }
    if (barrel.hasShow) {
      parts.add('show ${(import.supplied.toList()..sort()).join(', ')}');
    }
    final hidden = (barrel.hidden.where(import.targetNames.contains).toList()
      ..sort());
    if (hidden.isNotEmpty) parts.add('hide ${hidden.join(', ')}');
    return '${parts.join(' ')};';
  }

  List<String> _docImportUris(
    _RefCollector refs,
    List<_Entry> entries,
    List<_BarrelImport> barrelImports,
  ) {
    final docImports =
        _libraryDirective?.documentationComment?.docImports ??
        const <DocImport>[];
    final existing = {
      for (final docImport in docImports) docImport.import.uri.stringValue,
    };
    final uris = <String>{};
    for (final element in refs.docs.values) {
      if (entries.any((e) => e.supplies(element))) continue;
      final provider = barrelImports
          .where((b) => _importSupplies(b.element, element))
          .firstOrNull;
      if (provider == null) continue;
      final uri = _targetFor(provider.element.importedLibrary!, element).uri;
      if (!existing.contains(uri)) uris.add(uri);
    }
    return uris.toList()..sort();
  }

  LibraryDirective? get _libraryDirective =>
      _unit.unit.directives.whereType<LibraryDirective>().firstOrNull;

  _Edit _docImportEdit(List<String> uris, _Slice imports) {
    final lines = [for (final uri in uris) "/// @docImport '$uri';"];
    final library = _libraryDirective;
    if (library == null) return _withNewLibraryDirective(lines, imports.start);
    final comment = library.documentationComment;
    if (comment == null) {
      return _Edit(library.offset, library.offset, '${lines.join('\n')}\n');
    }
    if (!comment.tokens.first.lexeme.startsWith('///')) {
      throw _Abort(
        '$_where: a block doc comment on the library directive '
        'cannot take a doc import',
      );
    }
    final end = comment.tokens.last.end;
    return _Edit(end, end, '\n${lines.join('\n')}');
  }

  _Edit _withNewLibraryDirective(List<String> lines, int importsStart) {
    final first = math.min(_unit.unit.directives.first.offset, importsStart);
    return _Edit(first, first, '${lines.join('\n')}\nlibrary;\n\n');
  }

  String? _apply(List<_Edit> edits) {
    var content = _unit.content;
    edits.sort((a, b) {
      final byStart = b.start.compareTo(a.start);
      return byStart != 0 ? byStart : b.end.compareTo(a.end);
    });
    for (final edit in edits) {
      content = content.replaceRange(edit.start, edit.end, edit.text);
    }
    return content == _unit.content ? null : content;
  }
}
