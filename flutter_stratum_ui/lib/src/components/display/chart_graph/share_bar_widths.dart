import 'dart:math' as math;

import 'package:meta/meta.dart';

/// The narrowest a part draws while every part fits, in logical px.
const double _minPartWidth = 8;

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

/// Splits a row [width] px wide by [values], each finite and above zero.
///
/// A part whose share gives under 8 px takes 8, and the others give up that
/// room by their own shares. When 8 px each do not fit, the gap goes to 2 px;
/// when they still do not, every part takes one equal width.
@internal
ShareBarWidths shareBarWidths(
  List<double> values,
  double width, {
  double gap = 4,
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
        : _splitByShare(values, room),
    gap: drawnGap,
  );
}

/// Splits [room], which holds every part at the least width.
List<double> _splitByShare(List<double> values, double room) {
  final raised = <int>{};
  while (true) {
    final free = [
      for (var index = 0; index < values.length; index++)
        if (!raised.contains(index)) index,
    ];
    final left = room - raised.length * _minPartWidth;
    final sum = free.fold(0.0, (sum, index) => sum + values[index]);
    double widthOf(int index) => values[index] / sum * left;
    final under = free.where((index) => widthOf(index) < _minPartWidth);
    if (under.isEmpty) {
      return [
        for (var index = 0; index < values.length; index++)
          if (raised.contains(index)) _minPartWidth else widthOf(index),
      ];
    }
    raised.addAll(under.toList());
  }
}
