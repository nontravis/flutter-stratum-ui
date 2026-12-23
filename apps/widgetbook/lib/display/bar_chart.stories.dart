import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'bar_chart_knobs.dart';

part 'bar_chart.stories.g.dart';
part 'bar_chart.stories.usage.g.dart';

final _start = DateTime(2026, 1, 1);
final _end = DateTime(2026, 1, 7);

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
    'A screen reader reads one image whose label lists every bar label and '
        'value.',
    'A loading chart reads `Loading`, or its `loadingLabel`; a chart with no '
        'bars reads `No data`, or its `noDataLabel`.',
    'Every bar meets 3:1 against the page in every bundled theme.',
    'The chart takes no focus, no tap, and no hover.',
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
  formatValue: presetKnob('formatValue', barChartFormatValuePresets),
  chartTypeLabel: presetKnob('chartTypeLabel', barChartChartTypeLabelPresets),
  semanticsLabel: presetKnob('semanticsLabel', barChartSemanticsLabelPresets),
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
  formatValue: barChartFormatValuePresets.first,
  chartTypeLabel: barChartChartTypeLabelPresets.first,
  semanticsLabel: barChartSemanticsLabelPresets.first,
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
  setup: playgroundSetup,
  builder: (context, args) => StratumBarChart(
    bars: args.bars.valueOf(context),
    from: args.from.valueOf(context),
    to: args.to.valueOf(context),
    loading: args.loading,
    loadingLabel: args.loadingLabel.build(context),
    noDataLabel: args.noDataLabel.build(context),
    color: args.color,
    layout: args.layout,
    showNumbers: args.showNumbers,
    showGridRows: args.showGridRows,
    showBaseRow: args.showBaseRow,
    showTopDates: args.showTopDates,
    showBottomDates: args.showBottomDates,
    today: args.today.build(context),
    todayLabel: args.todayLabel.build(context),
    formatValue: args.formatValue.build(context),
    chartTypeLabel: args.chartTypeLabel.build(context),
    semanticsLabel: args.semanticsLabel.build(context),
    customHeight: args.customHeight.build(context),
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

/// [count] values that rise and fall between 12 and 56, the same every run.
List<num> _densityValues(int count) => [
  for (var index = 0; index < count; index++) 12 + (index * 17) % 45,
];

/// A chart of [values] at its default height.
StratumBarChart _atDefaultHeight(
  List<num> values, {
  StratumChartLayout layout = StratumChartLayout.full,
}) => StratumBarChart(
  bars: _bars(values),
  from: _start,
  to: _end,
  layout: layout,
);

/// [chart] at the width of the Figma variant [caption] names, scrolling
/// sideways in a narrower window.
VariantCell _figmaCell(String caption, Widget chart, {double width = 709}) =>
    VariantCell(
      caption: caption,
      child: RowLayout(
        scroll: const Scroll(),
        children: [
          ContainerLayout(
            style: WidgetStyle(width: width),
            child: chart,
          ),
        ],
      ),
    );

/// The Variants story: each hue, and each look.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'default size',
      cells: [
        _figmaCell(
          '⬒ layout=FULL, ➡️ direction=ONE · 40000541:122485',
          _atDefaultHeight([12, 30, 24, 40, 36]),
        ),
        _figmaCell(
          '⬒ layout=FULL, ➡️ direction=TWO · 40000541:122894',
          _atDefaultHeight([20, -12, 30, -25, 8]),
        ),
        _figmaCell(
          '⬒ layout=COMPACT, ➡️ direction=ONE · 40000541:124054',
          _atDefaultHeight([
            12,
            30,
            24,
            40,
            36,
          ], layout: StratumChartLayout.compact),
          width: 300,
        ),
        _figmaCell(
          '⬒ layout=COMPACT, ➡️ direction=TWO · 40000541:124116',
          _atDefaultHeight([
            20,
            -12,
            30,
            -25,
            8,
          ], layout: StratumChartLayout.compact),
          width: 300,
        ),
      ],
    ),
    VariantSection(
      title: 'color',
      cells: [
        for (final color in ColorEnum.values)
          VariantCell(
            caption: color.name,
            child: _small(_bars([12, 30, 24, 40]), color: color),
          ),
      ],
    ),
    VariantSection(
      title: 'bar count',
      cells: [
        for (final count in const [7, 12, 24])
          VariantCell(
            caption: '$count bars',
            child: _small(_bars(_densityValues(count))),
          ),
      ],
    ),
    VariantSection(
      title: 'look',
      cells: [
        VariantCell(
          caption: 'one color',
          child: _small(_bars([12, 30, 24, 40, 36])),
        ),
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

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => StratumBarChart(
      bars: _bars([12, 30, 24, 40, 36, 52, 48]),
      from: _start,
      to: _end,
    ),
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

const _trafficScenario = 'Analytics: visits this week';
const _storeScenario = 'E-commerce: profit and loss by month';
const _bankScenario = 'Banking: spending by category';

const _trafficTitle = SampleText(th: 'ผู้เข้าชมสัปดาห์นี้', en: 'Visits');
const _storeTitle = SampleText(th: 'กำไรและขาดทุนรายเดือน', en: 'Profit');
const _bankTitle = SampleText(th: 'ค่าใช้จ่ายตามหมวด', en: 'Spending');

/// A surface the scene draws a chart and its summary on.
Widget _card(
  BuildContext context, {
  required SampleText title,
  required StratumBarChart chart,
  required List<Widget> legends,
}) => ContainerLayout(
  style: WidgetStyle(
    backgroundColor: context.theme.color.background.defaults.surface,
    borderRadius: BorderRadius.circular(context.theme.radius.lg),
    padding: SpaceDirectional.insetAll(context.theme.space.md),
  ),
  child: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    children: [Text(title.of(context)), _sized(chart), ...legends],
  ),
);

Widget _trafficScene(BuildContext context) => _card(
  context,
  title: _trafficTitle,
  chart: StratumBarChart(
    bars: const [
      StratumBar(label: 'Mon', value: 820),
      StratumBar(label: 'Tue', value: 940),
      StratumBar(label: 'Wed', value: 910),
      StratumBar(label: 'Thu', value: 1180),
      StratumBar(label: 'Fri', value: 1320),
      StratumBar(label: 'Sat', value: 1100),
      StratumBar(label: 'Sun', value: 1260),
    ],
    from: _start,
    to: _end,
  ),
  legends: const [StratumChartLegend(label: 'Visits', value: '7,530')],
);

Widget _storeScene(BuildContext context) => _card(
  context,
  title: _storeTitle,
  chart: StratumBarChart(
    bars: const [
      StratumBar(label: 'Jan', value: 120, color: ColorEnum.green),
      StratumBar(label: 'Feb', value: -40, color: ColorEnum.red),
      StratumBar(label: 'Mar', value: 85, color: ColorEnum.green),
      StratumBar(label: 'Apr', value: -15, color: ColorEnum.red),
      StratumBar(label: 'May', value: 150, color: ColorEnum.green),
    ],
    from: _start,
    to: DateTime(2026, 5, 31),
  ),
  legends: const [
    StratumChartLegend(color: ColorEnum.green, label: 'Profit', value: '355'),
    StratumChartLegend(color: ColorEnum.red, label: 'Loss', value: '55'),
  ],
);

Widget _bankScene(BuildContext context) => _card(
  context,
  title: _bankTitle,
  chart: StratumBarChart(
    bars: const [
      StratumBar(label: 'Food', value: 4200, color: ColorEnum.orange),
      StratumBar(label: 'Travel', value: 1800, color: ColorEnum.sky),
      StratumBar(label: 'Bills', value: 6500, color: ColorEnum.red),
    ],
    from: _start,
    to: DateTime(2026, 1, 31),
  ),
  legends: const [
    StratumChartLegend(color: ColorEnum.orange, label: 'Food', value: '฿4,200'),
    StratumChartLegend(color: ColorEnum.sky, label: 'Travel', value: '฿1,800'),
    StratumChartLegend(color: ColorEnum.red, label: 'Bills', value: '฿6,500'),
  ],
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _trafficScenario, scene: _trafficScene),
    ExampleScenario(name: _storeScenario, scene: _storeScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
