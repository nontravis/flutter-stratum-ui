import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chat_view_custom_style.freezed.dart';

/// One `StratumChatView`'s own looks for what the view itself paints, laid
/// over the theme's; each field a view leaves null keeps the themed value, and
/// a null field never hides the others.
///
/// The messages and the composer keep their own looks.
@valueModel
abstract class StratumChatViewCustomStyle with _$StratumChatViewCustomStyle {
  const factory({
    /// The color of the empty text and of the error text of a failed first
    /// load.
    Color? textColor,

    /// The look of the unread pill's button.
    StratumButtonCustomStyle? pillStyle,

    /// The look of the jump-to-latest button.
    StratumIconButtonCustomStyle? jumpButtonStyle,
  }) = _StratumChatViewCustomStyle;
}
