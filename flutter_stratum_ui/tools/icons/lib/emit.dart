/// The emitters of the icon generator: the seven icon fonts, the Phosphor
/// holder classes, the anchor list, and the catalog list.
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

/// Builds the OpenType font of [family] as bytes.
///
/// [svgs] holds the SVG text of each glyph set, by kebab set name.
/// [codepoints] gives each set its codepoint, shared by every family. The
/// library places a glyph at `0xE000` plus its list index, so a codepoint no
/// glyph of [family] holds, such as a set [svgs] lacks, gets an empty filler
/// glyph, and the index equals the codepoint. An empty anchor glyph sits one
/// above the highest codepoint of [codepoints], in every family.
///
/// The encoder stamps the clock and its own name into the font; [timestamp]
/// replaces the clock, and the Stratum UI names replace the encoder's.
Uint8List buildFont({
  required String family,
  required Map<String, String> svgs,
  required Map<String, int> codepoints,
  required DateTime timestamp,
}) {
  final setOfCodepoint = {
    for (final MapEntry(key: set, :value) in codepoints.entries)
      if (svgs.containsKey(set)) value: set,
  };
  if (setOfCodepoint.isEmpty) {
    throw ArgumentError('No glyph of the $family family.');
  }
  // The anchor keeps the family in a release build, which copies a font whole
  // when the app names none of its glyphs.
  final anchor = anchorCodepoint(codepoints);
  final svgMap = {
    for (var code = firstCodepoint; code < anchor; code++)
      // A `set-` prefix keeps a set named `anchor` apart from the anchor.
      if (setOfCodepoint[code] case final set?)
        'set-$set': svgs[set]!
      else
        'filler-${code.toRadixString(16)}': _fillerSvg,
    'anchor': _fillerSvg,
  };

  // normalize: false keeps each glyph at the scale of its SVG.
  final font = svgToOtf(
    svgMap: svgMap,
    normalize: false,
    fontName: family,
  ).font;
  return stampFontMetadata(
    OTFWriter().write(font).buffer.asUint8List(),
    timestamp: timestamp,
  );
}

/// Returns the source of the Phosphor holder classes: one class per weight,
/// each with one constant per set, and the duotone type.
///
/// [sets] are the kebab set names in output order; [keywords] gives each set
/// its Figma keywords; [codepoints] gives each set its codepoint.
/// A set in [mirror] gets `matchTextDirection: true` on its constants, both
/// layers of its duotone constant included, so Flutter's `Icon` flips it under
/// right-to-left text.
String emitPhosphorIcons({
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
      '/// A duotone glyph: its back layer, drawn under its front layer.',
    )
    ..writeln('///')
    ..writeln(
      '/// Both layers sit at one codepoint. An `Icon` takes neither alone, so no '
      'duotone glyph draws one layer by mistake.',
    )
    ..writeln('final class $duotoneTypeName {')
    ..writeln('  /// Creates a glyph of [back] under [front].')
    ..writeln(
      '  const $duotoneTypeName({required this.back, required this.front});',
    )
    ..writeln()
    ..writeln('  /// The back layer, drawn faint under the front layer.')
    ..writeln('  final IconData back;')
    ..writeln()
    ..writeln('  /// The front layer.')
    ..writeln('  final IconData front;')
    ..writeln('}');
  for (final weight in Weight.values) {
    out
      ..writeln()
      ..writeln(
        '/// The Figma glyphs of the ${weight.name} weight, one constant per set.',
      )
      ..writeln('@staticIconProvider')
      ..writeln('abstract final class ${holderName(weight)} {');
    for (final set in sets) {
      final flip = mirror.contains(set) ? ', matchTextDirection: true' : '';
      final code = _hex(_codepoint(codepoints, set));
      String glyph(String family) =>
          "IconData($code, fontFamily: '$family', "
          "fontPackage: '$_package'$flip)";
      out.writeln('  /// $set (${weight.name})${_keywordText(keywords[set])}');
      if (weight == Weight.duotone) {
        out.writeln(
          '  static const $duotoneTypeName ${dartName(set)} = '
          "$duotoneTypeName(back: ${glyph(duotoneBackFamily)}, "
          'front: ${glyph(fontFamily(weight))});',
        );
      } else {
        out.writeln(
          '  static const IconData ${dartName(set)} = '
          '${glyph(fontFamily(weight))};',
        );
      }
    }
    out.writeln('}');
  }
  return out.toString();
}

/// Returns the source of the anchor list: one empty glyph per font family, the
/// duotone back included, at the anchor codepoint of [codepoints].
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
      '/// One empty glyph per font, so a release build subsets each font.',
    )
    ..writeln('const stratumIconFontAnchors = <IconData>[');
  for (final family in [
    for (final weight in Weight.values) fontFamily(weight),
    duotoneBackFamily,
  ]) {
    out.writeln(
      "  IconData($code, fontFamily: '$family', "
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
      "import 'package:$_package/src/themes/icons/phosphor_icons.g.dart';",
    )
    ..writeln()
    ..writeln("import 'icons_catalog_entry.dart';")
    ..writeln()
    ..writeln('/// Every glyph set of the icon set, in name order.')
    ..writeln('const iconsCatalog = <IconsCatalogEntry>[');
  for (final set in sets) {
    // Fail on a set with a missing codepoint, as the class emitter does.
    _codepoint(codepoints, set);
    final name = dartName(set);
    final words = [for (final w in keywords[set] ?? <String>[]) _quote(w)];
    final glyphs = [
      for (final weight in Weight.values)
        '${weight.name}: ${holderName(weight)}.$name',
    ];
    out.writeln(
      "  IconsCatalogEntry(kebabName: '$set', dartName: '$name', "
      'keywords: [${words.join(', ')}], ${glyphs.join(', ')}),',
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
