import '../kit/figma_variant.dart';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../layout/layout_page.dart';
import '../shell/catalog_section.dart';
import 'bar_chart_knobs.dart';
import 'chart_figma_examples.dart';

part 'bar_chart.stories.g.dart';
part 'bar_chart.stories.usage.g.dart';

final _start = DateTime(2026, 1, 1);
final _end = DateTime(2026, 1, 7);

/// Bars with an up and a down amount; the last down one reaches the lowest
/// tick.
const _twoWayBars = [
  StratumBar(label: 'Day 1', value: 30, downValue: 12),
  StratumBar(label: 'Day 2', value: 18, downValue: 24),
  StratumBar(label: 'Day 3', value: 25, downValue: 30),
];

/// One bar per value, labeled `Day 1`, `Day 2`, and so on, all in the chart's
/// color.
List<StratumBar> _bars(List<num> values) => [
  for (var day = 0; day < values.length; day++)
    StratumBar(label: 'Day ${day + 1}', value: values[day]),
];

@UsageExample.show()
Widget _example(BuildContext context) => SizedBox(
  width: 360,
  child: StratumBarChart(
    bars: const [
      StratumBar(label: 'Mon', value: 12),
      StratumBar(label: 'Tue', value: 30),
      StratumBar(label: 'Wed', value: 24),
    ],
    from: DateTime(2026, 1, 1),
    to: DateTime(2026, 1, 3),
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40001321-297775',
  ),
  usage: _$usage,
  dos: [
    'Put the numbers a reader needs in text beside the chart, or give the '
        'chart a `StratumChartLegend`, since no bar rests on color alone.',
    'Give every bar a `label`; the chart reads each label and value aloud.',
    'Give the chart a parent with a bounded width.',
  ],
  donts: [
    'Use it when the values split one whole into parts; the pie chart takes '
        'that.',
    'Use it when the reader follows change over time; the line chart takes '
        'that.',
    'Place it in an unbounded horizontal scroll view or row.',
  ],
  accessibility: [
    'A screen reader reads a summary of the chart, then steps through its '
        'bars one at a time with a swipe up or down.',
    'A loading chart reads `Loading`, or its `loadingLabel`; a chart with no '
        'bars reads `No data`, or its `noDataLabel`.',
    'Every bar meets 3:1 against the page in every bundled theme.',
    'Tab stops once at the chart. Left, Right, Home, and End read a bar, '
        'and Escape closes its card.',
    'A mouse reads the bar it rests on, and a finger reads it with a tap '
        'or a sideways drag.',
    'The bars move to new values at once, and the loading shimmer stops, '
        'while reduced motion is on.',
    'The chart keeps its size at 200% text scale.',
  ],
);

