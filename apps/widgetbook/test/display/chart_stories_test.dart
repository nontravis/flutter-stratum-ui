import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_curve.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_detail.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_diff.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_bar_item.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_value_rows.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
// The package brings fl_chart, and only its bars show how far one fades.
// ignore: depend_on_referenced_packages
import 'package:fl_chart/fl_chart.dart' show BarChart;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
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
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/kit/variants_grid.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';
import '../support/variant_cells.dart';

/// The Figma variants of one pie: its slices, and the node of each look.
class _PieExample {
  const _PieExample({
    required this.number,
    required this.values,
    required this.hues,
    required this.normal,
    required this.hovered,
    required this.selected,
  });

  final int number;
  final List<int> values;
  final List<ColorEnum> hues;
  final String? normal;
  final List<String> hovered;
  final List<String> selected;
}

const _pieExamples = [
  _PieExample(
    number: 1,
    values: [20, 20, 20, 20, 20],
    hues: [
      ColorEnum.red,
      ColorEnum.green,
      ColorEnum.amber,
      ColorEnum.blue,
      ColorEnum.teal,
    ],
    normal: '40000548:331',
    hovered: [
      '40002796:61707',
      '40002796:61726',
      '40002796:61745',
      '40002796:61764',
      '40002796:61783',
    ],
    selected: [
      '40002796:61802',
      '40002796:61821',
      '40002796:61840',
      '40002796:61859',
      '40002796:61878',
    ],
  ),
  _PieExample(
    number: 2,
    values: [50, 30, 20],
    hues: [ColorEnum.blue, ColorEnum.teal, ColorEnum.violet],
    normal: '40001321:301078',
    hovered: ['40002796:61897', '40002796:61914', '40002796:61931'],
    selected: ['40002796:61948', '40002796:61965', '40002796:61982'],
  ),
  _PieExample(
    number: 3,
    values: [40, 25, 20, 15],
    hues: [ColorEnum.green, ColorEnum.amber, ColorEnum.red, ColorEnum.blue],
    normal: '40001321:301087',
    hovered: [
      '40002796:61999',
      '40002796:62017',
      '40002796:62035',
      '40002796:62053',
    ],
    selected: [
      '40002796:62071',
      '40002796:62089',
      '40002796:62107',
      '40002796:62125',
    ],
  ),
  _PieExample(
    number: 4,
    values: [25, 20, 18, 15, 12, 10],
    hues: [
      ColorEnum.blue,
      ColorEnum.teal,
      ColorEnum.violet,
      ColorEnum.green,
      ColorEnum.amber,
      ColorEnum.red,
    ],
    normal: '40001321:301097',
    hovered: [
      '40002796:62143',
      '40002796:62163',
      '40002796:62183',
      '40002796:62203',
      '40002796:62223',
      '40002796:62243',
    ],
    selected: [
      '40002796:62263',
      '40002796:62283',
      '40002796:62303',
      '40002796:62323',
      '40002796:62343',
      '40002796:62363',
    ],
  ),
  _PieExample(
    number: 5,
    values: [70, 30],
    hues: [ColorEnum.brand, ColorEnum.teal],
    normal: '40001321:301109',
    hovered: ['40002796:62383', '40002796:62399'],
    selected: ['40002796:62415', '40002796:62431'],
  ),
];

/// The sum of the slices of [chart].
num _total(StratumPieChart chart) =>
    chart.slices.fold<num>(0, (sum, slice) => sum + slice.value);

/// The parts of each slice of [chart], each as its label and value.
List<List<String>> _partValues(StratumPieChart chart) => [
  for (final slice in chart.slices)
    [for (final part in slice.parts) '${part.label} ${part.value}'],
];

/// How many rings [chart] draws.
int _depth(StratumPieChart chart) {
  final parts = chart.slices.expand((slice) => slice.parts);
  if (parts.isEmpty) return 1;
  return parts.any((part) => part.parts.isNotEmpty) ? 3 : 2;
}

/// The caption of each Figma variant with more than one ring.
const _ringCaptions = [
  '🚦 state=NORMAL, 🔖 example=1, 🔢 ring=2 · 40002796:73395',
  '🚦 state=HOVERED, 🔖 example=1, 🔖 slice=1, 🔢 ring=2 · 40002796:73432',
  '🚦 state=SELECTED, 🔖 example=1, 🔖 slice=1, 🔢 ring=2 · 40002796:73469',
  '🚦 state=NORMAL, 🔖 example=2, 🔢 ring=2 · 40002796:73506',
  '🚦 state=HOVERED, 🔖 example=2, 🔖 slice=2, 🔢 ring=2 · 40002796:73545',
  '🚦 state=SELECTED, 🔖 example=2, 🔖 slice=2, 🔢 ring=2 · 40002796:73584',
  '🚦 state=NORMAL, 🔖 example=1, 🔢 ring=3 · 40002796:73623',
];

/// How opaque each legend entry tied to [controller] draws, in entry order.
List<double> _entryOpacities(
  WidgetTester tester,
  StratumChartController controller,
) {
  final entries = find.byWidgetPredicate(
    (widget) => widget is StratumChartLegend && widget.controller == controller,
  );
  return [
    for (var entry = 0; entry < entries.evaluate().length; entry++)
      tester
              .widgetList<Opacity>(
                find.descendant(
                  of: entries.at(entry),
                  matching: find.byType(Opacity),
                ),
              )
              .firstOrNull
              ?.opacity ??
          1,
  ];
}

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

/// The hue of each value the Figma color property takes.
final _figmaColors = <String, ColorEnum>{
  for (final color in ColorEnum.values) color.name.toUpperCase(): color,
  '🔴 NEGATIVE': ColorEnum.red,
  '🟢 POSITIVE': ColorEnum.green,
  '🟡 WARNING': ColorEnum.amber,
};

Finder _arrowIn(VariantCell cell) => inCell(
  cell,
  find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint &&
        widget.painter.runtimeType.toString() == '_ArrowPainter',
  ),
);

final Finder _cards = find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString() == 'ChartCard',
);

/// The words of each card on screen, top to bottom.
List<List<String>> _cardWords(WidgetTester tester) => [
  for (var card = 0; card < _cards.evaluate().length; card++)
    [
      for (final text in tester.widgetList<RichText>(
        find.descendant(of: _cards.at(card), matching: find.byType(RichText)),
      ))
        text.text.toPlainText(),
    ],
];

/// Scrolls to each chart a controller reads, in page order, and returns the
/// words of the cards on screen with it: a chart out of sight draws none.
Future<List<List<List<String>>>> _cardsInTurn<T extends Widget>(
  WidgetTester tester,
  StratumChartController? Function(T chart) controllerOf,
) async {
  final charts = tester
      .widgetList<T>(find.byType(T))
      .where((chart) => controllerOf(chart) != null)
      .toList();
  return [
    for (final chart in charts) await _cardsAt(tester, find.byWidget(chart)),
  ];
}

