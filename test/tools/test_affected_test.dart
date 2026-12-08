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

/// One catalog selection scenario: the changed paths, every catalog and
/// package source the scenario reads, and the expected outcome.
class _CatalogRow {
  const new(
    this.name, {
    required this.changed,
    this.catalog = const {},
    this.package = const {},
    this.runAll = false,
    this.reasons = const {},
  });

  final String name;
  final Set<String> changed;

  /// Every `widgetbook/lib` and `widgetbook/test` path to its source.
  final Map<String, String> catalog;

  /// Every `lib/` path to its source.
  final Map<String, String> package;
  final bool runAll;
  final Map<String, String> reasons;
}

const _badgeStories = 'widgetbook/lib/display/badge.stories.dart';
const _sections = 'widgetbook/test/support/sections';
const _shards = 'widgetbook/test/matrix/example_scenarios';
const _fooStory = 'widgetbook/lib/control/foo.stories.dart';
const _fooStoryTest = 'widgetbook/test/control/foo_stories_test.dart';
const _fooStoryImport =
    "import 'package:stratum_ui_widgetbook/control/foo.stories.dart';";

const _knobConvention = 'widgetbook/test/matrix/knob_convention_test.dart';

const _catalogRows = [
  _CatalogRow(
    'a stories file also picks the test that reads sources by path',
    changed: {_badgeStories},
    catalog: {_badgeStories: '', _knobConvention: ''},
    reasons: {_knobConvention: 'reads sources by path'},
  ),
  _CatalogRow(
    'a package component file also picks the test that reads sources by path',
    changed: {'lib/src/components/display/badge.dart'},
    catalog: {_knobConvention: ''},
    package: {'lib/src/components/display/badge.dart': ''},
    reasons: {_knobConvention: 'reads sources by path'},
  ),
  _CatalogRow(
    'a generated catalog file picks nothing the test reads by path',
    changed: {'widgetbook/lib/display/badge.stories.g.dart'},
    catalog: {
      'widgetbook/lib/display/badge.stories.g.dart': '',
      _knobConvention: '',
    },
  ),
  _CatalogRow(
    'a changed catalog test picks itself',
    changed: {'widgetbook/test/a_test.dart'},
    catalog: {'widgetbook/test/a_test.dart': ''},
    reasons: {'widgetbook/test/a_test.dart': 'changed test'},
  ),
  _CatalogRow(
    'a deleted catalog test picks nothing',
    changed: {'widgetbook/test/gone_test.dart'},
  ),
  _CatalogRow(
    'a stories file picks the shard of its section through the section list, '
    "not another section's",
    changed: {_badgeStories},
    catalog: {
      _badgeStories: '',
      '$_sections/display_pages.dart':
          "import 'package:stratum_ui_widgetbook/display/badge.stories.dart';",
      '$_sections/layout_pages.dart':
          "import 'package:stratum_ui_widgetbook/layout/box.stories.dart';",
      '$_shards/display_test.dart':
          "import '../../support/sections/display_pages.dart';",
      '$_shards/layout_test.dart':
          "import '../../support/sections/layout_pages.dart';",
    },
    reasons: {'$_shards/display_test.dart': 'import'},
  ),
  _CatalogRow(
    'a part file picks the importers of its library',
    changed: {'widgetbook/lib/display/card.parts.dart'},
    catalog: {
      'widgetbook/lib/display/card.parts.dart': "part of 'card.dart';",
      'widgetbook/lib/display/card.dart': "part 'card.parts.dart';",
      'widgetbook/test/display/card_test.dart':
          "import 'package:stratum_ui_widgetbook/display/card.dart';",
      'widgetbook/test/display/other_test.dart': '',
    },
    reasons: {'widgetbook/test/display/card_test.dart': 'import'},
  ),
  _CatalogRow(
    'a kit, shell, or test support change picks the whole catalog suite',
    changed: {
      'widgetbook/lib/kit/x.dart',
      'widgetbook/lib/shell/y.dart',
      'widgetbook/test/support/z.dart',
    },
    catalog: {
      'widgetbook/lib/kit/x.dart': '',
      'widgetbook/lib/shell/y.dart': '',
      'widgetbook/test/support/z.dart': '',
    },
    runAll: true,
    reasons: {
      'widgetbook/lib/kit/x.dart': 'catalog shared',
      'widgetbook/lib/shell/y.dart': 'catalog shared',
      'widgetbook/test/support/z.dart': 'catalog test support',
    },
  ),
  _CatalogRow(
    'a catalog pubspec change picks the whole catalog suite',
    changed: {'widgetbook/pubspec.yaml'},
    runAll: true,
    reasons: {'widgetbook/pubspec.yaml': 'catalog config'},
  ),
  _CatalogRow(
    'a catalog lockfile, build config, or asset change picks the whole '
    'catalog suite',
    changed: {
      'widgetbook/pubspec.lock',
      'widgetbook/build.yaml',
      'widgetbook/assets/themes/a.yaml',
    },
    runAll: true,
    reasons: {
      'widgetbook/pubspec.lock': 'catalog config',
      'widgetbook/build.yaml': 'catalog config',
      'widgetbook/assets/themes/a.yaml': 'catalog config',
    },
  ),
  _CatalogRow(
    'a catalog file reached through an export picks the tests importing the '
    'exporter',
    changed: {'widgetbook/lib/display/b.dart'},
    catalog: {
      'widgetbook/lib/display/b.dart': '',
      'widgetbook/lib/display/a.dart': "export 'b.dart';",
      'widgetbook/test/display/a_test.dart':
          "import 'package:stratum_ui_widgetbook/display/a.dart';",
    },
    reasons: {'widgetbook/test/display/a_test.dart': 'import'},
  ),
  _CatalogRow(
    'a non-Dart catalog lib file outside kit, shell, and builder picks nothing',
    changed: {'widgetbook/lib/display/notes.md'},
  ),
  _CatalogRow(
    'a package part file reaches the catalog test that uses its library',
    changed: {'lib/src/x/foo_part.dart'},
    catalog: {_fooStory: 'Foo();', _fooStoryTest: _fooStoryImport},
    package: {
      'lib/src/x/foo_part.dart': "part of 'foo.dart';\nclass _Hidden {}\n",
      _foo: "part 'foo_part.dart';\nclass Foo {}\n",
    },
    reasons: {_fooStoryTest: 'package lib/src/x/foo_part.dart'},
  ),
  _CatalogRow(
    'a deleted catalog lib file picks the whole catalog suite',
    changed: {'widgetbook/lib/display/gone.stories.dart'},
    runAll: true,
    reasons: {
      'widgetbook/lib/display/gone.stories.dart': 'deleted catalog file',
    },
  ),
  _CatalogRow(
    'a package file named by a catalog story picks the tests importing '
    'that story',
    changed: {_foo},
    catalog: {
      _fooStory: 'Foo();',
      _fooStoryTest: _fooStoryImport,
      'widgetbook/test/control/bar_stories_test.dart': '',
    },
    package: {_foo: _fooSource},
    reasons: {_fooStoryTest: 'package $_foo'},
  ),
  _CatalogRow(
    'a package file reached only through another package file still picks '
    'the catalog test',
    changed: {_foo},
    catalog: {_fooStory: 'Bar();', _fooStoryTest: _fooStoryImport},
    package: {
      _foo: _fooSource,
      'lib/src/x/bar.dart': 'class Bar { Foo? foo; }\n',
    },
    reasons: {_fooStoryTest: 'package $_foo'},
  ),
  _CatalogRow(
    'a catalog file importing a package file by its URI picks the tests '
    'reaching it',
    changed: {_foo},
    catalog: {
      _fooStory: "import 'package:flutter_stratum_ui/src/x/foo.dart';",
      _fooStoryTest: _fooStoryImport,
    },
    package: {_foo: _fooSource},
    reasons: {_fooStoryTest: 'package $_foo'},
  ),
  _CatalogRow(
    'a package barrel, theme asset, or pubspec change picks the whole '
    'catalog suite',
    changed: {
      'lib/src/src.dart',
      'assets/themes/default/theme.yaml',
      'pubspec.yaml',
    },
    package: {'lib/src/src.dart': "export 'x/foo.dart';\n"},
    runAll: true,
    reasons: {
      'lib/src/src.dart': 'barrel',
      'assets/themes/default/theme.yaml': 'theme asset',
      'pubspec.yaml': 'pubspec.yaml',
    },
  ),
  _CatalogRow(
    'a deleted package file or a reached public extension picks the whole '
    'catalog suite',
    changed: {'lib/src/x/gone.dart', _foo},
    package: {
      _foo: _fooSource,
      'lib/src/x/ext.dart': 'extension FooExt on Foo {}\n',
    },
    runAll: true,
    reasons: {'lib/src/x/gone.dart': 'deleted lib file', _foo: 'extension'},
  ),
  _CatalogRow(
    'a package file whose closure reaches an extension picks the tests naming '
    "its classes or that extension's members",
    changed: {'lib/src/x/box.dart'},
    catalog: {
      'widgetbook/lib/control/box.stories.dart': 'Box();',
      'widgetbook/test/control/box_stories_test.dart':
          "import 'package:stratum_ui_widgetbook/control/box.stories.dart';",
      'widgetbook/lib/control/pad.stories.dart': 'x.pad();',
      'widgetbook/test/control/pad_stories_test.dart':
          "import 'package:stratum_ui_widgetbook/control/pad.stories.dart';",
      'widgetbook/lib/control/gap.stories.dart': 'x.gap;',
      'widgetbook/test/control/gap_stories_test.dart':
          "import 'package:stratum_ui_widgetbook/control/gap.stories.dart';",
      'widgetbook/lib/control/other.stories.dart': 'Other();',
      'widgetbook/test/control/other_stories_test.dart':
          "import 'package:stratum_ui_widgetbook/control/other.stories.dart';",
    },
    package: {
      'lib/src/x/box.dart': 'class Box {}\n',
      'lib/src/x/box_ext.dart':
          'extension BoxExt on Box {\n'
          '  void pad() {}\n'
          '  int get gap => 1;\n'
          '  void _hidden() {}\n'
          '}\n',
    },
    reasons: {
      'widgetbook/test/control/box_stories_test.dart':
          'package lib/src/x/box.dart',
      'widgetbook/test/control/gap_stories_test.dart':
          'package lib/src/x/box.dart',
      'widgetbook/test/control/pad_stories_test.dart':
          'package lib/src/x/box.dart',
    },
  ),
  _CatalogRow(
    'the catalog test config picks the whole catalog suite, and so does a '
    'package file it imports',
    changed: {'widgetbook/test/flutter_test_config.dart', _foo},
    catalog: {
      'widgetbook/test/flutter_test_config.dart':
          "import 'package:flutter_stratum_ui/src/x/foo.dart';",
    },
    package: {_foo: _fooSource},
    runAll: true,
    reasons: {
      'widgetbook/test/flutter_test_config.dart': 'catalog test support',
      _foo: 'catalog test config',
    },
  ),
  _CatalogRow(
    'a package file that calls an extension member without naming its type '
    'joins the closure of the extension file',
    changed: {'lib/src/themes/curve_convert.dart'},
    catalog: {
      'widgetbook/lib/control/panel.stories.dart': 'Panel();',
      'widgetbook/test/control/panel_stories_test.dart':
          "import 'package:stratum_ui_widgetbook/control/panel.stories.dart';",
      'widgetbook/lib/control/other.stories.dart': 'Other();',
      'widgetbook/test/control/other_stories_test.dart':
          "import 'package:stratum_ui_widgetbook/control/other.stories.dart';",
    },
    package: {
      'lib/src/themes/curve_convert.dart':
          'extension CurveConvert on String {\n'
          '  int get curve => 1;\n'
          '}\n',
      'lib/src/x/panel.dart': 'class Panel { int c(String s) => s.curve; }\n',
    },
    reasons: {
      'widgetbook/test/control/panel_stories_test.dart':
          'package lib/src/themes/curve_convert.dart',
    },
  ),
  _CatalogRow(
    'a package file calling a method of an extension declared beside its type '
    'is reached from the declaring file',
    changed: {'lib/src/x/scope.dart'},
    catalog: {
      'widgetbook/lib/control/panel.stories.dart': 'Panel();',
      'widgetbook/test/control/panel_stories_test.dart':
          "import 'package:stratum_ui_widgetbook/control/panel.stories.dart';",
    },
    package: {
      'lib/src/x/scope.dart':
          'class Scope {}\n'
          'extension ScopeResolve on Scope {\n'
          '  int resolvedIn(Object c) => 1;\n'
          '}\n',
      'lib/src/x/panel.dart':
          'class Panel { int w(Object s) => s.resolvedIn(1); }\n',
    },
    reasons: {
      'widgetbook/test/control/panel_stories_test.dart':
          'package lib/src/x/scope.dart',
    },
  ),
  _CatalogRow(
    'a name the test config uses without importing it picks only the tests '
    'reaching it',
    changed: {_foo},
    catalog: {
      'widgetbook/test/flutter_test_config.dart': 'Foo();',
      _fooStory: 'Foo();',
      _fooStoryTest: _fooStoryImport,
    },
    package: {_foo: _fooSource},
    reasons: {_fooStoryTest: 'package $_foo'},
  ),
  _CatalogRow(
    'a catalog file the test config imports picks the whole catalog suite',
    changed: {_fooStory},
    catalog: {
      'widgetbook/test/flutter_test_config.dart': _fooStoryImport,
      _fooStory: '',
    },
    runAll: true,
    reasons: {_fooStory: 'catalog test config'},
  ),
  _CatalogRow(
    'a package file two import hops below a test config import picks the '
    'whole catalog suite',
    changed: {'lib/src/x/c.dart'},
    catalog: {
      'widgetbook/test/flutter_test_config.dart':
          "import 'package:flutter_stratum_ui/src/y/a.dart';",
    },
    package: {
      'lib/src/y/a.dart': "import '../x/b.dart';\nclass A {}\n",
      'lib/src/x/b.dart':
          "import 'package:flutter_stratum_ui/src/x/c.dart';\nclass B {}\n",
      'lib/src/x/c.dart': 'class C {}\n',
    },
    runAll: true,
    reasons: {'lib/src/x/c.dart': 'catalog test config'},
  ),
  _CatalogRow(
    'a package file below a test config import that also exports picks the '
    'whole catalog suite',
    changed: {'lib/src/y/z.dart'},
    catalog: {
      'widgetbook/test/flutter_test_config.dart':
          "import 'package:flutter_stratum_ui/src/y/entry.dart';",
    },
    package: {
      'lib/src/y/entry.dart':
          "export 'y.dart' show Y;\n"
          "import 'package:flutter_stratum_ui/src/y/z.dart';\n",
      'lib/src/y/y.dart': 'class Y {}\n',
      'lib/src/y/z.dart': 'class Z {}\n',
    },
    runAll: true,
    reasons: {'lib/src/y/z.dart': 'catalog test config'},
  ),
  _CatalogRow(
    'the package barrel the test config imports adds no file to the config '
    'closure',
    changed: {_foo},
    catalog: {
      'widgetbook/test/flutter_test_config.dart':
          "import 'package:flutter_stratum_ui/src/src.dart';",
      _fooStory: 'Foo();',
      _fooStoryTest: _fooStoryImport,
    },
    package: {
      'lib/src/src.dart':
          "export 'package:flutter_stratum_ui/flutter_stratum_ui.dart';\n",
      'lib/flutter_stratum_ui.dart': "export 'src/x/foo.dart';\n",
      _foo: _fooSource,
    },
    reasons: {_fooStoryTest: 'package $_foo'},
  ),
  _CatalogRow(
    'a package test or tool change picks no catalog test',
    changed: {'test/a_test.dart', 'tools/gen.dart', 'docs/readme.md'},
    catalog: {_fooStory: 'Foo();', _fooStoryTest: _fooStoryImport},
  ),
];

