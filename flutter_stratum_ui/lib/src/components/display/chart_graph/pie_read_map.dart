import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:meta/meta.dart';

const double _fullTurn = 2 * math.pi;
const double _quarterTurn = math.pi / 2;

/// The slices of a pie chart, each one item over its angle of the ring and
/// half the gap on each side.
///
/// The ring is the largest one that fits the plot, clockwise from the three
/// o'clock mark, before right-to-left text mirrors it.
@internal
class PieReadMap implements ChartReadMap {
  new(List<StratumPieSlice> slices)
    : items = ChartLevels.of([
        for (final slice in slices)
          ChartCategory(
            label: slice.label,
            value: slice.value,
            color: slice.color,
          ),
      ]).items;

  /// The inner edge of the ring as a share of its outer radius.
  static const double innerShare = 0.8;

  /// The least share of the ring a slice draws, so a slice never shrinks to
  /// the gap beside it and vanishes: about the gap plus a visible sliver.
  static const double _minSliceShare = 0.03;

  /// The slices drawn, first one first.
  final List<ChartLevelItem> items;

  /// The value each slice draws by: its own, raised to the least share when
  /// the ring holds more than one slice.
  late final List<double> sweeps = _sweepsOf(items);

  /// The angle each slice takes, gaps counted, in radians.
  late final List<double> _angles = _anglesOf(sweeps);

  @override
  int get count => items.length;

  @override
  StratumChartPlace placeAt(int index) => items[index].place;

  @override
  int? indexOf(StratumChartPlace? place) {
    final index = items.indexWhere((item) => item.place == place);
    return index < 0 ? null : index;
  }

  @override
  int? indexAt(Offset local, Size size) {
    if (count == 0) return null;
    final radius = size.shortestSide / 2;
    final spoke = local - size.center(Offset.zero);
    if (spoke.distance > radius || spoke.distance < radius * innerShare) {
      return null;
    }
    final angle = spoke.direction % _fullTurn;
    var end = 0.0;
    for (final (index, sweep) in _angles.indexed) {
      end += sweep;
      if (angle < end) return index;
    }
    return count - 1;
  }

  @override
  int? step(int? from, ChartReadStep step) => stepAlongRow(count, from, step);

  @override
  StratumChartHit hitOf(int index) {
    final item = items[index];
    final name = item.names.last;
    return StratumChartHit(
      place: item.place,
      label: name,
      values: [
        StratumChartHitValue(
          seriesIndex: 0,
          seriesLabel: name,
          index: item.place.index,
          value: item.value,
          color: item.color,
          share: item.share,
        ),
      ],
    );
  }

  /// The box around the slice, which holds a part of its neighbors too.
  @override
  Rect bandOf(int index, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    final inner = outer * innerShare;
    final start = _startOf(index);
    final end = start + _angles[index];
    final edges = [
      for (final angle in [start, end])
        for (final radius in [outer, inner])
          center + Offset.fromDirection(angle, radius),
      // The ring reaches farthest out at each quarter it passes.
      for (var k = (start / _quarterTurn).ceil(); k * _quarterTurn < end; k++)
        center + Offset.fromDirection(k * _quarterTurn, outer),
    ];
    return edges
        .skip(1)
        .fold(
          edges.first & Size.zero,
          (box, edge) => box.expandToInclude(edge & Size.zero),
        );
  }

  /// The point in the middle of the slice, halfway through its angle and its
  /// ring.
  @override
  Rect anchorOf(int index, Size size) {
    final radius = size.shortestSide / 2 * (1 + innerShare) / 2;
    final angle = _startOf(index) + _angles[index] / 2;
    final spoke = Offset.fromDirection(angle, radius);
    return size.center(Offset.zero) + spoke & Size.zero;
  }

  @override
  StratumChartHit? hitOfSeries(int series) => null;

  double _startOf(int index) =>
      _angles.take(index).fold(0, (sum, angle) => sum + angle);

  static List<double> _sweepsOf(List<ChartLevelItem> items) {
    final values = [for (final item in items) item.value.toDouble()];
    if (values.length < 2) return values;
    final floor = _sumOf(values) * _minSliceShare;
    return [for (final value in values) math.max(value, floor)];
  }

  static List<double> _anglesOf(List<double> sweeps) {
    final total = _sumOf(sweeps);
    return [for (final sweep in sweeps) sweep / total * _fullTurn];
  }

  static double _sumOf(List<double> values) =>
      values.fold(0, (sum, value) => sum + value);
}
