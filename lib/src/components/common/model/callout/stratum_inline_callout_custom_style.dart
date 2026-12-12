import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_inline_callout_custom_style.freezed.dart';

/// One `StratumInlineCallout`'s own colors, laid over the look of its accent;
/// each field left null keeps the themed value, and a null field never hides
/// the others.
@valueModel
abstract class StratumInlineCalloutCustomStyle
    with _$StratumInlineCalloutCustomStyle {
  const factory({
    /// The fill behind the callout.
    Color? background,

    /// The color of the border; an accent with no border draws none.
    Color? borderColor,

    /// The color of the title, the description, and the strong accent's link.
    Color? textColor,

    /// The color of the icon and the close button's X.
    Color? iconColor,
  }) = _StratumInlineCalloutCustomStyle;
}
