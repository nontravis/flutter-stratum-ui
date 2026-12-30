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
    /// The color of the text, the underline, and the icon in every state.
    Color? color,

    /// The color of the underline in every state, drawn as given; null keeps
    /// the underline of [color] at the theme's idle, hover, and press
    /// strengths, whole on a `MediaPlate`.
    Color? underlineColor,
  }) = _StratumLinkTextStyle;

  const new _();

  /// This style with every field it leaves null taken from [base].
  StratumLinkTextStyle over(StratumLinkTextStyle? base) => StratumLinkTextStyle(
    color: color ?? base?.color,
    underlineColor: underlineColor ?? base?.underlineColor,
  );
}
