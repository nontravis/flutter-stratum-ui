import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart'
    show ErrorsResult, LibraryElementResult, ResolvedUnitResult;
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/file_system/overlay_file_system.dart';
import 'package:analyzer/file_system/physical_file_system.dart';
// The public collection takes no byte store, and only a byte store on disk
// keeps the element model between test processes.
import 'package:analyzer/src/dart/analysis/analysis_context_collection.dart'
    show AnalysisContextCollectionImpl;
import 'package:analyzer/src/dart/analysis/file_byte_store.dart'
    show EvictingFileByteStore;
import 'package:path/path.dart' as p;

/// The window-size policy checker over the resolved AST.
///
/// Every Dart file under `root` is resolved by `package:analyzer`, with
/// overlays standing in for files that exist only in memory. A rule hit is
/// `path:line: <source>`:
///
/// (a) a `<`, `<=`, `>`, or `>=` whose resolved operator is declared by
///     `WindowSize`, or whose operand reads `.index` off a `WindowSize`
///     (order rule);
/// (b) a `switch` expression or statement over a `WindowSize` value with a
///     `default` or `_` case (order rule);
/// (c) a size-to-number table over `WindowSize` (size table rule): a `switch`
///     expression over one, or a conditional expression whose condition tests
///     one by `==` or `!=`, whose static type is `num`, `int`, or `double`; a
///     `switch` statement over one, or an if chain whose conditions test one
///     by `==` or `!=`, with a branch that returns or assigns a number; a map
///     literal keyed by one with number values. An if chain is one hit, at
///     its head.
///
/// A `WidgetSize` number table stays allowed, as do its order comparisons;
/// `WindowSize`'s operators stay public for app code, so the rule reads the
/// resolved operator's declaring element instead of the source text.
///
/// One [AnalysisContextCollection] serves every call in the process, so the
/// warm context is paid for once; overlays swap between calls without a
/// rebuild of the element model, and a call re-resolves only the files an
/// overlay change affects.
final class WindowSizePolicyChecker {
  /// Scans the package rooted at the process's working directory.
  new() {
    final packageRoot = Directory.current.path;
    _store = EvictingFileByteStore(_createCache(packageRoot), _cacheMaxBytes);
    _collection = AnalysisContextCollectionImpl(
      byteStore: _store,
      includedPaths: [packageRoot],
      resourceProvider: _provider,
      sdkPath: _dartSdkPath(),
    );
    _analyzedFiles = {
      for (final context in _collection.contexts)
        for (final path in context.contextRoot.analyzedFiles())
          if (p.extension(path) == '.dart') path,
    };
  }

  /// The cache path under the machine-wide cache root.
  static const String _cacheFolder = 'stratum_ui/window_size_policy';

  /// Creates and returns the folder that keeps the analyzer's element model
  /// between processes, as the analysis server does: the first creatable of
  /// `$XDG_CACHE_HOME`, `$HOME/.cache`, and the package's `.dart_tool`. One
  /// folder serves every checkout and worktree of the machine, safely, since
  /// its keys are content signatures and URIs, never paths.
  static String _createCache(String packageRoot) {
    final environment = Platform.environment;
    final roots = [
      ?_absoluteOrNull(environment['XDG_CACHE_HOME']),
      if (_absoluteOrNull(environment['HOME']) case final home?)
        p.join(home, '.cache'),
    ];
    for (final root in roots) {
      final cache = p.join(root, _cacheFolder);
      try {
        Directory(cache).createSync(recursive: true);
        return cache;
      } on FileSystemException {
        continue;
      }
    }
    final cache = p.join(packageRoot, '.dart_tool', _cacheFolder);
    Directory(cache).createSync(recursive: true);
    return cache;
  }

  /// [path] when it is absolute, as the XDG base directory spec requires of
  /// its variables, else `null`.
  static String? _absoluteOrNull(String? path) =>
      path != null && p.isAbsolute(path) ? path : null;

  /// The cache size past which the oldest entries are evicted; one full
  /// build of the package writes about 130 MB.
  static const int _cacheMaxBytes = 512 << 20;

  final OverlayResourceProvider _provider = OverlayResourceProvider(
    PhysicalResourceProvider.INSTANCE,
  );

  late final EvictingFileByteStore _store;

  late final AnalysisContextCollection _collection;

  /// The Dart files on disk that the analyzer analyzes, listed once before any
  /// overlay applies, since a walk of the whole package costs more than a
  /// scan call.
  late final Set<String> _analyzedFiles;

  final List<String> _appliedOverlays = [];

  /// Each resolved file's hits, kept until an overlay change affects the
  /// file, so a probe call resolves only what the probe can change.
  final Map<String, List<String>> _fileHits = {};