Future<List<List<String>>> _cardsAt(WidgetTester tester, Finder chart) async {
  await tester.ensureVisible(chart);
  await tester.pumpAndSettle();
  return _cardWords(tester);
}

Future<void> _expectTapBesideDrag<T extends Widget>(
  WidgetTester tester,
  Component page,
) async {
  await openAccessibilityScenario<T>(tester, page, StoryNames.keyboardAndFocus);

  expect(find.textContaining('Drag sideways'), findsOneWidget);
  expect(find.textContaining('Tap the'), findsOneWidget);
}

/// Rests a mouse on the middle of the Playground's chart and expects the
/// report of the callback.
Future<void> _expectHighlightReport<T extends Widget>(
  WidgetTester tester,
  Component page,
) async {
  await openStory<T>(
    tester,
    '${page.fullPath}/${StoryNames.playground}',
    catalog: [page],
  );
  expect(find.text('onHighlightChanged called'), findsNothing);

  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(find.byType(T)));
  await tester.pump();

  expect(find.text('onHighlightChanged called'), findsOneWidget);
}

/// Taps the Playground's chart with the helper knob `selectable` on and expects
/// the report of the callback.
Future<void> _expectSelectionReport<T extends Widget>(
  WidgetTester tester,
  Component page,
) async {
  await openStory<T>(
    tester,
    '${page.fullPath}/${StoryNames.playground}',
    knobs: {'selectable': 'true'},
    catalog: [page],
  );

  await tester.tapAt(tester.getCenter(find.byType(T)));
  await tester.pumpAndSettle();

  expect(find.textContaining('onSelectionChanged called'), findsOneWidget);
}

/// Long enough for a fade and a scroll, on a page that never settles.
const _oneSecond = Duration(seconds: 1);

