import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chat_status_custom_style.freezed.dart';

/// One `StratumChatStatus`'s own colors, laid over the theme's; each field a
/// status leaves null keeps the themed value, and a null field never hides
/// the others.
///
/// The Retry button, the discard button, and the spinner keep their own looks.
/// Also the escape hatch of a contrast exception: set [checkColor] to a color
/// that passes where the half-strength theme color does not.
@valueModel
abstract class StratumChatStatusCustomStyle
    with _$StratumChatStatusCustomStyle {
  const factory({
    /// The color of the check of a sent message and the two checks of a read
    /// one, drawn as given, with no half strength laid over it.
    Color? checkColor,

    /// The color of the icon a failed status draws when it has no action.
    Color? failureIconColor,
  }) = _StratumChatStatusCustomStyle;
}
