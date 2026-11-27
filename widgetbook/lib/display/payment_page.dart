import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_text.dart';

import 'artwork_catalog.g.dart';
import 'artwork_catalog_entry.dart';
import 'artwork_tile_grid.dart';

/// Lists every Thai bank logo of the Figma file, each placed with
/// `StratumArtworkImage` and named on its tile, above a field that keeps only
/// the tiles whose Thai name, English name, or code holds the typed text.
///
/// A null [size] leaves the artwork's default size in charge.
class PaymentPage extends StatelessWidget {
  /// Creates the payment page.
  const PaymentPage({super.key, this.size});

  /// The size in px of every tile's artwork, or null for the default size.
  final double? size;

  @override
  Widget build(BuildContext context) => ArtworkTileGrid<BankLogoCatalogEntry>(
    entries: bankLogoCatalog,
    filterLabel: CatalogText.filterBankLogos,
    tileKeyPrefix: 'payment.tile',
    artworkOf: (entry) => entry.logo,
    constantOf: (entry) => 'StratumBankLogos.${entry.dartName}',
    size: size,
  );
}