void main() {
  testWidgets("each line example shows its item's card with Figma's words", (
    tester,
  ) async {
    await _openGallery<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
    );

    final cards = await _cardsInTurn<StratumLineChart>(
      tester,
      // The revenue chart has a controller for its legend, and reads nothing.
      (chart) =>
          chart.controller?.highlighted == null ? null : chart.controller,
    );

    expect(cards, hasLength(4));
    expect(
      cards[0],
      contains(equals(['Mar 21, 2026', 'Revenue', '4.4', '+33.33%'])),
    );
    expect(
      cards[1],
      contains(
        equals([
          'Mar 13, 2026',
          'Sales',
          '5.9',
          'Latte',
          '38 cups',
          'Croissant',
          '21 pcs',
        ]),
      ),
    );
    expect(cards[2], contains(equals(['Mar 22, 2026', 'Revenue', '4.5'])));
    expect(cards[3], contains(equals(['Mar 18, 2026', 'Balance', r'$500'])));
  });

  testWidgets('the rows of a day with its own detail fill its card', (
    tester,
  ) async {
    await _openGallery<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
    );
    await _cardsAt(
      tester,
      find.byWidgetPredicate(
        (widget) =>
            widget is StratumLineChart && widget.tooltip?.slotBuilder != null,
      ),
    );
    final card = find.ancestor(of: find.text('Latte'), matching: _cards);
    Rect inCard(Finder matching) =>
        tester.getRect(find.descendant(of: card, matching: matching));
    final mark = inCard(find.byKey(const ValueKey('chart-card-swatch')));

    for (final name in ['Latte', 'Croissant']) {
      expect(
        inCard(find.text(name)).left,
        moreOrLessEquals(mark.left),
        reason: name,
      );
    }
    for (final count in ['38 cups', '21 pcs']) {
      expect(
        inCard(find.text(count)).right,
        moreOrLessEquals(inCard(find.text('5.9')).right),
        reason: count,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("the bar example shows its bar's card with Figma's words", (
    tester,
  ) async {
    await _openGallery<StratumBarChart>(tester, bar.StratumBarChartComponent);

    final cards = await _cardsInTurn<StratumBarChart>(
      tester,
      // The best month has a picked bar, and reads nothing.
      (chart) =>
          chart.controller?.highlighted == null ? null : chart.controller,
    );

    expect(cards, hasLength(2));
    expect(cards[0], contains(equals(['Thu, Mar 12, 2026', 'Visits', '8'])));
    expect(
      cards[1],
      contains(equals(['May 2026', 'Income', '7,000', 'Expense', '4,000'])),
    );
  });

  testWidgets('the line chart Accessibility story names the tap beside the '
      'drag', (tester) async {
    await _expectTapBesideDrag<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
    );
  });

  testWidgets('the bar chart Accessibility story names the tap beside the '
      'drag', (tester) async {
    await _expectTapBesideDrag<StratumBarChart>(
      tester,
      bar.StratumBarChartComponent,
    );
  });

  testWidgets('the line chart Playground reports onHighlightChanged', (
    tester,
  ) async {
    await _expectHighlightReport<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
    );
  });

  testWidgets('the bar chart Playground reports onHighlightChanged', (
    tester,
  ) async {
    await _expectHighlightReport<StratumBarChart>(
      tester,
      bar.StratumBarChartComponent,
    );
  });

  testWidgets('the bar chart Playground offers no tooltip preset that changes '
      'nothing on a bar', (tester) async {
    final arg = bar.$Playground.args.list
        .whereType<PresetArg<StratumChartTooltip>>()
        .single;

    expect(
      [for (final preset in arg.values) preset.name],
      ['Default', 'With a slot', 'None'],
    );
  });

  testWidgets('an example keeps its read look after the mouse leaves it', (
    tester,
  ) async {
    await _openGallery<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
    );
    final charts = tester
        .widgetList<StratumLineChart>(find.byType(StratumLineChart))
        .where((chart) => chart.controller?.highlighted != null)
        .toList();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    expect(charts, hasLength(4));
    for (final chart in charts) {
      final place = chart.controller!.highlighted;
      await tester.ensureVisible(find.byWidget(chart));
      await tester.pumpAndSettle();
      // Near the left end, a date none of the examples starts on.
      final rect = tester.getRect(find.byWidget(chart));
      await mouse.moveTo(Offset(rect.left + rect.width / 5, rect.center.dy));
      await tester.pumpAndSettle();
      expect(chart.controller!.highlighted, isNot(place));
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      expect(chart.controller!.highlighted, place);
    }
  });

  testWidgets('the best month shows its bar full and the others at 40 %', (
    tester,
  ) async {
    await _openGallery<StratumBarChart>(tester, bar.StratumBarChartComponent);
    final finder = find.byType(StratumBarChart).at(3);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();

    final chart = tester.widget<StratumBarChart>(finder);
    expect(chart.controller?.selected, const StratumChartPlace.bar(7));
    final colors = tester
        .widget<BarChart>(
          find.descendant(of: finder, matching: find.byType(BarChart)),
        )
        .data
        .barGroups
        .map((group) => group.barRods.firstWhere((rod) => rod.toY > 0).color!.a)
        .toList();
    expect(colors, [
      for (var month = 0; month < 12; month++)
        month == 7 ? 1 : closeTo(0.4, 0.01),
    ]);
    expect(find.text('Highest income:'), findsOneWidget);
    final amount = find.descendant(
      of: find.ancestor(of: finder, matching: find.byType(ColumnLayout)).first,
      matching: find.byType(StratumNumberText),
    );
    expect(tester.widget<StratumNumberText>(amount).value, 50000);
    expect(_cardWords(tester), isNot(contains(contains('August 2026'))));
  });

  testWidgets("picking a day shows that day's detail under the chart", (
    tester,
  ) async {
    await _openGallery<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
    );
    // A finder by place, as the pick rebuilds the chart.
    final finder = find.byType(StratumLineChart).at(4);
    final detail = find.byKey(const ValueKey('day-detail'));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    expect(detail, findsNothing);

    await tester.tapAt(tester.getCenter(finder));
    await tester.pumpAndSettle();

    final chart = tester.widget<StratumLineChart>(finder);
    final picked = (chart.controller!.selected! as StratumChartDatePlace).date;
    // The middle of the widget is a little left of the middle of the plot.
    expect(picked, DateTime(2026, 3, 15));
    for (final text in ['Mar 15, 2026', '19 cups', '11 pcs']) {
      expect(
        find.descendant(of: detail, matching: find.text(text)),
        findsOneWidget,
        reason: text,
      );
    }

    await tester.tapAt(tester.getCenter(finder));
    await tester.pumpAndSettle();
    expect(detail, findsNothing);
  });

  testWidgets('a tap on the revenue legend picks its line', (tester) async {
    await _openGallery<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
    );
    final entry = find.byType(StratumChartLegend);
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();

    await tester.tap(entry);
    await tester.pumpAndSettle();

    final chart = tester
        .widgetList<StratumLineChart>(find.byType(StratumLineChart))
        .first;
    expect(chart.controller?.selected, const StratumChartPlace.series(0));
  });

  testWidgets('the line chart Playground reports onSelectionChanged once '
      'selectable is on', (tester) async {
    await _expectSelectionReport<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
    );
  });

  testWidgets('the bar chart Playground reports onSelectionChanged once '
      'selectable is on', (tester) async {
    await _expectSelectionReport<StratumBarChart>(
      tester,
      bar.StratumBarChartComponent,
    );
  });

  testWidgets('the legend Playground ties the entry to a live chart', (
    tester,
  ) async {
    final page = legend.StratumChartLegendComponent;
    await openStory<StratumChartLegend>(
      tester,
      '${page.fullPath}/${StoryNames.playground}',
      knobs: {'controller': 'Live chart', 'place': 'First line'},
      catalog: [page],
    );

    await tester.tap(find.byType(StratumChartLegend));
    await tester.pumpAndSettle();

    final chart = tester.widget<StratumLineChart>(
      find.byType(StratumLineChart),
    );
    expect(chart.controller?.selected, const StratumChartPlace.series(0));
  });

  testWidgets('a mouse and a tap leave a tied legend Variants cell in its '
      'state', (tester) async {
    await openStory<VariantsGrid>(
      tester,
      '${legend.StratumChartLegendComponent.fullPath}/${StoryNames.variants}',
      catalog: [legend.StratumChartLegendComponent],
    );
    final charts = find.byType(StratumBarChart);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    expect(charts, findsNWidgets(6));
    for (var cell = 0; cell < 6; cell++) {
      await tester.ensureVisible(charts.at(cell));
      await tester.pump(_oneSecond);
      final controller = tester
          .widget<StratumBarChart>(charts.at(cell))
          .controller!;
      final state = (controller.highlighted, controller.selected);
      // The left bar, then the right one: one of them is not the cell's own.
      final rect = tester.getRect(charts.at(cell));
      for (final share in const [0.25, 0.75]) {
        final point = Offset(rect.left + rect.width * share, rect.center.dy);
        await mouse.moveTo(point);
        await tester.pump(_oneSecond);
        await mouse.moveTo(Offset.zero);
        await tester.pump(_oneSecond);
        await tester.tapAt(point);
        await tester.pump(_oneSecond);

        expect(
          (controller.highlighted, controller.selected),
          state,
          reason: 'cell $cell at $share',
        );
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the legend Variants draw each state at each size', (
    tester,
  ) async {
    await openStory<VariantsGrid>(
      tester,
      '${legend.StratumChartLegendComponent.fullPath}/${StoryNames.variants}',
      catalog: [legend.StratumChartLegendComponent],
    );
    final cells = [
      for (final section
          in tester.widget<VariantsGrid>(find.byType(VariantsGrid)).sections)
        ...section.cells,
    ];

    for (final (size, medium) in const [('SMALL', false), ('MEDIUM', true)]) {
      for (final state in const ['HOVERED', 'SELECTED', 'FADED']) {
        final caption = '📐 size=$size, 🚦 state=$state';
        final cell = cells.singleWhere((cell) => cell.caption == caption);
        final entry = tester.widget<StratumChartLegend>(
          inCell(
            cell,
            find.byWidgetPredicate(
              (widget) =>
                  widget is StratumChartLegend && widget.label == 'Legend',
            ),
          ),
        );
        final controller = entry.controller!;
        expect(
          (entry.size == WidgetSize.medium, entry.place),
          (medium, const StratumChartPlace.bar(0)),
          reason: caption,
        );
        expect(
          (controller.highlighted, controller.selected),
          switch (state) {
            'HOVERED' => (const StratumChartPlace.bar(0), null),
            'SELECTED' => (null, const StratumChartPlace.bar(0)),
            _ => (const StratumChartPlace.bar(1), null),
          },
          reason: caption,
        );
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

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
      'Balance with auto top-up',
      'Revenue on one day',
      'A day with its own detail',
      'Reading with a finger',
      'Balance on one day',
    ]);

    await _openGallery<StratumBarChart>(tester, bar.StratumBarChartComponent);
    expect(_captions(tester), [
      'Visits by day',
      'Profit and loss by month',
      'Visits on one day',
      'The best month',
      'Income and expense',
    ]);

    await _openGallery<StratumPieChart>(tester, pie.StratumPieChartComponent);
    expect(_captions(tester), [
      'Traffic by source',
      'Spending by category',
      'Spending on one category',
      'Traffic from one source',
      'Spending by category, in three levels',
      'Spending by category and detail',
    ]);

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

  testWidgets(
    'the first two line charts mark the rise from their first value',
    (tester) async {
      await _openGallery<StratumLineChart>(
        tester,
        line.StratumLineChartComponent,
      );

      // One marker on each chart, and the revenue legend's value.
      expect(_inGallery(find.text('+154.55%')), findsNWidgets(3));
      for (final chart
          in tester
              .widgetList<StratumLineChart>(find.byType(StratumLineChart))
              .take(2)) {
        expect(chart.showDiff, isTrue);
        expect(chart.compareValue, isNull);
      }
    },
  );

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
          1: 3.3,
          2: 5,
          3: 3.1,
          5: 4.2,
          6: 1.4,
          8: 2.2,
          9: 1.4,
          10: 2.2,
          11: 5.8,
          12: 5.8,
          13: 5.8,
          15: 3,
          16: 3.9,
          17: 2.2,
          18: 5.8,
          20: 3.9,
          21: 4.4,
          23: 4.4,
          24: 4.5,
          25: 2.2,
          27: 5.7,
          29: 3.5,
          31: 8.4,
        },
      ),
      (
        color: ColorEnum.brand,
        from: DateTime(2026, 3),
        to: DateTime(2026, 3, 31),
        today: DateTime(2026, 3, 16),
        points: {
          1: 3.3,
          2: 5,
          3: 3.1,
          4: 4.2,
          5: 1.4,
          6: 2.2,
          7: 5.8,
          8: 3,
          9: 3.9,
          10: 2.2,
          11: 5.8,
          12: 3.9,
          13: 4.4,
          14: 5.7,
          15: 3.5,
          16: 8.4,
        },
      ),
    ];
    expect(charts, hasLength(expected.length + 5));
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
    expect(charts, hasLength(expected.length + 3));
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

  testWidgets('the balance example draws its seven values, its threshold, '
      'and its pinned label', (tester) async {
    await _openGallery<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
    );

    final chart = tester
        .widgetList<StratumLineChart>(find.byType(StratumLineChart))
        .elementAt(2);
    final points = chart.series.single.points;
    expect(
      [for (final point in points) (point.date, point.value)],
      [
        for (final (day, value) in const [
          (1, 1200),
          (4, 920),
          (12, 600),
          (18, 500),
          (22, 220),
          (25, 1220),
          (29, 920),
        ])
          (DateTime(2026, 3, day), value),
      ],
    );
    expect((chart.from, chart.to), (DateTime(2026, 3), DateTime(2026, 3, 31)));
    expect(chart.curve, StratumLineCurve.step);
    expect(chart.showDots, isTrue);
    expect(chart.series.single.color, ColorEnum.blue);
    expect(
      (chart.threshold?.value, chart.threshold?.label, chart.threshold?.color),
      (250, r'Auto top-up at $250', StratumChartThresholdColor.warning),
    );
    expect(
      [
        for (final point in points)
          if (point.pinnedLabel case final label?)
            (point.date.day, label.text, label.color),
      ],
      [(25, r'+$1,000 auto top-up', StratumTrendColor.positive)],
    );
    expect(chart.formatValue?.call(1220), r'$1,220');
  });

  testWidgets('the balance example writes its words in Thai', (tester) async {
    await _openGallery<StratumLineChart>(
      tester,
      line.StratumLineChartComponent,
      locale: 'th',
    );

    final chart = tester
        .widgetList<StratumLineChart>(find.byType(StratumLineChart))
        .elementAt(2);
    expect(chart.threshold?.label, r'เติมเงินอัตโนมัติเมื่อเหลือ $250');
    expect(
      [
        for (final point in chart.series.single.points)
          if (point.pinnedLabel case final label?) label.text,
      ],
      [r'+$1,000 เติมเงินอัตโนมัติ'],
    );
  });

  testWidgets('the income example draws both amounts of each month', (
    tester,
  ) async {
    await _openGallery<StratumBarChart>(tester, bar.StratumBarChartComponent);

    final chart = tester
        .widgetList<StratumBarChart>(find.byType(StratumBarChart))
        .elementAt(4);
    expect(
      [for (final bar in chart.bars) (bar.value, bar.downValue)],
      const [
        (9500, 3000),
        (9500, 4500),
        (8000, 2500),
        (7000, 5000),
        (7000, 4000),
        (5000, 6000),
        (5500, 3500),
        (4500, 5500),
        (4500, 4500),
        (4000, 6500),
        (3000, 5000),
        (2500, 7000),
      ],
    );
    expect(chart.bars[4].label, 'May 2026');
    expect((chart.color, chart.downColor), (ColorEnum.green, ColorEnum.red));
    expect((chart.seriesLabel, chart.downSeriesLabel), ('Income', 'Expense'));
    expect((chart.from, chart.to), (DateTime(2026), DateTime(2026, 12, 31)));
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
        [
          (12400, ColorEnum.blue),
          (7440, ColorEnum.teal),
          (4960, ColorEnum.violet),
        ],
        [
          (4960, ColorEnum.green),
          (3100, ColorEnum.amber),
          (2480, ColorEnum.red),
          (1860, ColorEnum.blue),
        ],
        for (var nested = 0; nested < 2; nested++)
          [
            (12000, ColorEnum.blue),
            (7200, ColorEnum.teal),
            (4800, ColorEnum.violet),
          ],
      ],
    );
  });

  testWidgets('the two nested examples draw one set of data, two and three '
      'levels deep', (tester) async {
    await _openGallery<StratumPieChart>(tester, pie.StratumPieChartComponent);
    final [three, two] = tester
        .widgetList<StratumPieChart>(find.byType(StratumPieChart))
        .skip(4)
        .toList();

    expect(_partValues(two), [
      ['Groceries 6000', 'Eating out 4080', 'Coffee 1920'],
      ['Fuel 4320', 'Train 2880'],
      ['Rent 2880', 'Phone 1920'],
    ]);
    expect((_depth(two), _depth(three)), (2, 3));
    expect(_partValues(three), _partValues(two));
    expect(
      [
        for (final slice in three.slices)
          for (final part in slice.parts)
            [for (final inner in part.parts) inner.value],
      ],
      [
        [3600, 2400],
        [2400, 1680],
        [1920],
        [2640, 1680],
        [2880],
        [2880],
        [1920],
      ],
    );
  });

  testWidgets('the two-ring example names Eating out in the center and lights '
      'Food in the legend', (tester) async {
    await _openGallery<StratumPieChart>(tester, pie.StratumPieChartComponent);
    final finder = find.byType(StratumPieChart).at(5);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();

    final chart = tester.widget<StratumPieChart>(finder);
    expect(
      chart.controller?.highlighted,
      const StratumChartPlace.slice(0, part: 1),
    );
    for (final word in const ['Eating out', '4,080', '17%']) {
      expect(
        find.descendant(of: finder, matching: find.text(word)),
        findsOneWidget,
        reason: word,
      );
    }
    expect(_entryOpacities(tester, chart.controller!), [1, 0.4, 0.4]);

    final threeRings = find.byType(StratumPieChart).at(4);
    // Three rings leave room for the small center alone, which has no share.
    for (final word in const ['Food', '12,000']) {
      expect(
        find.descendant(of: threeRings, matching: find.text(word)),
        findsOneWidget,
        reason: word,
      );
    }
  });

  testWidgets('a switch of the pie chart controller knob hands the chart the '
      'other controller', (tester) async {
    final page = pie.StratumPieChartComponent;
    await openStory<StratumPieChart>(
      tester,
      '${page.fullPath}/${StoryNames.playground}',
      knobs: {'controller': 'Reads the second slice'},
      catalog: [page],
    );
    StratumChartController controller() => tester
        .widget<StratumPieChart>(find.byType(StratumPieChart))
        .controller!;
    expect(controller().highlighted, const StratumChartPlace.slice(1));

    await pickKnob(tester, 'controller', 'Selects the first slice');

    expect(
      (controller().highlighted, controller().selected),
      (null, const StratumChartPlace.slice(0)),
    );
  });

  testWidgets('a pie and its legend agree', (tester) async {
    await _openGallery<StratumPieChart>(tester, pie.StratumPieChartComponent);

    final entries = [
      for (final chart in tester.widgetList<StratumPieChart>(
        find.byType(StratumPieChart),
      ))
        for (final slice in chart.slices)
          [
            slice.label,
            slice.color,
            '${(slice.value * 100 / _total(chart)).round()}%',
          ],
    ];
    final legends = tester.widgetList<StratumChartLegend>(
      _inGallery(find.byType(StratumChartLegend)),
    );
    expect([
      for (final entry in legends) [entry.label, entry.color, entry.value],
    ], entries);
  });

  testWidgets('the spending example names its category in the center and '
      'lights its entry', (tester) async {
    await _openGallery<StratumPieChart>(tester, pie.StratumPieChartComponent);
    final finder = find.byType(StratumPieChart).at(2);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();

    final chart = tester.widget<StratumPieChart>(finder);
    expect(chart.controller?.highlighted, const StratumChartPlace.slice(0));
    for (final word in const ['Food', '12,400', '50%']) {
      expect(
        find.descendant(of: finder, matching: find.text(word)),
        findsOneWidget,
        reason: word,
      );
    }
    expect(
      find.descendant(
        of: finder,
        matching: find.byIcon(PhosphorIconsRegular.forkKnife),
      ),
      findsOneWidget,
    );
    expect(_entryOpacities(tester, chart.controller!), [1, 0.4, 0.4]);
  });

  testWidgets('the traffic example reads one source in a card and lights its '
      'entry', (tester) async {
    await _openGallery<StratumPieChart>(tester, pie.StratumPieChartComponent);
    final finder = find.byType(StratumPieChart).at(3);

    final cards = await _cardsAt(tester, finder);

    final chart = tester.widget<StratumPieChart>(finder);
    expect(chart.detail, StratumPieDetail.tooltip);
    expect(chart.controller?.highlighted, const StratumChartPlace.slice(3));
    expect(cards, contains(equals(['March 2026', 'Email', '1,860'])));
    expect(_entryOpacities(tester, chart.controller!), [0.4, 0.4, 0.4, 1]);
  });

  testWidgets('a pie example keeps its read look after the mouse leaves it', (
    tester,
  ) async {
    await _openGallery<StratumPieChart>(tester, pie.StratumPieChartComponent);
    final charts = tester
        .widgetList<StratumPieChart>(find.byType(StratumPieChart))
        .where((chart) => chart.controller != null)
        .toList();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    expect(charts, hasLength(4));
    for (final chart in charts) {
      final place = chart.controller!.highlighted;
      await tester.ensureVisible(find.byWidget(chart));
      await tester.pumpAndSettle();
      // The top of the ring, a slice neither example starts on.
      final rect = tester.getRect(find.byWidget(chart));
      await mouse.moveTo(rect.topCenter + Offset(0, rect.height / 20));
      await tester.pumpAndSettle();
      expect(chart.controller!.highlighted, isNot(place));
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      expect(chart.controller!.highlighted, place);
    }
  });

  testWidgets('the pie chart Accessibility story names the tap beside the '
      'drag', (tester) async {
    await _expectTapBesideDrag<StratumPieChart>(
      tester,
      pie.StratumPieChartComponent,
    );
  });

  testWidgets('the pie chart Playground reports onHighlightChanged', (
    tester,
  ) async {
    final page = pie.StratumPieChartComponent;
    await openStory<StratumPieChart>(
      tester,
      '${page.fullPath}/${StoryNames.playground}',
      catalog: [page],
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    // The top of the ring; its middle is the hole, which reads nothing.
    final rect = tester.getRect(find.byType(StratumPieChart));
    await mouse.moveTo(rect.topCenter + Offset(0, rect.height / 20));
    await tester.pump();

    expect(find.text('onHighlightChanged called'), findsOneWidget);
  });

  testWidgets('the pie chart Playground reports onSelectionChanged once '
      'selectable', (tester) async {
    final page = pie.StratumPieChartComponent;
    await openStory<StratumPieChart>(
      tester,
      '${page.fullPath}/${StoryNames.playground}',
      knobs: {'selectable': 'true'},
      catalog: [page],
    );

    final rect = tester.getRect(find.byType(StratumPieChart));
    await tester.tapAt(rect.topCenter + Offset(0, rect.height / 20));
    await tester.pumpAndSettle();

    expect(find.textContaining('onSelectionChanged called'), findsOneWidget);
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

  testWidgets('each line chart Variants cell draws its Figma variant', (
    tester,
  ) async {
    final cells = await openFigmaCells(tester, line.StratumLineChartComponent);

    expect(cells.map((cell) => cell.caption), [
      '⬒ layout=FULL, ➡️ direction=ONE · 40000541:122485',
      '⬒ layout=FULL, ➡️ direction=TWO · 40000541:122894',
      '⬒ layout=COMPACT, ➡️ direction=ONE · 40000541:124054',
      '⬒ layout=COMPACT, ➡️ direction=TWO · 40000541:124116',
      '🌈 color=GRAY, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40001394:316312',
      '🌈 color=BRAND, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40000541:122114',
      '🌈 color=BLUE, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40000541:122231',
      '🌈 color=🔴 NEGATIVE, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40000541:122225',
      '🌈 color=🟢 POSITIVE, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40000541:19332',
      '🌈 color=🟡 WARNING, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40000541:122237',
      '🌈 color=VIOLET, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40000541:122249',
      '🌈 color=TEAL, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40000541:122243',
      '🌈 color=ORANGE, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40001394:315960',
      '🌈 color=YELLOW, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40001394:315992',
      '🌈 color=LIME, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40001394:316024',
      '🌈 color=EMERALD, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40001394:316056',
      '🌈 color=CYAN, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40001394:316088',
      '🌈 color=SKY, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40001394:316120',
      '🌈 color=INDIGO, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40001394:316152',
      '🌈 color=PURPLE, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40001394:316184',
      '🌈 color=FUCHSIA, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40001394:316216',
      '🌈 color=PINK, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40001394:316248',
      '🌈 color=ROSE, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40001394:316280',
      '🌈 color=GRAY, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90904',
      '🌈 color=BRAND, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90469',
      '🌈 color=BLUE, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90701',
      '🌈 color=🔴 NEGATIVE, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90962',
      '🌈 color=🟢 POSITIVE, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90933',
      '🌈 color=🟡 WARNING, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90991',
      '🌈 color=VIOLET, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90759',
      '🌈 color=TEAL, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90614',
      '🌈 color=ORANGE, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90498',
      '🌈 color=YELLOW, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90527',
      '🌈 color=LIME, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90556',
      '🌈 color=EMERALD, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90585',
      '🌈 color=CYAN, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90643',
      '🌈 color=SKY, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90672',
      '🌈 color=INDIGO, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90730',
      '🌈 color=PURPLE, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90788',
      '🌈 color=FUCHSIA, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90817',
      '🌈 color=PINK, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90846',
      '🌈 color=ROSE, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=STEP · 40002796:90875',
      '🌈 color=BRAND, 🚦 state=NORMAL, 🔖 example=1, 🔖 curve=LINEAR · 40000541:122114',
      '🌈 color=BRAND, 🚦 state=LOADING, 🔖 example=--, 🔖 curve=LINEAR · 40000541:122117',
    ]);
    const widths = {'FULL': 709.0, 'COMPACT': 300.0};
    for (final cell in cells.take(4)) {
      final chart = inCell(cell, find.byType(StratumLineChart));
      final drawn = tester.widget<StratumLineChart>(chart);
      final named = variantValues(cell);
      final falls = named['direction'] == 'TWO';
      expect(
        tester.getSize(chart).width,
        widths[named['layout']],
        reason: cell.caption,
      );
      expect(
        drawn.layout.name.toUpperCase(),
        named['layout'],
        reason: cell.caption,
      );
      expect(
        (drawn.from, drawn.to),
        (DateTime(2025, 3), DateTime(2025, 3, 31)),
        reason: cell.caption,
      );
      expect(
        drawn.today,
        named['layout'] == 'FULL' ? DateTime(2025, 3, 16) : null,
        reason: cell.caption,
      );
      expect(
        drawn.series.single.points.any((point) => point.value < 0),
        falls,
        reason: cell.caption,
      );
      expect(drawn.compareValue, isNull, reason: cell.caption);
      expect(
        inCell(cell, find.text(falls ? '\u221266.67%' : '+200.00%')),
        findsOneWidget,
        reason: cell.caption,
      );
      expect(_arrowIn(cell), findsOneWidget, reason: cell.caption);
    }
    for (final cell in cells.skip(4)) {
      final chart = inCell(cell, find.byType(StratumLineChart));
      final drawn = tester.widget<StratumLineChart>(chart);
      final named = variantValues(cell);
      final loading = named['state'] == 'LOADING';
      expect(tester.getSize(chart), const Size(370, 100), reason: cell.caption);
      expect(
        drawn.series.single.color,
        _figmaColors[named['color']],
        reason: cell.caption,
      );
      expect(drawn.series.single.showArea, isTrue, reason: cell.caption);
      expect(drawn.loading, loading, reason: cell.caption);
      expect(
        drawn.curve.name.toUpperCase(),
        named['curve'],
        reason: cell.caption,
      );
      expect(drawn.showTopDates, isFalse, reason: cell.caption);
      expect(drawn.compareValue, isNull, reason: cell.caption);
      // 12 to 40, the first value of the mock line to its last.
      expect(
        inCell(cell, find.text('+233.33%')),
        loading ? findsNothing : findsOneWidget,
        reason: cell.caption,
      );
      expect(
        _arrowIn(cell),
        loading ? findsNothing : findsOneWidget,
        reason: cell.caption,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the compare cells run their arrow from the compare value to '
      'the last one', (tester) async {
    await openStory<VariantsGrid>(
      tester,
      '${line.StratumLineChartComponent.fullPath}/${StoryNames.variants}',
      catalog: [line.StratumLineChartComponent],
    );
    final cells = [
      for (final section
          in tester.widget<VariantsGrid>(find.byType(VariantsGrid)).sections)
        ...section.cells,
    ];

    for (final (caption, start) in [
      ('compare rise', 24),
      ('compare fall', 48),
    ]) {
      final cell = cells.singleWhere((cell) => cell.caption == caption);
      // The grid rows show where each value stands.
      final rows = inCell(cell, find.byType(ChartEstimateLine));
      (double, double) rowAt(Finder row) => (
        double.parse(tester.widget<ChartEstimateLine>(row).number!),
        tester.getCenter(row).dy,
      );
      final (low, lowY) = rowAt(rows.first);
      final (high, highY) = rowAt(rows.last);
      double levelOf(num value) =>
          lowY + (value - low) / (high - low) * (highY - lowY);
      final arrow = tester.getRect(
        inCell(
          cell,
          find.byWidgetPredicate(
            (widget) =>
                widget is CustomPaint &&
                widget.painter.runtimeType.toString() == '_ArrowPainter',
          ),
        ),
      );
      final rises = start < 36;

      expect(
        arrow.top,
        closeTo(levelOf(rises ? 36 : start), 0.5),
        reason: caption,
      );
      expect(
        arrow.bottom,
        closeTo(levelOf(rises ? start : 36), 0.5),
        reason: caption,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each bar chart Variants cell draws its Figma variant', (
    tester,
  ) async {
    final cells = await openFigmaCells(tester, bar.StratumBarChartComponent);

    expect(cells.map((cell) => cell.caption), [
      '⬒ layout=FULL, ➡️ direction=ONE · 40000541:122485',
      '⬒ layout=FULL, ➡️ direction=TWO · 40000541:122894',
      '⬒ layout=COMPACT, ➡️ direction=ONE · 40000541:124054',
      '⬒ layout=COMPACT, ➡️ direction=TWO · 40000541:124116',
      '🌈 color=GRAY, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001394:331436',
      '🌈 color=BRAND, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001321:298030',
      '🌈 color=BLUE, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001321:298059',
      '🌈 color=🔴 NEGATIVE, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001321:298117',
      '🌈 color=🟢 POSITIVE, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001321:298088',
      '🌈 color=🟡 WARNING, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001321:298146',
      '🌈 color=VIOLET, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001321:298204',
      '🌈 color=TEAL, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001321:298175',
      '🌈 color=ORANGE, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001394:316344',
      '🌈 color=YELLOW, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001394:317716',
      '🌈 color=LIME, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001394:319088',
      '🌈 color=EMERALD, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001394:320460',
      '🌈 color=CYAN, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001394:321832',
      '🌈 color=SKY, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001394:323204',
      '🌈 color=INDIGO, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001394:324576',
      '🌈 color=PURPLE, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001394:325948',
      '🌈 color=FUCHSIA, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001394:327320',
      '🌈 color=PINK, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001394:328692',
      '🌈 color=ROSE, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001394:330064',
      '🌈 color=BRAND, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001321:298030',
      '🌈 color=BRAND, 🔢 bar=12, ➡️ direction=UP, 🔖 example=1 · 40001321:297677',
      '🌈 color=BRAND, 🔢 bar=24, ➡️ direction=UP, 🔖 example=1 · 40001321:298527',
      '🌈 color=BRAND, 🔢 bar=7, ➡️ direction=UP, 🔖 example=1 · 40001321:298030',
    ]);
    const mock = {
      7: [40, 65, 50, 80, 60, 90, 75],
      12: [40, 55, 35, 70, 60, 85, 50, 75, 65, 90, 80, 95],
      24: [
        ...[30, 45, 35, 55, 40, 60, 50, 70, 45, 65, 55, 75],
        ...[60, 80, 50, 70, 65, 85, 60, 90, 70, 85, 80, 95],
      ],
    };
    const widths = {'FULL': 709.0, 'COMPACT': 300.0};
    for (final cell in cells.take(4)) {
      final chart = inCell(cell, find.byType(StratumBarChart));
      final drawn = tester.widget<StratumBarChart>(chart);
      final named = variantValues(cell);
      final falls = named['direction'] == 'TWO';
      expect(
        tester.getSize(chart).width,
        widths[named['layout']],
        reason: cell.caption,
      );
      expect(
        drawn.layout.name.toUpperCase(),
        named['layout'],
        reason: cell.caption,
      );
      expect(
        (drawn.from, drawn.to),
        (DateTime(2025, 3), DateTime(2025, 3, 31)),
        reason: cell.caption,
      );
      expect(
        drawn.today,
        named['layout'] == 'FULL' ? DateTime(2025, 3, 16) : null,
        reason: cell.caption,
      );
      expect(
        drawn.bars.any((bar) => bar.value < 0),
        falls,
        reason: cell.caption,
      );
    }
    for (final cell in cells.skip(4)) {
      final chart = inCell(cell, find.byType(StratumBarChart));
      final drawn = tester.widget<StratumBarChart>(chart);
      final count = int.parse(
        RegExp(r'bar=(\d+)').firstMatch(cell.caption)![1]!,
      );
      expect(tester.getSize(chart), const Size(370, 100), reason: cell.caption);
      expect(
        drawn.bars.map((bar) => bar.value),
        mock[count],
        reason: cell.caption,
      );
      expect(
        drawn.color,
        _figmaColors[variantValues(cell)['color']],
        reason: cell.caption,
      );
      expect(drawn.showNumbers, isFalse, reason: cell.caption);
    }
    // The track is a boolean in Figma, not a variant, so one plain cell has it.
    expect(
      [
        for (final section
            in tester.widget<VariantsGrid>(find.byType(VariantsGrid)).sections)
          for (final cell in section.cells)
            if (tester
                .widget<StratumBarChart>(
                  inCell(cell, find.byType(StratumBarChart)),
                )
                .showBackground)
              cell.caption,
      ],
      ['with track', 'two-way with track'],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each pie chart Variants cell draws its Figma variant', (
    tester,
  ) async {
    final cells = await openFigmaCells(tester, pie.StratumPieChartComponent);

    expect(cells.map((cell) => cell.caption), [
      '🚦 state=NORMAL, 🔖 example=1 · 40000548:331',
      '🚦 state=EMPTY, 🔖 example=-- · 40000541:16425',
      '🚦 state=LOADING, 🔖 example=-- · 40000541:123393',
      for (final example in _pieExamples) ...[
        if (example.normal case final node? when example.number > 1)
          '🚦 state=NORMAL, 🔖 example=${example.number} · $node',
        for (final (state, nodes) in [
          ('HOVERED', example.hovered),
          ('SELECTED', example.selected),
        ])
          for (final (index, node) in nodes.indexed)
            '🚦 state=$state, 🔖 example=${example.number}, '
                '🔖 slice=${index + 1} · $node',
      ],
      ..._ringCaptions,
      '📐 size=LARGE · 40002783:491957',
      '📐 size=MEDIUM · 40002783:492646',
      '📐 size=SMALL · 40002783:492653',
    ]);
    for (final cell in cells) {
      final chart = inCell(cell, find.byType(StratumPieChart));
      final drawn = tester.widget<StratumPieChart>(chart);
      final named = variantValues(cell);
      final state = named['state'];
      expect(tester.getSize(chart), const Size(350, 350), reason: cell.caption);
      expect(drawn.loading, state == 'LOADING', reason: cell.caption);
      expect(
        drawn.slices.every((slice) => slice.value == 0),
        state == 'EMPTY',
        reason: cell.caption,
      );
      if (named['size'] case final size?) {
        expect(drawn.center.size?.name.toUpperCase(), size);
        expect(
          drawn.controller?.highlighted,
          const StratumChartPlace.slice(0),
          reason: cell.caption,
        );
        continue;
      }
      if (named['ring'] case final ring?) {
        final picked = int.tryParse(named['slice'] ?? '');
        final place = switch ((named['example'], picked)) {
          (_, null) => null,
          ('2', final slice?) => StratumChartPlace.slice(0, part: slice - 1),
          (_, final slice?) => StratumChartPlace.slice(slice - 1),
        };
        expect(_depth(drawn), int.parse(ring), reason: cell.caption);
        expect(
          (drawn.controller?.highlighted, drawn.controller?.selected),
          (
            state == 'HOVERED' ? place : null,
            state == 'SELECTED' ? place : null,
          ),
          reason: cell.caption,
        );
        continue;
      }
      final number = int.tryParse(named['example']!);
      if (number == null) continue;
      final example = _pieExamples[number - 1];
      expect(
        [for (final slice in drawn.slices) (slice.value, slice.color)],
        [
          for (final (index, value) in example.values.indexed)
            (value, example.hues[index]),
        ],
        reason: cell.caption,
      );
      final place = switch (named['slice']) {
        final slice? => StratumChartPlace.slice(int.parse(slice) - 1),
        null => null,
      };
      expect(
        (drawn.controller?.highlighted, drawn.controller?.selected),
        (state == 'HOVERED' ? place : null, state == 'SELECTED' ? place : null),
        reason: cell.caption,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Tab reaches no pie Variants cell', (tester) async {
    await openFigmaCells(tester, pie.StratumPieChartComponent);
    final cells = [
      for (final section
          in tester.widget<VariantsGrid>(find.byType(VariantsGrid)).sections)
        ...section.cells,
    ];

    for (var press = 0; press < cells.length; press++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump(_oneSecond);

      expect(
        primaryFocus?.context?.findAncestorWidgetOfExactType<StratumPieChart>(),
        isNull,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a mouse and a tap leave a pie Variants cell in its state', (
    tester,
  ) async {
    final cells = await openFigmaCells(tester, pie.StratumPieChartComponent);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    for (final state in const ['HOVERED', 'SELECTED']) {
      final cell = cells.firstWhere(
        (cell) => variantValues(cell)['state'] == state,
      );
      final chart = inCell(cell, find.byType(StratumPieChart));
      await tester.ensureVisible(chart);
      await tester.pump(_oneSecond);
      final controller = tester.widget<StratumPieChart>(chart).controller!;
      final held = (controller.highlighted, controller.selected);
      final rect = tester.getRect(chart);
      final onRing = rect.centerLeft + Offset(rect.width / 20, 0);

      await mouse.moveTo(onRing);
      await tester.pump(_oneSecond);
      await mouse.moveTo(Offset.zero);
      await tester.pump(_oneSecond);
      await tester.tapAt(onRing);
      await tester.pump(_oneSecond);

      expect(
        (controller.highlighted, controller.selected),
        held,
        reason: state,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each bar item Variants cell draws its Figma variant', (
    tester,
  ) async {
    final cells = await openFigmaCells(
      tester,
      item.StratumChartBarItemComponent,
    );

    expect(cells.map((cell) => cell.caption), [
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=0 · 40000541:13458',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=05 · 40000541:13442',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=10 · 40000541:13470',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=15 · 40000541:13486',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=20 · 40000541:13502',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=25 · 40000541:13518',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=30 · 40000541:13534',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=35 · 40000541:13550',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=40 · 40000541:13566',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=45 · 40000541:13582',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=50 · 40000541:13598',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=55 · 40000541:13614',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40000541:13630',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=65 · 40000541:13646',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=70 · 40000541:13662',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=75 · 40000541:13678',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=80 · 40000541:13694',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=85 · 40000541:13710',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=90 · 40000541:13726',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=95 · 40000541:13742',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=100 · 40000541:13758',
      '🌈 color=GRAY, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40001394:315820',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40000541:13630',
      '🌈 color=BLUE, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40000541:12974',
      '🌈 color=🔴 NEGATIVE, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40000541:12318',
      '🌈 color=🟢 POSITIVE, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40000541:8544',
      '🌈 color=🟡 WARNING, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40000541:14286',
      '🌈 color=VIOLET, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40000541:15598',
      '🌈 color=TEAL, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40000541:14942',
      '🌈 color=ORANGE, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40001394:312212',
      '🌈 color=YELLOW, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40001394:312540',
      '🌈 color=LIME, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40001394:312868',
      '🌈 color=EMERALD, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40001394:313196',
      '🌈 color=CYAN, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40001394:313524',
      '🌈 color=SKY, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40001394:313852',
      '🌈 color=INDIGO, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40001394:314180',
      '🌈 color=PURPLE, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40001394:314508',
      '🌈 color=FUCHSIA, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40001394:314836',
      '🌈 color=PINK, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40001394:315164',
      '🌈 color=ROSE, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40001394:315492',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=False, 🔖 percent=60 · 40000541:13630',
      '🌈 color=BRAND, 🚦 state=NORMAL, ✅ selected=True, 🔖 percent=60 · 40000541:13642',
      '🌈 color=BRAND, 🚦 state=LOADING, ✅ selected=False, 🔖 percent=60 · 40000541:13634',
    ]);
    for (final cell in cells) {
      final bar = inCell(cell, find.byType(StratumChartBarItem));
      final drawn = tester.widget<StratumChartBarItem>(bar);
      final named = variantValues(cell);
      expect(tester.getSize(bar), const Size(12, 100), reason: cell.caption);
      expect(drawn.percent, int.parse(named['percent']!), reason: cell.caption);
      expect(drawn.color, _figmaColors[named['color']], reason: cell.caption);
      expect(drawn.selected, named['selected'] == 'True', reason: cell.caption);
      expect(drawn.loading, named['state'] == 'LOADING', reason: cell.caption);
      expect(drawn.showBackground, isTrue, reason: cell.caption);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the wide bar item cell draws a 40 px bar', (tester) async {
    await openStory<VariantsGrid>(
      tester,
      '${item.StratumChartBarItemComponent.fullPath}/${StoryNames.variants}',
      catalog: [item.StratumChartBarItemComponent],
    );
    final cell = [
      for (final section
          in tester.widget<VariantsGrid>(find.byType(VariantsGrid)).sections)
        ...section.cells,
    ].singleWhere((cell) => cell.caption == '40 px wide');

    expect(
      tester.getSize(inCell(cell, find.byType(StratumChartBarItem))).width,
      40,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each arrow diff Variants cell draws its Figma variant', (
    tester,
  ) async {
    final cells = await openFigmaCells(
      tester,
      arrow.StratumChartArrowDiffComponent,
    );

    expect(cells.map((cell) => cell.caption), [
      '🌈 color=🟢 POSITIVE · 40000541:4086',
      '🌈 color=🔴 NEGATIVE · 40000541:4092',
      '🌈 color=🟢 POSITIVE · 40000541:4086',
      '🌈 color=🔴 NEGATIVE · 40000541:4092',
    ]);
    final grid = tester.getRect(find.byType(VariantsGrid));
    for (final cell in cells) {
      final diff = inCell(cell, find.byType(StratumChartArrowDiff));
      final percent = tester.widget<StratumChartArrowDiff>(diff).percent;
      expect(tester.getSize(diff).width, 6, reason: cell.caption);
      expect(
        percent > 0,
        variantValues(cell)['color'] == '🟢 POSITIVE',
        reason: cell.caption,
      );
      // The percent spills past the 6 px marker and must stay on the page.
      final text = tester.getRect(inCell(cell, find.byType(Text)));
      expect(text.left, greaterThanOrEqualTo(grid.left), reason: cell.caption);
    }
    expect(inCell(cells.first, find.text('+1.54%')), findsOneWidget);
    expect(inCell(cells[1], find.text('\u22121.54%')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each legend Variants cell draws its Figma variant', (
    tester,
  ) async {
    final cells = await openFigmaCells(
      tester,
      legend.StratumChartLegendComponent,
    );

    expect(cells.map((cell) => cell.caption), [
      '📐 size=SMALL, 🚦 state=NORMAL · 40000541:4124',
      '📐 size=SMALL, 🚦 state=NORMAL · 40000541:4124',
      '📐 size=SMALL, 🚦 state=LOADING · 40000541:4128',
      '📐 size=MEDIUM, 🚦 state=NORMAL · 40002783:492580',
      '📐 size=MEDIUM, 🚦 state=LOADING · 40002783:492584',
    ]);
    for (final cell in cells) {
      final drawn = tester.widget<StratumChartLegend>(
        inCell(cell, find.byType(StratumChartLegend)),
      );
      expect(
        (drawn.color, drawn.label, drawn.value),
        (ColorEnum.green, 'Legend', '30%'),
        reason: cell.caption,
      );
      final named = variantValues(cell);
      expect(
        drawn.size == WidgetSize.medium,
        named['size'] == 'MEDIUM',
        reason: cell.caption,
      );
      expect(drawn.loading, named['state'] == 'LOADING', reason: cell.caption);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
