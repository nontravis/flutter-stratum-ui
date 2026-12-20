import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chip_style.freezed.dart';

/// The look of a chip, a small box with a label, an icon, and an optional
/// close button: the `customStyle` of Badge, Counter, Tag, StatusIndicator,
/// and the avatars, whose initials take [labelColor]. Each field set here
/// wins over the theme's value; a field left null keeps it.
///
/// Also the escape hatch of a contrast exception: set [labelColor] or
/// [iconColor] to a color that passes where the theme's own does not.
@valueModel
abstract class StratumChipStyle with _$StratumChipStyle {
  const factory({
    /// The chip's box: fill, border, radius, padding, and size.
    WidgetStyle? box,

    /// The label's text color.
    Color? labelColor,

    /// The color of the close glyph, of a Badge's icon, and of an avatar's
    /// person icon; on a Tag, of a ghost glyph lead too, while other leads
    /// keep their own colors.
    Color? iconColor,
  }) = _StratumChipStyle;

  const new _();

  /// These fields with [other]'s laid over them, field by field: a field
  /// [other] leaves null keeps this one's, and the two boxes merge as
  /// `WidgetStyle`s.
  StratumChipStyle merge(StratumChipStyle? other) {
    if (other == null) return this;
    return StratumChipStyle(
      box: box?.merge(other.box) ?? other.box,
      labelColor: other.labelColor ?? labelColor,
      iconColor: other.iconColor ?? iconColor,
    );
  }
}
