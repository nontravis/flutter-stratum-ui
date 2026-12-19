@TestOn('vm')
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const _packagePrefix = 'package:flutter_stratum_ui/';
const _allowListPath = 'test/src/own_barrel_imports_allowed.txt';
const _roots = [
  'lib',
  'test',
  '../apps/widgetbook/lib',
  '../apps/widgetbook/test',
];

/// The package seen from a catalog test, which `_resolve` maps back to
/// package-relative paths.
const _sisterPackage = '../flutter_stratum_ui/';
const _bundleDir = '.bundle';

CompilationUnit _parse(String content) =>
    parseString(content: content, throwIfDiagnostics: false).unit;

/// Whether [unit] declares nothing and exports unconditionally.
bool isBarrel(CompilationUnit unit) {
  final exports = unit.directives.whereType<ExportDirective>().toList();
  return unit.declarations.isEmpty &&
      exports.isNotEmpty &&
      exports.every((export) => export.configurations.isEmpty);
}

/// Every URI an import spells, its configuration branches included.
List<String> _importUris(CompilationUnit unit) => [
  for (final import in unit.directives.whereType<ImportDirective>()) ...[
    ?import.uri.stringValue,
    for (final configuration in import.configurations)
      ?configuration.uri.stringValue,
  ],
];

List<File> _dartFiles(String root) {
  final directory = Directory(root);
  if (!directory.existsSync()) fail('scanned root $root does not exist');
  return [
    for (final entity in directory.listSync(recursive: true))
      if (entity is File &&
          entity.path.endsWith('.dart') &&
          !p.split(entity.path).contains(_bundleDir))
        entity,
  ];
}

String? _resolve(String from, String uri) {
  if (uri.startsWith(_packagePrefix)) {
    return p.normalize(p.join('lib', uri.substring(_packagePrefix.length)));
  }
  if (uri.contains(':')) return null;
  final joined = p.normalize(p.join(p.dirname(from), uri));
  return joined.startsWith(_sisterPackage)
      ? joined.substring(_sisterPackage.length)
      : joined;
}

/// The URIs [source] imports that resolve, from [path], to one of [barrels].
List<String> importedBarrels(String path, String source, Set<String> barrels) =>
    [
      for (final uri in _importUris(_parse(source)))
        if (barrels.contains(_resolve(path, uri))) uri,
    ];

/// How to clear an own-barrel import in the file at [path].
String remedyFor(String path) {
  if (path.endsWith('.freezed.dart')) {
    return 'edit the source that declares it, then run: '
        'dart run build_runner build';
  }
  if (path.endsWith('.g.dart')) {
    return 'edit the template that emits it (tools/icons/lib/artwork_emit.dart '
        'or tools/gen_theme_tokens.dart), then regenerate';
  }
  return 'import the file that declares each symbol it uses, not the barrel';
}

Set<String> _barrelPaths() => {
  for (final file in _dartFiles('lib'))
    if (isBarrel(_parse(file.readAsStringSync()))) p.normalize(file.path),
};

Set<String> _allowedPaths() => {
  for (final line in File(_allowListPath).readAsLinesSync())
    if (line.trim().isNotEmpty && !line.trim().startsWith('#'))
      p.normalize(line.trim()),
};

void main() {
  test('an export-only library is a barrel', () {
    expect(isBarrel(_parse("library;\nexport 'a.dart';")), isTrue);
  });

  test('a library that declares and exports is not a barrel', () {
    expect(isBarrel(_parse("export 'a.dart';\nclass A {}")), isFalse);
  });

  test('a conditional export shim is not a barrel', () {
    final unit = _parse(
      "export 'a.dart' if (dart.library.js_interop) 'b.dart';",
    );

    expect(isBarrel(unit), isFalse);
  });

  test('an import inside a string literal is not a directive', () {
    final unit = _parse(
      "const s = '''\nimport 'package:flutter_stratum_ui/src/src.dart';\n''';",
    );

    expect(_importUris(unit), isEmpty);
  });

  group('importedBarrels', () {
    final barrels = {'lib/src/a/a.dart'};

    test('a catalog test importing a barrel by a relative URI is found', () {
      const uri = '../../../flutter_stratum_ui/lib/src/a/a.dart';

      expect(
        importedBarrels(
          '../apps/widgetbook/test/x_test.dart',
          "import '$uri';",
          barrels,
        ),
        [uri],
      );
    });

    test('a relative URI that resolves to a folder barrel is found', () {
      expect(
        importedBarrels('lib/src/b/b.dart', "import '../a/a.dart';", barrels),
        ['../a/a.dart'],
      );
    });

    test('a barrel named only in a configuration branch is found', () {
      const source = "import 'stub.dart' if (dart.library.io) '../a/a.dart';\n";

      expect(importedBarrels('lib/src/b/b.dart', source, barrels), [
        '../a/a.dart',
      ]);
    });

    test('an import of a declaring file is not found', () {
      expect(
        importedBarrels('lib/src/b/b.dart', "import '../a/c.dart';", barrels),
        isEmpty,
      );
    });
  });

  group('remedyFor', () {
    const byHand = 'import the file that declares';

    test('a generated file is fixed in its template', () {
      expect(remedyFor('lib/a.g.dart'), contains('template'));
      expect(remedyFor('lib/a.g.dart'), isNot(contains(byHand)));
    });

    test('a freezed file is regenerated by build_runner', () {
      expect(remedyFor('lib/a.freezed.dart'), contains('build_runner build'));
      expect(remedyFor('lib/a.freezed.dart'), isNot(contains(byHand)));
    });

    test('a hand-written file imports the declaring files instead', () {
      expect(remedyFor('lib/a.dart'), contains(byHand));
    });
  });

  test('every allow-listed file exists and imports a barrel', () {
    final barrels = _barrelPaths();
    final problems = <String>[];
    for (final path in _allowedPaths()) {
      final file = File(path);
      if (!file.existsSync()) {
        problems.add('$path does not exist');
        continue;
      }
      final importsBarrel = importedBarrels(
        path,
        file.readAsStringSync(),
        barrels,
      ).isNotEmpty;
      if (!importsBarrel) problems.add('$path imports no barrel');
    }

    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('no file under lib, test, widgetbook/lib, or widgetbook/test imports a '
      'barrel of the package', () {
    final barrels = _barrelPaths();
    final allowed = _allowedPaths();
    final offenders = <String>[];
    for (final file in _roots.expand(_dartFiles)) {
      final path = p.normalize(file.path);
      if (allowed.contains(path)) continue;
      final uris = importedBarrels(path, file.readAsStringSync(), barrels);
      for (final uri in uris) {
        offenders.add(
          '${p.posix.joinAll(p.split(path))} imports $uri; ${remedyFor(path)}',
        );
      }
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
