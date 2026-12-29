import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:meta/meta.dart';

/// A move between items. Left and right are the plot's own, before
/// right-to-left text turns them around.
@internal
enum ChartReadStep { left, right, up, down, first, last, next, previous }

/// The items of one chart's data, in the data's order.
@internal
abstract class ChartReadMap {
  int get count;

  StratumChartPlace placeAt(int index);

  /// The index of [place], or null when the data does not hold it.
  int? indexOf(StratumChartPlace? place);

  /// The item under [local] on a plot of [size], or null when none is there.
  int? indexAt(Offset local, Size size);

  /// The item [step] leads to from the item [from], null for nothing read; the
  /// result is null when this chart has no use for the step.
  int? step(int? from, ChartReadStep step);

  StratumChartHit hitOf(int index);

  /// A box in which every pointer hits the item: all of its room, or on a pie
  /// the largest box inside the slice.
  Rect bandOf(int index, Size size);

  /// Where the mark stands.
  Rect anchorOf(int index, Size size);

  /// The whole series at [series], or null when the chart has none there.
  StratumChartHit? hitOfSeries(int series);
}

/// The item [step] leads to in one row of [count] items, staying at each end;
/// null for up, down, and an empty row.
@internal
int? stepAlongRow(int count, int? from, ChartReadStep step) {
  if (count == 0) return null;
  final last = count - 1;
  return switch (step) {
    ChartReadStep.first => 0,
    ChartReadStep.last => last,
    ChartReadStep.right ||
    ChartReadStep.next => from == null ? 0 : (from + 1).clamp(0, last),
    ChartReadStep.left ||
    ChartReadStep.previous => from == null ? last : (from - 1).clamp(0, last),
    ChartReadStep.up || ChartReadStep.down => null,
  };
}
