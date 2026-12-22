import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_icon_button_metrics.freezed.dart';

/// The lengths of one icon button step, in logical px.
///
/// [StratumIconButtonMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one button's `metrics` retunes that button
/// alone. The corner radius is not here: it follows the theme's radius
/// tokens.
@valueModel
abstract class StratumIconButtonMetrics with _$StratumIconButtonMetrics {
  const factory({
    /// The side of the square box.
    required double side,

    /// The side of the glyph.
    required double glyphSide,

    /// The space between the box and the glyph on every side; null takes the
    /// design's padding for the step, a theme space token, or 14 px held by the
    /// huge step, and 0 draws none.
    double? padding,
  }) = _StratumIconButtonMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step, the
  /// smaller on a tie. The extra tiny size takes the tiny step.
  static StratumIconButtonMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _tiny,
    WidgetSize.tiny => _tiny,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _huge,
    WidgetSize.extraHuge => _huge,
  };

  static const _tiny = StratumIconButtonMetrics(side: 24, glyphSide: 16);

  static const _small = StratumIconButtonMetrics(side: 32, glyphSide: 16);

  static const _medium = StratumIconButtonMetrics(side: 40, glyphSide: 20);

  static const _large = StratumIconButtonMetrics(side: 48, glyphSide: 24);

  static const _huge = StratumIconButtonMetrics(
    side: 56,
    glyphSide: 28,
    padding: 14,
  );
}
