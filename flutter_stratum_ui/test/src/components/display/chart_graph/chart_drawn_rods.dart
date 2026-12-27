import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/donut_plot.dart';
import 'package:flutter_test/flutter_test.dart';

/// The rect each rod of the [BarChart] in the tree paints, in global
/// coordinates, in the order the engine draws them.
///
/// Reads what the engine paints, so a test can tell where a rod stands, not
/// only what the engine was told. A faint track behind a rod is not a rod and
/// is left out.
List<Rect> drawnRods(WidgetTester tester) {
  final leaf = find.descendant(
    of: find.byType(BarChart),
    matching: find.byWidgetPredicate(
      (widget) => widget is LeafRenderObjectWidget,
    ),
  );
  final box = tester.renderObject<RenderBox>(leaf);
  final canvas = TestRecordingCanvas();
  box.paint(TestRecordingPaintingContext(canvas), Offset.zero);
  final origin = box.localToGlobal(Offset.zero);
  return [
    for (final call in canvas.invocations)
      if (call.invocation.memberName == #drawRRect &&
          (call.invocation.positionalArguments.last as Paint).color.a > 0.5)
        (call.invocation.positionalArguments.first as RRect).outerRect.shift(
          origin,
        ),
  ];
}

/// What the chart engine paints now, one line for each shape: the call, its
/// bounds, and its color, in paint order.
///
/// Reads the paint calls of the one plot in the tree, an engine leaf or the
/// donut's own canvas, so a test can compare what is on screen with what a
/// fresh chart would paint.
List<String> paintedShapes(WidgetTester tester) {
  final donut = find.descendant(
    of: find.byType(DonutPlot),
    matching: find.byType(CustomPaint),
  );
  final leaf = donut.evaluate().isNotEmpty
      ? donut
      : find.byWidgetPredicate(
          (widget) => widget.runtimeType.toString().endsWith('ChartLeaf'),
        );
  final box = tester.renderObject<RenderBox>(leaf.first);
  final canvas = TestRecordingCanvas();
  box.paint(TestRecordingPaintingContext(canvas), Offset.zero);
  String describe(Object? argument) => switch (argument) {
    Path() => argument.getBounds().toString(),
    Paint() => argument.color.toString(),
    _ => argument.toString(),
  };
  return [
    for (final call in canvas.invocations)
      if ({
        #drawPath,
        #drawRRect,
        #drawArc,
        #drawCircle,
      }.contains(call.invocation.memberName))
        [
          call.invocation.memberName,
          ...call.invocation.positionalArguments.map(describe),
        ].join(' '),
  ];
}

/// Proves a data change shows its end value in one frame under the reduced
/// motion source ([app] or [platform]): after `host(0)` then `host(1)` and one
/// `pump`, the engine paints what a fresh `host(1)` paints; with no reduced
/// motion the same steps still paint the start.
Future<void> expectChangeJumpsToEnd(
  WidgetTester tester, {
  required Widget Function(
    int version, {
    required bool app,
    required bool platform,
  })
  host,
  required bool app,
  required bool platform,
}) async {
  await tester.pumpWidget(host(0, app: app, platform: platform));
  await tester.pumpWidget(host(1, app: app, platform: platform));
  await tester.pump();
  final shown = paintedShapes(tester);

  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(host(1, app: false, platform: false));
  final fresh = paintedShapes(tester);
  expect(shown, fresh, reason: 'reduced motion paints the end value at once');

  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(host(0, app: false, platform: false));
  await tester.pumpWidget(host(1, app: false, platform: false));
  await tester.pump();
  expect(
    paintedShapes(tester),
    isNot(fresh),
    reason: 'with motion the change has not arrived after one frame',
  );
}
