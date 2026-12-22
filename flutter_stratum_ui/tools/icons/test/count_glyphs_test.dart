import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:stratum_icons_tool/count_glyphs.dart';
import 'package:stratum_icons_tool/sfnt.dart' show SfntFont;
import 'package:test/test.dart';

import 'font_reader.dart';

const _fontFolder = '../../assets/fonts/icons';
const _fontPath = '$_fontFolder/PhosphorRegular.otf';
const _codepointsPath = 'codepoints.json';

/// The `font-subset` tool of the Flutter cache the running Dart belongs to.
///
/// Fails the test, naming the path searched, when the cache holds none.
File _fontSubset() {
  // The Dart binary sits at <cache>/dart-sdk/bin/dart in a Flutter checkout.
  final cache = File(Platform.resolvedExecutable).parent.parent.parent;
  final engine = Directory('${cache.path}/artifacts/engine');
  if (engine.existsSync()) {
    for (final dir in engine.listSync().whereType<Directory>()) {
      final tool = File('${dir.path}/font-subset');
      if (tool.existsSync()) return tool;
    }
  }
  fail('No font-subset tool under ${engine.path}/<platform>/font-subset.');
}

/// Runs the tree shaker's subset step on the built font [family], keeping
/// [codepoints] as the build feeds them on stdin, and returns the subset bytes.
Future<Uint8List> _subset(
  File tool,
  String family,
  List<int> codepoints,
) async {
  final dir = Directory.systemTemp.createTempSync('count_glyphs_');
  addTearDown(() => dir.deleteSync(recursive: true));
  final input = File('$_fontFolder/$family.otf').absolute;
  final output = File('${dir.path}/out.otf');
  final process = await Process.start(tool.path, [output.path, input.path]);
  process.stdin.write(codepoints.join(' '));
  await process.stdin.close();
  final code = await process.exitCode;
  expect(code, 0);
  return output.readAsBytesSync();
}

void main() {
  final full = File(_fontPath).readAsBytesSync();
  final codepoints = (jsonDecode(
    File(_codepointsPath).readAsStringSync(),
  ) as Map<String, dynamic>).map((name, value) => MapEntry(name, value as int));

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

  group('a release subset of a built font', () {
    const fonts = [
      'PhosphorThin',
      'PhosphorLight',
      'PhosphorRegular',
      'PhosphorBold',
      'PhosphorFill',
      'PhosphorDuotone',
      'PhosphorDuotoneBack',
    ];
    const space = 0x20;
    // Glyphs of one set, a duotone pair, and the front-only duotone glyph.
    final named = [
      'bell',
      'star',
      'wifi-none',
    ].map((name) => codepoints[name]!).toList();

    for (final font in fonts) {
      test('$font holds the named glyphs, .notdef, and space', () async {
        final subset = await _subset(_fontSubset(), font, [...named, space]);
        expect(countGlyphs(subset), named.length + 2);
      });
    }

    test('keeps one named glyph, .notdef, and space', () async {
      final one = await _subset(_fontSubset(), 'PhosphorRegular', [
        named.first,
        space,
      ]);
      expect(countGlyphs(one), 3);
    });

    for (final font in ['PhosphorDuotone', 'PhosphorDuotoneBack']) {
      test('$font holds a front-only duotone glyph alone, with .notdef and '
          'space', () async {
        final one = await _subset(_fontSubset(), font, [
          codepoints['wifi-none']!,
          space,
        ]);
        expect(countGlyphs(one), 3);
      });
    }
  });
}
