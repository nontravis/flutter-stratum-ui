/// Prints how many distinct artworks of each set a compiled web build holds,
/// as `<set> <found>/<total>`.
///
/// Usage: `dart run bin/count_artwork.dart <main.dart.js>`, from `tools/icons`.
library;

import 'dart:io';

import 'package:stratum_icons_tool/count_artwork.dart';

const _generatedDir = 'lib/src/components/display/icon_logo/generated';

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Usage: dart run bin/count_artwork.dart <main.dart.js>');
    exitCode = 64;
    return;
  }
  final compiled = File(args.single);
  if (!compiled.existsSync()) {
    stderr.writeln('No compiled file at ${args.single}');
    exitCode = 66;
    return;
  }
  final toolRoot = File.fromUri(Platform.script).parent.parent;
  final packageRoot = toolRoot.parent.parent;
  final markers = readDataMarkers(
    Directory('${packageRoot.path}/$_generatedDir'),
  );
  final counts = countArtwork(
    compiledJs: compiled.readAsStringSync(),
    dataMarkers: markers,
  );
  for (final MapEntry(:key, :value) in counts.entries) {
    stdout.writeln('${key.name} $value/${markers[key]!.length}');
  }
}
