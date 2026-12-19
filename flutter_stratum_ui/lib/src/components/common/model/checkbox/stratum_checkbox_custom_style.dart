import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_checkbox_custom_style.freezed.dart';

/// One `StratumCheckbox`'s own colors, laid over the theme's and the style's;
/// each field a box leaves null keeps the themed value, and a null field never
/// hides the others. A set field shows in every state.
@valueModel
abstract class StratumCheckboxCustomStyle with _$StratumCheckboxCustomStyle {
  const factory({
    /// The box's fill.
    Color? background,

    /// The box's border color; a border draws even where the style draws
    /// none.
    Color? borderColor,

    /// The color of the checkmark and the mixed dash.
    Color? markColor,
  }) = _StratumCheckboxCustomStyle;
}
