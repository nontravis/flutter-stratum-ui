// Each run builds a real analyzer collection and asserts results, never time:
// the slowest took 74 s at load 75, so this leaves 10x for a slower machine.
@Timeout(Duration(minutes: 13))
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/results.dart';
import 'package:stratum_lint/src/runner/lint_finding.dart';
import 'package:stratum_lint/src/runner/lint_runner.dart';
import 'package:test/test.dart';

import 'fixture_rules.dart';

void main() {
  late Directory tmp;
  late String fx;
  late String store;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('lint_runner_test');
    fx = '${tmp.path}/fx';
    store = '${tmp.path}/store';
    Directory('$store').createSync();
    _write('$fx/pubspec.yaml', 'name: fx\nenvironment:\n  sdk: ^3.14.0\n');
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  Future<List<LintFinding>> run({String? storeFolder}) => runLint(
    roots: [fx],
    repoRoot: tmp.path,
    rules: [DartIoImportRule(), ImportOfEmptyFileRule()],
    storeFolder: storeFolder ?? store,
  );

  test('reports a hit as a repo-relative path and position', () async {
    _write('$fx/lib/b.dart', "import 'dart:io';\n");
    final findings = await run();
    expect(findings, hasLength(1));
    final finding = findings.single;
    expect(finding.path, 'fx/lib/b.dart');
    expect(finding.line, 1);
    expect(finding.column, 8);
    expect(finding.rule, 'test_dart_io_import');
  });

  test('suppresses only the stratum_lint ignore forms', () async {
    _write(
      '$fx/lib/a.dart',
      "// ignore: stratum_lint/test_dart_io_import\nimport 'dart:io';\n",
    );
    _write(
      '$fx/lib/c.dart',
      "// ignore_for_file: stratum_lint/test_dart_io_import\nimport 'dart:io';\n",
    );
    _write(
      '$fx/lib/d.dart',
      "// ignore: test_dart_io_import\nimport 'dart:io';\n",
    );
    final findings = await run();
    expect(findings.map((f) => f.path), ['fx/lib/d.dart']);
  });

  test('reports again on a warm run', () async {
    _write('$fx/lib/b.dart', "import 'dart:io';\n");
    final cold = await run();
    final warm = await run();
    expect(cold, hasLength(1));
    expect(warm.map((f) => f.format()), cold.map((f) => f.format()));
  });

  test('sees an imported file gain a declaration on a warm run', () async {
    _write('$fx/lib/user.dart', "import 'barrel.dart';\n");
    _write('$fx/lib/barrel.dart', "export 'x.dart';\n");
    _write('$fx/lib/x.dart', 'class X {}\n');
    _write('$fx/lib/empty.dart', '\n');
    // user.dart imports barrel.dart, which declares no class itself.
    final cold = await run();
    expect(cold.map((f) => f.rule), ['test_import_of_empty_file']);
    File('$fx/lib/barrel.dart')
        .writeAsStringSync("export 'x.dart';\nclass Y {}\n");
    final warm = await run();
    expect(warm, isEmpty);
  });

  test(
    'a part file is covered through its library, not left unchecked',
    () async {
      _write('$fx/lib/m.dart', "import 'dart:io';\npart 'p.dart';\n");
      _write('$fx/lib/p.dart', "part of 'm.dart';\n");
      final unchecked = <String>[];
      final findings = await runLint(
        roots: [fx],
        repoRoot: tmp.path,
        rules: [DartIoImportRule()],
        storeFolder: store,
        onUnchecked: (path, reason) => unchecked.add(path),
      );
      expect(findings.map((f) => f.path), ['fx/lib/m.dart']);
      expect(unchecked, isEmpty);
    },
  );

  test('a result that is not a success names why the file went unchecked', () {
    expect(uncheckedReason(InvalidPathResult()), contains('InvalidPathResult'));
    expect(uncheckedReason(UnspecifiedInvalidResult()), isNotNull);
  });

  test("skips a file under the root's analyzer exclude", () async {
    _write(
      '$fx/analysis_options.yaml',
      'analyzer:\n  exclude:\n    - lib/gen/**\n',
    );
    _write('$fx/lib/gen/g.dart', "import 'dart:io';\n");
    expect(await run(), isEmpty);
  });

  test('analyzes a root that belongs to a pub workspace above it', () async {
    _write(
      '${tmp.path}/pubspec.yaml',
      'name: ws\nenvironment:\n  sdk: ^3.14.0\nworkspace:\n  - fx\n',
    );
    _write(
      '$fx/pubspec.yaml',
      'name: fx\nenvironment:\n  sdk: ^3.14.0\nresolution: workspace\n',
    );
    _write(
      '${tmp.path}/.dart_tool/package_config.json',
      '{"configVersion": 2, "packages": [{"name": "fx", '
          '"rootUri": "../fx", "packageUri": "lib/"}]}',
    );
    _write('$fx/lib/b.dart', "import 'dart:io';\n");
    _write('${tmp.path}/other/lib/o.dart', "import 'dart:io';\n");
    final findings = await run();
    expect(findings.map((f) => f.path), ['fx/lib/b.dart']);
  });

  test('skips a nested package under the root', () async {
    _write(
      '$fx/tools/inner/pubspec.yaml',
      'name: inner\nenvironment:\n  sdk: ^3.14.0\n',
    );
    // A package config of its own is what makes the analyzer see a new context.
    _write(
      '$fx/tools/inner/.dart_tool/package_config.json',
      '{"configVersion": 2, "packages": []}',
    );
    _write('$fx/tools/inner/lib/i.dart', "import 'dart:io';\n");
    expect(await run(), isEmpty);
  });
}

void _write(String path, String content) {
  File(path)
    ..createSync(recursive: true)
    ..writeAsStringSync(content);
}
