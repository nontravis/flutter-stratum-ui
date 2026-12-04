import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/src.dart';

/// The line width [line] limited to what a box of [side] holds.
double fittedSpinnerLine(double line, double side) => math.min(line, side);

/// The inset of a spinner of [step] drawn in a box of [side].
///
/// [inset] wins when set, else the design's inset for [step]; the result
/// leaves a diameter of at least [line], so the drawn shape never inverts.
double fittedSpinnerInset({
  required StratumTheme theme,
  required WidgetSize step,
  required double? inset,
  required double side,
  double line = 0,
}) {
  final wanted = inset ?? _designInset(theme, step);
  final room = (side - fittedSpinnerLine(line, side)) / 2;
  return math.min(wanted, room);
}

/// The design's inset of [step]: a theme space token at the large step, the
/// step's own length elsewhere.
double _designInset(StratumTheme theme, WidgetSize step) => switch (step) {
  WidgetSize.large || WidgetSize.huge => theme.space.xs4,
  WidgetSize.extraTiny ||
  WidgetSize.tiny ||
  WidgetSize.small ||
  WidgetSize.medium ||
  WidgetSize.extraHuge => StratumSpinnerMetrics.of(step).inset ?? 0,
};
