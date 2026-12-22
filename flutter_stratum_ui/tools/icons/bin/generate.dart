/// Generates the seven icon fonts, the Phosphor holder classes, and the catalog
/// list from the glyph files of `tools/icons/svg/`, plus the artwork sets: flags,
/// bank logos, social and wallet marks, and store badges (`shipped.json`, one
/// `.g.dart` file per set, and the artwork catalog).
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

import 'package:stratum_icons_tool/artwork_emit.dart';
import 'package:stratum_icons_tool/artwork_folders.dart';
import 'package:stratum_icons_tool/artwork_names.dart';
import 'package:stratum_icons_tool/artwork_rules.dart';
import 'package:stratum_icons_tool/artwork_shipped.dart';
import 'package:stratum_icons_tool/check_root.dart';
import 'package:stratum_icons_tool/codepoints.dart';
import 'package:stratum_icons_tool/duotone.dart';
import 'package:stratum_icons_tool/emit.dart';
import 'package:stratum_icons_tool/font_metadata.dart';
import 'package:stratum_icons_tool/mirror.dart';
import 'package:stratum_icons_tool/names.dart';
import 'package:stratum_icons_tool/source_rules.dart';

const _codepointsPath = 'tools/icons/codepoints.json';
const _classPath = 'lib/src/themes/icons/phosphor_icons.g.dart';
const _anchorsPath = 'lib/src/themes/icons/icon_font_anchors.g.dart';
const _catalogPath = '../apps/widgetbook/lib/display/icons_catalog.g.dart';
const _shippedArtworkPath = 'tools/icons/artwork/shipped.json';
const _artworkDir = 'lib/src/components/display/icon_logo/generated';
const _brandArtworkDir = 'lib/src/components/common/brand_artwork/generated';
const _storeBadgeDir = 'lib/src/components/control/brand_button/generated';
const _artworkCatalogPath =
    '../apps/widgetbook/lib/display/artwork_catalog.g.dart';
const _shapeTest = 'test/src/themes/icons/phosphor_icons_test.dart';

/// The seven font families: one per weight, then the duotone back.
final _families = [
  for (final weight in Weight.values) fontFamily(weight),
  duotoneBackFamily,
];

String _fontPath(String family) => 'assets/fonts/icons/$family.otf';

/// The output paths, relative to the package root.
final _outputs = [
  for (final family in _families) _fontPath(family),
  _classPath,
  _anchorsPath,
  _catalogPath,
  _codepointsPath,
  _shippedArtworkPath,
  for (final set in ArtworkSet.values) _artworkPath(set),
  _artworkCatalogPath,
];

