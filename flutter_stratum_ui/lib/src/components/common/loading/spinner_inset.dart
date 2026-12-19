import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// The line width [line] limited to what a box of [side] holds.
double fittedSpinnerLine(double line, double side) => math.min(line, side);

/// The inset of an arc, ring, or pie drawn in a box of [side].
///
/// [inset] wins when set, else [design]; the result leaves a diameter of at
/// least [line], so the drawn shape never inverts.
double fittedSpinnerInset({
  required double? inset,
  required double design,
  required double side,
  required double line,
}) {
  final room = (side - fittedSpinnerLine(line, side)) / 2;
  return math.min(inset ?? design, room);
}

/// The inset of the outcome disc in a box of [side]: always the theme's
/// `space.5xs`, whatever inset the arc, ring, and pie take.
double fittedSpinnerDiscInset({
  required StratumTheme theme,
  required double side,
}) => math.min(theme.space.xs5, side / 2);

/// The theme space token the Figma Spinner set binds to the inset of [step]:
/// none at extra-tiny, `space.5xs` at tiny, `space.4xs` above.
double spinnerStepInset(StratumTheme theme, WidgetSize step) => switch (step) {
  WidgetSize.extraTiny => 0,
  WidgetSize.tiny => theme.space.xs5,
  WidgetSize.small ||
  WidgetSize.medium ||
  WidgetSize.large ||
  WidgetSize.huge ||
  WidgetSize.extraHuge => theme.space.xs4,
};
