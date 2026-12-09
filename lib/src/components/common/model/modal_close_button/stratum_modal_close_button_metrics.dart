import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_modal_close_button_metrics.freezed.dart';

/// The lengths of one modal close button step, in logical px.
///
/// [StratumModalCloseButtonMetrics.of] gives the Figma step of a widget size;
/// a `copyWith` of it passed as one button's `metrics` retunes that button
/// alone. The corner radius is not here: it follows the theme's radius
/// tokens.
@valueModel
abstract class StratumModalCloseButtonMetrics
    with _$StratumModalCloseButtonMetrics {
  const factory({
    /// The side of the square box.
    required double side,

    /// The side of the glyph, or the box the "ESC" text fits into.
    required double glyphSide,

    /// The space between the box and the glyph on every side; null takes the
    /// theme's space token for the step, and 0 draws none.
    double? padding,
  }) = _StratumModalCloseButtonMetrics;

  const new _();

  /// The step of [size]; Figma draws small and medium, so every other size
  /// takes the nearest of the two.
  static StratumModalCloseButtonMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _medium,
    WidgetSize.huge => _medium,
    WidgetSize.extraHuge => _medium,
  };

  static const _small = StratumModalCloseButtonMetrics(
    side: 28,
    glyphSide: 16,
    padding: 6,
  );

  static const _medium = StratumModalCloseButtonMetrics(
    side: 36,
    glyphSide: 20,
    padding: 8,
  );
}
