@TestOn('vm')
@Timeout(Duration(minutes: 5))
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../tools/narrow_imports.dart';

// Every Dart source below is a one-line string: a physical line that starts
// with a directive keyword would count as an edge for the test runner.

const _pkgs = ['third', 'mega', 'far', 'slim', 'wide', 'narrow'];

const _files = <String, String>{
  'app/pubspec.yaml': 'name: app\nenvironment:\n  sdk: ^3.10.0\n',
  'app/analysis_options.yaml':
      'analyzer:\n  errors:\n    directives_ordering: error\n'
      'linter:\n  rules:\n    - directives_ordering\n'
      '    - comment_references\n',
  'app/tools/own_barrel_imports_allowed.txt':
      '# kept on purpose\ntest/surface_test.dart\n',
  'pkgs/far/lib/far.dart': 'class Far {}\n',
  'pkgs/wide/lib/wide.dart': 'class Common {}\nclass OnlyHere {}\n',
  'pkgs/narrow/lib/narrow.dart':
      "export 'package:wide/wide.dart' show Common;\nclass Extra2 {}\n",
  'pkgs/slim/lib/slim.dart': "export 'package:far/far.dart';\n",
  'pkgs/third/lib/third.dart': "export 'src/a.dart';\n",
  'pkgs/third/lib/src/a.dart': 'class Thing {}\nclass Clash {}\n',
  'pkgs/mega/lib/mega.dart':
      "export 'package:third/third.dart';\nexport 'package:far/far.dart';\n"
      'class Extra {}\n',
  'app/lib/app.dart':
      "export 'package:mega/mega.dart';\n"
      "export 'package:narrow/narrow.dart';\n"
      "export 'package:slim/slim.dart';\n"
      "export 'package:third/third.dart' hide Clash;\n"
      "export 'src/src.dart';\n",
  'app/lib/src/src.dart':
      "export 'boxed.dart';\n"
      "export 'caller.dart';\n"
      "export 'marker.dart';\n"
      "export 'mode.dart';\n"
      "export 'shim.dart';\n"
      "export 'taker.dart';\n"
      "export 'widgets/widgets.dart';\n",
  'app/lib/src/shim.dart':
      "export 'shim_io.dart' if (dart.library.js_interop) 'shim_web.dart';\n",
  'app/lib/src/shim_io.dart': 'class Shim {}\n',
  'app/lib/src/shim_web.dart': 'class Shim {}\n',
  'app/lib/src/widgets/widgets.dart':
      "export 'box.dart';\nexport 'call_ext.dart';\nexport 'ext.dart';\n"
      "export 'ops.dart';\n",
  'app/lib/src/widgets/box.dart': "part 'box_part.dart';\nclass Box {}\n",
  'app/lib/src/widgets/box_part.dart':
      "part of 'box.dart';\nclass PartBox {}\n",
  'app/lib/src/boxed.dart': "export 'widgets/box.dart';\nclass Boxed {}\n",
  'app/lib/src/widgets/ops.dart':
      "import 'box.dart';\n"
      "export 'box.dart' show Box;\n"
      'extension BoxOps on Box {\n'
      '  Box operator +(Box other) => other;\n'
      '}\n',
  'app/lib/src/widgets/ext.dart':
      "import 'box.dart';\n"
      'extension BoxLabel on Box {\n'
      "  String get label => 'box';\n"
      '}\n',
  'app/lib/src/widgets/call_ext.dart':
      "import 'box.dart';\n"
      'extension BoxCall on Box {\n'
      '  int call() => 1;\n'
      '}\n',
  'app/lib/src/mode.dart': 'enum Mode { a, b }\n',
  'app/lib/src/taker.dart': "import 'mode.dart';\nvoid take(Mode mode) {}\n",
  'app/lib/src/marker.dart':
      'class Marker {\n  const Marker();\n}\nconst marker = Marker();\n',
  'app/lib/src/caller.dart': 'class Caller {}\n',
  'app/lib/src/user.dart':
      "import 'package:app/app.dart';\n"
      "part 'user_part.dart';\n"
      '\n'
      '/// Pairs with [Caller].\n'
      '@marker\n'
      'class User {\n'
      '  List<Object> use() {\n'
      '    take(.a);\n'
      '    return <Object>[\n'
      '      Box() + Box(),\n'
      '      Box().label,\n'
      '      Box()(),\n'
      '      PartBox(),\n'
      '      Shim(),\n'
      '      Thing(),\n'
      '      Far(),\n'
      '    ];\n'
      '  }\n'
      '}\n',
  'app/lib/src/user_part.dart':
      "part of 'user.dart';\nfinal extra = Extra();\n",
  'app/lib/src/part_user.dart':
      "import 'package:app/app.dart';\nfinal partBox = PartBox();\n",
  'app/lib/src/gen.g.dart':
      "import 'package:app/app.dart';\nfinal box = Box();\n",
  'app/lib/src/prefixed_user.dart':
      "import 'package:app/app.dart';\n"
      "import 'package:third/third.dart' as t;\n"
      'final thing = Thing();\n'
      'final clash = t.Clash();\n',
  'app/lib/src/third_user.dart':
      "import 'package:app/app.dart';\nfinal thing = Thing();\n",
  'app/lib/src/far_user.dart':
      "import 'package:app/app.dart';\nfinal far = Far();\n",
  'app/lib/src/redundant_user.dart':
      "import 'package:app/app.dart';\n"
      "import 'package:far/far.dart';\n"
      'final far = Far();\n'
      'final extra = Extra();\n',
  'app/lib/src/doc_kept_user.dart':
      "import 'package:app/app.dart';\n"
      "import 'package:wide/wide.dart';\n\n"
      '/// See [OnlyHere].\n'
      'final common = Common();\n'
      'final extra2 = Extra2();\n',
  'app/lib/src/ops_user.dart':
      "import 'package:app/app.dart';\n"
      "import 'package:app/src/widgets/ops.dart';\n\n"
      'final sum = Box() + Box();\n'
      'final boxed = Boxed();\n',
  'app/lib/src/keep_comment_user.dart':
      '// keep me\n'
      "import 'package:app/app.dart';\n"
      "import 'package:mega/mega.dart';\n\n"
      'final far = Far();\n'
      'final extra = Extra();\n',
  'app/lib/src/stale_ignore_user.dart':
      "import 'package:app/app.dart';\n"
      '// ignore: unnecessary_import, the barrel re-exports far too.\n'
      "import 'package:far/far.dart';\n\n"
      'final far = Far();\n'
      'final thing = Thing();\n',
  'app/lib/src/shared_ignore_user.dart':
      "import 'package:app/app.dart';\n"
      '// ignore: unnecessary_import, deprecated_member_use, a reason.\n'
      "import 'package:far/far.dart';\n\n"
      'final far = Far();\n'
      'final thing = Thing();\n',
  'app/lib/src/hide_user.dart':
      "import 'package:app/app.dart' hide PartBox;\nfinal box = Box();\n",
  'app/lib/src/doc_user.dart':
      '/// Existing docs.\nlibrary;\n\n'
      "import 'package:app/app.dart';\n\n"
      '/// See [Caller].\nfinal box = Box();\n',
  'app/test/show_test.dart':
      "import 'package:app/app.dart' show Box;\nvoid main() {\n  Box();\n}\n",
  'app/test/surface_test.dart':
      "import 'package:app/app.dart';\nvoid main() {\n  Box();\n}\n",
  'app/test/.bundle/shard_0.dart': "import 'package:app/app.dart';\nfinal b = Box();\nfinal m = Missing();\n",
};

