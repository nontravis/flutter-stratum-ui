import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';

/// The span a line chart draws: from the midnight that opens the first day of
/// its period to the midnight after its last day, the end excluded.
///
/// Both ends sit in the zone of the dates they come from, and the end is built
/// as the next calendar day, so a daylight-saving day keeps its length.
///
/// Internal: no barrel exports this file.
class LineChartSpan {
  const new({required this.start, required this.end});

  /// The span of the days from [from] to [to], both included.
  static LineChartSpan ofDays(DateTime from, DateTime to) =>
      LineChartSpan(start: _midnight(from, from, 0), end: _midnight(to, to, 1));

  static DateTime _midnight(DateTime zone, DateTime day, int daysAfter) =>
      zone.isUtc
      ? DateTime.utc(day.year, day.month, day.day + daysAfter)
      : DateTime(day.year, day.month, day.day + daysAfter);

  final DateTime start;
  final DateTime end;

  /// Whether [date] is not before [start] and is before [end].
  bool contains(DateTime date) => !date.isBefore(start) && date.isBefore(end);

  /// Returns where the midnight that opens [day]'s day sits from 0 at [start]
  /// to 1 at [end].
  double dayPosition(DateTime day) => xOf(_midnight(start, day, 0), start, end);
}

/// Returns the [points] inside [span]; fails a debug assert when it had to
/// drop one.
List<StratumLinePoint> placePointsInSpan(
  List<StratumLinePoint> points,
  LineChartSpan span,
) {
  final inSpan = [
    for (final point in points)
      if (span.contains(point.date)) point,
  ];
  assert(
    inSpan.length == points.length,
    'A line point lies outside the chart period.',
  );
  return inSpan;
}

/// Returns where [date] sits from 0 at [from] to 1 at [to].
///
/// A period with no length, or a reversed one with [to] before [from],
/// returns 0.5 for every date.
double xOf(DateTime date, DateTime from, DateTime to) {
  final span = to.difference(from).inMicroseconds;
  if (span <= 0) return 0.5;
  return date.difference(from).inMicroseconds / span;
}

/// Returns the center of each of [count] bars spread evenly from 0 to 1.
List<double> barPositions(int count) {
  return [for (var index = 0; index < count; index++) (index + 0.5) / count];
}
