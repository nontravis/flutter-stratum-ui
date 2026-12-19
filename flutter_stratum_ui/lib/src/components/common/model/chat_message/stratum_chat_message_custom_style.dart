import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chat_message_custom_style.freezed.dart';

/// One `StratumChatMessage`'s own colors, laid over the theme's; each field a
/// message leaves null keeps the themed value, and a null field never hides
/// the others.
///
/// Also the escape hatch of a contrast exception: set [textColor] or
/// [bubbleColor] to a pair that passes where the theme's own does not.
@valueModel
abstract class StratumChatMessageCustomStyle
    with _$StratumChatMessageCustomStyle {
  const factory({
    /// The fill of the bubble.
    Color? bubbleColor,

    /// The color of the message text, the title, and the file names.
    Color? textColor,

    /// The color of the time line.
    Color? timeColor,
  }) = _StratumChatMessageCustomStyle;
}