const _userPath = 'app/lib/src/user.dart';

class _Run {
  const new(this.exitCode, this.stdout, this.stderr);

  final int exitCode;
  final List<String> stdout;
  final String stderr;
}

class _Fixture {
  new(this.name, {Map<String, String> extra = const {}}) {
    root = Directory.systemTemp.createTempSync('narrow_imports_${name}_').path;
    for (final entry in {..._files, ...extra}.entries) {
      final file = File(p.join(root, entry.key));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(entry.value);
    }
    _writePackageConfig();
  }

  final String name;
  late final String root;

  String get app => p.join(root, 'app');

  String read(String relative) =>
      File(p.join(root, relative)).readAsStringSync();

  /// Every file under the app, to its bytes (the package config excluded).
  Map<String, List<int>> snapshot() => {
    for (final entity in Directory(app).listSync(recursive: true))
      if (entity is File && !entity.path.contains('.dart_tool'))
        p.relative(entity.path, from: root): entity.readAsBytesSync(),
  };

  Future<_Run> run(List<String> args) async {
    final result = await Process.run('dart', [
      'run',
      'tools/narrow_imports.dart',
      '--root',
      app,
      ...args,
    ]);
    return _Run(
      result.exitCode,
      const LineSplitter().convert(result.stdout as String),
      result.stderr as String,
    );
  }

