import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_text_area_metrics.freezed.dart';

/// The text area's own values, as its Figma set draws them, in logical px.
@valueModel
abstract class StratumTextAreaMetrics with _$StratumTextAreaMetrics {
  const factory({
    /// The width of the whole field when the app sets none.
    @Default(280.0) double width,

    /// The least height of the input box, which a resize never goes below.
    @Default(96.0) double minHeight,

    /// The space between the box edge and the text, above and below.
    @Default(8.0) double verticalPadding,

    /// The space between the box edge and the text, at the start and end.
    @Default(12.0) double horizontalPadding,

    /// The side of the resize corner's painted glyph.
    @Default(8.0) double cornerGlyphSize,

    /// The space between the box's corner and the resize corner's glyph.
    @Default(4.0) double cornerInset,

    /// The side of the resize corner's hit box, which holds the glyph.
    @Default(24.0) double cornerHitSize,
  }) = _StratumTextAreaMetrics;

  const new _();

  /// The values Figma draws.
  static const standard = StratumTextAreaMetrics();
}
