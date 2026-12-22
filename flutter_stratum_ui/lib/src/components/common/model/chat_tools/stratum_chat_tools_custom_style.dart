import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chat_tools_custom_style.freezed.dart';

/// One `StratumChatTools`'s own icon colors, laid over the theme's; each field
/// a row leaves null keeps the themed value, and a null field never hides the
/// other.
///
/// Also the escape hatch of a contrast exception: set [toolColor] or
/// [sendColor] to a color that passes where the Figma color does not.
@valueModel
abstract class StratumChatToolsCustomStyle with _$StratumChatToolsCustomStyle {
  const factory({
    /// The color of the file, camera, media, and emoji icons, drawn as given
    /// at rest and while the row is disabled.
    Color? toolColor,

    /// The color of the send and stop icon.
    Color? sendColor,
  }) = _StratumChatToolsCustomStyle;
}
