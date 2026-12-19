import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_radio_metrics.freezed.dart';

/// The lengths of one radio step, in logical px.
///
/// [StratumRadioMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one radio's `metrics` retunes that radio
/// alone. The corner radius and the border widths are not here: they follow
/// the theme's radius and border tokens.
@valueModel
abstract class StratumRadioMetrics with _$StratumRadioMetrics {
  const factory({
    /// The diameter of the circle.
    required double side,

    /// The diameter of the knob a selected radio draws.
    required double knob,
  }) = _StratumRadioMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumRadioMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumRadioMetrics(side: 12, knob: 4);

  static const _medium = StratumRadioMetrics(side: 16, knob: 6);

  static const _large = StratumRadioMetrics(side: 20, knob: 8);
}
