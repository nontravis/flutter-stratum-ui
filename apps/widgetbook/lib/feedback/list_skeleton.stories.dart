import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/list_skeleton/list_skeleton.dart';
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
import '../kit/sample_text.dart';
import '../kit/story_set.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'list_skeleton_knobs.dart';
import 'loading_range_knob.dart';

part 'list_skeleton.stories.g.dart';
part 'list_skeleton.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumListSkeleton(dimension: 24);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3749-114501',
  ),
  usage: _$usage,
  dos: [
    'Show about as many rows as fill the view, so the list does not seem longer than it will be.',
  ],
  donts: [
    'Use it for one block of text; that takes the text skeleton.',
    'Use it for one picture or one round photo; that takes the square or oval skeleton.',
  ],
  accessibility: [
    'The shape stays out of the semantics tree; mark the region busy from '
        'the skeleton mode or from the app.',
    'The shimmer stops on the base color when motion is reduced.',
  ],
);

const meta = Meta(StratumListSkeleton.new, argsType: ListSkeletonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'List skeleton',
  path: CatalogFolder.loading,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
ListSkeletonKnobsArgs _knobs() => ListSkeletonKnobsArgs(
  dimension: skeletonDimensionKnob(initial: 24, min: 8, max: 96),
  shimmerDuration: shimmerDurationKnob(),
  shimmerBand: shimmerBandKnob(),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ListSkeletonKnobsArgs _fixedKnobs() => ListSkeletonKnobsArgs.fixed();

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumListSkeleton _frameChild(
  BuildContext context,
  ListSkeletonKnobsArgs args,
) => const StratumListSkeleton(dimension: 24);

/// The shape that fills the box its story frame gives it.
Widget _filling(BuildContext context) =>
    fixedBox(width: 160, height: 96, child: const StratumListSkeleton());

/// The width of one skeleton of the Variants story, in px.
const _variantWidth = 240.0;

/// Every dimension of the Figma set, in logical px.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'dimension',
      cells: [
        for (final dimension in const [
          12,
          16,
          18,
          20,
          24,
          28,
          32,
          36,
          40,
          48,
          56,
          64,
        ])
          VariantCell(
            caption: '$dimension',
            child: SizedBox(
              width: _variantWidth,
              child: StratumListSkeleton(dimension: dimension.toDouble()),
            ),
          ),
      ],
    ),
    VariantSection(
      title: 'box',
      cells: [
        VariantCell(
          caption: 'Free',
          child: fixedBox(
            width: _variantWidth,
            height: 96,
            child: const StratumListSkeleton(),
          ),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  builder: (context, args) => StratumListSkeleton(
    themeMode: args.themeMode,
    dimension: args.dimension,
    shimmerDuration: Duration(milliseconds: args.shimmerDuration),
    shimmerBand: args.shimmerBand,
  ),
  setup: (context, child, args) =>
      PlaygroundFrame(child: Story.defaultSetup(context, child, args)),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _filling),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _socialScenario = 'Social: loading a feed';
const _bankScenario = 'Banking: loading transactions';
const _foodScenario = 'Food delivery: loading restaurants';

const _socialSection = SampleText(th: 'ฟีดของคุณ', en: 'Your feed');
const _bankSection = SampleText(th: 'รายการล่าสุด', en: 'Recent transactions');
const _foodSection = SampleText(th: 'ร้านใกล้คุณ', en: 'Restaurants near you');

/// [rows] list skeletons of [dimension] under a [section] title.
Widget _list(
  BuildContext context, {
  required SampleText section,
  required int rows,
  required double dimension,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(section.of(context)),
    for (var row = 0; row < rows; row++)
      StratumListSkeleton(dimension: dimension),
  ],
);

Widget _socialScene(BuildContext context) =>
    _list(context, section: _socialSection, rows: 4, dimension: 56);

Widget _bankScene(BuildContext context) =>
    _list(context, section: _bankSection, rows: 5, dimension: 40);

Widget _foodScene(BuildContext context) =>
    _list(context, section: _foodSection, rows: 3, dimension: 72);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _socialScenario, scene: _socialScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _foodScenario, scene: _foodScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
