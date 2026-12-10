import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_radio_custom_style.freezed.dart';

/// One `StratumRadio`'s own colors, laid over the theme's and the style's;
/// each field a radio leaves null keeps the themed value, and a null field
/// never hides the others. A set field shows in every state.
@valueModel
abstract class StratumRadioCustomStyle with _$StratumRadioCustomStyle {
  const factory({
    /// The circle's fill.
    Color? background,

    /// The circle's border color; a border draws even where the style draws
    /// none.
    Color? borderColor,

    /// The color of the knob a selected radio draws.
    Color? knobColor,
  }) = _StratumRadioCustomStyle;
}