  EnumElement? _windowSize;

  EnumElement? _widgetSize;

  /// The rule hits under `root`, one `path:line: <source>` per break.
  Future<List<String>> windowSizeRuleHits({
    required String root,
    Map<String, String> overlays = const {},
  }) async {
    await _applyOverlays(overlays);
    await _resolveEnums();
    final hits = <String>[];
    for (final file in _dartFilesUnder(root, overlays: overlays)) {
      hits.addAll(_fileHits[file] ??= await _resolveFileHits(file));
    }
    await _store.flush();
    hits.sort();
    return hits;
  }

  /// The Dart files under `root` that the analyzer analyzes, plus every
  /// overlay inside `root` that it would analyze, so an in-memory probe is
  /// scanned without touching the disk. The analyzer's own file set keeps this
  /// list consistent with `analysis_options.yaml` excludes.
  List<String> _dartFilesUnder(
    String root, {
    Map<String, String> overlays = const {},
  }) {
    final absoluteRoot = _absolute(root);
    if (!Directory(absoluteRoot).existsSync()) {
      throw StateError('No such directory: $absoluteRoot');
    }
    final contextRoots = [
      for (final context in _collection.contexts) context.contextRoot,
    ];
    final files = <String>{
      for (final path in _analyzedFiles)
        if (p.isWithin(absoluteRoot, path)) path,
    };
    for (final overlay in overlays.keys) {
      final absolute = _absolute(overlay);
      if (p.isWithin(absoluteRoot, absolute) &&
          contextRoots.any((contextRoot) => contextRoot.isAnalyzed(absolute))) {
        files.add(absolute);
      }
    }
    return files.toList()..sort();
  }

  /// The rule hits of one file, from a fresh resolution.
  Future<List<String>> _resolveFileHits(String file) async {
    final context = _collection.contextFor(file);
    final result = await context.currentSession.getResolvedUnit(file);
    if (result is! ResolvedUnitResult) return const [];
    final visitor = _PolicyVisitor(
      windowSize: _windowSize,
      widgetSize: _widgetSize,
    );
    result.unit.accept(visitor);
    final path = _relative(file);
    final lines = result.lineInfo;
    return [
      for (final hit in visitor.hits)
        '$path:${lines.getLocation(hit.offset).lineNumber}: ${hit.source}',
    ];
  }

  /// The compile errors of every overlay file, each
  /// `path:line: <code>: <message>`, so a probe can prove the tree rejects
  /// an undeclared value.
  Future<List<String>> compileErrors(Map<String, String> overlays) async {
    await _applyOverlays(overlays);
    final errors = <String>[];
    for (final path in overlays.keys) {
      final file = _absolute(path);
      final context = _collection.contextFor(file);
      final result = await context.currentSession.getErrors(file);
      if (result is! ErrorsResult) continue;
      for (final diagnostic in result.diagnostics) {
        final line = result.lineInfo.getLocation(diagnostic.offset).lineNumber;
        final name = diagnostic.diagnosticCode.lowerCaseName;
        final message = diagnostic.problemMessage.messageText(
          includeUrl: false,
        );
        errors.add('${_relative(file)}:$line: $name: $message');
      }
    }
    errors.sort();
    return errors;
  }

  /// Frees the analysis context.
  Future<void> dispose() => _collection.dispose();

  /// Swaps the overlays: removes the ones no longer wanted, writes the new
  /// ones, and invalidates both sets, so the next result sees the change
  /// without rebuilding the context.
  Future<void> _applyOverlays(Map<String, String> overlays) async {
    final next = {
      for (final entry in overlays.entries) _absolute(entry.key): entry.value,
    };
    final changed = <String>{};
    _appliedOverlays.where((stale) => !next.containsKey(stale)).forEach((
      stale,
    ) {
      _provider.removeOverlay(stale);
      changed.add(stale);
    });
    for (final entry in next.entries) {
      final untouched =
          _provider.hasOverlay(entry.key) &&
          _provider.getFile(entry.key).readAsStringSync() == entry.value;
      if (!untouched) {
        _provider.setOverlay(
          entry.key,
          content: entry.value,
          modificationStamp: 0,
        );
        changed.add(entry.key);
      }
    }
    if (changed.isNotEmpty) {
      final context = _collection.contextFor(changed.first);
      changed.forEach(context.changeFile);
      final affected = await context.applyPendingFileChanges();
      affected.followedBy(changed).forEach(_fileHits.remove);
    }
    _appliedOverlays
      ..clear()
      ..addAll(next.keys);
  }

