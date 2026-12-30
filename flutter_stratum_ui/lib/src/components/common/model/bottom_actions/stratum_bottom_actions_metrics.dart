import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_bottom_actions_metrics.freezed.dart';

/// The lengths of one bottom actions step, in logical px.
///
/// [StratumBottomActionsMetrics.of] gives the Figma step of a widget size.
@valueModel
abstract class StratumBottomActionsMetrics with _$StratumBottomActionsMetrics {
  const factory({
    /// The least width of an action of a horizontal responsive row.
    required double minActionWidth,
  }) = _StratumBottomActionsMetrics;

  const new _();

  /// The step of [size]; the sizes below small take the small step, and the
  /// ones above large the huge step.
  static StratumBottomActionsMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _huge,
    WidgetSize.extraHuge => _huge,
  };

  static const _small = StratumBottomActionsMetrics(minActionWidth: 80);

  static const _medium = StratumBottomActionsMetrics(minActionWidth: 100);

  static const _large = StratumBottomActionsMetrics(minActionWidth: 120);

  static const _huge = StratumBottomActionsMetrics(minActionWidth: 136);
}
