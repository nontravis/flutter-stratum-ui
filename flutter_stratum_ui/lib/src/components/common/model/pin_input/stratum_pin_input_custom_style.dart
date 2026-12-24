import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_pin_input_custom_style.freezed.dart';

/// One `StratumPinInput`'s own colors, laid over the theme's and the style's;
/// each field left null keeps the themed value, and a null field never hides
/// the others. A set field shows in every state.
@valueModel
abstract class StratumPinInputCustomStyle with _$StratumPinInputCustomStyle {
  const factory({
    /// Every cell's fill.
    Color? background,

    /// Every cell's border color.
    Color? borderColor,

    /// The color of the digit and of the secure dot.
    Color? digitColor,

    /// The color of the blinking caret.
    Color? caretColor,

    /// The color of the error text.
    Color? errorTextColor,

    /// The color of the reference line.
    Color? referenceTextColor,
  }) = _StratumPinInputCustomStyle;
}
