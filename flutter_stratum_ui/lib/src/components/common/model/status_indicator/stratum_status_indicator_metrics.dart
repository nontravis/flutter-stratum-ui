import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_status_indicator_metrics.freezed.dart';

/// The lengths of one status indicator step, in logical px.
///
/// [StratumStatusIndicatorMetrics.of] gives the Figma step of a widget size;
/// a `copyWith` of it passed as one indicator's `metrics` retunes that
/// indicator alone. What Figma binds to a theme token is not here: the
/// padding and gap follow the theme's space tokens and the label size its
/// type scale. The dot has its own `StratumStatusDotMetrics`.
@valueModel
abstract class StratumStatusIndicatorMetrics
    with _$StratumStatusIndicatorMetrics {
  const factory({
    /// The height of the box at the text scale of 1.
    required double height,
  }) = _StratumStatusIndicatorMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumStatusIndicatorMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumStatusIndicatorMetrics(height: 16);

  static const _medium = StratumStatusIndicatorMetrics(height: 24);

  static const _large = StratumStatusIndicatorMetrics(height: 32);
}
