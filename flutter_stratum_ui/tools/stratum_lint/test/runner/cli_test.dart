// Each run builds a real analyzer collection and asserts results, never time:
// the slowest took 74 s at load 75, so this leaves 10x for a slower machine.
@Timeout(Duration(minutes: 13))
library;

import 'dart:io';

import 'package:stratum_lint/src/rules/elek_path_reader_listed.dart';
import 'package:stratum_lint/src/runner/cli.dart';
import 'package:test/test.dart';

import 'fixture_rules.dart';

void main() {
  late Directory repo;
  late String fx;

  setUp(() {
    repo = Directory.systemTemp.createTempSync('cli_test');
    _write(
      '${repo.path}/flutter_stratum_ui/tools/stratum_lint/pubspec.yaml',
      'name: stratum_lint\n',
    );
    _write(
      '${repo.path}/flutter_stratum_ui/tools/stratum_lint/lib/rule.dart',
      'class Rule {}\n',
    );
    fx = '${repo.path}/fx';
    _write('$fx/pubspec.yaml', 'name: fx\nenvironment:\n  sdk: ^3.14.0\n');
    _write(
      '$fx/.dart_tool/package_config.json',
      '{"configVersion": 2, "packages": [{"name": "fx", '
          '"rootUri": "../", "packageUri": "lib/"}]}',
    );
  });

  tearDown(() => repo.deleteSync(recursive: true));

  Future<int> run(
    List<String> args,
    StringBuffer out,
    StringBuffer err, {
    String? cwd,
  }) => runCli(
    args,
    out: out,
    err: err,
    workingDirectory: cwd ?? repo.path,
    environment: _cacheAt('${repo.path}/cache'),
    rules: [DartIoImportRule()],
  );

  test('exits 1 and prints one line per finding', () async {
    _write('$fx/lib/b.dart', "import 'dart:io';\n");
    final out = StringBuffer();
    final code = await run(['--no-cache', fx], out, StringBuffer());
    expect(code, 1);
    final lines = out.toString().trim().split('\n');
    expect(lines, hasLength(1));
    expect(lines.single, endsWith('[test_dart_io_import]'));
  });

  test('accepts a root with a trailing slash', () async {
    _write('$fx/lib/b.dart', "import 'dart:io';\n");
    final code = await run(
      ['--no-cache', '$fx/'],
      StringBuffer(),
      StringBuffer(),
    );
    expect(code, 1);
  });

  test('exits 2 and names a missing folder inside a pub workspace', () async {
    _write(
      '${repo.path}/pubspec.yaml',
      'name: ws\nenvironment:\n  sdk: ^3.14.0\nworkspace:\n  - fx\n',
    );
    _write(
      '$fx/pubspec.yaml',
      'name: fx\nenvironment:\n  sdk: ^3.14.0\nresolution: workspace\n',
    );
    _write(
      '${repo.path}/.dart_tool/package_config.json',
      '{"configVersion": 2, "packages": [{"name": "fx", '
          '"rootUri": "../fx", "packageUri": "lib/"}]}',
    );
    final missing = '$fx/zzmissing';
    final err = StringBuffer();
    expect(await run(['--no-cache', missing], StringBuffer(), err), 2);
    expect(err.toString(), contains(missing));
  });

  test('a package subfolder is analyzed as a root of its own', () async {
    _write('$fx/lib/b.dart', "import 'dart:io';\n");
    expect(
      await run(['--no-cache', '$fx/lib'], StringBuffer(), StringBuffer()),
      1,
    );
  });

  test('exits 2 and names a root that matches no analysis context', () async {
    final err = StringBuffer();
    final missing = '${repo.path}/nowhere';
    expect(await run(['--no-cache', missing], StringBuffer(), err), 2);
    expect(err.toString(), contains(missing));
  });

  test('prints the same lines on a cached rerun and keeps one store', () async {
    _write('$fx/lib/b.dart', "import 'dart:io';\n");
    final first = StringBuffer();
    final second = StringBuffer();
    expect(await run([fx], first, StringBuffer()), 1);
    expect(await run([fx], second, StringBuffer()), 1);
    expect(second.toString(), first.toString());
    final stores = Directory('${repo.path}/cache/stratum_lint')
        .listSync()
        .where((e) => e.path.contains('store-'));
    expect(stores, hasLength(1));
  });

  test('a second checkout reuses the entries of the first', () async {
    final cache = '${repo.path}/shared';
    List<String> resolved() => [
      for (final e in Directory(cache).listSync(recursive: true))
        if (e.path.endsWith('.resolved')) e.path,
    ]..sort();
    Future<String> lint(String checkout) async {
      _write(
        '$checkout/flutter_stratum_ui/tools/stratum_lint/pubspec.yaml',
        'name: stratum_lint\n',
      );
      _write(
        '$checkout/flutter_stratum_ui/tools/stratum_lint/lib/rule.dart',
        'class Rule {}\n',
      );
      _write(
        '$checkout/fx/pubspec.yaml',
        'name: fx\nenvironment:\n  sdk: ^3.14.0\n',
      );
      _write(
        '$checkout/fx/.dart_tool/package_config.json',
        '{"configVersion": 2, "packages": [{"name": "fx", '
            '"rootUri": "../", "packageUri": "lib/"}]}',
      );
      _write('$checkout/fx/lib/b.dart', "import 'dart:io';\n");
      final out = StringBuffer();
      final code = await runCli(
        ['$checkout/fx'],
        out: out,
        err: StringBuffer(),
        workingDirectory: checkout,
        environment: _cacheAt(cache),
        rules: [DartIoImportRule()],
      );
      expect(code, 1);
      return out.toString();
    }

    final first = await lint('${repo.path}/one');
    final entries = resolved();
    expect(entries, isNotEmpty);
    expect(await lint('${repo.path}/two'), first);
    expect(resolved(), entries);
  });

  test('a cache folder it cannot write only turns the store off', () async {
    _write('$fx/lib/b.dart', "import 'dart:io';\n");
    // A folder under a regular file cannot be created on any host.
    _write('${repo.path}/blocker', '');
    final out = StringBuffer();
    final err = StringBuffer();
    final code = await runCli(
      [fx],
      out: out,
      err: err,
      workingDirectory: repo.path,
      environment: _cacheAt('${repo.path}/blocker'),
      rules: [DartIoImportRule()],
    );
    expect(code, 1);
    expect(out.toString().trim().split('\n'), hasLength(1));
    final notes = err.toString().trim().split('\n');
    expect(notes, hasLength(1));
    expect(notes.single, contains('${repo.path}/blocker/stratum_lint: '));
  });

  test('--no-cache creates no store', () async {
    _write('$fx/lib/b.dart', 'class B {}\n');
    await run(['--no-cache', fx], StringBuffer(), StringBuffer());
    expect(Directory('${repo.path}/cache').existsSync(), isFalse);
  });

  test(
    'a list edit between warm runs takes effect with no new store',
    () async {
      _write('${repo.path}/tools/elek_always_run.txt', '');
      _write(
        '$fx/test/a_test.dart',
        "import 'dart:io';\nfinal a = File('lib/a.dart');\n",
      );
      final cacheFolder = Directory('${repo.path}/cache/stratum_lint');
      Future<int> warm() => runCli(
        [fx],
        out: StringBuffer(),
        err: StringBuffer(),
        workingDirectory: repo.path,
        environment: _cacheAt('${repo.path}/cache'),
        rules: [ElekPathReaderListed()],
      );
      List<String> stores() => [
        for (final e in cacheFolder.listSync())
          if (e.path.contains('store-')) e.path,
      ];

      expect(await warm(), 1);
      final before = stores();
      _write('${repo.path}/tools/elek_always_run.txt', 'fx/test/a_test.dart\n');
      expect(await warm(), 0);
      expect(stores(), before);
      _write('${repo.path}/tools/elek_always_run.txt', '');
      expect(await warm(), 1);
      expect(stores(), before);
    },
  );

  test('a generated test/.bundle folder is not analyzed', () async {
    _write('${repo.path}/tools/elek_always_run.txt', '');
    _write(
      '$fx/test/.bundle/a_test.dart',
      "import 'dart:io';\nfinal a = File('lib/a.dart');\n",
    );
    final code = await runCli(
      ['--no-cache', fx],
      out: StringBuffer(),
      err: StringBuffer(),
      workingDirectory: repo.path,
      environment: _cacheAt('${repo.path}/cache'),
      rules: [ElekPathReaderListed()],
    );
    expect(code, 0);
  });

  test('exits 0 and prints nothing on a clean root', () async {
    _write('$fx/lib/b.dart', 'class B {}\n');
    final out = StringBuffer();
    expect(await run(['--no-cache', fx], out, StringBuffer()), 0);
    expect(out.toString(), isEmpty);
  });

  test('exits 2 and names a root that has no package config', () async {
    _write('$fx/lib/b.dart', "import 'dart:io';\n");
    Directory('$fx/.dart_tool').deleteSync(recursive: true);
    final out = StringBuffer();
    final err = StringBuffer();
    expect(await run(['--no-cache', fx], out, err), 2);
    expect(out.toString(), isEmpty);
    expect(err.toString(), allOf(contains(fx), contains('dart pub get')));
  });

  test('exits 2 on a root that would skip a default root', () async {
    Directory('${repo.path}/apps/widgetbook').createSync(recursive: true);
    for (final root in [repo.path, '${repo.path}/apps']) {
      final err = StringBuffer();
      expect(await run(['--no-cache', root], StringBuffer(), err), 2);
      expect(err.toString(), contains('would skip'));
    }
  });

  test(
    'names a file that is not UTF-8 or cannot be read as unchecked',
    () async {
      File('$fx/lib/binary.dart')
        ..createSync(recursive: true)
        ..writeAsBytesSync([0x2f, 0x2f, 0x20, 0xff, 0x0a]);
      _write('$fx/lib/locked.dart', 'class Locked {}\n');
      Process.runSync('chmod', ['000', '$fx/lib/locked.dart']);
      final err = StringBuffer();
      expect(await run(['--no-cache', fx], StringBuffer(), err), 1);
      expect(
        err.toString().trim().split('\n'),
        unorderedEquals([
          startsWith('unchecked: $fx/lib/binary.dart: '),
          startsWith('unchecked: $fx/lib/locked.dart: '),
        ]),
      );
    },
    testOn: '!windows',
  );

  test('exits 2 on an unknown flag', () async {
    final err = StringBuffer();
    expect(await run(['--fast'], StringBuffer(), err), 2);
    expect(err.toString(), contains('usage'));
  });

  test('exits 2 outside the repository', () async {
    final outside = Directory.systemTemp.createTempSync('cli_outside');
    addTearDown(() => outside.deleteSync(recursive: true));
    final err = StringBuffer();
    expect(await run([], StringBuffer(), err, cwd: outside.path), 2);
    expect(err.toString(), contains('usage'));
  });
}

Map<String, String> _cacheAt(String folder) => {
  'STRATUM_LINT_CACHE_DIR': folder,
};

void _write(String path, String content) {
  File(path)
    ..createSync(recursive: true)
    ..writeAsStringSync(content);
}
