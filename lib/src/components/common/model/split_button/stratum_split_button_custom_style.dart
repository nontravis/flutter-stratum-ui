import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_split_button_custom_style.freezed.dart';

/// One `StratumSplitButton`'s own look, laid over the theme's size step and
/// the style's colors; each field a button leaves null keeps the themed value,
/// and a null field never hides the others.
@valueModel
abstract class StratumSplitButtonCustomStyle
    with _$StratumSplitButtonCustomStyle {
  const factory({
    /// The least height of both parts in logical px.
    double? height,

    /// The side of a leading or trailing icon in logical px.
    double? iconSide,

    /// The space between the main part's edge and its content.
    EdgeInsetsGeometry? padding,

    /// The corner radius of the whole button; each part keeps its outer
    /// corners.
    BorderRadiusGeometry? borderRadius,

    /// The fill of both parts.
    Color? background,

    /// The color of the label, the icons, and the caret.
    Color? foreground,

    /// The color of the border around the whole button.
    Color? borderColor,
  }) = _StratumSplitButtonCustomStyle;
}
