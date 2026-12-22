import 'dart:io';

import 'package:stratum_lint/src/runner/lint_cache.dart';
import 'package:test/test.dart';

void main() {
  late Directory tmp;
  late String lib;
  late String repo;
  late String cache;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('lint_cache_test');
    lib = '${tmp.path}/lib';
    repo = '${tmp.path}/repo';
    cache = '${tmp.path}/cache';
    Directory(lib).createSync(recursive: true);
    Directory('$repo/tools').createSync(recursive: true);
    File('$lib/a.dart').writeAsStringSync('class A {}');
    File('$repo/tools/list.txt').writeAsStringSync('x');
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  test('the salt moves when a rule source or a read file changes', () {
    String salt() => cacheSalt(
      ruleLibDir: lib,
      repoRoot: repo,
      readFiles: ['tools/list.txt'],
    );
    final first = salt();
    expect(salt(), first);
    File('$lib/a.dart').writeAsStringSync('class B {}');
    final second = salt();
    expect(second, isNot(first));
    File('$repo/tools/list.txt').writeAsStringSync('y');
    expect(salt(), isNot(second));
  });

  test(
    'the salt moves when the rule package lock or the Dart version changes',
    () {
      String salt({String version = 'v1'}) => cacheSalt(
        ruleLibDir: lib,
        repoRoot: repo,
        readFiles: const [],
        dartVersion: version,
      );
      final first = salt();
      expect(salt(version: 'v2'), isNot(first));
      File('${tmp.path}/pubspec.lock').writeAsStringSync('analyzer 14.8.0');
      final locked = salt();
      expect(locked, isNot(first));
      File('${tmp.path}/pubspec.lock').writeAsStringSync('analyzer 14.9.0');
      expect(salt(), isNot(locked));
    },
  );

  test('a missing read file hashes as empty', () {
    final salt = cacheSalt(
      ruleLibDir: lib,
      repoRoot: repo,
      readFiles: ['tools/none.txt'],
    );
    expect(salt, isNotEmpty);
  });

  test('prepareStore creates the store folder and removes stale stores', () {
    Directory('$cache/store-old').createSync(recursive: true);
    final store = prepareStore(cacheRoot: cache, salt: 'new');
    expect(store.existsSync(), isTrue);
    expect(Directory('$cache/store-old').existsSync(), isFalse);
  });
}
