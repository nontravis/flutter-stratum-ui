import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_diff.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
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
import 'chart_arrow_diff_knobs.dart';

part 'chart_arrow_diff.stories.g.dart';
part 'chart_arrow_diff.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    const StratumChartArrowDiff(percent: 1.54);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40000541-4085',
  ),
  usage: _$usage,
  dos: [
    'Pair the arrow with context that says whether the change is good or '
        'bad, since up is not always better.',
    'Pass the change in percent units: `1.54` shows `+1.54%`.',
    'Set `upLabel` and `downLabel` to a phrase that names what the change '
        'is against, such as `Up 1.54 percent from last month`.',
  ],
  donts: [
    'Use it when the marker shows where estimates begin or where today '
        'sits; the estimate and today lines take those.',
    'Rely on the arrow color alone; the arrow shape and the sign carry the '
        'direction.',
    'Pass a value that is not a finite number.',
  ],
  accessibility: [
    'A screen reader reads one node in words, such as `Up 1.54 percent`, '
        '`Down 3.20 percent`, or `No change`.',
    'The arrow shape and the sign carry the direction, never the color '
        'alone.',
    'A change that rounds to zero draws no arrow and reads `No change`.',
    'The arrow takes no focus and no tap, and it moves nothing.',
    'The text grows with the text scale and never overflows.',
  ],
);

const meta = Meta(StratumChartArrowDiff.new, argsType: ChartArrowDiffKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Chart arrow diff',
  path: CatalogFolder.chartAndGraphs,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

final _upLabels = <Preset<String>>[
  const Preset.none(),
  Preset('From last month', (context) => 'Up from last month'),
];

final _downLabels = <Preset<String>>[
  const Preset.none(),
  Preset('From last month', (context) => 'Down from last month'),
];

final _noChangeLabels = <Preset<String>>[
  const Preset.none(),
  Preset('From last month', (context) => 'Same as last month'),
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
ChartArrowDiffKnobsArgs _knobs() => ChartArrowDiffKnobsArgs(
  upLabel: presetKnob('upLabel', _upLabels),
  downLabel: presetKnob('downLabel', _downLabels),
  noChangeLabel: presetKnob('noChangeLabel', _noChangeLabels),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ChartArrowDiffKnobsArgs _fixedKnobs() => ChartArrowDiffKnobsArgs.fixed(
  upLabel: _upLabels.first,
  downLabel: _downLabels.first,
  noChangeLabel: _noChangeLabels.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumChartArrowDiff _frameChild(
  BuildContext context,
  ChartArrowDiffKnobsArgs args,
) => const StratumChartArrowDiff(percent: 1.54);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumChartArrowDiff(
    percent: args.percent,
    upLabel: args.upLabel.build(context),
    downLabel: args.downLabel.build(context),
    noChangeLabel: args.noChangeLabel.build(context),
    customStyle: args.customStyle.build(context),
  ),
);

/// The Variants story: a rise, a fall, and no change.
Widget _variantsGrid() => const VariantsGrid(
  sections: [
    VariantSection(
      title: 'direction',
      cells: [
        VariantCell(
          caption: 'rise',
          child: StratumChartArrowDiff(percent: 1.54),
        ),
        VariantCell(
          caption: 'fall',
          child: StratumChartArrowDiff(percent: -1.54),
        ),
        VariantCell(
          caption: 'no change',
          child: StratumChartArrowDiff(percent: 0),
        ),
      ],
    ),
    VariantSection(
      title: 'size',
      cells: [
        VariantCell(
          caption: 'large rise',
          child: StratumChartArrowDiff(percent: 1234.5),
        ),
        VariantCell(
          caption: 'small fall',
          child: StratumChartArrowDiff(percent: -0.07),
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

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => const StratumChartArrowDiff(percent: 1.54),
    states: [
      AccessibilityState(
        name: const SampleText(th: 'ลดลง', en: 'Fall'),
        cue: const SampleText(
          th: 'หน้าจออ่านว่าลดลง และลูกศรชี้ลงพร้อมเครื่องหมายลบ',
          en:
              'A screen reader reads Down, and the arrow points down with a '
              'minus sign',
        ),
        build: (context) => const StratumChartArrowDiff(percent: -1.54),
      ),
      AccessibilityState(
        name: const SampleText(th: 'ไม่เปลี่ยนแปลง', en: 'No change'),
        cue: const SampleText(
          th: 'หน้าจออ่านว่าไม่เปลี่ยนแปลง และไม่มีลูกศร',
          en: 'A screen reader reads No change, and no arrow draws',
        ),
        build: (context) => const StratumChartArrowDiff(percent: 0),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _trafficScenario = 'Analytics: visits against last month';
const _storeScenario = 'E-commerce: sales against last month';
const _bankScenario = 'Banking: balance against last month';

const _trafficTitle = SampleText(th: 'ผู้เข้าชม', en: 'Visits');
const _storeTitle = SampleText(th: 'ยอดขาย', en: 'Sales');
const _bankTitle = SampleText(th: 'ยอดเงินคงเหลือ', en: 'Balance');

/// A surface the scene draws its figure and its change on.
Widget _card(
  BuildContext context, {
  required SampleText title,
  required String figure,
  required double percent,
}) => ContainerLayout(
  style: WidgetStyle(
    backgroundColor: context.theme.color.background.defaults.surface,
    borderRadius: BorderRadius.circular(context.theme.radius.lg),
    padding: SpaceDirectional.insetAll(context.theme.space.md),
  ),
  child: WrapLayout(
    crossAxisAlignment: WrapCrossAlignment.center,
    gap: context.theme.space.md,
    runGap: context.theme.space.sm,
    children: [
      ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [Text(title.of(context)), Text(figure)],
      ),
      StratumChartArrowDiff(percent: percent),
    ],
  ),
);

Widget _trafficScene(BuildContext context) =>
    _card(context, title: _trafficTitle, figure: '12,480', percent: 8.31);

Widget _storeScene(BuildContext context) =>
    _card(context, title: _storeTitle, figure: '฿96,200', percent: -3.2);

Widget _bankScene(BuildContext context) =>
    _card(context, title: _bankTitle, figure: '฿54,000', percent: 0);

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
