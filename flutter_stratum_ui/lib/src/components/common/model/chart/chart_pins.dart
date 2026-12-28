import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_pin.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/chart_pins.freezed.dart';

/// The [pins] of a line chart, with the [lines] they stand on and the plot's y
/// range [minY] to [maxY].
///
/// Internal: no barrel exports this file.
@valueModel
class ChartPins with _$ChartPins {
  const new({
    required this.pins,
    required this.lines,
    required this.minY,
    required this.maxY,
  });

  final List<ChartPin> pins;

  /// Each line the plot engine draws, in its order: the points' place from 0 at
  /// the period start to 1 at its end, and their value.
  final List<List<Offset>> lines;
  final double minY;
  final double maxY;

  /// Where [pin] stands, its x from 0 to 1 along the period and its y from 0
  /// at the top of the plot to 1 at the bottom.
  Offset placeOf(ChartPin pin) {
    final point = lines[pin.line][pin.point];
    return Offset(point.dx, (maxY - point.dy) / (maxY - minY));
  }

  /// The pins [t] of the way from [a] to [b], each point and the range moving
  /// as the plot engine moves them, so a pin stays on its line; the pins are
  /// [b]'s at once, as is a point [a] does not have.
  static ChartPins lerp(ChartPins a, ChartPins b, double t) => ChartPins(
    pins: b.pins,
    lines: [
      for (final (index, line) in b.lines.indexed)
        [
          for (final (place, point) in line.indexed)
            Offset.lerp(
              a.lines.elementAtOrNull(index)?.elementAtOrNull(place) ?? point,
              point,
              t,
            )!,
        ],
    ],
    minY: lerpDouble(a.minY, b.minY, t)!,
    maxY: lerpDouble(a.maxY, b.maxY, t)!,
  );
}
