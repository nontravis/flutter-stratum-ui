import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_text.dart';

import 'artwork_catalog.g.dart';
import 'artwork_catalog_entry.dart';
import 'artwork_tile_grid.dart';

/// The shape a flag tile draws in.
enum FlagShape {
  /// The circle flags, `StratumCircleFlags`.
  circle,

  /// The rectangle flags, `StratumRectangleFlags`.
  rectangle,
}

/// Lists every flag of the Figma file, each placed with `StratumArtworkImage`
/// and named on its tile, above a field that keeps only the tiles whose Thai
/// name, English name, or code holds the typed text.
///
/// Draws each flag in [shape]. A null [size] leaves the artwork's default size
/// in charge.
class FlagsPage extends StatelessWidget {
  /// Creates the country flags page.
  const FlagsPage({super.key, this.shape = FlagShape.circle, this.size});

  /// The shape every flag tile draws.
  final FlagShape shape;

  /// The size in px of every tile's artwork, or null for the default size.
  final double? size;

  @override
  Widget build(BuildContext context) => ArtworkTileGrid<FlagCatalogEntry>(
    entries: flagCatalog,
    filterLabel: CatalogText.filterFlags,
    tileKeyPrefix: 'flags.tile',
    size: size,
    artworkOf: (entry) => switch (shape) {
      FlagShape.circle => entry.circle,
      FlagShape.rectangle => entry.rectangle,
    },
    constantOf: (entry) => switch (shape) {
      FlagShape.circle => 'StratumCircleFlags.${entry.dartName}',
      FlagShape.rectangle => 'StratumRectangleFlags.${entry.dartName}',
    },
  );
}