String _artworkPath(ArtworkSet set) => switch (set) {
  ArtworkSet.circle => '$_artworkDir/stratum_circle_flags.g.dart',
  ArtworkSet.rectangle => '$_artworkDir/stratum_rectangle_flags.g.dart',
  ArtworkSet.bank => '$_artworkDir/stratum_bank_logos.g.dart',
  ArtworkSet.social => '$_brandArtworkDir/stratum_social_marks.g.dart',
  ArtworkSet.wallet => '$_brandArtworkDir/stratum_wallet_marks.g.dart',
  ArtworkSet.store => '$_storeBadgeDir/stratum_store_badges.g.dart',
  ArtworkSet.logo => '$_brandArtworkDir/stratum_logo_marks.g.dart',
};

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
  final frontOnly = readMirror(File('${toolRoot.path}/front_only.txt'));
  final artworkDir = '${toolRoot.path}/artwork';
  final (files: artworkFiles, problems: folderProblems) = readArtworkFiles(
    artworkDir,
  );
  final codesFile = File('$artworkDir/codes.json');
  final names = ArtworkNames.read(File('$artworkDir/names.json'));
  final problems = <Object>[
    ...checkSources(files, readSvg, frontOnly: frontOnly),
    ...checkCodepoints(shipped),
    for (final name in unknownMirrorNames(mirror, _setNames(files)))
      'mirror.txt: $name matches no glyph set',
    for (final name in unknownMirrorNames(frontOnly, _setNames(files)))
      'front_only.txt: $name matches no glyph set',
    ...folderProblems,
    ...checkArtworkSources(
      files: artworkFiles,
      readSvg: (set, file) =>
          File('$artworkDir/${set.name}/$file').readAsStringSync(),
      codes: ArtworkCodes.read(codesFile),
      names: names,
    ),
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

  final removed = removedNames(
    shippedSets: shipped.keys,
    sets: sets,
    committedClasses: [
      if (File('${packageRoot.path}/$_classPath').existsSync())
        File('${packageRoot.path}/$_classPath').readAsStringSync(),
    ],
  );
  final shippedArtworkFile = File('${packageRoot.path}/$_shippedArtworkPath');
  final builtArtwork = {
    for (final MapEntry(:key, :value) in artworkFiles.entries)
      key: {for (final file in value) _stem(file)},
  };
  final removedArtwork = removedArtworkNames(
    shipped: readShippedArtwork(shippedArtworkFile),
    built: builtArtwork,
  );
  if (removed.isNotEmpty || removedArtwork.isNotEmpty) {
    stdout
      ..writeln('Removed names:')
      ..writeln([...removed, ...removedArtwork].join('\n'));
  }

  final codepoints = assignCodepoints(shipped: shipped, sets: sets);

  for (final MapEntry(key: family, value: glyphs) in _glyphsOfFamily(
    sets,
    svgs,
  ).entries) {
    _writeBytes(
      out,
      _fontPath(family),
      buildFont(
        family: family,
        svgs: glyphs,
        codepoints: codepoints,
        timestamp: fontTimestamp,
      ),
    );
  }
  _writeBytes(
    out,
    _classPath,
    utf8.encode(
      emitPhosphorIcons(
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

  final codes =
      jsonDecode(codesFile.readAsStringSync()) as Map<String, Object?>;
  final artwork = {
    for (final set in ArtworkSet.values)
      set: [
        for (final file in artworkFiles[set]!)
          ArtworkEntry(
            name: _stem(file),
            code: _codeOf(codes, set, _stem(file)),
            thaiName: names.of(_stem(file))!.th,
            englishName: names.of(_stem(file))!.en,
            svg: File('$artworkDir/${set.name}/$file').readAsStringSync(),
          ),
      ],
  };
  for (final MapEntry(key: set, value: entries) in artwork.entries) {
    _writeBytes(
      out,
      _artworkPath(set),
      utf8.encode(emitArtworkSet(set: set, entries: entries)),
    );
  }
  _writeBytes(
    out,
    _artworkCatalogPath,
    utf8.encode(
      emitArtworkCatalog(
        circle: artwork[ArtworkSet.circle]!,
        rectangle: artwork[ArtworkSet.rectangle]!,
        bank: artwork[ArtworkSet.bank]!,
      ),
    ),
  );
  final shippedArtworkOut = File('${out.path}/$_shippedArtworkPath')
    ..parent.createSync(recursive: true);
  writeShippedArtwork(shippedArtworkOut, builtArtwork);
  return 0;
}

/// The SVG of each set by font family. The duotone files split into the front
/// family and the back family; a set with no back layer gets an empty back.
Map<String, Map<String, String>> _glyphsOfFamily(
  List<String> sets,
  Map<String, String> svgs,
) {
  final split = {
    for (final set in sets) set: splitDuotone(svgs['$set-duotone']!),
  };
  return {
    for (final weight in Weight.values)
      fontFamily(weight): {
        for (final set in sets)
          set: weight == Weight.duotone
              ? split[set]!.front
              : svgs['$set-${weight.name}']!,
      },
    duotoneBackFamily: {for (final set in sets) set: split[set]!.back},
  };
}

String _stem(String file) => file.substring(0, file.length - '.svg'.length);

/// The code of [name] in [set] from `codes.json`, or null for a code-less name.
String? _codeOf(Map<String, Object?> codes, ArtworkSet set, String name) {
  final key = switch (set) {
    ArtworkSet.circle || ArtworkSet.rectangle => 'flags',
    ArtworkSet.bank => 'banks',
    ArtworkSet.social ||
    ArtworkSet.wallet ||
    ArtworkSet.store ||
    ArtworkSet.logo => null,
  };
  if (key == null) return null;
  return (codes[key] as Map<String, Object?>? ?? {})[name] as String?;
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
    final out = checkRoot(temp);
    final code = _write(toolRoot, packageRoot, out);
    if (code != 0) return code;
    final changed = [
      for (final path in _outputs)
        if (!_sameBytes(
          File('${out.path}/$path'),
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
