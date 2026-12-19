import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_modal_close_button_custom_style.freezed.dart';

/// One `StratumModalCloseButton`'s own look, laid over the theme's size step
/// and its Figma colors; each field a button leaves null keeps the themed
/// value, and a null field never hides the others.
@valueModel
abstract class StratumModalCloseButtonCustomStyle
    with _$StratumModalCloseButtonCustomStyle {
  const factory({
    /// The button's width and height in logical px.
    double? side,

    /// The glyph's width and height in logical px.
    double? glyphSide,

    /// The space between the button's edge and its glyph's box.
    EdgeInsetsGeometry? padding,

    /// The button's corner radius.
    BorderRadiusGeometry? borderRadius,

    /// The button's fill.
    Color? background,

    /// The glyph's or "ESC" text's color.
    Color? foreground,

    /// The button's border color.
    Color? borderColor,
  }) = _StratumModalCloseButtonCustomStyle;
}
