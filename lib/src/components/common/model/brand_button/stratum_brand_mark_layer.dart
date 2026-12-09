import 'package:flutter_stratum_ui/src/components/common/model/icon_logo/stratum_artwork.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_brand_mark_layer.freezed.dart';

/// One layer of a brand mark.
///
/// A mark with a token-bound part holds that part as its own layer.
@valueModel
abstract class StratumBrandMarkLayer with _$StratumBrandMarkLayer {
  /// Creates a layer that draws [artwork].
  ///
  /// A layer that [followsForeground] paints in the button's foreground color,
  /// else in the colors of its artwork.
  const factory({
    /// The compiled artwork of the layer.
    required StratumArtwork artwork,

    /// Whether the layer paints in the button's foreground color.
    required bool followsForeground,
  }) = _StratumBrandMarkLayer;
}
