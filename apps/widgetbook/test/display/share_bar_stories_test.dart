import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SizedBox;
import 'package:stratum_ui_widgetbook/display/share_bar.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';
import '../support/variant_cells.dart';

final _page = stories.StratumShareBarComponent;
final _catalog = [_page];

/// The hues of the parts of a variant, in order.
const _hues = [
  ColorEnum.violet,
  ColorEnum.orange,
  ColorEnum.blue,
  ColorEnum.teal,
  ColorEnum.pink,
  ColorEnum.yellow,
];

/// The values Figma draws in a one-row bar, by the count of parts.
const _values = {
  2: [65, 35],
  3: [50, 30, 20],
  4: [35, 30, 20, 15],
  5: [35, 25, 20, 12, 8],
  6: [34, 26, 18, 12, 8, 2],
};

Future<void> _openExamples(WidgetTester tester) =>
    openScenario<StratumShareBar>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      catalog: _catalog,
    );

/// The opacity each legend entry of [bar] draws at, by its label.
Map<String, double?> _entryOpacities(
  WidgetTester tester,
  StratumShareBar bar,
) => {
  for (final entry in tester.widgetList<StratumChartLegend>(
    find.byType(StratumChartLegend),
  ))
    if (entry.controller == bar.controller)
      entry.label: tester
          .widget<RowLayout>(
            find
                .descendant(
                  of: find.byWidget(entry),
                  matching: find.byType(RowLayout),
                )
                .first,
          )
          .style
          ?.opacity,
};

void main() {
  testWidgets('the Variants story draws the 21 one-row Figma variants', (
    tester,
  ) async {
    final cells = await openFigmaCells(tester, _page);

    expect(cells, hasLength(21));
    expect(
      cells.first.caption,
      '📐 size=SMALL, 🚦 state=NORMAL, 🔢 part=2, 🔢 row=1 · 40002796:94045',
    );
    expect(
      cells.last.caption,
      '📐 size=LARGE, 🚦 state=LOADING, 🔢 part=--, 🔢 row=1 · 40002796:94190',
    );
    for (final cell in cells) {
      final values = variantValues(cell);
      final bar = tester.widget<StratumShareBar>(
        inCell(cell, find.byType(StratumShareBar)),
      );
      expect(bar.size?.name, values['size']!.toLowerCase());
      expect(bar.loading, values['state'] == 'LOADING', reason: cell.caption);
      if (values['state'] == 'NORMAL') {
        expect(
          [for (final share in bar.shares) share.color],
          _hues.take(int.parse(values['part']!)),
          reason: cell.caption,
        );
        expect(
          [for (final share in bar.shares) share.value],
          _values[int.parse(values['part']!)],
          reason: cell.caption,
        );
      } else if (values['state'] == 'EMPTY') {
        expect(bar.shares, isEmpty, reason: cell.caption);
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Example story draws the two Figma examples in order', (
    tester,
  ) async {
    await _openExamples(tester);

    expect(
      tester
          .widget<ExampleGallery>(find.byType(ExampleGallery))
          .examples
          .map((example) => example.caption),
      ['Spending this month', 'Spending on one category, as a bar'],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the spending example lights one part and its entry', (
    tester,
  ) async {
    await _openExamples(tester);
    await tester.pumpAndSettle();
    final [month, category] = tester
        .widgetList<StratumShareBar>(find.byType(StratumShareBar))
        .toList();
    const food = StratumChartPlace.slice(2);

    expect(month.size, WidgetSize.medium);
    expect(category.size, WidgetSize.large);
    expect(month.controller?.highlighted, isNull);
    expect(_entryOpacities(tester, month).values, [1, 1, 1, 1]);
    expect(category.controller?.highlighted, food);
    expect(_entryOpacities(tester, category), {
      'Rent': 0.4,
      'Family': 0.4,
      'Food': 1,
      'Travel': 0.4,
    });
    expect(find.text('March 2026'), findsOneWidget);
    expect(find.textContaining('4,800'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.textContaining('4,800')).dy,
      lessThan(tester.getTopLeft(find.byWidget(category)).dy),
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(
      tester.getTopLeft(find.byWidget(category)) + const Offset(8, 8),
    );
    await tester.pumpAndSettle();
    expect(category.controller?.highlighted, const StratumChartPlace.slice(0));
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();

    expect(category.controller?.highlighted, food);
    await tester.pumpWidget(const SizedBox());
  });
}
