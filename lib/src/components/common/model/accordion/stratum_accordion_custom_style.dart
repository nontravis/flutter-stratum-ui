import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_accordion_custom_style.freezed.dart';

/// One `StratumAccordion`'s own colors, laid over the theme's; each field a
/// section leaves null keeps the themed value, and a null field never hides
/// the others.
@valueModel
abstract class StratumAccordionCustomStyle with _$StratumAccordionCustomStyle {
  const factory({
    /// The fill behind the header and the body.
    Color? background,

    /// The color of the border; a style with no border draws none.
    Color? borderColor,

    /// The color of the label, the icon, and the caret.
    Color? foreground,

    /// The color of both helper texts. The themed secondary text color
    /// passes no 4.5:1 contrast on the page in the light theme, so an app
    /// that shows helper text sets a color that passes on its surface.
    Color? helperColor,
  }) = _StratumAccordionCustomStyle;
}
