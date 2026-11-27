import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tools/test_affected.dart';

/// One selection scenario: the changed paths, the package files that exist,
/// the sources the scenario reads, and the expected outcome.
class _Row {
  const new(
    this.name, {
    required this.changed,
    this.tests = const {},
    this.lib = const {},
    this.unreadable = const {},
    this.runAll = false,
    this.reasons = const {},
  });

  final String name;
  final Set<String> changed;

  /// Every test path to its source.
  final Map<String, String> tests;

  /// Every readable `lib/` path to its source; any other path is gone.
  final Map<String, String> lib;

  /// `lib/` paths that exist but whose read throws.
  final Set<String> unreadable;
  final bool runAll;
  final Map<String, String> reasons;
}

const _foo = 'lib/src/x/foo.dart';
const _fooMirror = 'test/src/x/foo_test.dart';
const _fooSource = 'class Foo {}\n';

const _rows = [
  _Row(
    'a changed test picks itself',
    changed: {'test/a_test.dart'},
    tests: {'test/a_test.dart': ''},
    reasons: {'test/a_test.dart': 'changed test'},
  ),
  _Row(
    'a lib file picks its mirror test',
    changed: {_foo},
    tests: {_fooMirror: ''},
    lib: {_foo: _fooSource},
    reasons: {_fooMirror: 'mirror'},
  ),
  _Row(
    'a test naming a public declaration of the file is picked',
    changed: {_foo},
    tests: {_fooMirror: '', 'test/b_test.dart': 'Foo(1);'},
    lib: {_foo: _fooSource},
    reasons: {_fooMirror: 'mirror', 'test/b_test.dart': 'symbol Foo'},
  ),
  _Row(
    'a test naming only a longer word is not picked',
    changed: {_foo},
    tests: {_fooMirror: '', 'test/b_test.dart': 'FooBar();'},
    lib: {_foo: _fooSource},
    reasons: {_fooMirror: 'mirror'},
  ),
  _Row(
    'a lib file and its mirror test changed together keep the mirror reason',
    changed: {_foo, _fooMirror},
    tests: {_fooMirror: ''},
    lib: {_foo: _fooSource},
    reasons: {_fooMirror: 'mirror'},
  ),
  _Row(
    'a test importing the file is picked',
    changed: {_foo},
    tests: {
      _fooMirror: '',
      'test/c_test.dart': "import 'package:flutter_stratum_ui/src/x/foo.dart';",
    },
    lib: {_foo: _fooSource},
    reasons: {_fooMirror: 'mirror', 'test/c_test.dart': 'import'},
  ),
  _Row(
    'a file with a mixin, enum, typedef, function, and variable maps each',
    changed: {_foo},
    tests: {
      'test/m_test.dart': 'Mix',
      'test/e_test.dart': 'Kind',
      'test/t_test.dart': 'Alias',
      'test/f_test.dart': 'build()',
      'test/v_test.dart': 'limit',
    },
    lib: {
      _foo:
          'mixin Mix {}\n'
          'enum Kind { a }\n'
          'typedef Alias = int;\n'
          'void build() {}\n'
          'const limit = 1;\n',
    },
    reasons: {
      'test/m_test.dart': 'symbol Mix',
      'test/e_test.dart': 'symbol Kind',
      'test/t_test.dart': 'symbol Alias',
      'test/f_test.dart': 'symbol build',
      'test/v_test.dart': 'symbol limit',
    },
  ),
  _Row(
    'a part file maps through its symbols',
    changed: {_foo},
    tests: {'test/b_test.dart': 'Foo()'},
    lib: {_foo: "part of 'bar.dart';\nclass Foo {}\n"},
    reasons: {'test/b_test.dart': 'symbol Foo'},
  ),
  _Row(
    'a file with only a private declaration and no mirror runs all',
    changed: {_foo},
    tests: {'test/b_test.dart': '_Private()'},
    lib: {_foo: 'class _Private {}\n'},
    runAll: true,
    reasons: {_foo: 'no mapped test'},
  ),
  _Row(
    'a barrel runs all',
    changed: {'lib/src/src.dart'},
    lib: {'lib/src/src.dart': "export 'x/foo.dart';\nexport 'y.dart';\n"},
    runAll: true,
    reasons: {'lib/src/src.dart': 'barrel'},
  ),
  _Row(
    'a lib file that cannot be read runs all',
    changed: {'lib/src/gone.dart'},
    runAll: true,
    reasons: {'lib/src/gone.dart': 'deleted lib file'},
  ),
  _Row(
    'a theme asset runs all',
    changed: {'assets/themes/default/theme.yaml'},
    runAll: true,
    reasons: {'assets/themes/default/theme.yaml': 'theme asset'},
  ),
  _Row(
    'pubspec.yaml runs all',
    changed: {'pubspec.yaml'},
    runAll: true,
    reasons: {'pubspec.yaml': 'pubspec.yaml'},
  ),
  _Row(
    'dart_test.yaml runs all',
    changed: {'dart_test.yaml'},
    runAll: true,
    reasons: {'dart_test.yaml': 'dart_test.yaml'},
  ),
  _Row(
    'the test config runs all',
    changed: {'test/flutter_test_config.dart'},
    runAll: true,
    reasons: {'test/flutter_test_config.dart': 'test config'},
  ),
  _Row(
    'a shared test helper runs all',
    changed: {'test/src/fakes/fake_theme.dart'},
    runAll: true,
    reasons: {'test/src/fakes/fake_theme.dart': 'shared test file'},
  ),
  _Row(
    'a tool picks its mirror test',
    changed: {'tools/gen.dart'},
    tests: {'test/tools/gen_test.dart': ''},
    reasons: {'test/tools/gen_test.dart': 'mirror'},
  ),
  _Row(
    'a bin script picks its mirror test',
    changed: {'bin/stratum_theme.dart'},
    tests: {'test/bin/stratum_theme_test.dart': ''},
    reasons: {'test/bin/stratum_theme_test.dart': 'mirror'},
  ),
  _Row('a docs change picks nothing', changed: {'docs/readme.md'}),
  _Row(
    'a generated lib file runs all',
    changed: {'lib/src/x/generated/foo.freezed.dart'},
    lib: {'lib/src/x/generated/foo.freezed.dart': 'class Foo {}\n'},
    runAll: true,
    reasons: {'lib/src/x/generated/foo.freezed.dart': 'generated lib file'},
  ),
  _Row(
    'a lib file that exports and declares runs all as a barrel',
    changed: {_foo},
    tests: {_fooMirror: ''},
    lib: {_foo: "export 'bar.dart';\nclass Foo {}\n"},
    runAll: true,
    reasons: {_foo: 'barrel'},
  ),
  _Row(
    'any other asset runs all',
    changed: {'assets/fonts/a.ttf'},
    runAll: true,
    reasons: {'assets/fonts/a.ttf': 'asset'},
  ),
  _Row(
    'l10n.yaml runs all',
    changed: {'l10n.yaml'},
    runAll: true,
    reasons: {'l10n.yaml': 'l10n.yaml'},
  ),
  _Row(
    'build.yaml runs all',
    changed: {'build.yaml'},
    runAll: true,
    reasons: {'build.yaml': 'build.yaml'},
  ),
  _Row(
    'a shared helper also picks the test that imports it',
    changed: {'test/src/fakes/fake_theme.dart'},
    tests: {
      'test/src/guard_test.dart': "import 'fakes/fake_theme.dart';",
      'test/src/other_test.dart': "import 'fakes/other.dart';",
    },
    runAll: true,
    reasons: {
      'test/src/fakes/fake_theme.dart': 'shared test file',
      'test/src/guard_test.dart': 'changed helper',
    },
  ),
  _Row(
    'a non-Dart lib file runs all',
    changed: {'lib/src/x/labels.arb'},
    runAll: true,
    reasons: {'lib/src/x/labels.arb': 'lib asset'},
  ),
  _Row(
    'a file declaring a public extension runs all',
    changed: {_foo},
    lib: {_foo: 'extension Ext on int {}\n'},
    runAll: true,
    reasons: {_foo: 'extension'},
  ),
  _Row(
    'a file declaring an extension type picks by its type name',
    changed: {_foo},
    tests: {'test/b_test.dart': 'Id(1)'},
    lib: {_foo: 'extension type Id(int value) {}\n'},
    reasons: {'test/b_test.dart': 'symbol Id'},
  ),
  _Row(
    'a lib file that exists but fails to read runs all',
    changed: {'lib/src/locked.dart'},
    unreadable: {'lib/src/locked.dart'},
    runAll: true,
    reasons: {'lib/src/locked.dart': 'deleted lib file'},
  ),
  _Row(
    'one unmapped lib file runs all beside a mapped one',
    changed: {_foo, 'lib/src/x/bar.dart'},
    tests: {_fooMirror: ''},
    lib: {_foo: _fooSource, 'lib/src/x/bar.dart': 'class Bar {}\n'},
    runAll: true,
    reasons: {_fooMirror: 'mirror', 'lib/src/x/bar.dart': 'no mapped test'},
  ),
  _Row(
    'a changed test that is gone picks nothing',
    changed: {'test/z_test.dart'},
  ),
];

