import 'dart:ui';

import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/chart_compare.freezed.dart';

/// Where a chart marks a change: at [position] across the plot, from the
/// [start] value to the last [value] on the plot's y range [minY] to [maxY],
/// the change of [percent], over the [lines] of the plot.
///
/// Internal: no barrel exports this file.
@valueModel
class ChartCompare with _$ChartCompare {
  const new({
    required this.position,
    required this.value,
    required this.start,
    required this.minY,
    required this.maxY,
    required this.percent,
    this.lines = const [],
  });

  /// The last point's place from 0 at the period start to 1 at its end.
  final double position;

  /// The last point's value.
  final double value;

  /// The value the change is measured from.
  final double start;

  /// The lowest and highest value of the plot's y range.
  final double minY;
  final double maxY;

  /// The change from the start value to the last value, in percent units.
  final double percent;

  /// Each line of the plot: its points' place across as [position] counts it,
  /// and their value.
  final List<List<Offset>> lines;

  /// The last value's place from 0 at the top of the plot to 1 at the bottom.
  double get valueFraction => (maxY - value) / (maxY - minY);

  /// The marker [t] of the way from [a] to [b], moving the place, both values,
  /// the y range, and the lines the way the plot engine moves them, so the tip
  /// stays on the line; the percent is [b]'s at once, as are lines that hold
  /// other points.
  static ChartCompare lerp(ChartCompare a, ChartCompare b, double t) =>
      ChartCompare(
        position: _between(a.position, b.position, t),
        value: _between(a.value, b.value, t),
        start: _between(a.start, b.start, t),
        minY: _between(a.minY, b.minY, t),
        maxY: _between(a.maxY, b.maxY, t),
        percent: b.percent,
        lines: _linesBetween(a.lines, b.lines, t),
      );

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

  static List<List<Offset>> _linesBetween(
    List<List<Offset>> a,
    List<List<Offset>> b,
    double t,
  ) => [
    for (var line = 0; line < b.length; line++)
      if (line < a.length && a[line].length == b[line].length)
        _lineBetween(a[line], b[line], t)
      else
        b[line],
  ];

  static List<Offset> _lineBetween(List<Offset> a, List<Offset> b, double t) =>
      [for (var i = 0; i < b.length; i++) Offset.lerp(a[i], b[i], t)!];

  static double _between(double a, double b, double t) => a + (b - a) * t;
}