/// Every `.dart` file under [roots], as package-relative paths to sources.
Map<String, String> _sourcesUnder(List<String> roots) => {
  for (final root in roots)
    for (final entity in Directory(root).listSync(recursive: true))
      if (entity is File && entity.path.endsWith('.dart'))
        entity.path: entity.readAsStringSync(),
};

TestSelection _selectCatalog(_CatalogRow row) => selectCatalogTests(
  changed: row.changed,
  catalogSources: row.catalog,
  packageSources: row.package,
);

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

  group('selectCatalogTests', () {
    for (final row in _catalogRows) {
      test(row.name, () {
        final selection = _selectCatalog(row);

        expect(selection.runAll, row.runAll);
        expect(selection.reasons, row.reasons);
      });
    }
  });

  group('catalogTestCommand', () {
    const picked = TestSelection(
      runAll: false,
      reasons: {
        'widgetbook/test/b_test.dart': 'import',
        'widgetbook/test/a_test.dart': 'changed test',
      },
    );
    const all = TestSelection(
      runAll: true,
      reasons: {'widgetbook/lib/kit/x.dart': 'catalog shared'},
    );
    const none = TestSelection(runAll: false, reasons: {});

    test('catalogTestCommand runs the picked files from the catalog root, '
        'sorted, and the whole suite on runAll', () {
      expect(catalogTestCommand(picked, noPub: true), [
        'flutter',
        'test',
        '--no-pub',
        'test/a_test.dart',
        'test/b_test.dart',
      ]);
      expect(catalogTestCommand(all, noPub: false), ['flutter', 'test']);
      expect(catalogTestCommand(none, noPub: false), isNull);
    });
  });

  group('selectCatalogTests on the real catalog', () {
    test('on the real catalog, a Badge stories change picks the display shards '
        'and the tests that reach it only', () {
      final picked = selectCatalogTests(
        changed: {'widgetbook/lib/display/badge.stories.dart'},
        catalogSources: _sourcesUnder(['widgetbook/lib', 'widgetbook/test']),
        packageSources: _sourcesUnder(['lib']),
      ).reasons.keys.toSet();

      const shardKinds = [
        'preset_knobs_guard',
        'example_scenarios',
        'accessibility_scenarios',
        'playground_frame',
        'variants_grid',
      ];
      const wholeCatalog = {
        'widgetbook/test/shell/catalog_tree_test.dart',
        'widgetbook/test/matrix/sections_test.dart',
        'widgetbook/test/matrix/catalog_conformance_test.dart',
        'widgetbook/test/kit/docs/usage_previews_test.dart',
        'widgetbook/test/catalog_main_test.dart',
      };
      expect(
        picked,
        containsAll([
          for (final kind in shardKinds)
            'widgetbook/test/matrix/$kind/display_test.dart',
          'widgetbook/test/display/badge_stories_test.dart',
        ]),
      );
      // The Badge and chip playground tests open the Badge stories directly;
      // the others read the display page list.
      const displayImporters = {
        'widgetbook/test/display/badge_stories_test.dart',
        'widgetbook/test/display/chip_playground_size_test.dart',
        'widgetbook/test/display/chip_scenario_names_test.dart',
        'widgetbook/test/display/avatar_stories_test.dart',
        'widgetbook/test/kit/docs/catalog_docs_test.dart',
        'widgetbook/test/shell/component_size_addon_test.dart',
      };
      // The knob convention test parses every story file by path.
      expect(picked, contains(_knobConvention));
      expect(picked.where((p) => p.contains('/layout')), isEmpty);
      expect(
        picked.where(
          (p) =>
              !p.endsWith('/display_test.dart') &&
              !displayImporters.contains(p) &&
              !wholeCatalog.contains(p) &&
              p != _knobConvention,
        ),
        isEmpty,
      );
    });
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
