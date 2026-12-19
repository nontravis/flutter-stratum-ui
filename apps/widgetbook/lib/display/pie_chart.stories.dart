import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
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
import 'pie_chart_knobs.dart';

part 'pie_chart.stories.g.dart';
part 'pie_chart.stories.usage.g.dart';

/// Slices labeled `Part 1`, `Part 2`, and so on, one hue each from [colors].
List<StratumPieSlice> _slices(List<num> values, List<ColorEnum> colors) => [
  for (var part = 0; part < values.length; part++)
    StratumPieSlice(
      label: 'Part ${part + 1}',
      value: values[part],
      color: colors[part % colors.length],
    ),
];

const _hues = [
  ColorEnum.red,
  ColorEnum.green,
  ColorEnum.blue,
  ColorEnum.amber,
  ColorEnum.violet,
];

@UsageExample.show()
Widget _example(BuildContext context) => const StratumPieChart(
  slices: [
    StratumPieSlice(label: 'Direct', value: 28, color: ColorEnum.red),
    StratumPieSlice(label: 'Organic', value: 22, color: ColorEnum.green),
    StratumPieSlice(label: 'Referral', value: 50, color: ColorEnum.blue),
  ],
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40000541-16422',
  ),
  usage: _$usage,
  dos: [
    'Keep to a few slices, each with a distinct `label`; the chart reads '
        'each label and share aloud.',
    'Make the slices add up to the whole the reader expects.',
    'Pair each slice with a `StratumChartLegend` entry or a text label, '
        'since the angles carry no numbers.',
  ],
  donts: [
    'Use it when the values do not add up to one whole; the bar chart takes '
        'that.',
    'Use it when the reader follows change over a sequence; the line chart '
        'takes that.',
    'Rely on `color` alone to tell slices apart.',
  ],
  accessibility: [
    'A screen reader reads one image whose label lists every slice label and '
        'its share, such as `Direct 28%`, formatted for the locale.',
    'A loading chart reads `Loading`, or its `loadingLabel`; an empty ring '
        'reads `No data`, or its `noDataLabel`.',
    'Every slice meets 3:1 against the page in every bundled theme.',
    'The chart takes no focus, no tap, and no hover.',
    'The slices move to new values at once, and the shimmer stops, while '
        'reduced motion is on.',
    'The chart keeps its size at 200% text scale.',
  ],
);

