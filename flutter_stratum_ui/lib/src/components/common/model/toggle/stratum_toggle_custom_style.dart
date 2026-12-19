import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_toggle_custom_style.freezed.dart';

/// One `StratumToggle`'s own colors, laid over the theme's and the style's;
/// each field a toggle leaves null keeps the themed value, and a null field
/// never hides the others. A set field shows in every state.
@valueModel
abstract class StratumToggleCustomStyle with _$StratumToggleCustomStyle {
  const factory({
    /// The track's fill.
    Color? background,

    /// The track's border color; a border draws even where the style draws
    /// none.
    Color? borderColor,

    /// The knob's color.
    Color? knobColor,

    /// The color of the mixed dash and the loading arc.
    Color? markColor,
  }) = _StratumToggleCustomStyle;
}
