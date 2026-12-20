import 'dart:ui' show Offset, Paint, RRect;

import 'package:flutter/rendering.dart' show RenderBox;

import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_test/flutter_test.dart';

/// The alpha of the focus ring painted under [subject], the last `drawDRRect`
/// of its first [StratumFocusBorder]; 0 while it paints none.
double focusRingAlpha(WidgetTester tester, Finder subject) {
  var alpha = 0.0;
  expect(
    tester.renderObject(
      find
          .descendant(of: subject, matching: find.byType(StratumFocusBorder))
          .first,
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        alpha = arguments.whereType<Paint>().single.color.a;
      }
      return true;
    }),
  );
  return alpha;
}

/// Whether the focus ring painted under [subject] stays inside the box it
/// wraps: its outer edge is the box's own edge and it paints a ring inside it.
bool focusRingIsInside(WidgetTester tester, Finder subject) {
  final box = tester.renderObject<RenderBox>(
    find
        .descendant(of: subject, matching: find.byType(StratumFocusBorder))
        .first,
  );
  RRect? outer;
  expect(
    box,
    paints..everything((method, arguments) {
      if (method == #drawDRRect) outer = arguments.whereType<RRect>().first;
      return true;
    }),
  );
  return outer != null && outer!.outerRect == Offset.zero & box.size;
}
