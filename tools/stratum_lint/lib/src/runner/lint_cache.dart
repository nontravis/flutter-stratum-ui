// The analyzer is pinned exactly, and no public API hashes bytes the way its
// cache keys do.
// ignore_for_file: implementation_imports
import 'dart:io';

import 'package:analyzer/src/summary/api_signature.dart';

const _overrideVariable = 'STRATUM_LINT_CACHE_DIR';
const _folderName = 'stratum_lint';
const _storePrefix = 'store-';
// The hex shape of [cacheSalt], so only a folder this tool named is deleted.
final _storeName = RegExp('^$_storePrefix[0-9a-f]{32}\$');
const _lastUsedName = '.last_used';
const _unusedStoreAge = Duration(days: 14);
const _maxCacheBytes = 2 * 1024 * 1024 * 1024;

/// Returns the per-user folder that holds the stores, shared by every checkout;
/// null when [environment] names none.
///
/// The folder is `stratum_lint` inside `STRATUM_LINT_CACHE_DIR` in
/// [environment], else inside the platform cache folder.
String? cacheRootFor(
  Map<String, String> environment, {
  String? operatingSystem,
}) {
  String? folder(String name) => switch (environment[name]) {
    null || '' => null,
    final value => value,
  };
  final override = folder(_overrideVariable);
  if (override != null) return '$override/$_folderName';
  final home = folder('HOME');
  final base = switch (operatingSystem ?? Platform.operatingSystem) {
    'windows' => folder('LOCALAPPDATA'),
    'macos' => home == null ? null : '$home/Library/Caches',
    _ => folder('XDG_CACHE_HOME') ?? (home == null ? null : '$home/.cache'),
  };
  return base == null ? null : '$base/$_folderName';
}

/// Hashes every `.dart` file under [ruleLibDir], the rule package's
/// `pubspec.lock`, and [dartVersion].
///
/// The analyzer's cache key holds rule names only, so a store lives under this
/// salt: a changed rule starts a fresh store. Every checkout with the same salt
/// shares one store. A `lib/` file's result is reused across checkouts; a
/// `test/` file has an absolute URI, so each checkout resolves its own.
///
/// The salt covers the rule package only. A rule also reads files it does not
/// analyze (the barrel an import names, the list that marks the repository
/// root), and the cache does not track them, so run a release tag's gate with
/// `--no-cache`.
String cacheSalt({required String ruleLibDir, String? dartVersion}) {
  final signature = ApiSignature();
  final sources =
      Directory(ruleLibDir)
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in sources) {
    signature
      ..addString(file.path.substring(ruleLibDir.length))
      ..addBytes(file.readAsBytesSync());
  }
  final lock = File('$ruleLibDir/../pubspec.lock');
  signature
    ..addString(dartVersion ?? Platform.version)
    ..addBytes(lock.existsSync() ? lock.readAsBytesSync() : const <int>[]);
  return signature.toHex();
}

/// Creates `<cacheRoot>/store-<salt>`, then evicts what is no longer used.
///
/// Another salt's store goes only after two weeks without a run, since another
/// branch may use it. Above [maxBytes] in total, the oldest entries go first.
/// A run that loses an entry to another run computes it again.
Directory prepareStore({
  required String cacheRoot,
  required String salt,
  DateTime? now,
  int maxBytes = _maxCacheBytes,
}) {
  final time = now ?? DateTime.now();
  final store = Directory('$cacheRoot/$_storePrefix$salt')
    ..createSync(recursive: true);
  File('${store.path}/$_lastUsedName')
    ..writeAsStringSync('')
    ..setLastModifiedSync(time);
  // Only store folders are ever deleted from: the root may hold other files.
  final others = [
    for (final folder in Directory(cacheRoot).listSync().whereType<Directory>())
      if (_storeName.hasMatch(_name(folder)) && _name(folder) != _name(store))
        folder,
  ];
  final kept = [store];
  for (final other in others) {
    if (time.difference(_lastUsed(other)) > _unusedStoreAge) {
      _ignoringOtherRuns(() => other.deleteSync(recursive: true));
    } else {
      kept.add(other);
    }
  }
  _evictOldestEntries(kept, maxBytes: maxBytes);
  return store;
}

String _name(Directory folder) =>
    folder.uri.pathSegments.lastWhere((part) => part.isNotEmpty);

DateTime _lastUsed(Directory store) {
  final stamp = File('${store.path}/$_lastUsedName').statSync();
  return stamp.type == FileSystemEntityType.notFound
      ? store.statSync().modified
      : stamp.modified;
}

void _evictOldestEntries(List<Directory> stores, {required int maxBytes}) {
  final entries = <(File, FileStat)>[];
  var total = 0;
  for (final store in stores) {
    _ignoringOtherRuns(() {
      for (final file in store.listSync(recursive: true).whereType<File>()) {
        if (file.path.endsWith(_lastUsedName)) continue;
        final stat = file.statSync();
        if (stat.type == FileSystemEntityType.notFound) continue;
        entries.add((file, stat));
        total += stat.size;
      }
    });
  }
  if (total <= maxBytes) return;
  entries.sort((a, b) => a.$2.modified.compareTo(b.$2.modified));
  for (final (file, stat) in entries) {
    if (total <= maxBytes) return;
    _ignoringOtherRuns(file.deleteSync);
    total -= stat.size;
  }
}

/// Another run may delete or rename the same files; eviction is best effort.
void _ignoringOtherRuns(void Function() action) {
  try {
    action();
  } on FileSystemException {
    return;
  }
}
