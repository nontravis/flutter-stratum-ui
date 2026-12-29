import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_mark.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/sparkline.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/trend_text.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SizedBox;
import 'package:stratum_ui_widgetbook/display/trend_text.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';
import '../support/variant_cells.dart';

final _page = stories.StratumTrendTextComponent;
final _catalog = [_page];

void main() {
  testWidgets('the Variants story draws the 45 Figma variants', (tester) async {
    final cells = await openFigmaCells(tester, _page);

    expect(cells, hasLength(45));
    expect({for (final cell in cells) cell.caption}, hasLength(45));
    expect(
      cells.first.caption,
      '🕶️ style=GHOST, 📐 size=14, 🌈 color=POSITIVE, 🚦 state=NORMAL · '
      '40002796:68701',
    );
    for (final cell in cells) {
      final values = variantValues(cell);
      final reason = cell.caption;
      final trend = tester.widget<StratumTrendText>(
        inCell(cell, find.byType(StratumTrendText)),
      );
      expect(trend.style.name, values['style']!.toLowerCase(), reason: reason);
      expect('${trend.fontSize.value.toInt()}', values['size'], reason: reason);
      expect(
        trend.trendColor.name,
        values['color']!.toLowerCase(),
        reason: reason,
      );
      expect(trend.loading, values['state'] == 'LOADING', reason: reason);
      expect(
        trend.number.value == null,
        values['state'] == 'NO_DATA',
        reason: reason,
      );
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes every knob to the trend', (tester) async {
    await openStory<StratumTrendText>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {
        'number': 'Loss',
        'values': 'Falling',
        'mark': 'arrow',
        'note': 'Long',
        'semanticsLabel': 'Sample word',
        'trendColor': 'negative',
        'fontSize': '12',
        'style': 'subtle',
        'loading': 'true',
        'themeMode': 'dark',
        'customStyle': 'Card',
      },
      catalog: _catalog,
    );

    final trend = tester.widget<StratumTrendText>(
      find.byType(StratumTrendText),
    );
    expect(trend.number.value, -10);
    expect(trend.values.last, lessThan(trend.values.first));
    expect(trend.mark, StratumTrendMark.arrow);
    expect(trend.note, 'vs the same period of last year');
    expect(trend.semanticsLabel, '10 percent better than last month');
    expect(trend.trendColor, StratumTrendColor.negative);
    expect(trend.fontSize, FontSize.s12);
    expect(trend.style, StratumTrendTextStyle.subtle);
    expect(trend.loading, isTrue);
    expect(trend.themeMode?.name, 'dark');
    expect(trend.customStyle?.backgroundColor, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground starts in the neutral color of the widget', (
    tester,
  ) async {
    await openStory<StratumTrendText>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumTrendText>(find.byType(StratumTrendText)).trendColor,
      StratumTrendColor.neutral,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Example gallery shows the Figma examples in Figma order', (
    tester,
  ) async {
    await openScenario<StratumTrendText>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      catalog: _catalog,
    );

    expect(
      [
        for (final example
            in tester
                .widget<ExampleGallery>(find.byType(ExampleGallery))
                .examples)
          example.caption,
      ],
      ['Revenue this month', 'Costs went up', 'Sales by product'],
    );
    expect(
      [
        for (final trend in tester.widgetList<StratumTrendText>(
          find.byType(StratumTrendText),
        ))
          (trend.number.value, trend.trendColor),
      ],
      [(12, StratumTrendColor.positive), (8, StratumTrendColor.negative)],
    );
    final lines = find.byWidgetPredicate(
      (widget) => widget is StratumSparkline && widget.customWidth == 64,
    );
    expect(lines, findsNWidgets(3));
    expect(
      {for (var i = 0; i < 3; i++) tester.getTopLeft(lines.at(i)).dx},
      hasLength(1),
      reason: 'the lines stand in one column',
    );
    final amounts = find.byWidgetPredicate(
      (widget) =>
          widget is StratumNumberText && widget.fontSize == FontSize.s14,
    );
    expect(amounts, findsNWidgets(4));
    expect(
      {
        for (var i = 0; i < 4; i++)
          tester.getTopRight(amounts.at(i)).dx.round(),
      },
      hasLength(1),
      reason: 'the amounts end at one edge',
    );
    await tester.pumpWidget(const SizedBox());
  });
}
