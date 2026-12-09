/// The emitters of the icon generator: the three icon fonts, the `StratumIcons`
/// class, and the catalog list.
library;

import 'dart:typed_data';

import 'package:icon_font_generator/icon_font_generator.dart';

import 'codepoints.dart';
import 'font_metadata.dart';
import 'names.dart';
import 'source_rules.dart';

const _package = 'flutter_stratum_ui';

/// The header every generated file opens with.
const generatedHeader = '''
// GENERATED CODE - DO NOT MODIFY BY HAND.
// Run `dart run bin/generate.dart` in tools/icons to regenerate.

// dart format off
// coverage:ignore-file
// ignore_for_file: type=lint
''';

// An SVG with no outline: the glyph that fills a codepoint no glyph holds.
const _fillerSvg =
    '<svg width="24" height="24" xmlns="http://www.w3.org/2000/svg"/>';

/// Builds the OpenType font of [weight] as bytes.
///
/// [svgs] holds the SVG text of each glyph key (`<kebab-name>-<weight>`).
/// [codepoints] gives each set its codepoint, shared by its weights. The
/// library places a glyph at `0xE000` plus its list index, so a codepoint no
/// glyph of [weight] holds gets an empty filler glyph, and the index equals
/// the codepoint. An empty anchor glyph sits one above the highest codepoint of
/// [codepoints], in every weight.
///
/// The encoder stamps the clock and its own name into the font; [timestamp]
/// replaces the clock, and the Stratum UI names replace the encoder's.
Uint8List buildFont({
  required Weight weight,
  required Map<String, String> svgs,
  required Map<String, int> codepoints,
  required DateTime timestamp,
}) {
  final keyOfCodepoint = {
    for (final MapEntry(key: set, :value) in codepoints.entries)
      if (svgs.containsKey('$set-${weight.name}')) value: '$set-${weight.name}',
  };
  if (keyOfCodepoint.isEmpty) {
    throw ArgumentError('No glyph of the ${weight.name} weight.');
  }
  // The anchor keeps the weight in a release build, which copies a font whole
  // when the app names none of its glyphs.
  final anchor = anchorCodepoint(codepoints);
  keyOfCodepoint[anchor] = 'anchor';
  final svgMap = {
    for (var code = firstCodepoint; code <= anchor; code++)
      keyOfCodepoint[code] ?? 'filler-${code.toRadixString(16)}':
          svgs[keyOfCodepoint[code]] ?? _fillerSvg,
  };

  // normalize: false keeps each glyph at the scale of its SVG.
  final font = svgToOtf(
    svgMap: svgMap,
    normalize: false,
    fontName: fontFamily(weight),
  ).font;
  return stampFontMetadata(
    OTFWriter().write(font).buffer.asUint8List(),
    timestamp: timestamp,
  );
}

/// Returns the source of the `StratumIcons` class.
///
/// [sets] are the kebab set names in output order; [keywords] gives each set
/// its Figma keywords; [codepoints] gives each set its codepoint.
/// A set in [mirror] gets `matchTextDirection: true` on its three constants,
/// so Flutter's `Icon` flips it under right-to-left text.
String emitStratumIcons({
  required List<String> sets,
  required Map<String, List<String>> keywords,
  required Map<String, int> codepoints,
  required Set<String> mirror,
}) {
  final out = StringBuffer(generatedHeader)
    ..writeln()
    ..writeln("import 'package:flutter/widgets.dart';")
    ..writeln()
    ..writeln(
      '/// The Figma glyphs of the icon set, one constant per set and weight.',
    )
    ..writeln('@staticIconProvider')
    ..writeln('abstract final class StratumIcons {');
  for (final set in sets) {
    final words = _keywordText(keywords[set]);
    final flip = mirror.contains(set) ? ', matchTextDirection: true' : '';
    for (final weight in Weight.values) {
      final code = _hex(_codepoint(codepoints, set));
      out
        ..writeln('  /// $set (${weight.name})$words')
        ..writeln(
          '  static const IconData ${dartName(set, weight)} = '
          "IconData($code, fontFamily: '${fontFamily(weight)}', "
          "fontPackage: '$_package'$flip);",
        );
    }
  }
  out.writeln('}');
  return out.toString();
}

/// Returns the source of the anchor list: one empty glyph per weight, at the
/// anchor codepoint of [codepoints] on that weight's family.
String emitAnchors({required Map<String, int> codepoints}) {
  final code = _hex(anchorCodepoint(codepoints));
  final out = StringBuffer(generatedHeader)
    ..writeln()
    ..writeln("import 'package:flutter/widgets.dart';")
    ..writeln()
    ..writeln(
      '// WORKAROUND: Flutter copies a declared icon font whole when a release '
      'build records no glyph of it (flutter/flutter#191733); remove the '
      'anchors when that issue is fixed in the Flutter floor the package '
      'names.',
    )
    ..writeln(
      '/// One empty glyph per weight, so a release build subsets each font.',
    )
    ..writeln('const stratumIconFontAnchors = <IconData>[');
  for (final weight in Weight.values) {
    out.writeln(
      "  IconData($code, fontFamily: '${fontFamily(weight)}', "
      "fontPackage: '$_package'),",
    );
  }
  out.writeln('];');
  return out.toString();
}

/// Returns the source of the catalog list of the Widgetbook icons page.
///
/// [sets] are the kebab set names in output order; [keywords] gives each set
/// its Figma keywords; [codepoints] gives each set its codepoint.
String emitCatalog({
  required List<String> sets,
  required Map<String, List<String>> keywords,
  required Map<String, int> codepoints,
}) {
  final out = StringBuffer(generatedHeader)
    ..writeln()
    ..writeln(
      "import 'package:$_package/src/themes/icons/stratum_icons.g.dart';",
    )
    ..writeln()
    ..writeln("import 'icons_catalog_entry.dart';")
    ..writeln()
    ..writeln('/// Every glyph set of the icon set, in name order.')
    ..writeln('const iconsCatalog = <IconsCatalogEntry>[');
  for (final set in sets) {
    // Fail on a set with a missing codepoint, as the class emitter does.
    _codepoint(codepoints, set);
    final words = [for (final w in keywords[set] ?? <String>[]) _quote(w)];
    out.writeln(
      "  IconsCatalogEntry(kebabName: '$set', dartName: "
      "'${dartName(set, Weight.regular)}', keywords: [${words.join(', ')}], "
      'regular: StratumIcons.${dartName(set, Weight.regular)}, '
      'light: StratumIcons.${dartName(set, Weight.light)}, '
      'fill: StratumIcons.${dartName(set, Weight.fill)}),',
    );
  }
  out.writeln('];');
  return out.toString();
}

int _codepoint(Map<String, int> codepoints, String set) {
  final code = codepoints[set];
  if (code == null) throw StateError('No codepoint for $set.');
  return code;
}

String _hex(int code) => '0x${code.toRadixString(16).toUpperCase()}';

/// The `: kw, kw` tail of a doc line, empty for a set with no keywords.
String _keywordText(List<String>? words) {
  if (words == null || words.isEmpty) return '';
  final line = words.join(', ').replaceAll(RegExp(r'\s+'), ' ');
  return ': $line';
}

/// [text] as a single-quoted Dart string literal.
String _quote(String text) {
  final escaped = text
      .replaceAll(r'\', r'\\')
      .replaceAll("'", r"\'")
      .replaceAll(r'$', r'\$')
      .replaceAll(RegExp(r'\s+'), ' ');
  return "'$escaped'";
}
