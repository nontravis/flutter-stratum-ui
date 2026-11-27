/// Prints the glyph count of each font file given.
///
/// Usage: `dart run bin/count_glyphs.dart <font>...`, from `tools/icons`.
library;

import 'dart:io';

import 'package:stratum_icons_tool/count_glyphs.dart';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run bin/count_glyphs.dart <font>...');
    exitCode = 64;
    return;
  }
  for (final path in args) {
    final file = File(path);
    if (!file.existsSync()) {
      stderr.writeln('No font file at $path');
      exitCode = 66;
      return;
    }
    stdout.writeln('${countGlyphs(file.readAsBytesSync())}\t$path');
  }
}
