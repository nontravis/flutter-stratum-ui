/// The emitter of the flag and bank logo sets: one Dart class per set, one
/// constant per artwork file, holding the compiled vector data.
library;

import 'dart:convert';

import 'package:vector_graphics_compiler/vector_graphics_compiler.dart';

import 'artwork_mask.dart';
import 'artwork_rules.dart';
import 'emit.dart';
import 'names.dart';
import 'source_rules.dart';

/// One artwork file ready to emit.
final class ArtworkEntry {
  /// Creates an entry; [code] is null for a file with no code.
  const ArtworkEntry({
    required this.name,
    required this.thaiName,
    required this.englishName,
    required this.svg,
    this.code,
  });

  /// The kebab file name without `.svg`.
  final String name;

  /// The country or bank code, or null.
  final String? code;

  /// The Thai display name.
  final String thaiName;

  /// The English display name.
  final String englishName;

  /// The text of the SVG file.
  final String svg;
}

/// The class name of [set], such as `StratumCircleFlags`.
String artworkClassName(ArtworkSet set) => switch (set) {
  ArtworkSet.circle => 'StratumCircleFlags',
  ArtworkSet.rectangle => 'StratumRectangleFlags',
  ArtworkSet.bank => 'StratumBankLogos',
  ArtworkSet.social => 'StratumSocialMarks',
  ArtworkSet.wallet => 'StratumWalletMarks',
  ArtworkSet.store => 'StratumStoreBadges',
};

const _setDoc = {
  ArtworkSet.circle: 'The Figma circle flags, one constant per flag.',
  ArtworkSet.rectangle: 'The Figma rectangle flags, one constant per flag.',
  ArtworkSet.bank: 'The Figma Thai bank logos, one constant per bank tile.',
  ArtworkSet.social: 'The Figma social marks, one constant per mark layer.',
  ArtworkSet.wallet: 'The Figma wallet marks, one constant per mark layer.',
  ArtworkSet.store: 'The Figma store badges, one constant per badge layer.',
};

const _artworkImport =
    'package:flutter_stratum_ui/src/components/common/model/icon_logo/'
    'stratum_artwork.dart';

const _generatedImportDir =
    'package:flutter_stratum_ui/src/components/display/icon_logo/generated';

/// Returns the source of the catalog's two lists: `flagCatalog`, one entry per
/// [circle] flag paired with the [rectangle] flag of the same file name, then
/// `bankLogoCatalog`, one entry per [bank] tile.
///
/// Throws a [StateError] for a circle flag with no rectangle twin.
String emitArtworkCatalog({
  required List<ArtworkEntry> circle,
  required List<ArtworkEntry> rectangle,
  required List<ArtworkEntry> bank,
}) {
  final rectangleNames = {for (final entry in rectangle) entry.name};
  final out = StringBuffer(generatedHeader)
    ..writeln()
    ..writeln("import '$_generatedImportDir/stratum_bank_logos.g.dart';")
    ..writeln("import '$_generatedImportDir/stratum_circle_flags.g.dart';")
    ..writeln("import '$_generatedImportDir/stratum_rectangle_flags.g.dart';")
    ..writeln()
    ..writeln("import 'artwork_catalog_entry.dart';")
    ..writeln()
    ..writeln('/// Every flag tile, in file order.')
    ..writeln('const flagCatalog = <FlagCatalogEntry>[');
  for (final entry in circle) {
    if (!rectangleNames.contains(entry.name)) {
      throw StateError('No rectangle flag for ${entry.name}.');
    }
    final member = dartName(entry.name, Weight.regular);
    _writeCatalogEntry(
      out,
      'FlagCatalogEntry',
      entry,
      constants: {
        'circle': '${artworkClassName(ArtworkSet.circle)}.$member',
        'rectangle': '${artworkClassName(ArtworkSet.rectangle)}.$member',
      },
    );
  }
  out
    ..writeln('];')
    ..writeln()
    ..writeln(
      '/// Every bank logo tile, the fallback tile included, in file order.',
    )
    ..writeln('const bankLogoCatalog = <BankLogoCatalogEntry>[');
  for (final entry in bank) {
    _writeCatalogEntry(
      out,
      'BankLogoCatalogEntry',
      entry,
      constants: {
        'logo':
            '${artworkClassName(ArtworkSet.bank)}.'
            '${dartName(entry.name, Weight.regular)}',
      },
    );
  }
  out.writeln('];');
  return out.toString();
}

void _writeCatalogEntry(
  StringBuffer out,
  String className,
  ArtworkEntry entry, {
  required Map<String, String> constants,
}) {
  out
    ..writeln('  $className(')
    ..writeln("    dartName: '${dartName(entry.name, Weight.regular)}',")
    ..writeln('    code: ${entry.code == null ? 'null' : "'${entry.code}'"},');
  for (final MapEntry(:key, :value) in constants.entries) {
    out.writeln('    $key: $value,');
  }
  out.writeln('  ),');
}

