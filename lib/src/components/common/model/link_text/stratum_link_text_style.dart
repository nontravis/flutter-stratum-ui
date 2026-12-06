import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_link_text_style.freezed.dart';

/// One `StratumLinkText`'s own colors, laid over the theme's link colors;
/// each field a link leaves null keeps the themed value, and a null field
/// never hides the others. Registered under `StratumLinkText` in
/// `componentPartDefaults` it recolors every link; passed as one link's
/// `customStyle` it wins field by field.
@valueModel
abstract class StratumLinkTextStyle with _$StratumLinkTextStyle {
  const factory({
    /// The color of the text, the underline, and the icon while the link is
    /// enabled, in every state but disabled.
    Color? color,

    /// The color of the text, the underline, and the icon while the link is
    /// disabled, before the underline's own opacity.
    Color? disabledColor,
  }) = _StratumLinkTextStyle;

  const new _();

  /// This style with every field it leaves null taken from [base].
  StratumLinkTextStyle over(StratumLinkTextStyle? base) => StratumLinkTextStyle(
    color: color ?? base?.color,
    disabledColor: disabledColor ?? base?.disabledColor,
  );
}