const meta = Meta(StratumPieChart.new, argsType: PieChartKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Pie chart',
  path: CatalogFolder.chartAndGraphs,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

final _slicesPresets = <RequiredPreset<List<StratumPieSlice>>>[
  RequiredPreset(
    'Five slices',
    (context) => _slices([28, 22, 18, 17, 15], _hues),
  ),
  RequiredPreset('Two slices', (context) => _slices([60, 40], _hues)),
  RequiredPreset('One slice', (context) => _slices([100], _hues)),
  RequiredPreset('A zero slice', (context) => _slices([50, 0, 30, 20], _hues)),
  RequiredPreset('All zero', (context) => _slices([0, 0, 0], _hues)),
  RequiredPreset('No slices', (context) => const []),
];

final _styles = <Preset<WidgetStyle>>[
  const Preset.none(),
  Preset('Padded', _padded),
];

WidgetStyle _padded(BuildContext context) =>
    WidgetStyle(padding: SpaceDirectional.insetAll(context.theme.space.md));

/// A fresh set of knobs: one per constructor param, in constructor order.
PieChartKnobsArgs _knobs() => PieChartKnobsArgs(
  slices: requiredPresetKnob('slices', _slicesPresets),
  customSize: presetKnob('customSize', pieChartCustomSizePresets),
  loadingLabel: presetKnob('loadingLabel', pieChartLoadingLabelPresets),
  noDataLabel: presetKnob('noDataLabel', pieChartNoDataLabelPresets),
  chartTypeLabel: presetKnob('chartTypeLabel', pieChartChartTypeLabelPresets),
  semanticsLabel: presetKnob('semanticsLabel', pieChartSemanticsLabelPresets),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
PieChartKnobsArgs _fixedKnobs() => PieChartKnobsArgs.fixed(
  slices: _slicesPresets.first,
  customSize: pieChartCustomSizePresets.first,
  loadingLabel: pieChartLoadingLabelPresets.first,
  noDataLabel: pieChartNoDataLabelPresets.first,
  chartTypeLabel: pieChartChartTypeLabelPresets.first,
  semanticsLabel: pieChartSemanticsLabelPresets.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumPieChart _frameChild(BuildContext context, PieChartKnobsArgs args) =>
    StratumPieChart(slices: _slices([1, 2, 3], _hues));

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumPieChart(
    slices: args.slices.valueOf(context),
    customSize: args.customSize.build(context),
    loading: args.loading,
    loadingLabel: args.loadingLabel.build(context),
    noDataLabel: args.noDataLabel.build(context),
    chartTypeLabel: args.chartTypeLabel.build(context),
    semanticsLabel: args.semanticsLabel.build(context),
    customStyle: args.customStyle.build(context),
  ),
);

/// A 120 px chart of [slices].
Widget _small(List<StratumPieSlice> slices, {bool loading = false}) =>
    StratumPieChart(slices: slices, customSize: 120, loading: loading);

/// A hue to sit beside [color] that is not [color] itself.
ColorEnum _partner(ColorEnum color) =>
    color == ColorEnum.gray ? ColorEnum.brand : ColorEnum.gray;

/// The Variants story: each hue, and each look.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'color',
      cells: [
        for (final color in ColorEnum.values)
          VariantCell(
            caption: color.name,
            child: _small(_slices([60, 40], [color, _partner(color)])),
          ),
      ],
    ),
    VariantSection(
      title: 'look',
      cells: [
        VariantCell(
          caption: 'five slices',
          child: _small(_slices([28, 22, 18, 17, 15], _hues)),
        ),
        VariantCell(caption: 'one slice', child: _small(_slices([100], _hues))),
        VariantCell(
          caption: 'a zero slice',
          child: _small(_slices([50, 0, 30, 20], _hues)),
        ),
        VariantCell(caption: 'empty', child: _small(_slices([0, 0], _hues))),
        VariantCell(
          caption: 'loading',
          child: _small(_slices([1, 2], _hues), loading: true),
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

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) =>
        StratumPieChart(slices: _slices([28, 22, 18, 17, 15], _hues)),
    states: [
      AccessibilityState(
        name: _loadingWord,
        cue: const SampleText(
          th: 'หน้าจออ่านว่ากำลังโหลด และวงแหวนเป็นเงาวิบวับ',
          en: 'A screen reader reads Loading, and the ring is a shimmer',
        ),
        build: (context) =>
            StratumPieChart(slices: _slices([1, 2], _hues), loading: true),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _trafficScenario = 'Analytics: traffic by source';
const _storeScenario = 'E-commerce: sales by category';
const _bankScenario = 'Banking: spending by category';

const _trafficTitle = SampleText(th: 'ที่มาของผู้เข้าชม', en: 'Traffic');
const _storeTitle = SampleText(th: 'ยอดขายตามหมวด', en: 'Sales');
const _bankTitle = SampleText(th: 'ค่าใช้จ่ายตามหมวด', en: 'Spending');

/// A surface the scene draws a chart and its legend on.
Widget _card(
  BuildContext context, {
  required SampleText title,
  required StratumPieChart chart,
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
    children: [Text(title.of(context)), chart, ...legends],
  ),
);

Widget _trafficScene(BuildContext context) => _card(
  context,
  title: _trafficTitle,
  chart: const StratumPieChart(
    slices: [
      StratumPieSlice(label: 'Direct', value: 28, color: ColorEnum.red),
      StratumPieSlice(label: 'Organic', value: 22, color: ColorEnum.green),
      StratumPieSlice(label: 'Referral', value: 18, color: ColorEnum.blue),
      StratumPieSlice(label: 'Social', value: 17, color: ColorEnum.amber),
      StratumPieSlice(label: 'Email', value: 15, color: ColorEnum.violet),
    ],
  ),
  legends: const [
    StratumChartLegend(color: ColorEnum.red, label: 'Direct', value: '28%'),
    StratumChartLegend(color: ColorEnum.green, label: 'Organic', value: '22%'),
    StratumChartLegend(color: ColorEnum.blue, label: 'Referral', value: '18%'),
    StratumChartLegend(color: ColorEnum.amber, label: 'Social', value: '17%'),
    StratumChartLegend(color: ColorEnum.violet, label: 'Email', value: '15%'),
  ],
);

Widget _storeScene(BuildContext context) => _card(
  context,
  title: _storeTitle,
  chart: const StratumPieChart(
    customSize: 200,
    slices: [
      StratumPieSlice(label: 'Shoes', value: 640, color: ColorEnum.orange),
      StratumPieSlice(label: 'Bags', value: 310, color: ColorEnum.teal),
      StratumPieSlice(label: 'Hats', value: 90, color: ColorEnum.violet),
    ],
  ),
  legends: const [
    StratumChartLegend(color: ColorEnum.orange, label: 'Shoes', value: '640'),
    StratumChartLegend(color: ColorEnum.teal, label: 'Bags', value: '310'),
    StratumChartLegend(color: ColorEnum.violet, label: 'Hats', value: '90'),
  ],
);

Widget _bankScene(BuildContext context) => _card(
  context,
  title: _bankTitle,
  chart: const StratumPieChart(
    customSize: 160,
    slices: [
      StratumPieSlice(label: 'Food', value: 4200, color: ColorEnum.orange),
      StratumPieSlice(label: 'Travel', value: 1800, color: ColorEnum.sky),
      StratumPieSlice(label: 'Bills', value: 6500, color: ColorEnum.red),
    ],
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
