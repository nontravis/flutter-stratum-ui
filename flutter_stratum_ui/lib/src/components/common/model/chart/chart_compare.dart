import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/chart_compare.freezed.dart';

/// Where a chart marks a change: at [position] across the plot, the last
/// [value] on the plot's y range [minY] to [maxY], and the change of
/// [percent].
///
/// Internal: no barrel exports this file.
@valueModel
class ChartCompare with _$ChartCompare {
  const new({
    required this.position,
    required this.value,
    required this.minY,
    required this.maxY,
    required this.percent,
  });

  /// The last point's place from 0 at the period start to 1 at its end.
  final double position;

  /// The last point's value.
  final double value;

  /// The lowest and highest value of the plot's y range.
  final double minY;
  final double maxY;

  /// The change from the compare value to the last value, in percent units.
  final double percent;

  /// The last value's place from 0 at the top of the plot to 1 at the bottom.
  double get valueFraction => (maxY - value) / (maxY - minY);

  /// The marker [t] of the way from [a] to [b], moving the place, the last
  /// value, and the y range the way the plot engine moves them, so the tip
  /// stays on the line; the percent is [b]'s at once.
  static ChartCompare lerp(ChartCompare a, ChartCompare b, double t) =>
      ChartCompare(
        position: _between(a.position, b.position, t),
        value: _between(a.value, b.value, t),
        minY: _between(a.minY, b.minY, t),
        maxY: _between(a.maxY, b.maxY, t),
        percent: b.percent,
      );

  static double _between(double a, double b, double t) => a + (b - a) * t;

  /// The change from [compareValue] to [lastValue] in percent units, against
  /// the size of [compareValue] so a fall below a negative value reads as a
  /// fall; null when [compareValue] is 0, or either value or the change is
  /// not finite.
  static double? percentChange(num compareValue, num lastValue) {
    final compare = compareValue.toDouble();
    final last = lastValue.toDouble();
    if (!compare.isFinite || !last.isFinite || compare == 0) return null;
    final percent = (last - compare) / compare.abs() * 100;
    return percent.isFinite ? percent : null;
  }
}
