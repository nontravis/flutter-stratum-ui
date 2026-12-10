import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_toggle_metrics.freezed.dart';

/// The lengths of one toggle step, in logical px.
///
/// [StratumToggleMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one toggle's `metrics` retunes that toggle
/// alone. The corner radius and the border widths are not here: they follow
/// the theme's radius and border tokens.
@valueModel
abstract class StratumToggleMetrics with _$StratumToggleMetrics {
  const factory({
    /// The length of the track.
    required double width,

    /// The height of the track.
    required double height,

    /// The diameter of the knob, which sits centered across the track.
    required double knob,

    /// The length of the dash a mixed toggle draws.
    required double mixedLength,

    /// The side of the box the loading spinner arc is drawn in.
    required double spinnerSide,

    /// The line width of the loading spinner arc.
    required double spinnerStroke,

    /// The opacity an off outline knob draws at while hovered.
    required double hoverKnobOpacity,
  }) = _StratumToggleMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumToggleMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumToggleMetrics(
    width: 22,
    height: 12,
    knob: 8,
    mixedLength: 6,
    spinnerSide: 12,
    spinnerStroke: 1,
    hoverKnobOpacity: 0.7,
  );

  static const _medium = StratumToggleMetrics(
    width: 28,
    height: 16,
    knob: 12,
    mixedLength: 8,
    spinnerSide: 14,
    spinnerStroke: 1,
    hoverKnobOpacity: 0.6,
  );

  static const _large = StratumToggleMetrics(
    width: 32,
    height: 20,
    knob: 16,
    mixedLength: 10,
    spinnerSide: 16,
    spinnerStroke: 1.5,
    hoverKnobOpacity: 0.7,
  );
}
