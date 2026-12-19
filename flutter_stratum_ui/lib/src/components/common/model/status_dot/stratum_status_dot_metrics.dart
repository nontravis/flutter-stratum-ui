import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_status_dot_metrics.freezed.dart';

/// The length of the status dot, in logical px.
///
/// [StratumStatusDotMetrics.of] gives the one step Figma draws, whatever the
/// widget size; a `copyWith` of it passed as one dot's `metrics` retunes that
/// dot alone.
@valueModel
abstract class StratumStatusDotMetrics with _$StratumStatusDotMetrics {
  const factory({
    /// The side of the dot on both axes.
    required double side,
  }) = _StratumStatusDotMetrics;

  const new _();

  /// The one drawn step, which every size takes.
  static StratumStatusDotMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _step,
    WidgetSize.tiny => _step,
    WidgetSize.small => _step,
    WidgetSize.medium => _step,
    WidgetSize.large => _step,
    WidgetSize.huge => _step,
    WidgetSize.extraHuge => _step,
  };

  static const _step = StratumStatusDotMetrics(side: 8);
}
