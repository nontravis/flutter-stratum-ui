import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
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
import 'chart_legend_knobs.dart';

part 'chart_legend.stories.g.dart';
part 'chart_legend.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    const StratumChartLegend(label: 'Direct', value: '28%');

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40000541-4123',
  ),
  usage: _$usage,
  dos: [
    'Give the legend the same `color` the chart draws its series in.',
    'Keep the label to short, parallel terms from the data, such as '
        '`Orders` and `Returns`.',
    'List the legends in the same order as the series.',
    'Set `loading` while the series names arrive, so the key keeps its '
        'place.',
  ],
  donts: [
    'Use it when every series is labeled directly on the chart.',
    'Rely on the dot color alone; the label names the series.',
    'Use it for a status that stands alone; the status indicator takes '
        'that.',
  ],
  accessibility: [
    'A screen reader reads one node, the label then the value, such as '
        '`Direct, 28%`; the dot adds none.',
    'A loading legend reads `Loading`.',
    'The legend takes no focus and no tap.',
    'The loading shimmer stops while reduced motion is on.',
    'A long text wraps at 200% text scale and never overflows.',
  ],
);

const meta = Meta(StratumChartLegend.new, argsType: ChartLegendKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Chart legend',
  path: CatalogFolder.chartAndGraphs,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _direct = SampleText(th: 'ทางตรง', en: 'Direct');
const _orders = SampleText(th: 'คำสั่งซื้อ', en: 'Orders');
const _long = SampleText(
  th: 'ค้นหาทางธรรมชาติจากเครื่องมือค้นหา',
  en: 'Organic search from every engine',
);

final _labels = <RequiredPreset<String>>[
  RequiredPreset('Short', (context) => _direct.of(context)),
  RequiredPreset('Orders', (context) => _orders.of(context)),
  RequiredPreset('Long', (context) => _long.of(context)),
];

final _values = <Preset<String>>[
  Preset('Percent', (context) => '28%'),
  Preset('Count', (context) => '1,240'),
  const Preset.none(),
];

final _styles = <Preset<WidgetStyle>>[
  const Preset.none(),
  Preset('Padded', _padded),
];

WidgetStyle _padded(BuildContext context) => WidgetStyle(
  padding: SpaceDirectional.insetSymmetric(
    horizontal: context.theme.space.sm,
    vertical: context.theme.space.xs,
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
ChartLegendKnobsArgs _knobs() => ChartLegendKnobsArgs(
  label: requiredPresetKnob('label', _labels),
  value: presetKnob('value', _values),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ChartLegendKnobsArgs _fixedKnobs() => ChartLegendKnobsArgs.fixed(
  label: _labels.first,
  value: _values.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumChartLegend _frameChild(
  BuildContext context,
  ChartLegendKnobsArgs args,
) => const StratumChartLegend(label: 'Direct', value: '28%');

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumChartLegend(
    color: args.color,
    label: args.label.valueOf(context),
    value: args.value.build(context),
    loading: args.loading,
    customStyle: args.customStyle.build(context),
  ),
);

/// The Variants story: each hue, and each look.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'color',
      cells: [
        for (final color in ColorEnum.values)
          VariantCell(
            caption: color.name,
            child: StratumChartLegend(
              color: color,
              label: 'Legend',
              value: '30%',
            ),
          ),
      ],
    ),
    const VariantSection(
      title: 'look',
      cells: [
        VariantCell(
          caption: 'label and value',
          child: StratumChartLegend(label: 'Legend', value: '30%'),
        ),
        VariantCell(
          caption: 'label only',
          child: StratumChartLegend(label: 'Legend'),
        ),
        VariantCell(
          caption: 'loading',
          child: StratumChartLegend(label: 'Legend', loading: true),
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
        StratumChartLegend(label: _direct.of(context), value: '28%'),
    states: [
      AccessibilityState(
        name: _loadingWord,
        cue: const SampleText(
          th: 'หน้าจออ่านว่ากำลังโหลด และจุดกับข้อความเป็นเงาวิบวับ',
          en:
              'A screen reader reads Loading, and the dot and text are a '
              'shimmer',
        ),
        build: (context) =>
            StratumChartLegend(label: _direct.of(context), loading: true),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _trafficScenario = 'Analytics: traffic sources';
const _storeScenario = 'E-commerce: orders and returns';
const _bankScenario = 'Banking: budget by category';

const _trafficTitle = SampleText(th: 'แหล่งที่มาของผู้เข้าชม', en: 'Traffic');
const _storeTitle = SampleText(th: 'คำสั่งซื้อและการคืนสินค้า', en: 'Orders');
const _bankTitle = SampleText(th: 'งบเดือนนี้', en: 'Budget');

const _sources = [
  (SampleText(th: 'ทางตรง', en: 'Direct'), '28%', ColorEnum.brand),
  (SampleText(th: 'ออร์แกนิก', en: 'Organic'), '22%', ColorEnum.green),
  (SampleText(th: 'อ้างอิง', en: 'Referral'), '18%', ColorEnum.amber),
  (SampleText(th: 'โซเชียล', en: 'Social'), '17%', ColorEnum.sky),
];

const _orderSeries = [
  (SampleText(th: 'คำสั่งซื้อ', en: 'Orders'), '1,240', ColorEnum.blue),
  (SampleText(th: 'คืนสินค้า', en: 'Returns'), '86', ColorEnum.red),
];

const _budgetSeries = [
  (SampleText(th: 'อาหาร', en: 'Food'), '฿8,000', ColorEnum.orange),
  (SampleText(th: 'เดินทาง', en: 'Travel'), '฿3,500', ColorEnum.sky),
  (SampleText(th: 'บิล', en: 'Bills'), '฿10,000', ColorEnum.red),
];

/// A surface the scene draws its legends on.
Widget _card(
  BuildContext context, {
  required SampleText title,
  required List<(SampleText, String, ColorEnum)> series,
}) => ContainerLayout(
  style: WidgetStyle(
    backgroundColor: context.theme.color.background.defaults.surface,
    borderRadius: BorderRadius.circular(context.theme.radius.lg),
    padding: SpaceDirectional.insetAll(context.theme.space.md),
  ),
  child: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    children: [
      Text(title.of(context)),
      for (final (label, value, color) in series)
        StratumChartLegend(
          color: color,
          label: label.of(context),
          value: value,
        ),
    ],
  ),
);

Widget _trafficScene(BuildContext context) =>
    _card(context, title: _trafficTitle, series: _sources);

Widget _storeScene(BuildContext context) =>
    _card(context, title: _storeTitle, series: _orderSeries);

Widget _bankScene(BuildContext context) =>
    _card(context, title: _bankTitle, series: _budgetSeries);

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