const meta = Meta(StratumBarChart.new, argsType: BarChartKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Bar chart',
  path: CatalogFolder.chartAndGraphs,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

final _barsPresets = <RequiredPreset<List<StratumBar>>>[
  RequiredPreset('One color', (context) => _bars([12, 30, 24, 40, 36, 52, 48])),
  RequiredPreset(
    'Own colors',
    (context) => const [
      StratumBar(label: 'Food', value: 40, color: ColorEnum.orange),
      StratumBar(label: 'Travel', value: 25, color: ColorEnum.sky),
      StratumBar(label: 'Bills', value: 55, color: ColorEnum.red),
    ],
  ),
  RequiredPreset('With negative', (context) => _bars([20, -12, 30, -25, 8])),
  RequiredPreset('Two-way', (context) => _twoWayBars),
  RequiredPreset('All negative', (context) => _bars([-5, -20, -12])),
  RequiredPreset('Equal values', (context) => _bars([5, 5, 5, 5, 5])),
  RequiredPreset('All zero', (context) => _bars([0, 0, 0, 0])),
  RequiredPreset('One bar', (context) => _bars([8])),
  RequiredPreset('No bars', (context) => const []),
];

final _fromPresets = <RequiredPreset<DateTime>>[
  RequiredPreset('1 Jan 2026', (context) => _start),
];

final _toPresets = <RequiredPreset<DateTime>>[
  RequiredPreset('7 Jan 2026', (context) => _end),
  RequiredPreset('31 Jan 2026', (context) => DateTime(2026, 1, 31)),
];

final _styles = <Preset<WidgetStyle>>[
  const Preset.none(),
  Preset('Padded', _padded),
];

WidgetStyle _padded(BuildContext context) =>
    WidgetStyle(padding: SpaceDirectional.insetAll(context.theme.space.md));

/// A fresh set of knobs: one per constructor param, in constructor order.
BarChartKnobsArgs _knobs() => BarChartKnobsArgs(
  bars: requiredPresetKnob('bars', _barsPresets),
  from: requiredPresetKnob('from', _fromPresets),
  to: requiredPresetKnob('to', _toPresets),
  loadingLabel: presetKnob('loadingLabel', barChartLoadingLabelPresets),
  noDataLabel: presetKnob('noDataLabel', barChartNoDataLabelPresets),
  today: presetKnob('today', barChartTodayPresets),
  todayLabel: presetKnob('todayLabel', barChartTodayLabelPresets),
  threshold: presetKnob('threshold', barChartThresholdPresets),
  thresholdLabel: presetKnob('thresholdLabel', barChartThresholdLabelPresets),
  maxBarWidth: requiredPresetKnob('maxBarWidth', barChartMaxBarWidthPresets),
  seriesLabel: presetKnob('seriesLabel', barChartSeriesLabelPresets),
  downSeriesLabel: presetKnob(
    'downSeriesLabel',
    barChartDownSeriesLabelPresets,
  ),
  formatValue: presetKnob('formatValue', barChartFormatValuePresets),
  chartTypeLabel: presetKnob('chartTypeLabel', barChartChartTypeLabelPresets),
  semanticsLabel: presetKnob('semanticsLabel', barChartSemanticsLabelPresets),
  readerLabel: presetKnob('readerLabel', barChartReaderLabelPresets),
  controller: presetKnob('controller', barChartControllerPresets),
  tooltip: presetKnob('tooltip', barChartTooltipPresets),
  customHeight: presetKnob('customHeight', barChartCustomHeightPresets),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
BarChartKnobsArgs _fixedKnobs() => BarChartKnobsArgs.fixed(
  bars: _barsPresets.first,
  from: _fromPresets.first,
  to: _toPresets.first,
  loadingLabel: barChartLoadingLabelPresets.first,
  noDataLabel: barChartNoDataLabelPresets.first,
  today: barChartTodayPresets.first,
  todayLabel: barChartTodayLabelPresets.first,
  threshold: barChartThresholdPresets.first,
  thresholdLabel: barChartThresholdLabelPresets.first,
  maxBarWidth: barChartMaxBarWidthPresets.first,
  seriesLabel: barChartSeriesLabelPresets.first,
  downSeriesLabel: barChartDownSeriesLabelPresets.first,
  formatValue: barChartFormatValuePresets.first,
  chartTypeLabel: barChartChartTypeLabelPresets.first,
  semanticsLabel: barChartSemanticsLabelPresets.first,
  readerLabel: barChartReaderLabelPresets.first,
  controller: barChartControllerPresets.first,
  tooltip: barChartTooltipPresets.first,
  customHeight: barChartCustomHeightPresets.first,
  customStyle: _styles.first,
);

/// Gives a chart the bounded width it needs.
Widget _sized(Widget chart) => SizedBox(width: 360, child: chart);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumBarChart _frameChild(BuildContext context, BarChartKnobsArgs args) =>
    StratumBarChart(bars: _bars([1, 2, 3]), from: _start, to: _end);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) =>
      LayoutStoryScope(child: playgroundSetup(context, child, args)),
  builder: (context, args) => StratumBarChart(
    bars: args.bars.valueOf(context),
    from: args.from.valueOf(context),
    to: args.to.valueOf(context),
    loading: args.loading,
    themeMode: args.themeMode,
    loadingLabel: args.loadingLabel.build(context),
    noDataLabel: args.noDataLabel.build(context),
    color: args.color,
    layout: args.layout,
    showNumbers: args.showNumbers,
    showGridRows: args.showGridRows,
    showBaseRow: args.showBaseRow,
    showBackground: args.showBackground,
    showTopDates: args.showTopDates,
    showBottomDates: args.showBottomDates,
    today: args.today.build(context),
    todayLabel: args.todayLabel.build(context),
    threshold: args.threshold.build(context),
    thresholdLabel: args.thresholdLabel.build(context),
    maxBarWidth: args.maxBarWidth.valueOf(context),
    seriesLabel: args.seriesLabel.build(context),
    downSeriesLabel: args.downSeriesLabel.build(context),
    downColor: args.downColor,
    formatValue: args.formatValue.build(context),
    chartTypeLabel: args.chartTypeLabel.build(context),
    semanticsLabel: args.semanticsLabel.build(context),
    readerLabel: args.readerLabel.build(context),
    controller: args.controller.build(context),
    showHover: args.showHover,
    tooltip: args.tooltip.build(context),
    customHeight: args.customHeight.build(context),
    onHighlightChanged: reportValue(context, 'onHighlightChanged'),
    onSelectionChanged: args.selectable
        ? reportValue(context, 'onSelectionChanged')
        : null,
    customStyle: args.customStyle.build(context),
  ),
);

