import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_curve.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_period.dart';
import 'package:meta/meta.dart';

/// Where a step line ends across the plot, from 0 to 1: the end of the
/// period, or of [today]'s day when it is marked, and never before [lastPoint].
@internal
double stepLineEnd({
  required LineChartSpan span,
  required double lastPoint,
  DateTime? today,
}) {
  if (today == null) return 1;
  // In UTC, where every day has a midnight; only its calendar day counts.
  final tomorrow = DateTime.utc(today.year, today.month, today.day + 1);
  return math.max(lastPoint, span.dayPosition(tomorrow));
}

/// The corners a step line draws through [points] up to [end], for a marker
/// that must stay clear of the line.
@internal
List<Offset> stepLineCorners(List<Offset> points, double end) {
  if (points.isEmpty) return const [];
  final corners = [points.first];
  void runTo(double x) {
    if (x > corners.last.dx) corners.add(Offset(x, corners.last.dy));
  }

  for (final point in points.skip(1)) {
    if (point.dy == corners.last.dy) continue;
    runTo(point.dx);
    corners.add(point);
  }
  runTo(end);
  return corners;
}

/// The points that carry a dot: on a step line each whose value differs from
/// the one before, on a linear one each but the first.
@internal
Set<int> chartDotIndexes(List<num> values, StratumLineCurve curve) => {
  for (var index = 1; index < values.length; index++)
    if (curve == StratumLineCurve.linear || values[index] != values[index - 1])
      index,
};
