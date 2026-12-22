// The analyzer is pinned exactly, and no public API hashes bytes the way its
// cache keys do.
// ignore_for_file: implementation_imports
import 'dart:io';

import 'package:analyzer/src/summary/api_signature.dart';

/// Hashes every `.dart` file under [ruleLibDir], the rule package's
/// `pubspec.lock`, and [dartVersion].
///
/// The analyzer's cache key holds rule names only, so a store lives under this
/// salt: a changed rule starts a fresh store. The salt covers the rule package
/// only. A rule also reads files it does not analyze (the barrel an import
/// names, the list that marks the repository root), and the cache does not
/// track them, so run a release tag's gate with `--no-cache`.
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

/// Creates `<cacheRoot>/store-<salt>` and deletes every other `store-*` folder.
Directory prepareStore({required String cacheRoot, required String salt}) {
  final current = 'store-$salt';
  final root = Directory(cacheRoot);
  if (root.existsSync()) {
    for (final entry in root.listSync()) {
      final name = entry.path.split(Platform.pathSeparator).last;
      if (entry is Directory && name.startsWith('store-') && name != current) {
        entry.deleteSync(recursive: true);
      }
    }
  }
  return Directory('$cacheRoot/$current')..createSync(recursive: true);
}
