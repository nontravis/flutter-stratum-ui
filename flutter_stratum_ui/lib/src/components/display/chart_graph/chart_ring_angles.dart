import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:meta/meta.dart';

/// The hole of a pie with one ring, as a share of the ring's diameter.
@internal
const double chartOneRingHole = 0.8;

/// The gap between slices of a pie with one ring, as a share of its side.
const double _oneRingGapShare = 0.03;

/// The thickness of each of two or three rings, as a share of the side.
const double _ringShare = 0.08;

/// The gap between two rings and between their slices, as a share of the side.
const double _gapShare = 0.023;

/// The least share of the drawn whole an item with no parts takes, so it never
/// shrinks to the gap beside it and vanishes.
const double _minShare = 0.03;

/// The angle an item takes with half the gap on each side, in turns, clockwise
/// from three o'clock.
@internal
class RingArc {
  const new({required this.start, required this.sweep});

  final double start;
  final double sweep;
}

/// The edges of one ring, as distances from the center.
@internal
class RingBand {
  const new({required this.inner, required this.outer});

  final double inner;
  final double outer;
}

/// A stretch along one ring: the item [index], or the empty place inside an
/// item with no parts when [index] is null.
@internal
class RingPlace {
  const new({required this.index, required this.value});

  final int? index;

  /// The value it draws by, in the unit of every other place on every ring.
  final double value;
}

/// The value each item of [levels] draws by.
///
/// An item with no parts takes its own, raised to the least share; one with
/// parts takes the sum of theirs. Parts that miss their item's value are scaled
/// to it first.
@internal
List<double> chartRingValues(ChartLevels levels) {
  final items = levels.items;
  final scaled = <double>[];
  for (final item in items) {
    final parent = item.parent;
    scaled.add(
      parent == null ? item.value.toDouble() : scaled[parent] * item.drawn,
    );
  }
  final least = _sumOf(scaled, levels.itemsOn(0)) * _minShare;
  final values = [for (final value in scaled) math.max(value, least)];
  // An item stands before its parts, so from the last one on they are ready.
  for (var index = items.length - 1; index >= 0; index--) {
    final children = items[index].children;
    if (children.isNotEmpty) values[index] = _sumOf(values, children);
  }
  return values;
}

/// Returns the arc of each item of [levels]; parts fill exactly their item's.
@internal
List<RingArc> chartRingArcs(ChartLevels levels) {
  final values = chartRingValues(levels);
  final total = _sumOf(values, levels.itemsOn(0));
  final arcs = <RingArc>[];
  var categoryStart = 0.0;
  final partStarts = <int, double>{};
  for (final (index, item) in levels.items.indexed) {
    final parent = item.parent;
    final start = parent == null ? categoryStart : partStarts[parent]!;
    final sweep = values[index] / total;
    if (parent == null) {
      categoryStart += sweep;
    } else {
      partStarts[parent] = start + sweep;
    }
    partStarts[index] = start;
    arcs.add(RingArc(start: start, sweep: sweep));
  }
  return arcs;
}

/// Returns the places along each ring of [levels], the outer one first; every
/// ring goes once around.
@internal
List<List<RingPlace>> chartRingPlaces(ChartLevels levels) {
  final values = chartRingValues(levels);
  RingPlace placeOf(int index) => RingPlace(index: index, value: values[index]);
  List<RingPlace> inside(RingPlace place) {
    final index = place.index;
    final children = index == null
        ? const <int>[]
        : levels.items[index].children;
    return children.isEmpty
        ? [RingPlace(index: null, value: place.value)]
        : [for (final child in children) placeOf(child)];
  }

  final rings = [
    [for (final index in levels.itemsOn(0)) placeOf(index)],
  ];
  while (rings.length < levels.depth) {
    rings.add([for (final place in rings.last) ...inside(place)]);
  }
  return rings;
}

/// Returns the band of each of [depth] rings, the outer one first, in a pie of
/// [side].
@internal
List<RingBand> chartRingBands(double side, int depth) {
  final radius = side / 2;
  if (depth == 1) {
    return [RingBand(inner: radius * chartOneRingHole, outer: radius)];
  }
  return [
    for (var ring = 0; ring < depth; ring++)
      RingBand(
        inner: radius - side * (ring * (_ringShare + _gapShare) + _ringShare),
        outer: radius - side * ring * (_ringShare + _gapShare),
      ),
  ];
}

/// Returns the gap between two slices, and between two rings, of a pie of
/// [side] with [depth] rings.
@internal
double chartRingGap(double side, int depth) =>
    side * (depth == 1 ? _oneRingGapShare : _gapShare);

double _sumOf(List<double> values, List<int> indexes) =>
    indexes.fold(0, (sum, index) => sum + values[index]);
