import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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
  size: NullableEnumArg<WidgetSize>(
    null,
    values: const [WidgetSize.small, WidgetSize.medium],
  ),
  customWidth: presetKnob('customWidth', chartLegendCustomWidthPresets),
  customHeight: presetKnob('customHeight', chartLegendCustomHeightPresets),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ChartLegendKnobsArgs _fixedKnobs() => ChartLegendKnobsArgs.fixed(
  label: _labels.first,
  value: _values.first,
  customWidth: chartLegendCustomWidthPresets.first,
  customHeight: chartLegendCustomHeightPresets.first,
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
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    loading: args.loading,
    customStyle: args.customStyle.build(context),
  ),
);

/// Figma's name of the legend variant that draws a green dot.
const _normalVariant = '📐 size=SMALL, 🚦 state=NORMAL · 40000541:4124';

/// The Variants story: each hue, and each look.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'color',
      cells: [
        for (final color in ColorEnum.values)
          VariantCell(
            caption: color == ColorEnum.green ? _normalVariant : color.name,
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
          caption: _normalVariant,
          child: StratumChartLegend(
            color: ColorEnum.green,
            label: 'Legend',
            value: '30%',
          ),
        ),
        VariantCell(
          caption: 'label only',
          child: StratumChartLegend(label: 'Legend'),
        ),
        VariantCell(
          caption: '📐 size=SMALL, 🚦 state=LOADING · 40000541:4128',
          child: StratumChartLegend(
            color: ColorEnum.green,
            label: 'Legend',
            value: '30%',
            loading: true,
          ),
        ),
        VariantCell(
          caption: '📐 size=MEDIUM, 🚦 state=NORMAL · 40002783:492580',
          child: StratumChartLegend(
            color: ColorEnum.green,
            label: 'Legend',
            value: '30%',
            size: WidgetSize.medium,
          ),
        ),
        VariantCell(
          caption: '📐 size=MEDIUM, 🚦 state=LOADING · 40002783:492584',
          child: StratumChartLegend(
            color: ColorEnum.green,
            label: 'Legend',
            value: '30%',
            size: WidgetSize.medium,
            loading: true,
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

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: chartLegendExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
