import 'package:flutter_stratum_ui/src/components/common/model/icon_logo/stratum_artwork.dart';

/// One tile of an artwork page: a flag in both shapes, or a bank logo.
sealed class ArtworkCatalogEntry {
  const ArtworkCatalogEntry({required this.dartName, required this.code});

  /// The member name of the constant, in `StratumCircleFlags`,
  /// `StratumRectangleFlags`, or `StratumBankLogos`.
  final String dartName;

  /// The country or bank code, or null when the artwork has none.
  final String? code;

  /// The artwork that carries the names of this entry.
  StratumArtwork get names;
}

/// One flag, held in both shapes.
final class FlagCatalogEntry extends ArtworkCatalogEntry {
  /// Creates the entry of one flag from its [circle] and [rectangle] shapes.
  const FlagCatalogEntry({
    required super.dartName,
    required super.code,
    required this.circle,
    required this.rectangle,
  });

  /// The circle flag.
  final StratumArtwork circle;

  /// The rectangle flag.
  final StratumArtwork rectangle;

  @override
  StratumArtwork get names => circle;
}

/// One bank logo tile.
final class BankLogoCatalogEntry extends ArtworkCatalogEntry {
  /// Creates the entry of one bank tile from its [logo].
  const BankLogoCatalogEntry({
    required super.dartName,
    required super.code,
    required this.logo,
  });

  /// The bank logo.
  final StratumArtwork logo;

  @override
  StratumArtwork get names => logo;
}
