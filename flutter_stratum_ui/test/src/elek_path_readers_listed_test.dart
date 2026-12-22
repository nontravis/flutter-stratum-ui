@TestOn('vm')
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const _packagePrefix = 'package:flutter_stratum_ui/';
const _alwaysRunPath = '../tools/elek_always_run.txt';
const _testRoots = ['test', '../apps/widgetbook/test'];

/// The package seen from a catalog test, which `_resolve` maps back to
/// package-relative paths.
const _sisterPackage = '../flutter_stratum_ui/';
const _bundleDir = '.bundle';

// elek fingerprints declared assets, so a read of `assets/` needs no listing.
final _sourceRead = RegExp(
  r'''(?:File|Directory)\(\s*(['"])((?:lib|tools|\.\./apps/[^/'\"]+|skills|\.\./tools|\.\./\.\./flutter_stratum_ui/lib)(?:/[^'"]*)?)\1''',
);
final _readHelper = RegExp(r'exportLinesMatching\(');
final _directiveLine = RegExp(
  r'''^[ \t]*(?:import|export|part)[ \t]+(['"])(.+?)\1''',
  multiLine: true,
);

CompilationUnit _parse(String source) =>
    parseString(content: source, throwIfDiagnostics: false).unit;

/// The `lib/` and `tools/` paths [source] reads, and its path-reading helper
/// calls, leaving out a file the test imports: elek fingerprints that file.
List<String> sourceReads(String path, String source) {
  final imported = {
    for (final directive in _parse(source).directives)
      if (directive is ImportDirective)
        ?_resolve(path, directive.uri.stringValue ?? ''),
  };
  return [
    for (final match in _sourceRead.allMatches(source))
      if (!imported.contains(
        p.normalize(
          match.group(2)!.replaceFirst('../../flutter_stratum_ui/', ''),
        ),
      ))
        match.group(2)!,
    for (final match in _readHelper.allMatches(source)) match.group(0)!,
  ];
}

/// The URIs of every barrel named by an import, export, or part line of
/// [source] that sits inside a string literal rather than a directive.
List<String> stringBarrelUris(String path, String source, Set<String> barrels) {
  final unit = _parse(source);
  final directiveOffsets = {
    for (final directive in unit.directives.whereType<UriBasedDirective>())
      directive.uri.offset,
  };
  return [
    for (final match in _directiveLine.allMatches(source))
      if (!directiveOffsets.contains(match.end - match.group(2)!.length - 2))
        if (barrels.contains(_resolve(path, match.group(2)!))) match.group(2)!,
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

/// Whether [unit] declares nothing and exports unconditionally.
bool _isBarrel(CompilationUnit unit) {
  final exports = unit.directives.whereType<ExportDirective>().toList();
  return unit.declarations.isEmpty &&
      exports.isNotEmpty &&
      exports.every((export) => export.configurations.isEmpty);
}

Set<String> _barrelPaths() => {
  for (final file in _dartFiles('lib'))
    if (_isBarrel(_parse(file.readAsStringSync()))) p.normalize(file.path),
};

Set<String> _alwaysRun() => {
  for (final line in File(_alwaysRunPath).readAsLinesSync())
    if (line.trim().isNotEmpty && !line.trim().startsWith('#'))
      p.normalize(p.relative(line.trim(), from: 'flutter_stratum_ui')),
};

void main() {
  group('sourceReads', () {
    const path = 'test/x_test.dart';

    test('a File literal rooted at lib is a read', () {
      expect(sourceReads(path, "File('lib/src/a.dart')"), ['lib/src/a.dart']);
    });

    test('a Directory literal that is exactly tools is a read', () {
      expect(sourceReads(path, "Directory('tools').listSync()"), ['tools']);
    });

    test('a widgetbook test reading the package above is a read', () {
      expect(sourceReads(path, 'File("../../flutter_stratum_ui/lib/a.dart")'), [
        '../../flutter_stratum_ui/lib/a.dart',
      ]);
    });

    test('a package test reading the catalog lib is a read', () {
      expect(sourceReads(path, "File('../apps/widgetbook/lib/a.dart')"), [
        '../apps/widgetbook/lib/a.dart',
      ]);
    });

    test('a read of another app, the skills, or the tools above is a read', () {
      expect(sourceReads(path, "File('../apps/example/a.yaml')"), [
        '../apps/example/a.yaml',
      ]);
      expect(sourceReads(path, "File('skills/a/SKILL.md')"), [
        'skills/a/SKILL.md',
      ]);
      expect(sourceReads(path, "Directory('../tools')"), ['../tools']);
    });

    test('the export-line helper is a read', () {
      expect(
        sourceReads(path, 'exportLinesMatching(RegExp(r"a"))'),
        isNotEmpty,
      );
    });

    test('a read of a file the test imports is not a read', () {
      const source =
          "import 'package:flutter_stratum_ui/src/a.dart';\n"
          "final s = File(\n'lib/src/a.dart',\n).readAsStringSync();";

      expect(sourceReads(path, source), isEmpty);
    });

    test('a read of a fingerprinted asset or a temp path is not a read', () {
      expect(sourceReads(path, "File('assets/themes/a.yaml')"), isEmpty);
      expect(sourceReads(path, r"File('$dir/lib.dart')"), isEmpty);
    });
  });

  group('stringBarrelUris', () {
    final barrels = {'lib/src/src.dart', 'lib/src/a/a.dart'};

    test('a package barrel named inside a string literal is found', () {
      const source =
          "const s = '''\n"
          "import 'package:flutter_stratum_ui/src/src.dart';\n"
          "''';";

      expect(stringBarrelUris('test/x_test.dart', source, barrels), [
        'package:flutter_stratum_ui/src/src.dart',
      ]);
    });

    test('a relative barrel named inside a string literal is found', () {
      const source = "const s = '''\nexport '../lib/src/a/a.dart';\n''';";

      expect(stringBarrelUris('test/x_test.dart', source, barrels), [
        '../lib/src/a/a.dart',
      ]);
    });

    test('a relative barrel named by a catalog test is found', () {
      const source =
          "const s = '''\n"
          "export '../../../flutter_stratum_ui/lib/src/a/a.dart';\n"
          "''';";

      expect(
        stringBarrelUris(
          '../apps/widgetbook/test/x_test.dart',
          source,
          barrels,
        ),
        ['../../../flutter_stratum_ui/lib/src/a/a.dart'],
      );
    });

    test('a real directive and a non-barrel string are not found', () {
      const source =
          "import 'package:flutter_stratum_ui/src/src.dart';\n"
          "const s = '''\nimport 'package:flutter_stratum_ui/src/b.dart';\n''';";

      expect(stringBarrelUris('test/x_test.dart', source, barrels), isEmpty);
    });
  });

  test('every test file that reads a source by path is on the always-run '
      'list', () {
    final barrels = _barrelPaths();
    final alwaysRun = _alwaysRun();
    final offenders = <String>[];
    for (final file in _testRoots.expand(_dartFiles)) {
      final path = p.normalize(file.path);
      if (!path.endsWith('_test.dart') || alwaysRun.contains(path)) continue;
      final source = file.readAsStringSync();
      final posix = p.posix.joinAll(p.split(path));
      if (sourceReads(path, source).isNotEmpty) {
        offenders.add(
          '$posix reads a source by path; add it to $_alwaysRunPath',
        );
      }
      for (final uri in stringBarrelUris(path, source, barrels)) {
        offenders.add(
          '$posix names the barrel $uri in a string literal; '
          'add it to $_alwaysRunPath',
        );
      }
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
