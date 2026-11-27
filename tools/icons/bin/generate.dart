/// Generates the icon fonts, the `StratumIcons` class, and the catalog list
/// from the glyph files of `tools/icons/svg/`.
///
/// Usage, from `tools/icons`:
/// - `dart run bin/generate.dart` writes every output. The fonts carry one
///   fixed date, so one set of glyph files always gives the same font bytes.
/// - `dart run bin/generate.dart --check` writes the outputs to a temp folder
///   and exits 1 when any committed output would change. When none would, it
///   runs the all-glyph shape check and exits with its status.
library;

import 'dart:convert';
import 'dart:io';

import 'package:stratum_icons_tool/codepoints.dart';
import 'package:stratum_icons_tool/emit.dart';
import 'package:stratum_icons_tool/font_metadata.dart';
import 'package:stratum_icons_tool/mirror.dart';
import 'package:stratum_icons_tool/names.dart';
import 'package:stratum_icons_tool/source_rules.dart';

const _codepointsPath = 'tools/icons/codepoints.json';
const _classPath = 'lib/src/themes/icons/stratum_icons.g.dart';
const _anchorsPath = 'lib/src/themes/icons/icon_font_anchors.g.dart';
const _catalogPath = 'widgetbook/lib/display/icons_catalog.g.dart';
const _shapeTest = 'test/src/themes/icons/stratum_icons_test.dart';

String _fontPath(Weight weight) =>
    'assets/fonts/icons/${fontFamily(weight)}.otf';

/// The output paths, relative to the package root.
final _outputs = [
  for (final weight in Weight.values) _fontPath(weight),
  _classPath,
  _anchorsPath,
  _catalogPath,
  _codepointsPath,
];

Future<void> main(List<String> args) async {
  final check = args.contains('--check');
  final unknown = args.where((a) => a != '--check');
  if (unknown.isNotEmpty) {
    stderr.writeln('Unknown argument: ${unknown.first}');
    exitCode = 64;
    return;
  }
  final toolRoot = File.fromUri(Platform.script).parent.parent;
  final packageRoot = toolRoot.parent.parent;
  exitCode = check
      ? await _check(toolRoot, packageRoot)
      : _write(toolRoot, packageRoot, packageRoot);
}

/// Writes every output under [out]; returns the exit code.
int _write(Directory toolRoot, Directory packageRoot, Directory out) {
  final svgDir = Directory('${toolRoot.path}/svg');
  final files = [
    for (final file in svgDir.listSync().whereType<File>())
      if (!file.uri.pathSegments.last.startsWith('.'))
        file.uri.pathSegments.last,
  ]..sort();
  String readSvg(String name) =>
      File('${svgDir.path}/$name').readAsStringSync();

  final shipped = readCodepoints(File('${packageRoot.path}/$_codepointsPath'));
  final mirror = readMirror(File('${toolRoot.path}/mirror.txt'));
  final problems = <Object>[
    ...checkSources(files, readSvg),
    ...checkCodepoints(shipped),
    for (final name in unknownMirrorNames(mirror, _setNames(files)))
      'mirror.txt: $name matches no glyph set',
  ];
  if (problems.isNotEmpty) {
    problems.forEach(stderr.writeln);
    return 1;
  }

  // A glyph key is the file name without `.svg`: `<kebab-name>-<weight>`.
  final svgs = {
    for (final file in files)
      file.substring(0, file.length - '.svg'.length): readSvg(file),
  };
  final sets = _setNames(files);

  final keywords = _readKeywords(File('${toolRoot.path}/keywords.json'));
  final disagree = sets.toSet().difference(keywords.keys.toSet()).toList()
    ..addAll(keywords.keys.toSet().difference(sets.toSet()));
  if (disagree.isNotEmpty) {
    stderr.writeln(
      'keywords.json and svg/ disagree on: ${disagree.take(10).join(', ')}. '
      'Run bin/keywords.dart again.',
    );
    return 1;
  }

  final classFile = File('${packageRoot.path}/$_classPath');
  final removed = removedNames(
    shippedSets: shipped.keys,
    sets: sets,
    committedClass: classFile.existsSync() ? classFile.readAsStringSync() : '',
  );
  if (removed.isNotEmpty) {
    stdout
      ..writeln('Removed StratumIcons names:')
      ..writeln(removed.join('\n'));
  }

  final codepoints = assignCodepoints(shipped: shipped, sets: sets);

  for (final weight in Weight.values) {
    _writeBytes(
      out,
      _fontPath(weight),
      buildFont(
        weight: weight,
        svgs: svgs,
        codepoints: codepoints,
        timestamp: fontTimestamp,
      ),
    );
  }
  _writeBytes(
    out,
    _classPath,
    utf8.encode(
      emitStratumIcons(
        sets: sets,
        keywords: keywords,
        codepoints: codepoints,
        mirror: mirror,
      ),
    ),
  );
  _writeBytes(
    out,
    _anchorsPath,
    utf8.encode(emitAnchors(codepoints: codepoints)),
  );
  _writeBytes(
    out,
    _catalogPath,
    utf8.encode(
      emitCatalog(sets: sets, keywords: keywords, codepoints: codepoints),
    ),
  );
  final codepointsFile = File('${out.path}/$_codepointsPath')
    ..parent.createSync(recursive: true);
  writeCodepoints(codepointsFile, codepoints);
  return 0;
}

/// The sorted glyph set names of [files]; a file without a `-` has no set.
List<String> _setNames(List<String> files) {
  return {
    for (final file in files)
      if (file.lastIndexOf('-') > 0) file.substring(0, file.lastIndexOf('-')),
  }.toList()..sort();
}

/// Compares fresh outputs with the committed ones; with no difference, runs
/// the all-glyph shape check. Returns the exit code.
Future<int> _check(Directory toolRoot, Directory packageRoot) async {
  final temp = Directory.systemTemp.createTempSync('stratum_icons_check_');
  try {
    final code = _write(toolRoot, packageRoot, temp);
    if (code != 0) return code;
    final changed = [
      for (final path in _outputs)
        if (!_sameBytes(
          File('${temp.path}/$path'),
          File('${packageRoot.path}/$path'),
        ))
          path,
    ];
    if (changed.isNotEmpty) {
      stderr
        ..writeln('Committed outputs differ from the generated ones:')
        ..writeln(changed.map((path) => '  $path').join('\n'))
        ..writeln('Run `dart run bin/generate.dart` and commit the result.');
      return 1;
    }
  } finally {
    temp.deleteSync(recursive: true);
  }
  final shape = await Process.start(
    'flutter',
    ['test', '-P', 'all-glyphs', '--tags', 'icons-golden', _shapeTest],
    workingDirectory: packageRoot.path,
    mode: ProcessStartMode.inheritStdio,
  );
  return shape.exitCode;
}

Map<String, List<String>> _readKeywords(File file) {
  final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  return {
    for (final MapEntry(:key, :value) in json.entries)
      key: [for (final word in value! as List<Object?>) word! as String],
  };
}

void _writeBytes(Directory out, String path, List<int> bytes) {
  File('${out.path}/$path')
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(bytes);
}

bool _sameBytes(File a, File b) {
  if (!a.existsSync() || !b.existsSync()) return false;
  final left = a.readAsBytesSync();
  final right = b.readAsBytesSync();
  if (left.length != right.length) return false;
  for (var i = 0; i < left.length; i++) {
    if (left[i] != right[i]) return false;
  }
  return true;
}
