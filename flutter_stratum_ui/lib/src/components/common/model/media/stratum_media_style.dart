import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_media_style.freezed.dart';

/// One Image or Video's own look, laid over the frame's own; each field left
/// null keeps the theme's color and radius or the frame's `metrics` length, and
/// a null field never hides the others.
@valueModel
abstract class StratumMediaStyle with _$StratumMediaStyle {
  const factory({
    /// The fill behind the picture, the placeholder, and the loading look.
    Color? background,

    /// The corner radius of the box.
    BorderRadiusGeometry? borderRadius,

    /// The color of the placeholder icon.
    Color? iconColor,

    /// The placeholder icon's width and height in logical px.
    double? iconSize,

    /// The text style of the placeholder label.
    TextStyle? labelStyle,

    /// The space between the placeholder icon and its label in logical px.
    double? gap,

    /// The distance from the box's top-end corner to the close button in
    /// logical px.
    double? closeInset,

    /// The close button's own look, laid over the one it takes from the
    /// picture under it; each field left null keeps that one. An opaque
    /// background with no foreground draws an on-color X. A color set here
    /// answers for its own contrast.
    StratumIconButtonCustomStyle? closeButton,
  }) = _StratumMediaStyle;
}
