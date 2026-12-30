import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/sparkline.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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
import 'sparkline_knobs.dart';

part 'sparkline.stories.g.dart';
part 'sparkline.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const StratumSparkline(
  values: [4, 6, 5, 8, 7, 10],
  trendColor: StratumTrendColor.positive,
  semanticsLabel: 'Sales, rising over 30 days',
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40002796-68700',
  ),
  usage: _$usage,
  dos: [
    'Put it beside a number or in a table row, when the course matters more '
        'than each value.',
    'Set the color by whether the move is good: rising costs go up in the '
        'negative color.',
    'Give every line in a column the same width and the same period, so the '
        'rows compare.',
  ],
  donts: [
    'Use it when the reader must read a value or a date; use a line chart.',
    'Let the color alone say the direction; the number beside the line or '
        '`semanticsLabel` says it.',
  ],
  accessibility: [
    'A screen reader skips the line unless `semanticsLabel` is given; then it '
        'reads one image with that label.',
    'The line takes no focus, pointer, or key, so it adds no Tab stop.',
    'The line has no motion.',
    'The line keeps its size at 200% text scale.',
  ],
);

const meta = Meta(StratumSparkline.new, argsType: SparklineKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Sparkline',
  path: CatalogFolder.chartAndGraphs,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _rising = <num>[44, 35, 32, 44, 39, 50, 41, 50, 47, 56, 56];
const _falling = <num>[46, 53, 56, 45, 51, 40, 49, 52, 32];
const _steady = <num>[45, 47, 43, 46, 42, 46, 44, 47, 44, 45];

const _salesLabel = SampleText(
  th: 'ยอดขาย เพิ่มขึ้นในรอบ 30 วัน',
  en: 'Sales, rising over 30 days',
);

final _values = <RequiredPreset<List<num>>>[
  RequiredPreset('Rising', (context) => _rising),
  RequiredPreset('Falling', (context) => _falling),
  RequiredPreset('Steady', (context) => _steady),
  RequiredPreset('One value', (context) => const [7]),
  RequiredPreset('No value', (context) => const []),
];

final _semanticsLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => _salesLabel.of(context)),
];

