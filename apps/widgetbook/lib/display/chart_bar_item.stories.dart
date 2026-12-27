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
ChartBarItemKnobsArgs _knobs() =>
    ChartBarItemKnobsArgs(customStyle: presetKnob('customStyle', _styles));

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ChartBarItemKnobsArgs _fixedKnobs() =>
    ChartBarItemKnobsArgs.fixed(customStyle: _styles.first);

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
    showBackground: args.showBackground,
    selected: args.selected,
    loading: args.loading,
    customStyle: args.customStyle.build(context),
  ),
);

/// Every fifth percent from 0 to 100.
final _percents = [for (var percent = 0; percent <= 100; percent += 5) percent];

/// The Variants story: each percent, each hue, and each look.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'percent',
      cells: [
        for (final percent in _percents)
          VariantCell(
            caption: '$percent',
            child: StratumChartBarItem(percent: percent),
          ),
      ],
    ),
    VariantSection(
      title: 'color',
      cells: [
        for (final color in ColorEnum.values)
          VariantCell(
            caption: color.name,
            child: StratumChartBarItem(percent: 60, color: color),
          ),
      ],
    ),
    const VariantSection(
      title: 'look',
      cells: [
        VariantCell(caption: 'track', child: StratumChartBarItem(percent: 60)),
        VariantCell(
          caption: 'no track',
          child: StratumChartBarItem(percent: 60, showBackground: false),
        ),
        VariantCell(
          caption: 'selected',
          child: StratumChartBarItem(percent: 60, selected: true),
        ),
        VariantCell(
          caption: 'loading',
          child: StratumChartBarItem(percent: 60, loading: true),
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
