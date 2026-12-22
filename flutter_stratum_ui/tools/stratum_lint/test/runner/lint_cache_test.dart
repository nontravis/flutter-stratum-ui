import 'dart:io';

import 'package:stratum_lint/src/runner/lint_cache.dart';
import 'package:test/test.dart';

void main() {
  late Directory tmp;
  late String lib;
  late String cache;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('lint_cache_test');
    lib = '${tmp.path}/lib';
    cache = '${tmp.path}/cache';
    Directory(lib).createSync(recursive: true);
    File('$lib/a.dart').writeAsStringSync('class A {}');
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  test('the salt moves when a rule source changes', () {
    String salt() => cacheSalt(ruleLibDir: lib);
    final first = salt();
    expect(salt(), first);
    File('$lib/a.dart').writeAsStringSync('class B {}');
    expect(salt(), isNot(first));
  });

  test(
    'the salt moves when the rule package lock or the Dart version changes',
    () {
      String salt({String version = 'v1'}) =>
          cacheSalt(ruleLibDir: lib, dartVersion: version);
      final first = salt();
      expect(salt(version: 'v2'), isNot(first));
      File('${tmp.path}/pubspec.lock').writeAsStringSync('analyzer 14.8.0');
      final locked = salt();
      expect(locked, isNot(first));
      File('${tmp.path}/pubspec.lock').writeAsStringSync('analyzer 14.9.0');
      expect(salt(), isNot(locked));
    },
  );

  test('prepareStore creates the store folder and removes stale stores', () {
    Directory('$cache/store-old').createSync(recursive: true);
    final store = prepareStore(cacheRoot: cache, salt: 'new');
    expect(store.existsSync(), isTrue);
    expect(Directory('$cache/store-old').existsSync(), isFalse);
  });
}