/// A 120 px chart of [bars] in [color].
Widget _small(List<StratumBar> bars, {ColorEnum color = ColorEnum.brand}) =>
    _sized(
      StratumBarChart(
        bars: bars,
        from: _start,
        to: _end,
        color: color,
        customHeight: 120,
      ),
    );

/// The period Figma writes on a chart container, and the day its today line
/// marks, halfway along.
final _containerStart = DateTime(2025, 3);
final _containerEnd = DateTime(2025, 3, 31);
final _containerToday = DateTime(2025, 3, 16);

/// The values of a container cell, on Figma's scale of 10 up and down.
const _oneWay = <num>[2, 5, 4, 10, 6];
const _twoWay = <num>[6, -4, 10, -10, 2];

/// A chart of [values] at its default height, as a chart container draws it:
/// only the full layout marks today.
StratumBarChart _atDefaultHeight(
  List<num> values, {
  StratumChartLayout layout = StratumChartLayout.full,
}) => StratumBarChart(
  bars: _bars(values),
  from: _containerStart,
  to: _containerEnd,
  today: layout == StratumChartLayout.full ? _containerToday : null,
  layout: layout,
);

/// [chart] at the width of the Figma variant [caption] names.
VariantCell _figmaCell(String caption, Widget chart, {double width = 709}) =>
    VariantCell(
      caption: caption,
      child: FigmaFrame(width: width, child: chart),
    );

/// The node id of the 7-bar mock variant of each color.
const _mockNodes = {
  ColorEnum.gray: '40001394:331436',
  ColorEnum.brand: '40001321:298030',
  ColorEnum.blue: '40001321:298059',
  ColorEnum.red: '40001321:298117',
  ColorEnum.green: '40001321:298088',
  ColorEnum.amber: '40001321:298146',
  ColorEnum.violet: '40001321:298204',
  ColorEnum.teal: '40001321:298175',
  ColorEnum.orange: '40001394:316344',
  ColorEnum.yellow: '40001394:317716',
  ColorEnum.lime: '40001394:319088',
  ColorEnum.emerald: '40001394:320460',
  ColorEnum.cyan: '40001394:321832',
  ColorEnum.sky: '40001394:323204',
  ColorEnum.indigo: '40001394:324576',
  ColorEnum.purple: '40001394:325948',
  ColorEnum.fuchsia: '40001394:327320',
  ColorEnum.pink: '40001394:328692',
  ColorEnum.rose: '40001394:330064',
};

/// The heights Figma draws in its mock variants of 7, 12, and 24 bars.
const _mockValues = <int, List<num>>{
  7: [40, 65, 50, 80, 60, 90, 75],
  12: [40, 55, 35, 70, 60, 85, 50, 75, 65, 90, 80, 95],
  24: [
    ...[30, 45, 35, 55, 40, 60, 50, 70, 45, 65, 55, 75],
    ...[60, 80, 50, 70, 65, 85, 60, 90, 70, 85, 80, 95],
  ],
};

/// A cell of the mock variant of [count] bars in [color] at [node]: the bars
/// alone.
VariantCell _mockCell(int count, ColorEnum color, String node) => _figmaCell(
  '🌈 color=${figmaColorName(color)}, 🔢 bar=$count, ➡️ direction=UP, '
  '🔖 example=1 · $node',
  StratumBarChart(
    bars: _bars(_mockValues[count]!),
    from: _start,
    to: _end,
    color: color,
    showNumbers: false,
    showGridRows: false,
    showBaseRow: false,
    showTopDates: false,
    showBottomDates: false,
    customHeight: 100,
  ),
  width: 370,
);