  /// Resolves the `WindowSize` and `WidgetSize` enum elements from their
  /// declaring libraries, once, so every unit matches by element identity
  /// however it imports them: directly, or through any barrel's `export`
  /// chain (`LibraryImport.importedLibrary.getEnum` stops at the first hop).
  Future<void> _resolveEnums() async {
    if (_windowSize != null && _widgetSize != null) return;
    final session = _collection.contexts.first.currentSession;
    final windowLibrary = await session.getLibraryByUri(
      'package:flutter_stratum_ui/src/themes/constant/window_size.dart',
    );
    final widgetLibrary = await session.getLibraryByUri(
      'package:flutter_stratum_ui/src/themes/constant/widget_size.dart',
    );
    _windowSize = windowLibrary is LibraryElementResult
        ? windowLibrary.element.getEnum('WindowSize')
        : null;
    _widgetSize = widgetLibrary is LibraryElementResult
        ? widgetLibrary.element.getEnum('WidgetSize')
        : null;
  }
}

/// One recorded rule break: its offset in the unit and its source text.
class _Hit {
  const new(this.offset, this.source);

  final int offset;

  final String source;
}

/// Walks a resolved unit and records one [_Hit] per rule break.
class _PolicyVisitor extends RecursiveAstVisitor<void> {
  /// Records hits while walking a unit that names [windowSize] or
  /// [widgetSize], however it imports them.
  new({required this.windowSize, required this.widgetSize});

  /// The declaring `WindowSize` enum element, or `null` while unresolved.
  final EnumElement? windowSize;

  /// The declaring `WidgetSize` enum element, or `null` while unresolved.
  final EnumElement? widgetSize;

  /// One entry per rule break the unit holds.
  final List<_Hit> hits = [];

  @override
  void visitBinaryExpression(BinaryExpression node) {
    final operator = node.operator.type;
    if (operator == TokenType.LT ||
        operator == TokenType.LT_EQ ||
        operator == TokenType.GT ||
        operator == TokenType.GT_EQ) {
      final element = node.element;
      final byOperator =
          element != null && element.enclosingElement == windowSize;
      if (byOperator ||
          _isWindowIndex(node.leftOperand) ||
          _isWindowIndex(node.rightOperand)) {
        hits.add(
          _Hit(node.offset, 'order comparison ${node.toSource()} (order rule)'),
        );
      }
    }
    super.visitBinaryExpression(node);
  }

  @override
  void visitSwitchExpression(SwitchExpression node) {
    final subject = node.expression.staticType;
    final isWindow = _is(subject, windowSize);
    final isWidget = _is(subject, widgetSize);
    if (isWindow || isWidget) {
      var hasCatchAll = false;
      for (final switchCase in node.cases) {
        if (_isCatchAllPattern(switchCase.guardedPattern.pattern)) {
          hasCatchAll = true;
          break;
        }
      }
      if (hasCatchAll) {
        hits.add(
          _Hit(node.offset, 'catch-all switch ${node.toSource()} (order rule)'),
        );
      }
      if (isWindow && _isNumeric(node.staticType)) {
        hits.add(
          _Hit(
            node.offset,
            'size-to-number ${node.toSource()} (size table rule)',
          ),
        );
      }
    }
    super.visitSwitchExpression(node);
  }

  @override
  void visitSwitchStatement(SwitchStatement node) {
    final subject = node.expression.staticType;
    if (_is(subject, windowSize)) {
      for (final member in node.members) {
        final isCatchAll =
            member is SwitchDefault ||
            (member is SwitchPatternCase &&
                _isCatchAllPattern(member.guardedPattern.pattern));
        if (isCatchAll) {
          hits.add(
            _Hit(
              node.offset,
              'catch-all switch ${node.toSource()} (order rule)',
            ),
          );
          break;
        }
      }
    }
    if (_isWindowSize(subject) && node.members.any(_yieldsNumber)) {
      hits.add(
        _Hit(
          node.offset,
          'size-to-number ${node.toSource()} (size table rule)',
        ),
      );
    }
    super.visitSwitchStatement(node);
  }

  @override
  void visitConditionalExpression(ConditionalExpression node) {
    if (_testsSize(node.condition) && _isNumeric(node.staticType)) {
      hits.add(
        _Hit(
          node.offset,
          'size-to-number ${node.toSource()} (size table rule)',
        ),
      );
    }
    super.visitConditionalExpression(node);
  }

  @override
  void visitIfStatement(IfStatement node) {
    final parent = node.parent;
    final isChainHead =
        parent is! IfStatement || !identical(parent.elseStatement, node);
    if (isChainHead) {
      for (
        Statement? link = node;
        link is IfStatement;
        link = link.elseStatement
      ) {
        if (_testsSize(link.expression) && _yieldsNumber(link.thenStatement)) {
          hits.add(
            _Hit(
              node.offset,
              'size-to-number ${node.toSource()} (size table rule)',
            ),
          );
          break;
        }
      }
    }
    super.visitIfStatement(node);
  }

