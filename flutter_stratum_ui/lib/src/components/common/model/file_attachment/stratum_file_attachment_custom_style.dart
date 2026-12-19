import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_file_attachment_custom_style.freezed.dart';

/// One `StratumFileAttachment`'s own colors, laid over the theme's; each field
/// an attachment leaves null keeps the themed value, and a null field never
/// hides the others.
///
/// Also the escape hatch of a contrast exception: set [linkColor] to a color
/// that passes where the themed one does not.
@valueModel
abstract class StratumFileAttachmentCustomStyle
    with _$StratumFileAttachmentCustomStyle {
  const factory({
    /// The color of each file name and of the overflow count, drawn as given,
    /// with no softening laid over it.
    Color? linkColor,

    /// The color of the paperclip before each name.
    Color? iconColor,
  }) = _StratumFileAttachmentCustomStyle;
}
