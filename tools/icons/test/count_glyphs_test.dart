import 'dart:io';
import 'dart:typed_data';

import 'package:stratum_icons_tool/count_glyphs.dart';
import 'package:stratum_icons_tool/sfnt.dart' show SfntFont;
import 'package:test/test.dart';

import 'font_reader.dart';

const _fontPath = '../../assets/fonts/icons/StratumIconsRegular.otf';

/// The `font-subset` tool of the Flutter cache the running Dart belongs to, or
/// null when the cache holds none.
File? _fontSubset() {
  // The Dart binary sits at <cache>/dart-sdk/bin/dart in a Flutter checkout.
  final cache = File(Platform.resolvedExecutable).parent.parent.parent;
  final engine = Directory('${cache.path}/artifacts/engine');
  if (!engine.existsSync()) return null;
  for (final dir in engine.listSync().whereType<Directory>()) {
    final tool = File('${dir.path}/font-subset');
    if (tool.existsSync()) return tool;
  }
  return null;
}

void main() {
  final full = File(_fontPath).readAsBytesSync();

  test('counts the glyphs of a full font as its maxp states', () {
    expect(countGlyphs(full), FontReader(full).glyphCount);
    expect(countGlyphs(full), greaterThan(1000));
  });

  test('throws on bytes that are not a font', () {
    expect(() => countGlyphs(Uint8List(4)), throwsFormatException);
  });

  test('throws a clear error on a font with no maxp table', () {
    final noMaxp = SfntFont(0x4F54544F, {'head': Uint8List(54)}).toBytes();
    expect(
      () => countGlyphs(noMaxp),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('maxp'),
        ),
      ),
    );
  });

  test('counts the kept glyphs plus .notdef of a subset font', () async {
    final tool = _fontSubset();
    if (tool == null) {
      markTestSkipped('No font-subset in the Flutter cache.');
      return;
    }
    final dir = Directory.systemTemp.createTempSync('count_glyphs_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final input = File('${dir.path}/in.otf')..writeAsBytesSync(full);
    final output = File('${dir.path}/out.otf');
    final process = await Process.start(tool.path, [output.path, input.path]);
    // Three codepoints of the Regular font, in decimal, as the tree shaker
    // feeds them on stdin: U+E002, U+E005, and U+E00E.
    process.stdin.write('57346 57349 57358');
    await process.stdin.close();
    final code = await process.exitCode;
    expect(code, 0);
    expect(countGlyphs(output.readAsBytesSync()), 4);
  });
}
