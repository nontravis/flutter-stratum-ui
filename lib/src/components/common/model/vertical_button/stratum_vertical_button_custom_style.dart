import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_vertical_button_custom_style.freezed.dart';

/// One `StratumVerticalButton`'s own look, laid over the theme's size step and
/// the style's colors; each field a button leaves null keeps the themed value,
/// and a null field never hides the others.
@valueModel
abstract class StratumVerticalButtonCustomStyle
    with _$StratumVerticalButtonCustomStyle {
  const factory({
    /// The least height of the box in logical px.
    double? height,

    /// The side of the icon, and of the busy mark that takes its place, in
    /// logical px.
    double? iconSide,

    /// The space between the box's edge and its content.
    EdgeInsetsGeometry? padding,

    /// The button's corner radius.
    BorderRadiusGeometry? borderRadius,

    /// The button's fill.
    Color? background,

    /// The color of the label and the icon.
    Color? foreground,

    /// The button's border color.
    Color? borderColor,
  }) = _StratumVerticalButtonCustomStyle;
}
