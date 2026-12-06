import 'package:flutter_stratum_ui/src/components/common/model/model.dart';

/// Returns the [points] whose date lies in [from] to [to], both included.
///
/// A reversed period, with [to] before [from], holds no date, so the result
/// is empty.
List<StratumLinePoint> pointsInPeriod(
  List<StratumLinePoint> points,
  DateTime from,
  DateTime to,
) {
  return [
    for (final point in points)
      if (!point.date.isBefore(from) && !point.date.isAfter(to)) point,
  ];
}

/// Returns [pointsInPeriod]; fails a debug assert when it had to drop one.
List<StratumLinePoint> placePointsInPeriod(
  List<StratumLinePoint> points,
  DateTime from,
  DateTime to,
) {
  final inPeriod = pointsInPeriod(points, from, to);
  assert(
    inPeriod.length == points.length,
    'A line point lies outside the chart period.',
  );
  return inPeriod;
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
