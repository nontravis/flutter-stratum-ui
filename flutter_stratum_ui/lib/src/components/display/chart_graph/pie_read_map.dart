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

  /// How many shapes, from flat to tall, [bandOf] tries, and how often it
  /// halves the reach of each, which ends under a hundredth of a px.
  static const int _boxShapes = 8;
  static const int _halvings = 16;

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
          index: item.indexInParent,
          value: item.value,
          color: item.color,
          share: item.share,
        ),
      ],
    );
  }

  /// The largest box around the item's middle that lies inside its slice.
  ///
  /// A slice is no box, and one around it would cover its neighbors.
  @override
  Rect bandOf(int index, Size size) {
    final middle = anchorOf(index, size).center - size.center(Offset.zero);
    var largest = Offset.zero;
    for (var shape = 0; shape < _boxShapes; shape++) {
      final corner = Offset.fromDirection(
        (shape + 0.5) / _boxShapes * _quarterTurn,
      );
      final reach = corner * _reachIn(index, size, middle, corner);
      if (reach.dx * reach.dy > largest.dx * largest.dy) largest = reach;
    }
    return Rect.fromCenter(
      center: size.center(Offset.zero) + middle,
      width: largest.dx * 2,
      height: largest.dy * 2,
    );
  }

  /// How far a box around [middle] may reach along [corner] inside the item.
  double _reachIn(int index, Size size, Offset middle, Offset corner) {
    final band = _bandsOn(size)[items[index].level];
    // Past a quarter turn off its middle no box fits the ring, and up to there
    // four corners inside the angle hold the whole box.
    final widest = math.min(_arcs[index].sweep / 2 * _fullTurn, _quarterTurn);
    bool holds(double reach) {
      final box = Rect.fromCenter(
        center: middle,
        width: corner.dx * reach * 2,
        height: corner.dy * reach * 2,
      );
      final nearest = Offset(
        0.0.clamp(box.left, box.right),
        0.0.clamp(box.top, box.bottom),
      );
      return nearest.distance >= band.inner &&
          [box.topLeft, box.topRight, box.bottomLeft, box.bottomRight].every(
            (corner) =>
                corner.distance <= band.outer &&
                _angleBetween(corner, middle) <= widest,
          );
    }

    var inside = 0.0;
    var outside = band.outer;
    for (var halving = 0; halving < _halvings; halving++) {
      final reach = (inside + outside) / 2;
      if (holds(reach)) {
        inside = reach;
      } else {
        outside = reach;
      }
    }
    return inside;
  }

  static double _angleBetween(Offset a, Offset b) =>
      math.atan2(a.dx * b.dy - a.dy * b.dx, a.dx * b.dx + a.dy * b.dy).abs();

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
