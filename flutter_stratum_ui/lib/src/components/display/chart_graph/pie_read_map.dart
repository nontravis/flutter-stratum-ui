import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_ring_angles.dart';
import 'package:meta/meta.dart';

const double _fullTurn = 2 * math.pi;
const double _quarterTurn = math.pi / 2;

/// The slices of a pie chart and their parts in outline order, each one item
/// over its angle of its ring and half the gap on each side.
///
/// The outer ring is the largest one that fits the plot, clockwise from the
/// three o'clock mark, before right-to-left text mirrors it.
@internal
class PieReadMap implements ChartReadMap {
  new(this.levels);

  final ChartLevels levels;

  late final List<RingArc> _arcs = chartRingArcs(levels);

  /// The items drawn: a slice, its first part and what that holds, its next
  /// part, then the next slice.
  List<ChartLevelItem> get items => levels.items;

  /// How many rings the pie has.
  int get rings => levels.depth;

  @override
  int get count => items.length;

  @override
  StratumChartPlace placeAt(int index) => items[index].place;

  @override
  int? indexOf(StratumChartPlace? place) {
    final index = items.indexWhere((item) => item.place == place);
    return index < 0 ? null : index;
  }

  /// Over the empty place inside an item with no parts it is that item.
  @override
  int? indexAt(Offset local, Size size) {
    if (count == 0) return null;
    final spoke = local - size.center(Offset.zero);
    final bands = _bandsOn(size);
    final distance = spoke.distance;
    if (distance > bands.first.outer || distance < bands.last.inner) {
      return null;
    }
    final turn = spoke.direction % _fullTurn / _fullTurn;
    int nearest(List<int> along) => along.firstWhere(
      (index) => turn < _arcs[index].start + _arcs[index].sweep,
      orElse: () => along.last,
    );
    final halfGap = _halfGapOn(size);
    var index = nearest(levels.itemsOn(0));
    for (final band in bands.take(rings - 1)) {
      final children = items[index].children;
      if (distance >= band.inner - halfGap || children.isEmpty) break;
      index = nearest(children);
    }
    return index;
  }

  @override
  int? step(int? from, ChartReadStep step) => levels.step(from, step);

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

  /// The box around the item, which holds a part of its neighbors too.
  @override
  Rect bandOf(int index, Size size) {
    final center = size.center(Offset.zero);
    final item = items[index];
    final bands = _bandsOn(size);
    final band = bands[item.level];
    final halfGap = _halfGapOn(size);
    final outer = item.level == 0 ? band.outer : band.outer + halfGap;
    final inner = item.children.isEmpty
        ? bands.last.inner
        : band.inner - halfGap;
    final start = _arcs[index].start * _fullTurn;
    final end = start + _arcs[index].sweep * _fullTurn;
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

  /// The box as thick as the item's ring around the item's middle.
  @override
  Rect anchorOf(int index, Size size) {
    final RingBand(:inner, :outer) = _bandsOn(size)[items[index].level];
    final RingArc(:start, :sweep) = _arcs[index];
    final spoke = Offset.fromDirection(
      (start + sweep / 2) * _fullTurn,
      (inner + outer) / 2,
    );
    return Rect.fromCircle(
      center: size.center(Offset.zero) + spoke,
      radius: (outer - inner) / 2,
    );
  }

  @override
  StratumChartHit? hitOfSeries(int series) => null;

  List<RingBand> _bandsOn(Size size) =>
      chartRingBands(size.shortestSide, rings);

  double _halfGapOn(Size size) => chartRingGap(size.shortestSide, rings) / 2;
}