/// The Variants story: each hue, and each look.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'default size',
      cells: [
        _figmaCell(
          '⬒ layout=FULL, ➡️ direction=ONE · 40000541:122485',
          _atDefaultHeight(_oneWay),
        ),
        _figmaCell(
          '⬒ layout=FULL, ➡️ direction=TWO · 40000541:122894',
          _atDefaultHeight(_twoWay),
        ),
        _figmaCell(
          '⬒ layout=COMPACT, ➡️ direction=ONE · 40000541:124054',
          _atDefaultHeight(_oneWay, layout: StratumChartLayout.compact),
          width: 300,
        ),
        _figmaCell(
          '⬒ layout=COMPACT, ➡️ direction=TWO · 40000541:124116',
          _atDefaultHeight(_twoWay, layout: StratumChartLayout.compact),
          width: 300,
        ),
      ],
    ),
    VariantSection(
      title: 'color',
      cells: [
        for (final color in ColorEnum.values)
          _mockCell(7, color, _mockNodes[color]!),
      ],
    ),
    VariantSection(
      title: 'bar count',
      cells: [
        _mockCell(7, ColorEnum.brand, _mockNodes[ColorEnum.brand]!),
        _mockCell(12, ColorEnum.brand, '40001321:297677'),
        _mockCell(24, ColorEnum.brand, '40001321:298527'),
      ],
    ),
    VariantSection(
      title: 'look',
      cells: [
        _mockCell(7, ColorEnum.brand, _mockNodes[ColorEnum.brand]!),
        VariantCell(
          caption: 'own colors',
          child: _small(const [
            StratumBar(label: 'a', value: 40, color: ColorEnum.orange),
            StratumBar(label: 'b', value: 25, color: ColorEnum.sky),
            StratumBar(label: 'c', value: 55, color: ColorEnum.red),
          ]),
        ),
        VariantCell(
          caption: 'with negative',
          child: _small(_bars([20, -12, 30, -25, 8])),
        ),
        VariantCell(caption: 'all zero', child: _small(_bars([0, 0, 0, 0]))),
        VariantCell(caption: 'one bar', child: _small(_bars([8]))),
        VariantCell(
          caption: 'loading',
          child: _sized(
            StratumBarChart(
              bars: _bars([12, 30, 24]),
              from: _start,
              to: _end,
              loading: true,
              customHeight: 120,
            ),
          ),
        ),
        VariantCell(caption: 'no data', child: _small(const [])),
        VariantCell(
          caption: 'with track',
          child: _sized(
            StratumBarChart(
              bars: _bars([12, -12, 30]),
              from: _start,
              to: _end,
              showBackground: true,
              customHeight: 120,
            ),
          ),
        ),
        VariantCell(
          caption: 'two-way with track',
          child: _sized(
            StratumBarChart(
              bars: _twoWayBars,
              from: _start,
              to: _end,
              showBackground: true,
              customHeight: 120,
            ),
          ),
        ),
      ],
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

const _loadingWord = SampleText(th: 'กำลังโหลด', en: 'Loading');
const _noDataWord = SampleText(th: 'ไม่มีข้อมูล', en: 'No data');

/// The sideways drag that reads bar after bar has a tap and keys beside
/// it.
const _tapAlternative = GestureAlternative(
  gesture: SampleText(
    th: 'ลากนิ้วไปด้านข้างบนกราฟ',
    en: 'Drag sideways across the plot',
  ),
  alternative: SampleText(
    th: 'แตะแท่งที่ต้องการ หรือกด Tab ไปที่กราฟแล้วกดลูกศรซ้ายหรือขวา',
    en: 'Tap the bar you want, or Tab to the chart and press Left or Right',
  ),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => StratumBarChart(
      bars: _bars([12, 30, 24, 40, 36, 52, 48]),
      from: _start,
      to: _end,
    ),
    gestureAlternatives: const [_tapAlternative],
    states: [
      AccessibilityState(
        name: _loadingWord,
        cue: const SampleText(
          th: 'หน้าจออ่านว่ากำลังโหลด และแท่งเป็นเงาวิบวับ',
          en: 'A screen reader reads Loading, and the bars are a shimmer',
        ),
        build: (context) => StratumBarChart(
          bars: _bars([12, 30, 24]),
          from: _start,
          to: _end,
          loading: true,
        ),
      ),
      AccessibilityState(
        name: _noDataWord,
        cue: const SampleText(
          th: 'หน้าจออ่านว่าไม่มีข้อมูล และกริดว่างเปล่า',
          en: 'A screen reader reads No data, and the grid is empty',
        ),
        build: (context) =>
            StratumBarChart(bars: const [], from: _start, to: _end),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: barChartExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
