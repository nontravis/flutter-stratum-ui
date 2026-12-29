// ignore_for_file: implementation_imports
import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/src.dart';

import '../perf/perf_kit.dart';

/// S15-chart-read: a line chart of two series with a point on every day of a
/// year, its card on.
class ChartReading extends StatelessWidget {
  const new({super.key, required this.kit, this.onHighlightChanged});

  /// The layouts the page around the chart draws with.
  final PerfKit kit;

  /// Told each item the chart reads.
  final ValueChanged<StratumChartHit?>? onHighlightChanged;

  static const _frame = WidgetStyle(margin: EdgeInsets.all(16));

  @override
  Widget build(BuildContext context) {
    return kit.container(
      style: _frame,
      child: StratumLineChart(
        series: _series,
        from: _dayOfYear(0),
        to: _dayOfYear(_days - 1),
        onHighlightChanged: onHighlightChanged,
      ),
    );
  }
}

const _days = 365;

DateTime _dayOfYear(int index) => DateTime(2025, 1, 1 + index);

final _series = <StratumLineSeries>[
  _seriesOf('This year', ColorEnum.blue, phase: 0),
  _seriesOf('Last year', ColorEnum.orange, phase: 2),
];

/// A wave with a ripple on it, so neighbor days differ and no run is flat.
StratumLineSeries _seriesOf(
  String label,
  ColorEnum color, {
  required double phase,
}) => StratumLineSeries(
  label: label,
  color: color,
  points: [
    for (var day = 0; day < _days; day++)
      StratumLinePoint(
        date: _dayOfYear(day),
        value: 100 + 40 * math.sin(day / 29 + phase) + 8 * math.sin(day / 3),
      ),
  ],
);
