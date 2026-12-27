import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_diff.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_bar_item.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/bar_chart.stories.dart' as bar;
import 'package:stratum_ui_widgetbook/display/chart_arrow_diff.stories.dart'
    as arrow;
import 'package:stratum_ui_widgetbook/display/chart_bar_item.stories.dart'
    as item;
import 'package:stratum_ui_widgetbook/display/chart_legend.stories.dart'
    as legend;
import 'package:stratum_ui_widgetbook/display/line_chart.stories.dart' as line;
import 'package:stratum_ui_widgetbook/display/pie_chart.stories.dart' as pie;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

Future<void> _openGallery<T extends Widget>(
  WidgetTester tester,
  Component page, {
  String locale = 'en',
}) => openScenario<T>(
  tester,
  '${page.fullPath}/${StoryNames.example}',
  figmaExamplesScenarioName,
  toolbar: {
    'locale': {'name': locale},
  },
  catalog: [page],
);

Iterable<String> _captions(WidgetTester tester) => tester
    .widget<ExampleGallery>(find.byType(ExampleGallery))
    .examples
    .map((example) => example.caption);

Finder _inGallery(Finder finder) =>
    find.descendant(of: find.byType(ExampleGallery), matching: finder);

void main() {
  testWidgets('each chart page draws its own Figma examples in order', (
    tester,
  ) async {
    await _openGallery<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
    );
    expect(_captions(tester), [
      'Revenue over a month',
      'Visits this month, up to today',
    ]);

    await _openGallery<StratumBarChart>(tester, bar.StratumBarChartComponent);
    expect(_captions(tester), ['Visits by day', 'Profit and loss by month']);

    await _openGallery<StratumPieChart>(tester, pie.StratumPieChartComponent);
    expect(_captions(tester), ['Traffic by source', 'Spending by category']);

    await _openGallery<StratumChartBarItem>(
      tester,
      item.StratumChartBarItemComponent,
    );
    expect(_captions(tester), ['Steps against a daily goal']);

    await _openGallery<StratumChartArrowDiff>(
      tester,
      arrow.StratumChartArrowDiffComponent,
    );
    expect(_captions(tester), [
      'Sales, up on last month',
      'Returns, down on last month',
    ]);

    await _openGallery<StratumChartLegend>(
      tester,
      legend.StratumChartLegendComponent,
    );
    expect(_captions(tester), [
      'Revenue over a month',
      'Traffic by source',
      'Spending by category',
    ]);
  });

  testWidgets('both line charts mark a rise of 1.54 percent', (tester) async {
    await _openGallery<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
    );

    // One marker on each chart, and the revenue legend's value.
    expect(_inGallery(find.text('+1.54%')), findsNWidgets(3));
  });

  testWidgets('the revenue chart shows Buddhist years in Thai', (tester) async {
    await _openGallery<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
      locale: 'th',
    );

    expect(_inGallery(find.textContaining('2568')), findsWidgets);
    expect(_inGallery(find.textContaining('2025')), findsNothing);
  });

  testWidgets('each line chart draws its own data', (tester) async {
    await _openGallery<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
    );

    final charts = tester
        .widgetList<StratumLineChart>(find.byType(StratumLineChart))
        .toList();
    final expected = [
      (
        color: ColorEnum.blue,
        from: DateTime(2025, 3),
        to: DateTime(2025, 3, 31),
        today: null,
        points: {
          1: 0,
          2: 0,
          3: 8.1,
          5: 5.9,
          6: 8.1,
          8: 3.9,
          9: 5.9,
          10: 4.5,
          11: 5.9,
          13: 5.9,
          15: 3.1,
          16: 3.9,
          17: 2.3,
          18: 5.9,
          20: 3.9,
          21: 4.5,
          23: 4.5,
          24: 2.3,
          26: 5.8,
          29: 3.6,
          31: 8.3,
        },
      ),
      (
        color: ColorEnum.brand,
        from: DateTime(2026, 3),
        to: DateTime(2026, 3, 31),
        today: DateTime(2026, 3, 16),
        points: {
          1: 0,
          2: 8.1,
          3: 5.9,
          4: 8.1,
          5: 3.9,
          6: 5.9,
          7: 5.9,
          8: 3.1,
          9: 2.3,
          10: 5.9,
          11: 3.9,
          12: 4.5,
          13: 2.3,
          14: 5.8,
          15: 3.6,
          16: 8.3,
        },
      ),
    ];
    expect(charts, hasLength(expected.length));
    for (var index = 0; index < expected.length; index++) {
      final (:color, :from, :to, :today, :points) = expected[index];
      final chart = charts[index];
      final reason = 'line chart ${index + 1}';
      expect(chart.from, from, reason: reason);
      expect(chart.to, to, reason: reason);
      expect(chart.today, today, reason: reason);
      expect(chart.series.single.color, color, reason: reason);
      expect(
        [
          for (final point in chart.series.single.points)
            (point.date, point.value),
        ],
        [
          for (final MapEntry(key: day, :value) in points.entries)
            (DateTime(from.year, from.month, day), value),
        ],
        reason: reason,
      );
    }
  });

  testWidgets('each bar chart draws its own data', (tester) async {
    await _openGallery<StratumBarChart>(tester, bar.StratumBarChartComponent);

    const gain = ColorEnum.green;
    const loss = ColorEnum.red;
    final charts = tester
        .widgetList<StratumBarChart>(find.byType(StratumBarChart))
        .toList();
    final expected = [
      (
        from: DateTime(2026, 3, 9),
        to: DateTime(2026, 3, 15),
        bars: <(num, ColorEnum)>[
          for (final value in <num>[4, 6.5, 5, 8, 6, 9, 7.5])
            (value, ColorEnum.brand),
        ],
      ),
      (
        from: DateTime(2026),
        to: DateTime(2026, 12, 31),
        bars: <(num, ColorEnum)>[
          (4, gain),
          (-2.5, loss),
          (5.5, gain),
          (7, gain),
          (6, gain),
          (-4, loss),
          (5, gain),
          (7.5, gain),
          (-2, loss),
          (6.5, gain),
          (8, gain),
          (9.5, gain),
        ],
      ),
    ];
    expect(charts, hasLength(expected.length));
    for (var index = 0; index < expected.length; index++) {
      final (:from, :to, :bars) = expected[index];
      final chart = charts[index];
      final reason = 'bar chart ${index + 1}';
      expect(chart.from, from, reason: reason);
      expect(chart.to, to, reason: reason);
      expect(
        [for (final bar in chart.bars) (bar.value, bar.color ?? chart.color)],
        bars,
        reason: reason,
      );
    }
  });

  testWidgets('each pie draws its own shares', (tester) async {
    await _openGallery<StratumPieChart>(tester, pie.StratumPieChartComponent);

    expect(
      [
        for (final chart in tester.widgetList<StratumPieChart>(
          find.byType(StratumPieChart),
        ))
          [for (final slice in chart.slices) (slice.value, slice.color)],
      ],
      [
        [
          (40, ColorEnum.green),
          (25, ColorEnum.amber),
          (20, ColorEnum.red),
          (15, ColorEnum.blue),
        ],
        [(50, ColorEnum.blue), (30, ColorEnum.teal), (20, ColorEnum.violet)],
      ],
    );
  });

  testWidgets('a pie and its legend agree', (tester) async {
    await _openGallery<StratumPieChart>(tester, pie.StratumPieChartComponent);

    final slices = [
      for (final chart in tester.widgetList<StratumPieChart>(
        find.byType(StratumPieChart),
      ))
        ...chart.slices,
    ];
    final legends = tester.widgetList<StratumChartLegend>(
      _inGallery(find.byType(StratumChartLegend)),
    );
    expect(
      [
        for (final entry in legends) [entry.label, entry.color, entry.value],
      ],
      [
        for (final slice in slices)
          [slice.label, slice.color, '${slice.value}%'],
      ],
    );
  });

  for (final (locale, days) in const [
    (
      'en',
      [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ],
    ),
    (
      'th',
      [
        'วันจันทร์',
        'วันอังคาร',
        'วันพุธ',
        'วันพฤหัสบดี',
        'วันศุกร์',
        'วันเสาร์',
        'วันอาทิตย์',
      ],
    ),
  ]) {
    testWidgets('each step bar reads its day in $locale', (tester) async {
      final semantics = tester.ensureSemantics();
      await _openGallery<StratumChartBarItem>(
        tester,
        item.StratumChartBarItemComponent,
        locale: locale,
      );

      const percents = [80, 65, 100, 45, 90, 75, 60];
      final bars = find.byType(StratumChartBarItem);
      expect(bars, findsNWidgets(days.length));
      for (var day = 0; day < days.length; day++) {
        expect(
          tester.getSemantics(bars.at(day)),
          isSemantics(
            label: days[day],
            value: '${percents[day]}%',
            isSelected: day == days.length - 1,
          ),
        );
      }
      semantics.dispose();
    });
  }

  testWidgets('a fall shows a minus sign', (tester) async {
    await _openGallery<StratumChartArrowDiff>(
      tester,
      arrow.StratumChartArrowDiffComponent,
    );

    expect(find.text('+8.31%'), findsOneWidget);
    expect(find.text('−3.20%'), findsOneWidget);
  });
}
