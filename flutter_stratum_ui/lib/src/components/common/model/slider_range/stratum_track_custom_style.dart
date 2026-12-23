import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_track_custom_style.freezed.dart';

/// One track's own colors, laid over the theme's; each field a track leaves
/// null keeps the themed value.
@valueModel
abstract class StratumTrackCustomStyle with _$StratumTrackCustomStyle {
  const factory({
    /// The color of the rail.
    Color? rail,

    /// The color of the fill.
    Color? fill,

    /// The color of each handle, at rest, hovered, and pressed.
    Color? handle,

    /// The color of the ring around each handle.
    Color? handleRing,
  }) = _StratumTrackCustomStyle;
}
