import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:meta/meta.dart';

/// The narrowest a part draws while every part fits, in logical px.
const double _minPartWidth = 8;

/// The gap between two parts and between two rows, in logical px.
@internal
const double shareBarGap = 4;

/// The gap once the parts do not fit at [_minPartWidth], in logical px.
const double _tightGap = 2;

/// The most of the row the gaps may take together.
const double _maxGapShare = 0.3;

/// The width of each part of a row, and the gap between two of them, in
/// logical px; together they fill the row.
@internal
class ShareBarWidths {
  const new({required this.widths, required this.gap});

  final List<double> widths;
  final double gap;
}

/// Where one item stands in its row, from the start side, in logical px.
@internal
class ShareSpan {
  const new({required this.start, required this.width});

  final double start;
  final double width;
}

/// The place of each item of a bar with rows, in the order of its levels, and
/// the one gap between neighbors in every row, in logical px.
@internal
class ShareRowWidths {
  const new({required this.items, required this.gap});

  final List<ShareSpan> items;
  final double gap;
}

/// Splits a row [width] px wide by [values], each finite and above zero.
///
/// A part whose share gives under 8 px takes 8, and the others give up that
/// room by their own shares. When 8 px each do not fit, the gap goes to 2 px;
/// when they still do not, every part takes one equal width.
@internal
ShareBarWidths shareBarWidths(
  List<double> values,
  double width, {
  double gap = shareBarGap,
}) {
  final count = values.length;
  if (count == 0) return ShareBarWidths(widths: const [], gap: gap);
  final gaps = count - 1;
  final least = count * _minPartWidth;
  double capped(double wanted) =>
      gaps == 0 ? wanted : math.min(wanted, width * _maxGapShare / gaps);
  var drawnGap = capped(gap);
  if (least + drawnGap * gaps > width) {
    drawnGap = capped(math.min(gap, _tightGap));
  }
  final room = width - drawnGap * gaps;
  return ShareBarWidths(
    widths: least > room
        ? List.filled(count, room / count)
        : _splitByShare(values, room, List.filled(count, _minPartWidth)),
    gap: drawnGap,
  );
}

/// The start and width of every item of [levels] in a bar [width] px wide.
///
/// The parts of an item fill exactly its width, so an item is at least as wide
/// as the least widths of its parts and the gaps between them. When those do
/// not fit, the gap shrinks in every row, then all items with no parts are
/// equal. While the items move, [drawn] holds the share each draws over.
@internal
ShareRowWidths shareRowWidths(
  ChartLevels levels,
  double width, {
  List<double>? drawn,
}) {
  final items = levels.items;
  final shares = drawn ?? [for (final item in items) item.drawn];
  // Down the bar, the items with no parts stand beside each other as one row.
  final ends = items.where((item) => item.children.isEmpty).length;
  final narrowest = shareBarWidths(List.filled(ends, 1), width);
  final gap = narrowest.gap;
  final least = _leastWidths(
    items,
    endWidth: math.min(
      _minPartWidth,
      narrowest.widths.firstOrNull ?? _minPartWidth,
    ),
    gap: gap,
  );
  final spans = List.filled(items.length, const ShareSpan(start: 0, width: 0));
  void fill(List<int> row, ShareSpan room) {
    if (row.isEmpty) return;
    final widths = _splitByShare(
      [for (final index in row) shares[index]],
      room.width - gap * (row.length - 1),
      [for (final index in row) least[index]],
    );
    var start = room.start;
    for (final (order, index) in row.indexed) {
      spans[index] = ShareSpan(start: start, width: widths[order]);
      start += widths[order] + gap;
    }
  }

  fill(levels.itemsOn(0), ShareSpan(start: 0, width: width));
  for (final (index, item) in items.indexed) {
    fill(item.children, spans[index]);
  }
  return ShareRowWidths(items: spans, gap: gap);
}

/// The gap between two rows of a bar [height] px high, never higher than a row.
@internal
double shareRowGap(double height, int rows, {double gap = shareBarGap}) =>
    math.min(gap, height / (2 * rows - 1));

/// The height of each row in a bar [height] px high.
@internal
double shareRowHeight(double height, int rows, {double gap = shareBarGap}) =>
    (height - shareRowGap(height, rows, gap: gap) * (rows - 1)) / rows;

/// The narrowest each of [items] draws: [endWidth] with no parts, else what
/// its parts and their gaps take.
List<double> _leastWidths(
  List<ChartLevelItem> items, {
  required double endWidth,
  required double gap,
}) {
  final least = List.filled(items.length, endWidth);
  // The parts of an item come after it, so their widths are known by then.
  for (var index = items.length - 1; index >= 0; index--) {
    final children = items[index].children;
    if (children.isEmpty) continue;
    least[index] = children.fold(
      gap * (children.length - 1),
      (sum, child) => sum + least[child],
    );
  }
  return least;
}

/// Splits [room], which holds every part at its [least] width, by [values].
List<double> _splitByShare(
  List<double> values,
  double room,
  List<double> least,
) {
  final raised = <int>{};
  while (true) {
    final free = [
      for (var index = 0; index < values.length; index++)
        if (!raised.contains(index)) index,
    ];
    final left = raised.fold(room, (left, index) => left - least[index]);
    final sum = free.fold(0.0, (sum, index) => sum + values[index]);
    double widthOf(int index) => values[index] / sum * left;
    final under = free.where((index) => widthOf(index) < least[index]);
    if (under.isEmpty) {
      return [
        for (var index = 0; index < values.length; index++)
          if (raised.contains(index)) least[index] else widthOf(index),
      ];
    }
    raised.addAll(under.toList());
  }
}
