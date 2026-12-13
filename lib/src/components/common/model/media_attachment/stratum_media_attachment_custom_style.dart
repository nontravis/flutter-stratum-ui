import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_media_attachment_custom_style.freezed.dart';

/// One `StratumMediaAttachment`'s own look, laid over the theme's; each field
/// an attachment leaves null keeps the themed look, and a null field never
/// hides the other.
///
/// Also the escape hatch of a contrast exception: set the badge's
/// `labelColor` to a color that passes where the themed one does not.
@valueModel
abstract class StratumMediaAttachmentCustomStyle
    with _$StratumMediaAttachmentCustomStyle {
  const factory({
    /// The look of every picture: its fill, corner radius, and placeholder.
    StratumMediaStyle? picture,

    /// The look of the "+N" badge: its box and its label color.
    StratumChipStyle? badge,
  }) = _StratumMediaAttachmentCustomStyle;
}
