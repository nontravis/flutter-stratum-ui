import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_comment_form_custom_style.freezed.dart';

/// One `StratumCommentForm`'s own button looks, laid over the theme's; each
/// field a form leaves null keeps the themed look, and a null field never
/// hides the others.
@valueModel
abstract class StratumCommentFormCustomStyle
    with _$StratumCommentFormCustomStyle {
  const factory({
    /// The look of the button that posts the comment or reply.
    StratumButtonCustomStyle? submitButton,

    /// The look of the Cancel and Retry buttons.
    StratumButtonCustomStyle? actionButtons,
  }) = _StratumCommentFormCustomStyle;
}
