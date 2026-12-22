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

  test('prepareStore keeps another salt\'s store that was used lately', () {
    prepareStore(cacheRoot: cache, salt: 'other');
    final store = prepareStore(cacheRoot: cache, salt: 'new');
    expect(store.existsSync(), isTrue);
    expect(Directory('$cache/store-other').existsSync(), isTrue);
  });

  test('prepareStore evicts a store that no run used for two weeks', () {
    prepareStore(cacheRoot: cache, salt: 'old');
    prepareStore(
      cacheRoot: cache,
      salt: 'new',
      now: DateTime.now().add(const Duration(days: 15)),
    );
    expect(Directory('$cache/store-old').existsSync(), isFalse);
  });

  test('prepareStore drops the oldest entries over the size cap', () {
    final store = prepareStore(cacheRoot: cache, salt: 'new');
    File entry(String name, int hoursOld) => File('${store.path}/$name')
      ..writeAsBytesSync(List.filled(100, 0))
      ..setLastModifiedSync(DateTime.now().subtract(Duration(hours: hoursOld)));
    final old = entry('old', 2);
    final fresh = entry('fresh', 1);
    prepareStore(cacheRoot: cache, salt: 'new', maxBytes: 150);
    expect(old.existsSync(), isFalse);
    expect(fresh.existsSync(), isTrue);
  });

  test('prepareStore never deletes a file outside a store', () {
    final other = File('$cache/notes/a.txt')
      ..createSync(recursive: true)
      ..writeAsBytesSync(List.filled(100, 0));
    prepareStore(cacheRoot: cache, salt: 'new', maxBytes: 0);
    expect(other.existsSync(), isTrue);
  });

  test('the cache root follows the platform, and the override wins', () {
    String? root(String os, Map<String, String> environment) =>
        cacheRootFor(environment, operatingSystem: os);
    expect(root('macos', {'HOME': '/h', 'STRATUM_LINT_CACHE_DIR': '/o'}), '/o');
    expect(root('macos', {'HOME': '/h'}), '/h/Library/Caches/stratum_lint');
    expect(root('linux', {'HOME': '/h'}), '/h/.cache/stratum_lint');
    expect(
      root('linux', {'HOME': '/h', 'XDG_CACHE_HOME': '/x'}),
      '/x/stratum_lint',
    );
    expect(root('windows', {'LOCALAPPDATA': r'C:\a'}), r'C:\a/stratum_lint');
    expect(root('linux', {}), isNull);
  });
}
