import '../kit/figma_variant.dart';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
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
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'chart_figma_examples.dart';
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
    showDiff: args.showDiff,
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
      showDiff: compareValue != null,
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

/// The period Figma writes on a chart container, and the day its today line
/// marks, halfway along.
final _containerStart = DateTime(2025, 3);
final _containerEnd = DateTime(2025, 3, 31);
final _containerToday = DateTime(2025, 3, 16);

/// The values of a container cell, on Figma's scale of 10 up and down.
const _oneWay = <num>[2, 5, 4, 10, 6];
const _twoWay = <num>[6, -4, 10, -10, 2];

/// The days of the period that hold a value of a container cell.
const _containerDays = [0, 7, 15, 22, 30];

/// A chart of [values] at its default height, as a chart container draws it:
/// only the full layout marks today.
StratumLineChart _atDefaultHeight(
  List<num> values, {
  StratumChartLayout layout = StratumChartLayout.full,
}) => StratumLineChart(
  series: [
    StratumLineSeries(
      points: [
        for (final (index, day) in _containerDays.indexed)
          StratumLinePoint(
            date: _containerStart.add(Duration(days: day)),
            value: values[index],
          ),
      ],
      color: ColorEnum.brand,
      showArea: true,
    ),
  ],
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

/// The node id of the mock line variant of each color.
const _mockNodes = {
  ColorEnum.gray: '40001394:316312',
  ColorEnum.brand: '40000541:122114',
  ColorEnum.blue: '40000541:122231',
  ColorEnum.red: '40000541:122225',
  ColorEnum.green: '40000541:19332',
  ColorEnum.amber: '40000541:122237',
  ColorEnum.violet: '40000541:122249',
  ColorEnum.teal: '40000541:122243',
  ColorEnum.orange: '40001394:315960',
  ColorEnum.yellow: '40001394:315992',
  ColorEnum.lime: '40001394:316024',
  ColorEnum.emerald: '40001394:316056',
  ColorEnum.cyan: '40001394:316088',
  ColorEnum.sky: '40001394:316120',
  ColorEnum.indigo: '40001394:316152',
  ColorEnum.purple: '40001394:316184',
  ColorEnum.fuchsia: '40001394:316216',
  ColorEnum.pink: '40001394:316248',
  ColorEnum.rose: '40001394:316280',
};

/// The values of a mock variant, and the value its `+1.54%` marker compares
/// the last one with.
const _mockValues = <num>[12, 30, 24, 40];
const _mockCompareValue = 39.394;

String _mockCaption(ColorEnum color) =>
    '🌈 color=${figmaColorName(color)}, 🚦 state=NORMAL, 🔖 example=1 · '
    '${_mockNodes[color]}';

/// A chart as a mock variant draws it: the area line and its marker alone.
StratumLineChart _mockChart(ColorEnum color, {bool loading = false}) =>
    StratumLineChart(
      series: [_line(_mockValues, color: color, showArea: true)],
      from: _start,
      to: _start.add(Duration(days: _mockValues.length - 1)),
      showDiff: true,
      compareValue: _mockCompareValue,
      loading: loading,
      showNumbers: false,
      showGridRows: false,
      showBaseRow: false,
      showTopDates: false,
      showBottomDates: false,
      customHeight: 100,
    );

/// A cell of a mock variant.
VariantCell _mockCell(String caption, Widget chart) =>
    _figmaCell(caption, chart, width: 370);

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
          _mockCell(_mockCaption(color), _mockChart(color)),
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
        _mockCell(_mockCaption(ColorEnum.brand), _mockChart(ColorEnum.brand)),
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
        _mockCell(
          '🌈 color=BRAND, 🚦 state=LOADING, 🔖 example=-- · 40000541:122117',
          _mockChart(ColorEnum.brand, loading: true),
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

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: lineChartExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
