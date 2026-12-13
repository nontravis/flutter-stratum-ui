import 'package:flutter_stratum_ui/src/components/common/model/chat_tools/stratum_chat_tools_custom_style.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chat_message_input_custom_style.freezed.dart';

/// One `StratumChatMessageInput`'s own look, laid over the theme's; each field
/// a composer leaves null keeps the themed value, and a null field never hides
/// the other.
@valueModel
abstract class StratumChatMessageInputCustomStyle
    with _$StratumChatMessageInputCustomStyle {
  const factory({
    /// The icon colors of the tools row under the field.
    StratumChatToolsCustomStyle? tools,

    /// The side of each attachment chip in logical px; null draws Figma's
    /// 100.
    double? chipSide,
  }) = _StratumChatMessageInputCustomStyle;
}
