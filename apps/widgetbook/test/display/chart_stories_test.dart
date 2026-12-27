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

  testWidgets('the visits chart ends at today', (tester) async {
    await _openGallery<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
    );

    final visits = tester
        .widgetList<StratumLineChart>(find.byType(StratumLineChart))
        .last;
    expect(visits.series.single.points.last.date, DateTime(2026, 3, 16));
    expect(visits.today, DateTime(2026, 3, 16));
  });

  testWidgets('a loss hangs below zero in red', (tester) async {
    await _openGallery<StratumBarChart>(tester, bar.StratumBarChartComponent);

    final months = tester
        .widgetList<StratumBarChart>(find.byType(StratumBarChart))
        .last
        .bars;
    expect(months, hasLength(12));
    for (var index = 0; index < months.length; index++) {
      final isLoss = const [1, 5, 8].contains(index);
      expect(months[index].value < 0, isLoss, reason: 'bar ${index + 1}');
      expect(
        months[index].color,
        isLoss ? ColorEnum.red : ColorEnum.green,
        reason: 'bar ${index + 1}',
      );
    }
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