  void _writePackageConfig() {
    final config = {
      'configVersion': 2,
      'packages': [
        {
          'name': 'app',
          'rootUri': '../',
          'packageUri': 'lib/',
          'languageVersion': '3.10',
        },
        for (final pkg in _pkgs)
          {
            'name': pkg,
            'rootUri': Uri.directory(p.join(root, 'pkgs', pkg)).toString(),
            'packageUri': 'lib/',
            'languageVersion': '3.10',
          },
      ],
    };
    final file = File(p.join(app, '.dart_tool', 'package_config.json'));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(jsonEncode(config));
  }
}

void main() {
  late _Fixture written;
  late _Run writeRun;
  late String user;
  late _Fixture dry;
  late Map<String, List<int>> dryBefore;
  late _Run dryRun;
  late _Fixture broken;
  late Map<String, List<int>> brokenBefore;
  late _Run brokenRun;
  late Map<String, List<int>> original;

  setUpAll(() async {
    written = _Fixture('write');
    original = written.snapshot();
    writeRun = await written.run(['lib', 'test']);
    user = written.read(_userPath);

    dry = _Fixture('dry_run');
    dryBefore = dry.snapshot();
    dryRun = await dry.run(['--dry-run', 'lib', 'test']);

    broken = _Fixture(
      'error',
      extra: {_userPath: '${_files[_userPath]}final missing = Missing();\n'},
    );
    brokenBefore = broken.snapshot();
    brokenRun = await broken.run(['lib', 'test']);
  });

  tearDownAll(() {
    for (final fixture in [written, dry, broken]) {
      Directory(fixture.root).deleteSync(recursive: true);
    }
  });

  test('the write run succeeds', () {
    expect(writeRun.exitCode, 0, reason: writeRun.stderr);
  });

  test('an own symbol imports its declaring library', () {
    expect(user, contains("import 'package:app/src/widgets/box.dart';"));
    expect(user, isNot(contains('package:app/app.dart')));
  });

  test('a symbol declared in a part imports the part owner', () {
    final partUser = written.read('app/lib/src/part_user.dart');
    expect(partUser, contains("import 'package:app/src/widgets/box.dart';"));
    expect(partUser, isNot(contains('box_part.dart')));
    final after = written.snapshot();
    for (final path in [
      'app/lib/src/widgets/box_part.dart',
      'app/lib/src/user_part.dart',
    ]) {
      expect(after[path], original[path], reason: path);
    }
  });

  test('an annotation, an extension operator, getter, and implicit call import '
      'their libraries', () {
    expect(user, contains('package:app/src/marker.dart'));
    expect(user, contains('package:app/src/widgets/ops.dart'));
    expect(user, contains('package:app/src/widgets/ext.dart'));
    expect(user, contains('package:app/src/widgets/call_ext.dart'));
  });

  test('a dot-shorthand reference adds no import', () {
    expect(user, contains('package:app/src/taker.dart'));
    expect(user, isNot(contains('package:app/src/mode.dart')));
  });

  test('a symbol behind a conditional shim keeps the shim import', () {
    expect(user, contains("import 'package:app/src/shim.dart';"));
    expect(user, isNot(contains('shim_io.dart')));
    expect(user, isNot(contains('shim_web.dart')));
  });

  test(
    "a third-party symbol imports the barrel's export target with its hide",
    () {
      expect(
        written.read('app/lib/src/third_user.dart'),
        contains("import 'package:third/third.dart' hide Clash;"),
      );
    },
  );

  test("a symbol from a part goes to the owning library's imports", () {
    expect(user, contains("import 'package:mega/mega.dart';"));
  });

  test('a doc-only reference becomes a doc import', () {
    expect(
      user,
      contains("/// @docImport 'package:app/src/caller.dart';\nlibrary;"),
    );
    expect(user, isNot(contains("import 'package:app/src/caller.dart';")));
  });

  test('a show clause narrows with the names each library supplies', () {
    expect(
      written.read('app/test/show_test.dart'),
      contains("import 'package:app/src/widgets/box.dart' show Box;"),
    );
  });

  test('generated and allow-listed files stay untouched', () {
    final after = written.snapshot();
    for (final path in [
      'app/lib/src/gen.g.dart',
      'app/test/surface_test.dart',
    ]) {
      expect(after[path], original[path], reason: path);
    }
  });

  test('a .bundle shard is neither resolved nor rewritten', () {
    expect(writeRun.exitCode, 0, reason: writeRun.stderr);
    expect(
      written.snapshot()['app/test/.bundle/shard_0.dart'],
      original['app/test/.bundle/shard_0.dart'],
    );
  });

  test('a second run changes nothing', () async {
    final again = await written.run(['lib', 'test']);
    expect(again.exitCode, 0, reason: again.stderr);
    expect(again.stdout, ['0 files changed']);
  });

  test('--dry-run lists the files and writes none', () {
    expect(dryRun.exitCode, 0, reason: dryRun.stderr);
    expect(dryRun.stdout, [
      'lib/src/doc_kept_user.dart',
      'lib/src/doc_user.dart',
      'lib/src/far_user.dart',
      'lib/src/hide_user.dart',
      'lib/src/keep_comment_user.dart',
      'lib/src/ops_user.dart',
      'lib/src/part_user.dart',
      'lib/src/prefixed_user.dart',
      'lib/src/redundant_user.dart',
      'lib/src/shared_ignore_user.dart',
      'lib/src/stale_ignore_user.dart',
      'lib/src/third_user.dart',
      'lib/src/user.dart',
      'test/show_test.dart',
      '14 files would change',
    ]);
    expect(dry.snapshot(), dryBefore);
  });

  test('an unresolved library aborts with no writes', () {
    expect(brokenRun.exitCode, 1);
    expect(brokenRun.stderr, contains('lib/src/user.dart'));
    expect(broken.snapshot(), brokenBefore);
  });

  test('with no target in the declaring package, the target with the fewest '
      'names wins', () {
    final text = written.read('app/lib/src/far_user.dart');
    expect(text, contains("import 'package:slim/slim.dart';"));
    expect(text, isNot(contains('far.dart')));
  });

  test('the written fixture analyzes clean', () async {
    final result = await Process.run('dart', [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: written.app);
    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
  });

  test('a prefixed import supplies no unprefixed name', () {
    final text = written.read('app/lib/src/prefixed_user.dart');
    expect(text, contains("import 'package:third/third.dart' hide Clash;"));
    expect(text, contains("import 'package:third/third.dart' as t;"));
  });

  test("a barrel import's own hide carries onto the new import", () {
    expect(
      written.read('app/lib/src/hide_user.dart'),
      contains("import 'package:app/src/widgets/box.dart' hide PartBox;"),
    );
  });

  test('a doc import merges into an existing library doc comment', () {
    expect(
      written.read('app/lib/src/doc_user.dart'),
      contains(
        "/// Existing docs.\n/// @docImport 'package:app/src/caller.dart';\n"
        'library;',
      ),
    );
  });

  test('a barrel import with a prefix aborts with no writes', () async {
    final fixture = _Fixture(
      'prefixed_barrel',
      extra: {
        'app/lib/src/prefixed_barrel.dart':
            "import 'package:app/app.dart' as a;\nfinal box = a.Box();\n",
      },
    );
    addTearDown(() => Directory(fixture.root).deleteSync(recursive: true));
    final before = fixture.snapshot();
    final run = await fixture.run(['lib', 'test']);
    expect(run.exitCode, 1);
    expect(run.stderr, contains('prefix'));
    expect(fixture.snapshot(), before);
  });

  test(
    'an own barrel exported with a combinator aborts with no writes',
    () async {
      final fixture = _Fixture(
        'barrel_combinator',
        extra: {
          'app/lib/app.dart':
              "export 'package:mega/mega.dart';\n"
              "export 'package:narrow/narrow.dart';\n"
              "export 'package:slim/slim.dart';\n"
              "export 'package:third/third.dart' hide Clash;\n"
              "export 'src/src.dart' hide Caller;\n",
        },
      );
      addTearDown(() => Directory(fixture.root).deleteSync(recursive: true));
      final before = fixture.snapshot();
      final run = await fixture.run(['lib', 'test']);
      expect(run.exitCode, 1);
      expect(run.stderr, contains('combinator'));
      expect(fixture.snapshot(), before);
    },
  );

  test('no file outside the changed set is written', () async {
    const untouched = 'app/lib/src/untouched.dart';
    final fixture = _Fixture(
      'untouched',
      extra: {untouched: "import 'dart:async';\nvoid untouched() {}\n"},
    );
    addTearDown(() => Directory(fixture.root).deleteSync(recursive: true));
    final before = fixture.snapshot();
    final run = await fixture.run(['lib', 'test']);
    expect(run.exitCode, 0, reason: run.stderr);
    final changed = {
      for (final line in run.stdout.where((l) => l.endsWith('.dart')))
        p.join('app', line),
    };
    expect(changed, isNotEmpty);
    final after = fixture.snapshot();
    for (final entry in before.entries) {
      if (changed.contains(entry.key)) continue;
      expect(after[entry.key], entry.value, reason: entry.key);
    }
  });

  test('a kept import that supplies a doc-only reference stays', () {
    final text = written.read('app/lib/src/doc_kept_user.dart');
    expect(text, contains("import 'package:wide/wide.dart';"));
    expect(text, contains("import 'package:narrow/narrow.dart';"));
  });

  test('a kept import used only through an extension operator stays', () {
    final text = written.read('app/lib/src/ops_user.dart');
    expect(text, contains("import 'package:app/src/widgets/ops.dart';"));
    expect(text, contains("import 'package:app/src/boxed.dart';"));
  });

  test('a comment above a barrel import with no replacement survives', () {
    expect(
      written.read('app/lib/src/keep_comment_user.dart'),
      startsWith("// keep me\nimport 'package:mega/mega.dart';"),
    );
  });

  test('a kept import that a new import covers is dropped', () {
    final text = written.read('app/lib/src/redundant_user.dart');
    expect(text, contains("import 'package:mega/mega.dart';"));
    expect(text, isNot(contains('package:far/far.dart')));
  });

  test('a comment above a dropped kept import survives', () async {
    final fixture = _Fixture(
      'dropped_comment',
      extra: {
        'app/lib/src/dropped_comment.dart':
            "import 'package:app/app.dart';\n"
            '// about far\n'
            "import 'package:far/far.dart';\n\n"
            'final far = Far();\n'
            'final extra = Extra();\n',
      },
    );
    addTearDown(() => Directory(fixture.root).deleteSync(recursive: true));
    final run = await fixture.run(['lib', 'test']);
    expect(run.exitCode, 0, reason: run.stderr);
    expect(
      fixture.read('app/lib/src/dropped_comment.dart'),
      "// about far\nimport 'package:mega/mega.dart';\n\n"
      'final far = Far();\n'
      'final extra = Extra();\n',
    );
  });

  test(
    'a comment above a dropped kept import moves onto the next kept import',
    () async {
      final fixture = _Fixture(
        'dropped_comment_forward',
        extra: {
          'app/lib/src/dropped_forward.dart':
              "import 'package:app/app.dart';\n"
              '// about far\n'
              "import 'package:far/far.dart';\n"
              "import 'package:wide/wide.dart';\n\n"
              'final far = Far();\n'
              'final extra = Extra();\n'
              'final only = OnlyHere();\n',
        },
      );
      addTearDown(() => Directory(fixture.root).deleteSync(recursive: true));
      final run = await fixture.run(['lib', 'test']);
      expect(run.exitCode, 0, reason: run.stderr);
      expect(
        fixture.read('app/lib/src/dropped_forward.dart'),
        "import 'package:mega/mega.dart';\n"
        '// about far\n'
        "import 'package:wide/wide.dart';\n\n"
        'final far = Far();\n'
        'final extra = Extra();\n'
        'final only = OnlyHere();\n',
      );
      final analyzed = await Process.run('dart', [
        'analyze',
        '--fatal-infos',
      ], workingDirectory: fixture.app);
      expect(
        analyzed.exitCode,
        0,
        reason: '${analyzed.stdout}${analyzed.stderr}',
      );
    },
  );

  test('a kept import loses the stale unnecessary_import suppression', () {
    final text = written.read('app/lib/src/stale_ignore_user.dart');
    expect(text, contains("import 'package:far/far.dart';"));
    expect(text, isNot(contains('ignore:')));
  });

  test('a suppression that names another lint keeps that lint', () {
    final text = written.read('app/lib/src/shared_ignore_user.dart');
    expect(text, contains('// ignore: deprecated_member_use, a reason.\n'));
    expect(text, isNot(contains('unnecessary_import')));
  });

  test('a barrel in an import configuration aborts with no writes', () async {
    const shapes = {
      'barrel_default':
          "import 'package:app/app.dart' if (dart.library.io) "
          "'package:app/src/widgets/box.dart' show Box;\nfinal box = Box();\n",
      'barrel_branch':
          "import 'package:far/far.dart' if (dart.library.io) "
          "'package:app/app.dart' show Far;\nfinal far = Far();\n",
    };
    for (final shape in shapes.entries) {
      const path = 'app/lib/src/conditional_user.dart';
      final fixture = _Fixture(shape.key, extra: {path: shape.value});
      addTearDown(() => Directory(fixture.root).deleteSync(recursive: true));
      final before = fixture.snapshot();
      final run = await fixture.run(['lib', 'test']);
      expect(run.exitCode, 1, reason: shape.key);
      expect(run.stderr, contains('lib/src/conditional_user.dart'));
      expect(run.stderr, contains('configuration'));
      expect(fixture.snapshot(), before, reason: shape.key);
    }
  });

  test('a comment set apart between two imports stays above the import that '
      'followed it', () async {
    final fixture = _Fixture(
      'sectioned',
      extra: {
        'app/lib/src/sectioned.dart':
            "import 'dart:async';\n\n// Models.\n\n"
            "import 'package:app/app.dart';\n\nfinal box = Box();\n",
      },
    );
    addTearDown(() => Directory(fixture.root).deleteSync(recursive: true));
    final run = await fixture.run(['lib', 'test']);
    expect(run.exitCode, 0, reason: run.stderr);
    expect(
      fixture.read('app/lib/src/sectioned.dart'),
      "import 'dart:async';\n\n// Models.\n"
      "import 'package:app/src/widgets/box.dart';\n\nfinal box = Box();\n",
    );
    expect(
      fixture.read('app/lib/src/third_user.dart'),
      contains("import 'package:third/third.dart' hide Clash;"),
    );
  });

  test('a usage error exits 64', () async {
    final result = await Process.run('dart', [
      'run',
      'tools/narrow_imports.dart',
      '--bogus',
    ]);
    expect(result.exitCode, usageExitCode);
    expect(usageExitCode, 64);
  });
}