/// Returns the source of the class of [set], one constant per [entries] item.
///
/// Each constant holds the `encodeSvg` bytes of its file as a base64 string
/// on a line of its own that starts with `data: `. A constant takes its Dart
/// name from the file name by the glyph rule.
String emitArtworkSet({
  required ArtworkSet set,
  required List<ArtworkEntry> entries,
}) {
  final out = StringBuffer(generatedHeader)
    ..writeln()
    ..writeln("import '$_artworkImport';")
    ..writeln()
    ..writeln('/// ${_setDoc[set]}')
    ..writeln('abstract final class ${artworkClassName(set)} {');
  for (final entry in entries) {
    // The three optimizers call PathOps, whose failure on a large path the
    // compiler ignores, so they drop shapes of the artwork.
    final bytes = encodeSvg(
      xml: maskAsAlpha(entry.svg),
      debugName: entry.name,
      enableMaskingOptimizer: false,
      enableClippingOptimizer: false,
      enableOverdrawOptimizer: false,
    );
    out
      ..writeln('  /// ${_docLine(entry)}')
      ..writeln(
        '  static const StratumArtwork ${dartName(entry.name, Weight.regular)}'
        ' = StratumArtwork(',
      )
      ..writeln("    name: '${entry.name}',");
    if (entry.code != null) out.writeln("    code: '${entry.code}',");
    out
      ..writeln("    thaiName: ${_quote(entry.thaiName)},")
      ..writeln("    englishName: ${_quote(entry.englishName)},")
      ..writeln("    data: '${base64Encode(bytes)}',")
      ..writeln('  );');
  }
  if (_hasCodes(set)) _writeLookup(out, set, entries);
  _writeList(out, set, entries);
  out.writeln('}');
  return out.toString();
}

bool _hasCodes(ArtworkSet set) =>
    set == ArtworkSet.circle ||
    set == ArtworkSet.rectangle ||
    set == ArtworkSet.bank;

/// The name of the bank set's fallback tile, which no list holds.
const _fallbackName = 'none';

/// Writes the private code map and `byCode`; a flag code matches in any
/// letter case, a bank code exactly.
void _writeLookup(
  StringBuffer out,
  ArtworkSet set,
  List<ArtworkEntry> entries,
) {
  final isFlag = set != ArtworkSet.bank;
  out
    ..writeln()
    ..writeln(
      '  static const Map<String, StratumArtwork> _byCode = '
      '<String, StratumArtwork>{',
    );
  for (final entry in entries) {
    final code = entry.code;
    if (code == null) continue;
    final key = isFlag ? _asciiUpper(code) : code;
    out.writeln("    '$key': ${dartName(entry.name, Weight.regular)},");
  }
  out
    ..writeln('  };')
    ..writeln()
    ..writeln(
      '  /// Returns the artwork of [code], or null when none has that code.',
    )
    ..writeln(
      isFlag
          ? '  /// A code matches in any ASCII letter case and is never trimmed.'
          : '  /// A code matches as the exact three-digit string.',
    )
    ..writeln('  static StratumArtwork? byCode(String code) =>')
    ..writeln(
      isFlag
          ? '      _byCode[String.fromCharCodes([\n'
                '        for (final unit in code.codeUnits)\n'
                '          if (unit >= 0x61 && unit <= 0x7a) unit - 0x20 else unit,\n'
                '      ])];'
          : '      _byCode[code];',
    );
}

/// [text] with the letters a-z upper-cased and every other character kept.
String _asciiUpper(String text) =>
    text.replaceAllMapped(RegExp('[a-z]'), (m) => m[0]!.toUpperCase());

/// Writes `all`: every constant in file order, less the bank fallback tile.
void _writeList(StringBuffer out, ArtworkSet set, List<ArtworkEntry> entries) {
  out
    ..writeln()
    ..writeln('  /// Every artwork of the set, in export file-name order.')
    ..writeln('  static const List<StratumArtwork> all = [');
  for (final entry in entries) {
    if (set == ArtworkSet.bank && entry.name == _fallbackName) continue;
    out.writeln('    ${dartName(entry.name, Weight.regular)},');
  }
  out.writeln('  ];');
}

String _docLine(ArtworkEntry entry) =>
    entry.englishName.replaceAll(RegExp(r'\s+'), ' ');

/// [text] as a single-quoted Dart string literal.
String _quote(String text) {
  final escaped = text
      .replaceAll(r'\', r'\\')
      .replaceAll("'", r"\'")
      .replaceAll(r'$', r'\$')
      .replaceAll(RegExp(r'\s+'), ' ');
  return "'$escaped'";
}