final _styles = <Preset<WidgetStyle>>[
  const Preset.none(),
  Preset(
    'Blue',
    (context) =>
        WidgetStyle(foregroundColor: context.theme.color.icon.color.blue),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
SparklineKnobsArgs _knobs() => SparklineKnobsArgs(
  values: requiredPresetKnob('values', _values),
  semanticsLabel: presetKnob('semanticsLabel', _semanticsLabels),
  size: NullableEnumArg<WidgetSize>(
    null,
    values: const [WidgetSize.small, WidgetSize.medium],
  ),
  customWidth: presetKnob('customWidth', sparklineCustomWidthPresets),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SparklineKnobsArgs _fixedKnobs() => SparklineKnobsArgs.fixed(
  values: _values.first,
  semanticsLabel: _semanticsLabels.first,
  customWidth: sparklineCustomWidthPresets.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSparkline _frameChild(BuildContext context, SparklineKnobsArgs args) =>
    const StratumSparkline(values: _rising);

/// The line of an Accessibility scenario, with its label.
Widget _labeled(BuildContext context) => StratumSparkline(
  values: _rising,
  trendColor: StratumTrendColor.positive,
  semanticsLabel: _salesLabel.of(context),
);

/// The first node of the Figma set; its variants take every second id, in the
/// order size, color, direction.
const _firstVariantNode = 68664;

/// The Figma variants of one [size] step: each color in each direction.
VariantSection _variantsOf(String figmaSize, WidgetSize size, int sizeIndex) {
  const colors = {
    'POSITIVE': StratumTrendColor.positive,
    'NEGATIVE': StratumTrendColor.negative,
    'NEUTRAL': StratumTrendColor.neutral,
  };
  const directions = {'UP': _rising, 'DOWN': _falling, 'STABLE': _steady};
  var node = _firstVariantNode + sizeIndex * 18;
  final cells = <VariantCell>[];
  for (final color in colors.entries) {
    for (final direction in directions.entries) {
      cells.add(
        VariantCell(
          caption:
              '📐 size=$figmaSize, ➡️ direction=${direction.key}, '
              '🌈 color=${color.key} · 40002796:$node',
          child: StratumSparkline(
            values: direction.value,
            trendColor: color.value,
            size: size,
          ),
        ),
      );
      node += 2;
    }
  }
  return VariantSection(title: figmaSize, cells: cells);
}

/// The Variants story: the 18 Figma variants.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    _variantsOf('MEDIUM', WidgetSize.medium, 0),
    _variantsOf('SMALL', WidgetSize.small, 1),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumSparkline(
    values: args.values.valueOf(context),
    semanticsLabel: args.semanticsLabel.build(context),
    trendColor: args.trendColor,
    size: args.size,
    customWidth: args.customWidth.build(context),
    themeMode: args.themeMode,
    customStyle: args.customStyle.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

const _costsLabel = SampleText(
  th: 'ค่าใช้จ่าย เพิ่มขึ้นในรอบ 30 วัน',
  en: 'Costs, rising over 30 days',
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _labeled,
    states: [
      AccessibilityState(
        name: const SampleText(th: 'ข่าวดี', en: 'Good news'),
        cue: const SampleText(
          th: 'รูปเส้นวิ่งขึ้น และหน้าจออ่านว่ายอดขายเพิ่มขึ้น',
          en: 'The line climbs, and a screen reader reads rising sales',
        ),
        build: _labeled,
      ),
      AccessibilityState(
        name: const SampleText(th: 'ข่าวร้าย', en: 'Bad news'),
        cue: const SampleText(
          th: 'รูปเส้นวิ่งขึ้น และหน้าจออ่านว่าค่าใช้จ่ายเพิ่มขึ้น',
          en: 'The line climbs, and a screen reader reads rising costs',
        ),
        build: (context) => StratumSparkline(
          values: _rising,
          trendColor: StratumTrendColor.negative,
          semanticsLabel: _costsLabel.of(context),
        ),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _tableScenario = 'Shop - sales of each product';
const _revenueScenario = 'Banking - revenue rising';
const _costsScenario = 'Operations - costs rising';

typedef _Trend = ({
  SampleText name,
  SampleText number,
  SampleText label,
  List<num> values,
  StratumTrendColor color,
});

const _products = <_Trend>[
  (
    name: SampleText(th: 'กาแฟคั่ว', en: 'Roasted coffee'),
    number: SampleText(th: '1,240 ชิ้น', en: '1,240 sold'),
    label: SampleText(
      th: 'ยอดขายกาแฟคั่ว เพิ่มขึ้นในรอบ 30 วัน',
      en: 'Roasted coffee sales, rising over 30 days',
    ),
    values: _rising,
    color: StratumTrendColor.positive,
  ),
  (
    name: SampleText(th: 'ชาเขียว', en: 'Green tea'),
    number: SampleText(th: '860 ชิ้น', en: '860 sold'),
    label: SampleText(
      th: 'ยอดขายชาเขียว ลดลงในรอบ 30 วัน',
      en: 'Green tea sales, falling over 30 days',
    ),
    values: _falling,
    color: StratumTrendColor.negative,
  ),
  (
    name: SampleText(th: 'โกโก้', en: 'Cocoa'),
    number: SampleText(th: '512 ชิ้น', en: '512 sold'),
    label: SampleText(
      th: 'ยอดขายโกโก้ ทรงตัวในรอบ 30 วัน',
      en: 'Cocoa sales, steady over 30 days',
    ),
    values: _steady,
    color: StratumTrendColor.neutral,
  ),
];

const _revenue = <_Trend>[
  (
    name: SampleText(th: 'รายได้เดือนนี้', en: 'Revenue this month'),
    number: SampleText(th: '฿128,400', en: '฿128,400'),
    label: SampleText(
      th: 'รายได้ เพิ่มขึ้นในรอบ 30 วัน',
      en: 'Revenue, rising over 30 days',
    ),
    values: _rising,
    color: StratumTrendColor.positive,
  ),
];

const _costs = <_Trend>[
  (
    name: SampleText(th: 'ค่าใช้จ่ายเดือนนี้', en: 'Costs this month'),
    number: SampleText(th: '฿64,200', en: '฿64,200'),
    label: _costsLabel,
    values: _rising,
    color: StratumTrendColor.negative,
  ),
];

/// A card of [rows], each a name, a number, and its small line, with the lines
/// in one column.
Widget _table(BuildContext context, List<_Trend> rows) => ContainerLayout(
  style: WidgetStyle(
    backgroundColor: context.theme.color.background.defaults.surface,
    borderRadius: BorderRadius.circular(context.theme.radius.lg),
    padding: SpaceDirectional.insetAll(context.theme.space.md),
  ),
  child: ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    gap: context.theme.space.sm,
    children: [
      for (final row in rows)
        RowLayout(
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: context.theme.space.sm,
          children: [
            Expanded(child: Text(row.name.of(context))),
            Text(row.number.of(context)),
            StratumSparkline(
              values: row.values,
              trendColor: row.color,
              size: WidgetSize.small,
              semanticsLabel: row.label.of(context),
            ),
          ],
        ),
    ],
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _tableScenario,
      scene: (context) => _table(context, _products),
    ),
    ExampleScenario(
      name: _revenueScenario,
      scene: (context) => _table(context, _revenue),
    ),
    ExampleScenario(
      name: _costsScenario,
      scene: (context) => _table(context, _costs),
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
