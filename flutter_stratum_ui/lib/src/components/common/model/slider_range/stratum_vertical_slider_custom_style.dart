import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_vertical_slider_custom_style.freezed.dart';

/// One vertical slider's own colors, laid over the theme's; each field a slider
/// leaves null keeps the themed value.
@valueModel
abstract class StratumVerticalSliderCustomStyle
    with _$StratumVerticalSliderCustomStyle {
  const factory({
    /// The color of the rail.
    Color? rail,

    /// The color of the fill.
    Color? fill,

    /// The color of each handle, at rest, hovered, and pressed.
    Color? handle,

    /// The color of the ring around each handle.
    Color? handleRing,

    /// The color of the boundary labels.
    Color? boundaryLabel,

    /// The color of the ticks and tick labels.
    Color? marks,
  }) = _StratumVerticalSliderCustomStyle;
}
