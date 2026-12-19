import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/fl_chart_adapter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chart_drawn_rods.dart';

List<String> _exportLines(String path) =>
    File(path)
        .readAsLinesSync()
        .where((line) => line.startsWith('export '))
        .toList();

void main() {
  test('chart barrel exports no engine file', () {
    final lines = [
      ..._exportLines(
        'lib/src/components/display/chart_graph/chart_graph.dart',
      ),
      ..._exportLines('lib/src/components/display/display.dart'),
    ];

    expect(lines, isNotEmpty);
    expect(lines.where((line) => line.contains('engine/')), isEmpty);
    expect(lines.where((line) => line.contains('fl_chart')), isEmpty);
  });

  testWidgets('adapter builds an empty line plot', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 200,
          height: 100,
          child: linePlot(
            series: const [],
            minY: 0,
            maxY: 1,
            duration: Duration.zero,
            curve: Curves.easeInOutSine,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('adapter turns touch off', (tester) async {
    const color = Color(0xFF2196F3);
    final plots = <Widget>[
      linePlot(
        series: const [
          LinePlotSeries(points: [Offset(0, 1), Offset(1, 2)], color: color),
        ],
        minY: 0,
        maxY: 3,
        duration: Duration.zero,
        curve: Curves.easeInOutSine,
      ),
      barPlot(
        bars: const [
          BarPlotBar(value: 1, color: color),
          BarPlotBar(value: 2, color: color),
        ],
        rodWidth: 12,
        radius: 4,
        minY: 0,
        maxY: 3,
        duration: Duration.zero,
        curve: Curves.easeInOutSine,
      ),
      piePlot(
        values: const [1, 2],
        colors: const [color, Color(0xFFE91E63)],
        centerRadius: 40,
        ringWidth: 20,
        gap: 4,
        cornerRadius: 4,
        duration: Duration.zero,
        curve: Curves.easeInOutSine,
      ),
    ];

    for (final plot in plots) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: SizedBox(width: 200, height: 200, child: plot)),
        ),
      );

      switch (plot) {
        case LineChart(:final data):
          expect(data.lineTouchData.enabled, isFalse);
          expect(data.lineTouchData.handleBuiltInTouches, isFalse);
        case BarChart(:final data):
          expect(data.barTouchData.enabled, isFalse);
          expect(data.barTouchData.handleBuiltInTouches, isFalse);
        case PieChart(:final data):
          expect(data.pieTouchData.enabled, isFalse);
        default:
          fail('unexpected plot');
      }

      final center = tester.getCenter(find.byWidget(plot));
      await tester.tapAt(center);
      await tester.pump();
      await tester.dragFrom(center, const Offset(40, 0));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('adapter draws bars from the zero row, centered in equal '
      'slots', (tester) async {
    const color = Color(0xFF2196F3);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            height: 100,
            child: barPlot(
              bars: const [
                BarPlotBar(value: 6, color: color),
                BarPlotBar(value: -4, color: color),
              ],
              rodWidth: 12,
              radius: 4,
              minY: -10,
              maxY: 10,
              duration: Duration.zero,
              curve: Curves.easeInOutSine,
            ),
          ),
        ),
      ),
    );

    final plot = tester.getRect(find.byType(BarChart));
    final zeroRow = plot.top + plot.height / 2;
    final rods = drawnRods(tester);
    expect(rods, hasLength(2));
    expect(rods[0].bottom, closeTo(zeroRow, 0.01));
    expect(rods[0].top, closeTo(plot.top + plot.height * 0.2, 0.01));
    expect(rods[1].top, closeTo(zeroRow, 0.01));
    expect(rods[1].bottom, closeTo(plot.top + plot.height * 0.7, 0.01));
    for (var i = 0; i < rods.length; i++) {
      expect(
        rods[i].center.dx,
        closeTo(plot.left + plot.width * (i + 0.5) / 2, 0.01),
        reason: 'rod $i',
      );
    }
  });

  testWidgets('adapter fills a line area down to zero', (tester) async {
    const color = Color(0xFF2196F3);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 200,
          height: 100,
          child: linePlot(
            series: const [
              LinePlotSeries(
                points: [Offset(0, -4), Offset(1, 6)],
                color: color,
                showArea: true,
              ),
            ],
            minY: -10,
            maxY: 10,
            duration: Duration.zero,
            curve: Curves.easeInOutSine,
          ),
        ),
      ),
    );

    final area = tester
        .widget<LineChart>(find.byType(LineChart))
        .data
        .lineBarsData
        .single
        .belowBarData;
    expect(area.applyCutOffY, isTrue);
    expect(area.cutOffY, 0);
  });

  testWidgets('adapter builds an empty bar plot', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 200,
          height: 100,
          child: barPlot(
            bars: const [],
            rodWidth: 12,
            radius: 4,
            minY: 0,
            maxY: 1,
            duration: Duration.zero,
            curve: Curves.easeInOutSine,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<BarChart>(find.byType(BarChart)).data.barGroups,
      isEmpty,
    );
  });

  testWidgets('adapter builds an empty pie plot', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 200,
          height: 100,
          child: piePlot(
            values: const [],
            colors: const [],
            centerRadius: 40,
            ringWidth: 20,
            gap: 4,
            cornerRadius: 4,
            duration: Duration.zero,
            curve: Curves.easeInOutSine,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<PieChart>(find.byType(PieChart)).data.sections,
      isEmpty,
    );
  });

  test('slice color falls back to the last color', () {
    const colors = [Color(0xFF111111), Color(0xFF222222)];

    expect(sliceColor(colors, 0), colors[0]);
    expect(sliceColor(colors, 5), colors[1]);
  });
}