  @override
  void visitSetOrMapLiteral(SetOrMapLiteral node) {
    final type = node.staticType;
    if (node.isMap &&
        type is InterfaceType &&
        type.isDartCoreMap &&
        _isWindowSize(type.typeArguments.first) &&
        _isNumeric(type.typeArguments.last)) {
      hits.add(
        _Hit(
          node.offset,
          'size-to-number ${node.toSource()} (size table rule)',
        ),
      );
    }
    super.visitSetOrMapLiteral(node);
  }

  /// Whether [condition] tests a `WindowSize` by `==` or `!=`, alone or
  /// inside an `&&` or `||`.
  bool _testsSize(Expression condition) {
    final test = condition.unParenthesized;
    if (test is! BinaryExpression) return false;
    final operator = test.operator.type;
    if (operator == TokenType.AMPERSAND_AMPERSAND ||
        operator == TokenType.BAR_BAR) {
      return _testsSize(test.leftOperand) || _testsSize(test.rightOperand);
    }
    return (operator == TokenType.EQ_EQ || operator == TokenType.BANG_EQ) &&
        (_isWindowSize(test.leftOperand.staticType) ||
            _isWindowSize(test.rightOperand.staticType));
  }

  /// Whether [operand] reads `.index` off a `WindowSize` value.
  bool _isWindowIndex(Expression operand) {
    final read = operand.unParenthesized;
    final (target, name) = switch (read) {
      PrefixedIdentifier(:final prefix, :final identifier) => (
        prefix,
        identifier.name,
      ),
      PropertyAccess(:final realTarget, :final propertyName) => (
        realTarget,
        propertyName.name,
      ),
      _ => (null, null),
    };
    return name == 'index' && _is(target?.staticType, windowSize);
  }

  /// Whether [node] returns or assigns a number, outside any function
  /// nested in it.
  bool _yieldsNumber(AstNode node) {
    final finder = _NumberYieldFinder(_isNumeric);
    node.accept(finder);
    return finder.found;
  }

  bool _isWindowSize(DartType? type) => _is(type, windowSize);

  /// A `_` wildcard, or a constant `_` identifier used as a pattern.
  bool _isCatchAllPattern(DartPattern pattern) {
    if (pattern is WildcardPattern) return true;
    return pattern is ConstantPattern &&
        pattern.expression is SimpleIdentifier &&
        (pattern.expression as SimpleIdentifier).token.lexeme == '_';
  }

  bool _is(DartType? type, EnumElement? target) =>
      target != null && type is InterfaceType && type.element == target;

  bool _isNumeric(DartType? type) =>
      type is InterfaceType &&
      (type.isDartCoreNum || type.isDartCoreInt || type.isDartCoreDouble);
}

/// Finds a `return` or an assignment of a number in a branch, skipping the
/// bodies of functions nested in it, which yield to their own callers.
class _NumberYieldFinder extends RecursiveAstVisitor<void> {
  new(this._isNumeric);

  final bool Function(DartType? type) _isNumeric;

  /// Whether the walked branch returns or assigns a number.
  bool found = false;

  @override
  void visitReturnStatement(ReturnStatement node) {
    if (_isNumeric(node.expression?.staticType)) found = true;
    super.visitReturnStatement(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    if (_isNumeric(node.staticType)) found = true;
    super.visitAssignmentExpression(node);
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {}
}

String _absolute(String path) =>
    p.isAbsolute(path) ? p.normalize(path) : p.normalize(p.absolute(path));

String _relative(String file) => p.relative(file, from: Directory.current.path);

/// The Flutter SDK's bundled Dart SDK: `FLUTTER_ROOT`'s
/// `bin/cache/dart-sdk` when set, else the ancestor of the test runner's own
/// executable that holds it.
String _dartSdkPath() {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null && flutterRoot.isNotEmpty) {
    final sdk = p.join(flutterRoot, 'bin', 'cache', 'dart-sdk');
    if (Directory(sdk).existsSync()) return sdk;
  }
  var directory = File(Platform.resolvedExecutable).parent;
  while (true) {
    final candidate = p.join(directory.path, 'bin', 'cache', 'dart-sdk');
    if (Directory(candidate).existsSync()) return candidate;
    final parent = directory.parent;
    if (parent.path == directory.path) break;
    directory = parent;
  }
  throw StateError('No dart-sdk found above ${Platform.resolvedExecutable}');
}