TestSelection _select(_Row row) => selectTests(
  changed: row.changed,
  existing: {...row.tests.keys, ...row.lib.keys, ...row.unreadable},
  testSources: row.tests,
  readLib: (path) => row.lib[path] ?? (throw FileSystemException('gone', path)),
);

void main() {
  group('selectTests', () {
    for (final row in _rows) {
      test(row.name, () {
        final selection = _select(row);

        expect(selection.runAll, row.runAll);
        expect(selection.reasons, row.reasons);
      });
    }
  });

  group('parseNulSeparated', () {
    test('splits on NUL, keeps spaces in a path, and drops empties', () {
      expect(parseNulSeparated('NTD OS/a b.dart\u0000lib/c.dart\u0000\u0000'), {
        'NTD OS/a b.dart',
        'lib/c.dart',
      });
      expect(parseNulSeparated(''), isEmpty);
    });
  });

  group('git arguments', () {
    test('the diff lists NUL-separated, package-relative, unpaired paths', () {
      expect(diffArgs('abc123'), [
        'diff',
        '--name-only',
        '--relative',
        '--no-renames',
        '-z',
        'abc123',
      ]);
    });

    test('the untracked listing honors ignores and separates by NUL', () {
      expect(untrackedArgs(), [
        'ls-files',
        '--others',
        '--exclude-standard',
        '-z',
      ]);
    });
  });

  group('testCommand', () {
    const picked = TestSelection(
      runAll: false,
      reasons: {'test/b_test.dart': 'import', 'test/a_test.dart': 'mirror'},
    );
    const all = TestSelection(runAll: true, reasons: {'pubspec.yaml': 'x'});
    const none = TestSelection(runAll: false, reasons: {});

    const allWithPicks = TestSelection(
      runAll: true,
      reasons: {
        'pubspec.yaml': 'x',
        'test/z_test.dart': 'changed helper',
        'test/a_test.dart': 'changed test',
      },
    );

    test(
      'runs the inner-loop set on runAll and the sorted picks otherwise',
      () {
        expect(testCommand(all, noPub: false), [
          ['flutter', 'test', '--exclude-tags', 'guard,slow'],
        ]);
        expect(testCommand(all, noPub: true), [
          ['flutter', 'test', '--no-pub', '--exclude-tags', 'guard,slow'],
        ]);
        expect(testCommand(picked, noPub: false), [
          ['flutter', 'test', 'test/a_test.dart', 'test/b_test.dart'],
        ]);
        expect(testCommand(picked, noPub: true), [
          [
            'flutter',
            'test',
            '--no-pub',
            'test/a_test.dart',
            'test/b_test.dart',
          ],
        ]);
      },
    );

    test('a run-all selection also runs its picked guard and slow tests', () {
      expect(testCommand(allWithPicks, noPub: true), [
        ['flutter', 'test', '--no-pub', '--exclude-tags', 'guard,slow'],
        [
          'flutter',
          'test',
          '--no-pub',
          '--tags',
          'guard || slow',
          'test/a_test.dart',
          'test/z_test.dart',
        ],
      ]);
    });

    test('gives no command when nothing is picked', () {
      expect(testCommand(none, noPub: false), isEmpty);
    });
  });
}
