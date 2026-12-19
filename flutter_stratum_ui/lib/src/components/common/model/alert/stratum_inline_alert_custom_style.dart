import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_inline_alert_custom_style.freezed.dart';

/// One `StratumInlineAlert`'s own colors, laid over the look of its kind and
/// accent; each field left null keeps the themed value, and a null field never
/// hides the others.
@valueModel
abstract class StratumInlineAlertCustomStyle
    with _$StratumInlineAlertCustomStyle {
  const factory({
    /// The fill behind the alert.
    Color? background,

    /// The color of the border; an accent with no border draws none.
    Color? borderColor,

    /// The color of the title, the description, and the strong accent's link.
    Color? textColor,

    /// The color of the kind icon and the close button's X.
    Color? iconColor,
  }) = _StratumInlineAlertCustomStyle;
}
