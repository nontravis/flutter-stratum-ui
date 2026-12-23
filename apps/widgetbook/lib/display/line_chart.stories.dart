import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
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
import 'line_chart_knobs.dart';

part 'line_chart.stories.g.dart';
part 'line_chart.stories.usage.g.dart';

final _start = DateTime(2026, 1, 1);
final _end = DateTime(2026, 1, 8);

/// One series of [values], a day apart from [_start], plus a point of
/// [lateValue] at 20:00 on the day of [_end] when it is not null.
StratumLineSeries _line(
  List<num> values, {
  ColorEnum color = ColorEnum.brand,
  bool showArea = false,
  num? lateValue,
}) => StratumLineSeries(
  points: [
    for (var day = 0; day < values.length; day++)
      StratumLinePoint(
        date: _start.add(Duration(days: day)),
        value: values[day],
      ),
    if (lateValue != null)
      StratumLinePoint(
        date: DateTime(_end.year, _end.month, _end.day, 20),
        value: lateValue,
      ),
  ],
  color: color,
  showArea: showArea,
);

@UsageExample.show()
Widget _example(BuildContext context) => SizedBox(
  width: 360,
  child: StratumLineChart(
    series: [
      StratumLineSeries(
        points: [
          StratumLinePoint(date: DateTime(2026, 1, 1), value: 12),
          StratumLinePoint(date: DateTime(2026, 1, 4), value: 30),
          StratumLinePoint(date: DateTime(2026, 1, 7), value: 24),
        ],
        color: ColorEnum.brand,
        showArea: true,
      ),
    ],
    from: DateTime(2026, 1, 1),
    to: DateTime(2026, 1, 7),
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40000541-109440',
  ),
  usage: _$usage,
  dos: [
    'Pair each line with a `StratumChartLegend` of the same `color`, so no '
        'line rests on color alone.',
    'Put the numbers a reader needs in text beside the chart, since the '
        'chart reads as one image.',
    'Keep every point inside `from` and `to`; a point outside is dropped.',
    'Give the chart a parent with a bounded width.',
  ],
  donts: [
    'Use it when the values split one whole into parts; the pie chart takes '
        'that.',
    'Use it for a single share from 0 to 100; the chart bar item takes '
        'that.',
    'Place it in an unbounded horizontal scroll view or row.',
  ],
  accessibility: [
    'A screen reader reads one image with no children; the app puts the '
        'numbers in text beside it.',
    'A loading chart reads `Loading`, or its `loadingLabel`; a chart with no '
        'points reads `No data`, or its `noDataLabel`.',
    'Every line meets 3:1 against the page in every bundled theme.',
    'The chart takes no focus, no tap, and no hover.',
    'The lines move to new values at once, and the loading shimmer stops, '
        'while reduced motion is on.',
    'The chart keeps its size at 200% text scale.',
  ],
);

