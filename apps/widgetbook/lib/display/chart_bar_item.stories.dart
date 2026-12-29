import '../kit/figma_variant.dart';

import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_bar_item.dart';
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
import 'chart_bar_item_knobs.dart';

part 'chart_bar_item.stories.g.dart';
part 'chart_bar_item.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    const StratumChartBarItem(percent: 40, color: ColorEnum.brand);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40000541-8507',
  ),
  usage: _$usage,
  dos: [
    'Give every bar a visible label beside it, such as its category, since '
        'the bar itself reads only its percent.',
    'Keep every bar of one set on the same 0 to 100 scale.',
    'Set `loading` while the value arrives, so the set keeps its place.',
  ],
  donts: [
    'Use it when the values split one whole into parts; the pie chart takes '
        'that.',
    'Use it when the reader follows change over a sequence; the line chart '
        'takes that.',
    'Rely on `color` alone to tell bars apart; a label or the value must '
        'say it.',
  ],
  accessibility: [
    'A screen reader reads one image whose value is the percent, such as '
        '`40%`, formatted for the locale.',
    'A loading bar reads `Loading`; a selected bar reads as selected.',
    'The bar takes no focus, no tap, and no hover.',
    'The loading shimmer stops while reduced motion is on.',
    'The bar keeps its size at 200% text scale.',
  ],
);

const meta = Meta(StratumChartBarItem.new, argsType: ChartBarItemKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Chart bar item',
  path: CatalogFolder.chartAndGraphs,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

final _styles = <Preset<WidgetStyle>>[
  const Preset.none(),
  const Preset('Wide', _wide),
  const Preset('Tall', _tall),
];

WidgetStyle _wide(BuildContext context) => const WidgetStyle(width: 32);

WidgetStyle _tall(BuildContext context) => const WidgetStyle(height: 160);

/// A fresh set of knobs: one per constructor param, in constructor order.
ChartBarItemKnobsArgs _knobs() => ChartBarItemKnobsArgs(
  customWidth: presetKnob('customWidth', chartBarItemCustomWidthPresets),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ChartBarItemKnobsArgs _fixedKnobs() => ChartBarItemKnobsArgs.fixed(
  customWidth: chartBarItemCustomWidthPresets.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumChartBarItem _frameChild(
  BuildContext context,
  ChartBarItemKnobsArgs args,
) => const StratumChartBarItem(percent: 40);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumChartBarItem(
    percent: args.percent,
    color: args.color,
    customWidth: args.customWidth.build(context),
    showBackground: args.showBackground,
    selected: args.selected,
    loading: args.loading,
    customStyle: args.customStyle.build(context),
  ),
);

/// The node id of the brand variant at every fifth percent from 0 to 100.
const _percentNodes = {
  0: '40000541:13458',
  5: '40000541:13442',
  10: '40000541:13470',
  15: '40000541:13486',
  20: '40000541:13502',
  25: '40000541:13518',
  30: '40000541:13534',
  35: '40000541:13550',
  40: '40000541:13566',
  45: '40000541:13582',
  50: '40000541:13598',
  55: '40000541:13614',
  60: '40000541:13630',
  65: '40000541:13646',
  70: '40000541:13662',
  75: '40000541:13678',
  80: '40000541:13694',
  85: '40000541:13710',
  90: '40000541:13726',
  95: '40000541:13742',
  100: '40000541:13758',
};

/// The node id of the variant at 60 percent of each color.
const _colorNodes = {
  ColorEnum.gray: '40001394:315820',
  ColorEnum.brand: '40000541:13630',
  ColorEnum.blue: '40000541:12974',
  ColorEnum.red: '40000541:12318',
  ColorEnum.green: '40000541:8544',
  ColorEnum.amber: '40000541:14286',
  ColorEnum.violet: '40000541:15598',
  ColorEnum.teal: '40000541:14942',
  ColorEnum.orange: '40001394:312212',
  ColorEnum.yellow: '40001394:312540',
  ColorEnum.lime: '40001394:312868',
  ColorEnum.emerald: '40001394:313196',
  ColorEnum.cyan: '40001394:313524',
  ColorEnum.sky: '40001394:313852',
  ColorEnum.indigo: '40001394:314180',
  ColorEnum.purple: '40001394:314508',
  ColorEnum.fuchsia: '40001394:314836',
  ColorEnum.pink: '40001394:315164',
  ColorEnum.rose: '40001394:315492',
};

/// Figma's name of a variant; the percent reads `05` for 5.
String _variantCaption(
  String node, {
  int percent = 60,
  ColorEnum color = ColorEnum.brand,
  String state = 'NORMAL',
  bool selected = false,
}) =>
    '🌈 color=${figmaColorName(color)}, 🚦 state=$state, '
    '✅ selected=${selected ? 'True' : 'False'}, '
    '🔖 percent=${percent == 5 ? '05' : percent} · $node';

/// The Variants story: each percent, each hue, and each look.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'percent',
      cells: [
        for (final MapEntry(key: percent, value: node) in _percentNodes.entries)
          VariantCell(
            caption: _variantCaption(node, percent: percent),
            child: StratumChartBarItem(percent: percent),
          ),
      ],
    ),
    VariantSection(
      title: 'color',
      cells: [
        for (final color in ColorEnum.values)
          VariantCell(
            caption: _variantCaption(_colorNodes[color]!, color: color),
            child: StratumChartBarItem(percent: 60, color: color),
          ),
      ],
    ),
    VariantSection(
      title: 'look',
      cells: [
        VariantCell(
          caption: _variantCaption('40000541:13630'),
          child: const StratumChartBarItem(percent: 60),
        ),
        const VariantCell(
          caption: 'no track',
          child: StratumChartBarItem(percent: 60, showBackground: false),
        ),
        VariantCell(
          caption: _variantCaption('40000541:13642', selected: true),
          child: const StratumChartBarItem(percent: 60, selected: true),
        ),
        VariantCell(
          caption: _variantCaption('40000541:13634', state: 'LOADING'),
          child: const StratumChartBarItem(percent: 60, loading: true),
        ),
        const VariantCell(
          caption: '40 px wide',
          child: StratumChartBarItem(percent: 60, customWidth: 40),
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
    build: (context) => const StratumChartBarItem(percent: 40),
    states: [
      AccessibilityState(
        name: const SampleText(th: 'ถูกเลือก', en: 'Selected'),
        cue: const SampleText(
          th: 'หน้าจออ่านว่าถูกเลือก และมีพื้นหลังที่ต่างออกไป',
          en: 'A screen reader reads it as selected, and the backdrop differs',
        ),
        build: (context) =>
            const StratumChartBarItem(percent: 40, selected: true),
      ),
      AccessibilityState(
        name: _loadingWord,
        cue: const SampleText(
          th: 'หน้าจออ่านว่ากำลังโหลด และแท่งเป็นเงาวิบวับ',
          en: 'A screen reader reads Loading, and the bar is a shimmer',
        ),
        build: (context) =>
            const StratumChartBarItem(percent: 40, loading: true),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: chartBarItemExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
