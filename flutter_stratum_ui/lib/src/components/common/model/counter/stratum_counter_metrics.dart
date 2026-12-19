import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_counter_metrics.freezed.dart';

/// The lengths of one counter step, in logical px.
///
/// [StratumCounterMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one counter's `metrics` retunes that counter
/// alone. What Figma binds to a theme token is not here: the padding follows
/// the theme's space tokens and the label size its type scale.
@valueModel
abstract class StratumCounterMetrics with _$StratumCounterMetrics {
  const factory({
    /// The height of the box at the text scale of 1.
    required double height,
  }) = _StratumCounterMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumCounterMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumCounterMetrics(height: 16);

  static const _medium = StratumCounterMetrics(height: 20);

  static const _large = StratumCounterMetrics(height: 24);
}
