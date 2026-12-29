import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar_plot.dart';
import 'package:flutter_test/flutter_test.dart';

/// The parts a share bar draws, each with its color, in the order drawn; the
/// one bar on the page, or the one inside [bar].
List<(RRect, Color)> shareBarParts(WidgetTester tester, {Finder? bar}) {
  final plot = find.byType(ShareBarPlot);
  final parts = <(RRect, Color)>[];
  expect(
    tester.renderObject(
      find.descendant(
        of: bar == null ? plot : find.descendant(of: bar, matching: plot),
        matching: find.byType(CustomPaint),
      ),
    ),
    paints..everything((method, arguments) {
      if (method == #drawRRect) {
        parts.add((arguments[0] as RRect, (arguments[1] as Paint).color));
      }
      return true;
    }),
  );
  return parts;
}
