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

/// How many rows the shares of [bar] go down.
int _depthOf(StratumShareBar bar) =>
    bar.shares.any((share) => share.parts.any((part) => part.parts.isNotEmpty))
    ? 3
    : bar.shares.any((share) => share.parts.isNotEmpty)
    ? 2
    : 1;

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
  testWidgets('the Variants story draws the 27 Figma variants', (tester) async {
    final cells = await openFigmaCells(tester, _page);

    expect(cells, hasLength(27));
    expect(
      cells.first.caption,
      '📐 size=SMALL, 🚦 state=NORMAL, 🔢 part=2, 🔢 row=1 · 40002796:94045',
    );
    expect(
      cells.last.caption,
      '📐 size=LARGE, 🚦 state=NORMAL, 🔢 part=3, 🔢 row=2 · 40002809:493055',
    );
    for (final cell in cells) {
      final values = variantValues(cell);
      final bar = tester.widget<StratumShareBar>(
        inCell(cell, find.byType(StratumShareBar)),
      );
      expect(bar.size?.name, values['size']!.toLowerCase());
      expect(bar.loading, values['state'] == 'LOADING', reason: cell.caption);
      if (values['row'] != '1') {
        continue;
      }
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

  testWidgets('the Variants story draws one cell for each variant with rows, '
      'holding the part Figma picks', (tester) async {
    final cells = [
      for (final cell in await openFigmaCells(tester, _page))
        if (variantValues(cell)['row'] != '1') cell,
    ];

    expect(
      [for (final cell in cells) cell.caption.split(' · ').last],
      [
        '40002809:493007',
        '40002809:493031',
        '40002809:493079',
        '40002809:493103',
        '40002809:493127',
        '40002809:493055',
      ],
    );
    const eatingOut = StratumChartPlace.slice(0, part: 1);
    for (final cell in cells) {
      final values = variantValues(cell);
      final bar = tester.widget<StratumShareBar>(
        inCell(cell, find.byType(StratumShareBar)),
      );
      expect(bar.size?.name, values['size']!.toLowerCase());
      expect(
        [for (final share in bar.shares) share.color],
        [ColorEnum.blue, ColorEnum.teal, ColorEnum.violet],
        reason: cell.caption,
      );
      expect(_depthOf(bar), int.parse(values['row']!), reason: cell.caption);
      expect(
        bar.controller?.highlighted,
        values['state'] == 'HOVERED' ? eatingOut : null,
        reason: cell.caption,
      );
      expect(
        bar.controller?.selected,
        values['state'] == 'SELECTED' ? eatingOut : null,
        reason: cell.caption,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground bar is read-only until selectable is on', (
    tester,
  ) async {
    await openStory<StratumShareBar>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'periodLabel': 'Sample word'},
      catalog: _catalog,
    );
    final readOnly = tester.widget<StratumShareBar>(
      find.byType(StratumShareBar),
    );
    expect(readOnly.onSelectionChanged, isNull);
    expect(readOnly.periodLabel, 'March 2026');

    await openStory<StratumShareBar>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'selectable': 'true'},
      catalog: _catalog,
    );
    await tester.tapAt(tester.getCenter(find.byType(StratumShareBar)));
    await tester.pumpAndSettle();

    expect(find.textContaining('onSelectionChanged called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Example story draws the three Figma examples in order', (
    tester,
  ) async {
    await _openExamples(tester);

    expect(
      tester
          .widget<ExampleGallery>(find.byType(ExampleGallery))
          .examples
          .map((example) => example.caption),
      [
        'Spending this month',
        'Spending on one category, as a bar',
        'Spending by category and detail, as a bar',
      ],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the spending example lights one part and its entry', (
    tester,
  ) async {
    await _openExamples(tester);
    await tester.pumpAndSettle();
    final [month, category, _] = tester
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
    // This card and the one of the example below name the month.
    expect(find.text('March 2026'), findsNWidgets(2));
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

  testWidgets('the nested example lights Eating out and Food', (tester) async {
    await _openExamples(tester);
    await tester.pumpAndSettle();
    final detail = tester
        .widgetList<StratumShareBar>(find.byType(StratumShareBar))
        .last;

    expect(
      detail.controller?.highlighted,
      const StratumChartPlace.slice(0, part: 1),
    );
    expect(_depthOf(detail), 2);
    expect(_entryOpacities(tester, detail), {
      'Food': 1,
      'Travel': 0.4,
      'Bills': 0.4,
    });
    expect(find.textContaining('4,080'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
