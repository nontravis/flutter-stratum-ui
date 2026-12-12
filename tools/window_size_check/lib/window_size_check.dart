import 'dart:io';

import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/analysis/session.dart';
// The public collection takes no byte store; a store on disk keeps the
// element model between runs.
import 'package:analyzer/src/dart/analysis/analysis_context_collection.dart'
    show AnalysisContextCollectionImpl;
import 'package:analyzer/src/dart/analysis/file_byte_store.dart'
    show EvictingFileByteStore;
import 'package:path/path.dart' as p;

import 'src/policy_visitor.dart';

/// The folder under the package root whose files the rules cover.
const String componentsFolder = 'lib/src/components';

const String _windowSizeUri =
    'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

/// Resolves every analyzed Dart file under [componentsFolder] of the package
/// at [packageRoot] and returns its rule hits, sorted, one
/// `path:line: <description>` each, with `path` relative to [packageRoot].
///
/// Throws [StateError] when the folder is missing or `WindowSize` does not
/// resolve (no `pub get`), so a broken setup never reads as clean.
Future<List<String>> findWindowSizeHits(String packageRoot) async {
  final root = p.normalize(p.absolute(packageRoot));
  final components = p.join(root, componentsFolder);
  if (!Directory(components).existsSync()) {
    throw StateError('No such directory: $components');
  }
  final store = EvictingFileByteStore(_createCache(root), _cacheMaxBytes);
  final collection = AnalysisContextCollectionImpl(
    byteStore: store,
    includedPaths: [components],
  );
  try {
    final hits = <String>[];
    for (final context in collection.contexts) {
      await _requireWindowSize(context.currentSession);
      for (final file in context.contextRoot.analyzedFiles()) {
        if (p.extension(file) != '.dart') continue;
        final result = await context.currentSession.getResolvedUnit(file);
        if (result is! ResolvedUnitResult) continue;
        final visitor = PolicyVisitor();
        result.unit.accept(visitor);
        final path = p.relative(file, from: root);
        for (final hit in visitor.hits) {
          final line = result.lineInfo.getLocation(hit.offset).lineNumber;
          hits.add('$path:$line: ${hit.description}');
        }
      }
    }
    await store.flush();
    return hits..sort();
  } finally {
    await collection.dispose();
  }
}

/// The cache size past which the least recently used entries are evicted: one
/// full build writes about 130 MB, so a run never evicts its own entries, and
/// the folder stops growing as the code changes over time.
const int _cacheMaxBytes = 1 << 30;

/// Creates and returns this checkout's analyzer cache under `.dart_tool`, one
/// per checkout, so other checkouts never evict its entries.
String _createCache(String root) {
  final cache = p.join(root, '.dart_tool', 'window_size_check', 'cache');
  Directory(cache).createSync(recursive: true);
  return cache;
}

Future<void> _requireWindowSize(AnalysisSession session) async {
  final library = await session.getLibraryByUri(_windowSizeUri);
  if (library is LibraryElementResult &&
      library.element.getEnum('WindowSize') != null) {
    return;
  }
  throw StateError(
    'Cannot resolve WindowSize from $_windowSizeUri; '
    'run `flutter pub get` in the package first.',
  );
}
