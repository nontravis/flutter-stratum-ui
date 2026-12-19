import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chat_divider_custom_style.freezed.dart';

/// One `StratumChatDivider`'s own colors, laid over the theme's; each field a
/// divider leaves null keeps the themed value, and a null field never hides
/// the others.
///
/// Also the escape hatch of a contrast exception: set [labelColor] to a color
/// that passes where the theme's own does not.
@valueModel
abstract class StratumChatDividerCustomStyle
    with _$StratumChatDividerCustomStyle {
  const factory({
    /// The color of the label's text.
    Color? labelColor,

    /// The color of the two side lines.
    Color? lineColor,
  }) = _StratumChatDividerCustomStyle;
}
