import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:meta/meta.dart';

/// Where the card stands: [beside] the item at the plot's top, [above] the
/// plot, centered on the item, or [aboveOrBelow] it, never over a plot too low
/// to share.
@internal
enum ChartCardPlace { beside, above, aboveOrBelow }

/// Above on touch, where a finger covers the item, and on a compact chart;
/// else beside.
@internal
ChartCardPlace chartCardPlaceOf(
  ChartReadSource source,
  StratumChartLayout layout,
) => source == ChartReadSource.touch || layout == StratumChartLayout.compact
    ? ChartCardPlace.above
    : ChartCardPlace.beside;

/// Returns the top-left corner of a card of size [card]; every box is in the
/// overlay's space, so right-to-left text has mirrored [anchor] and [pinned]
/// already.
///
/// A card beside the item keeps [gap] px off [anchor], on its end side in the
/// first half of [plot] and on its start side in the second. A card above
/// touches the plot, and with no room over it in [safeArea] moves into the plot
/// on the side with more room. A card above or below keeps [gap] px off the
/// plot, and with room on neither side takes the wider one. Beside the item, a
/// card that would cover [pinned] takes the other side when that one is clear.
/// It stays between the sides of [chart] and inside [safeArea]; one wider than
/// either starts at the start edge.
@internal
Offset placeChartCard({
  required ChartCardPlace place,
  required Rect chart,
  required Rect plot,
  required Rect anchor,
  required Size card,
  required Rect safeArea,
  required double gap,
  Rect? pinned,
  bool isRtl = false,
}) {
  Offset inside(double x, double y) {
    final inChart = _slide(
      x,
      card.width,
      chart.left,
      chart.right,
      startsAtMax: isRtl,
    );
    return Offset(
      _slide(
        inChart,
        card.width,
        safeArea.left,
        safeArea.right,
        startsAtMax: isRtl,
      ),
      _slide(y, card.height, safeArea.top, safeArea.bottom),
    );
  }

  if (place == ChartCardPlace.aboveOrBelow) {
    final above = plot.top - gap - card.height;
    final below = plot.bottom + gap;
    final roomAbove = above - safeArea.top;
    final roomBelow = safeArea.bottom - below - card.height;
    final isAbove = roomAbove >= 0 || roomAbove >= roomBelow;
    return inside(anchor.center.dx - card.width / 2, isAbove ? above : below);
  }

  final top = plot.top - card.height;
  final isAbove = place == ChartCardPlace.above;
  if (isAbove && top >= safeArea.top) {
    return inside(anchor.center.dx - card.width / 2, top);
  }

  Offset beside({required bool onRight}) => inside(
    onRight ? anchor.right + gap : anchor.left - gap - card.width,
    plot.top,
  );
  final onRight = _hasMoreRoomOnRight(
    isAbove ? chart.intersect(safeArea) : plot,
    anchor,
    isRtl: isRtl,
  );
  final preferred = beside(onRight: onRight);
  if (pinned == null || !(preferred & card).overlaps(pinned)) return preferred;
  final other = beside(onRight: !onRight);
  return (other & card).overlaps(pinned) ? preferred : other;
}

/// How far two rooms may differ, in px, and still count as equal.
const double _roomTolerance = 0.01;

/// Whether [bounds] leaves more room to the right of [anchor] than to its left;
/// with the same room the start side counts as the wider one.
bool _hasMoreRoomOnRight(Rect bounds, Rect anchor, {required bool isRtl}) {
  final lead = (bounds.right - anchor.right) - (anchor.left - bounds.left);
  return lead.abs() < _roomTolerance ? isRtl : lead > 0;
}

/// [start] slid until [extent] fits between [min] and [max]; what does not fit
/// starts at [min], or ends at [max] when [startsAtMax].
double _slide(
  double start,
  double extent,
  double min,
  double max, {
  bool startsAtMax = false,
}) {
  final last = max - extent;
  if (last < min) return startsAtMax ? last : min;
  return start.clamp(min, last);
}