const meta = Meta(StratumLineChart.new, argsType: LineChartKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Line chart',
  path: CatalogFolder.chartAndGraphs,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

final _seriesPresets = <RequiredPreset<List<StratumLineSeries>>>[
  RequiredPreset(
    'One line',
    (context) => [
      _line([12, 30, 24, 40, 36, 52, 48], showArea: true, lateValue: 44),
    ],
  ),
  RequiredPreset(
    'Two lines',
    (context) => [
      _line([12, 30, 24, 40, 36, 52, 48], showArea: true),
      _line([20, 18, 26, 22, 30, 28, 34], color: ColorEnum.amber),
    ],
  ),
  RequiredPreset(
    'Equal values',
    (context) => [
      _line([5, 5, 5, 5, 5]),
    ],
  ),
  RequiredPreset(
    'All zero',
    (context) => [
      _line([0, 0, 0, 0]),
    ],
  ),
  RequiredPreset(
    'One point',
    (context) => [
      _line([8]),
    ],
  ),
  RequiredPreset('No points', (context) => [_line([])]),
];

final _fromPresets = <RequiredPreset<DateTime>>[
  RequiredPreset('1 Jan 2026', (context) => _start),
];

final _toPresets = <RequiredPreset<DateTime>>[
  RequiredPreset('8 Jan 2026', (context) => _end),
  RequiredPreset('31 Jan 2026', (context) => DateTime(2026, 1, 31)),
];

final _styles = <Preset<WidgetStyle>>[
  const Preset.none(),
  Preset('Padded', _padded),
];

WidgetStyle _padded(BuildContext context) =>
    WidgetStyle(padding: SpaceDirectional.insetAll(context.theme.space.md));

/// A fresh set of knobs: one per constructor param, in constructor order.
LineChartKnobsArgs _knobs() => LineChartKnobsArgs(
  series: requiredPresetKnob('series', _seriesPresets),
  from: requiredPresetKnob('from', _fromPresets),
  to: requiredPresetKnob('to', _toPresets),
  loadingLabel: presetKnob('loadingLabel', lineChartLoadingLabelPresets),
  noDataLabel: presetKnob('noDataLabel', lineChartNoDataLabelPresets),
  today: presetKnob('today', lineChartTodayPresets),
  todayLabel: presetKnob('todayLabel', lineChartTodayLabelPresets),
  compareValue: presetKnob('compareValue', lineChartCompareValuePresets),
  formatValue: presetKnob('formatValue', lineChartFormatValuePresets),
  chartTypeLabel: presetKnob('chartTypeLabel', lineChartChartTypeLabelPresets),
  semanticsLabel: presetKnob('semanticsLabel', lineChartSemanticsLabelPresets),
  upLabel: presetKnob('upLabel', lineChartUpLabelPresets),
  downLabel: presetKnob('downLabel', lineChartDownLabelPresets),
  customHeight: presetKnob('customHeight', lineChartCustomHeightPresets),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
LineChartKnobsArgs _fixedKnobs() => LineChartKnobsArgs.fixed(
  series: _seriesPresets.first,
  from: _fromPresets.first,
  to: _toPresets.first,
  loadingLabel: lineChartLoadingLabelPresets.first,
  noDataLabel: lineChartNoDataLabelPresets.first,
  today: lineChartTodayPresets.first,
  todayLabel: lineChartTodayLabelPresets.first,
  compareValue: lineChartCompareValuePresets.first,
  formatValue: lineChartFormatValuePresets.first,
  chartTypeLabel: lineChartChartTypeLabelPresets.first,
  semanticsLabel: lineChartSemanticsLabelPresets.first,
  upLabel: lineChartUpLabelPresets.first,
  downLabel: lineChartDownLabelPresets.first,
  customHeight: lineChartCustomHeightPresets.first,
  customStyle: _styles.first,
);

/// Gives a chart the bounded width it needs.
Widget _sized(Widget chart) => SizedBox(width: 360, child: chart);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumLineChart _frameChild(BuildContext context, LineChartKnobsArgs args) =>
    StratumLineChart(
      series: [
        _line([1, 2, 3]),
      ],
      from: _start,
      to: _end,
    );

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumLineChart(
    series: args.series.valueOf(context),
    from: args.from.valueOf(context),
    to: args.to.valueOf(context),
    loading: args.loading,
    loadingLabel: args.loadingLabel.build(context),
    noDataLabel: args.noDataLabel.build(context),
    layout: args.layout,
    showNumbers: args.showNumbers,
    showGridRows: args.showGridRows,
    showBaseRow: args.showBaseRow,
    showTopDates: args.showTopDates,
    showBottomDates: args.showBottomDates,
    today: args.today.build(context),
    todayLabel: args.todayLabel.build(context),
    compareValue: args.compareValue.build(context),
    formatValue: args.formatValue.build(context),
    chartTypeLabel: args.chartTypeLabel.build(context),
    semanticsLabel: args.semanticsLabel.build(context),
    upLabel: args.upLabel.build(context),
    downLabel: args.downLabel.build(context),
    customHeight: args.customHeight.build(context),
    customStyle: args.customStyle.build(context),
  ),
);

/// One Variants cell: an area line with one marker or row setting.
VariantCell _markerCell(
  String caption, {
  num? compareValue,
  DateTime? today,
  StratumChartLayout layout = StratumChartLayout.full,
  bool showNumbers = true,
  bool showGridRows = true,
  bool showBaseRow = true,
  bool showTopDates = true,
  bool showBottomDates = true,
}) => VariantCell(
  caption: caption,
  child: _sized(
    StratumLineChart(
      series: [
        _line([12, 30, 24, 40, 36], showArea: true),
      ],
      from: _start,
      to: _start.add(const Duration(days: 4)),
      customHeight: 160,
      compareValue: compareValue,
      today: today,
      layout: layout,
      showNumbers: showNumbers,
      showGridRows: showGridRows,
      showBaseRow: showBaseRow,
      showTopDates: showTopDates,
      showBottomDates: showBottomDates,
    ),
  ),
);

/// A chart of [values] at its default height.
StratumLineChart _atDefaultHeight(
  List<num> values, {
  StratumChartLayout layout = StratumChartLayout.full,
}) => StratumLineChart(
  series: [_line(values, showArea: true)],
  from: _start,
  to: _start.add(Duration(days: values.length - 1)),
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
            child: _sized(
              StratumLineChart(
                series: [
                  _line([12, 30, 24, 40], color: color),
                ],
                from: _start,
                to: _start.add(const Duration(days: 3)),
                customHeight: 120,
              ),
            ),
          ),
      ],
    ),
    VariantSection(
      title: 'marker and rows',
      cells: [
        _markerCell('compare rise', compareValue: 24),
        _markerCell('compare fall', compareValue: 48),
        _markerCell('today line', today: _start.add(const Duration(days: 2))),
        _markerCell('compact rows', layout: StratumChartLayout.compact),
        _markerCell('no numbers', showNumbers: false),
        _markerCell('no grid rows', showGridRows: false),
        _markerCell('no base row', showBaseRow: false),
        _markerCell('no top dates', showTopDates: false),
        _markerCell('no bottom dates', showBottomDates: false),
        _markerCell('no dates', showTopDates: false, showBottomDates: false),
      ],
    ),
    VariantSection(
      title: 'look',
      cells: [
        VariantCell(
          caption: 'line',
          child: _sized(
            StratumLineChart(
              series: [
                _line([12, 30, 24, 40, 36]),
              ],
              from: _start,
              to: _start.add(const Duration(days: 4)),
              customHeight: 120,
            ),
          ),
        ),
        VariantCell(
          caption: 'area',
          child: _sized(
            StratumLineChart(
              series: [
                _line([12, 30, 24, 40, 36], showArea: true),
              ],
              from: _start,
              to: _start.add(const Duration(days: 4)),
              customHeight: 120,
            ),
          ),
        ),
        VariantCell(
          caption: 'two lines',
          child: _sized(
            StratumLineChart(
              series: [
                _line([12, 30, 24, 40, 36], showArea: true),
                _line([20, 18, 26, 22, 30], color: ColorEnum.amber),
              ],
              from: _start,
              to: _start.add(const Duration(days: 4)),
              customHeight: 120,
            ),
          ),
        ),
        VariantCell(
          caption: 'equal values',
          child: _sized(
            StratumLineChart(
              series: [
                _line([5, 5, 5, 5, 5]),
              ],
              from: _start,
              to: _start.add(const Duration(days: 4)),
              customHeight: 120,
            ),
          ),
        ),
        VariantCell(
          caption: 'one point',
          child: _sized(
            StratumLineChart(
              series: [
                _line([8]),
              ],
              from: _start,
              to: _start.add(const Duration(days: 4)),
              customHeight: 120,
            ),
          ),
        ),
        VariantCell(
          caption: 'loading',
          child: _sized(
            StratumLineChart(
              series: [
                _line([12, 30, 24, 40, 36]),
              ],
              from: _start,
              to: _start.add(const Duration(days: 4)),
              loading: true,
              customHeight: 120,
            ),
          ),
        ),
        VariantCell(
          caption: 'no data',
          child: _sized(
            StratumLineChart(
              series: const [],
              from: _start,
              to: _start.add(const Duration(days: 4)),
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

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => StratumLineChart(
      series: [
        _line([12, 30, 24, 40, 36, 52, 48], showArea: true),
        _line([20, 18, 26, 22, 30, 28, 34], color: ColorEnum.amber),
      ],
      from: _start,
      to: _end,
    ),
    states: [
      AccessibilityState(
        name: _loadingWord,
        cue: const SampleText(
          th: 'หน้าจออ่านว่ากำลังโหลด และเส้นเป็นเงาวิบวับ',
          en: 'A screen reader reads Loading, and the line is a shimmer',
        ),
        build: (context) => StratumLineChart(
          series: [
            _line([12, 30, 24, 40, 36]),
          ],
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
            StratumLineChart(series: const [], from: _start, to: _end),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _trafficScenario = 'Analytics: visits this week';
const _storeScenario = 'E-commerce: orders and returns';
const _bankScenario = 'Banking: balance over a week';

const _trafficTitle = SampleText(th: 'ผู้เข้าชมสัปดาห์นี้', en: 'Visits');
const _storeTitle = SampleText(th: 'คำสั่งซื้อและการคืนสินค้า', en: 'Orders');
const _bankTitle = SampleText(th: 'ยอดคงเหลือ 7 วัน', en: 'Balance');

/// A surface the scene draws a chart and its summary on.
Widget _card(
  BuildContext context, {
  required SampleText title,
  required StratumLineChart chart,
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
  chart: StratumLineChart(
    series: [
      _line([820, 940, 910, 1180, 1320, 1100, 1260], showArea: true),
    ],
    from: _start,
    to: _end,
  ),
  legends: const [StratumChartLegend(label: 'Visits', value: '1,260')],
);

Widget _storeScene(BuildContext context) => _card(
  context,
  title: _storeTitle,
  chart: StratumLineChart(
    series: [
      _line([120, 150, 140, 180, 210, 190, 240], color: ColorEnum.blue),
      _line([8, 12, 6, 14, 9, 11, 10], color: ColorEnum.red),
    ],
    from: _start,
    to: _end,
  ),
  legends: const [
    StratumChartLegend(color: ColorEnum.blue, label: 'Orders', value: '240'),
    StratumChartLegend(color: ColorEnum.red, label: 'Returns', value: '10'),
  ],
);

Widget _bankScene(BuildContext context) => _card(
  context,
  title: _bankTitle,
  chart: StratumLineChart(
    series: [
      _line([
        12500,
        12500,
        12500,
        12500,
        12500,
        12500,
        12500,
      ], color: ColorEnum.green),
    ],
    from: _start,
    to: _end,
  ),
  legends: const [
    StratumChartLegend(
      color: ColorEnum.green,
      label: 'Balance',
      value: '฿12,500',
    ),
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
