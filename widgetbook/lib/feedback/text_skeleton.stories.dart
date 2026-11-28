import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/example_scenario.dart';
import '../kit/sample_text.dart';
import '../shell/catalog_section.dart';
import 'loading_range_knob.dart';
import 'text_skeleton_knobs.dart';

part 'text_skeleton.stories.g.dart';

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3749-114130',
  ),
  usage: '''
StratumTextSkeleton(
  fontSize: FontSize.s16,
  length: StratumTextSkeletonLength.threeFifths,
  align: StratumTextSkeletonAlign.end,
)''',
  dos: [
    'Match the number and length of lines to the real copy, with the last '
        'line of a paragraph shorter.',
  ],
  donts: [
    'Use it for a picture or a rectangular block; that takes the square '
        'skeleton.',
    'Use it for a round item, such as a profile photo; that takes the oval '
        'skeleton.',
    'Use it for a whole list of rows; that takes the list skeleton.',
  ],
  accessibility: [
    'The bar stays out of the semantics tree; mark the region busy from the '
        'skeleton mode or from the app.',
    'The bar grows with the font size and the text scale, and stays one line '
        'tall.',
    'The start and end alignments mirror in right-to-left text.',
    'The shimmer stops on the base color when motion is reduced.',
  ],
);

const meta = Meta(StratumTextSkeleton.new, argsType: TextSkeletonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Text skeleton',
  path: CatalogFolder.loading,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
TextSkeletonKnobsArgs _knobs() => TextSkeletonKnobsArgs(
  shimmerDuration: shimmerDurationKnob(),
  shimmerBand: shimmerBandKnob(),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TextSkeletonKnobsArgs _fixedKnobs() => TextSkeletonKnobsArgs.fixed();

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumTextSkeleton _frameChild(
  BuildContext context,
  TextSkeletonKnobsArgs args,
) => const StratumTextSkeleton();

/// A paragraph of bars, the last one shorter.
Widget _paragraph(BuildContext context) => const SizedBox(
  width: 240,
  child: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      StratumTextSkeleton(
        fontSize: FontSize.s16,
        length: StratumTextSkeletonLength.full,
      ),
      StratumTextSkeleton(
        fontSize: FontSize.s16,
        length: StratumTextSkeletonLength.full,
      ),
      StratumTextSkeleton(
        fontSize: FontSize.s16,
        length: StratumTextSkeletonLength.threeFifths,
      ),
    ],
  ),
);

/// Every font size of the Figma set at each length, on the start side, then
/// each alignment at half the width.
Widget _variantsGrid() => ColumnLayout(
  scroll: const Scroll(),
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: 16,
  children: [
    for (final size in FontSize.values)
      if (size != FontSize.s48)
        ColumnLayout(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(size.name),
            for (final length in StratumTextSkeletonLength.values)
              SizedBox(
                width: 240,
                child: StratumTextSkeleton(fontSize: size, length: length),
              ),
          ],
        ),
    ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Alignment'),
        for (final align in StratumTextSkeletonAlign.values)
          SizedBox(
            width: 240,
            child: StratumTextSkeleton(
              length: StratumTextSkeletonLength.half,
              align: align,
            ),
          ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  builder: (context, args) => StratumTextSkeleton(
    themeMode: args.themeMode,
    fontSize: args.fontSize,
    length: args.length,
    align: args.align,
  ),
  setup: (context, child, args) => skeletonStorySetup(
    context,
    child,
    args,
    milliseconds: args.shimmerDuration,
    band: args.shimmerBand,
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _paragraph),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _newsScenario = 'News: loading an article';
const _recipeScenario = 'Recipes: loading a method';
const _mailScenario = 'Email: loading a message';

const _newsSection = SampleText(th: 'ข่าวเศรษฐกิจ', en: 'Business news');
const _recipeSection = SampleText(
  th: 'วิธีทำต้มยำกุ้ง',
  en: 'How to make tom yum',
);
const _mailSection = SampleText(th: 'กล่องจดหมาย', en: 'Inbox');

/// A headline bar over [lengths], one body bar each, under a [section] title.
Widget _article(
  BuildContext context, {
  required SampleText section,
  required StratumTextSkeletonLength headline,
  required List<StratumTextSkeletonLength> lengths,
}) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(section.of(context)),
    StratumTextSkeleton(fontSize: FontSize.s24, length: headline),
    for (final length in lengths)
      StratumTextSkeleton(fontSize: FontSize.s14, length: length),
  ],
);

Widget _newsScene(BuildContext context) => _article(
  context,
  section: _newsSection,
  headline: StratumTextSkeletonLength.fourFifths,
  lengths: const [
    StratumTextSkeletonLength.full,
    StratumTextSkeletonLength.full,
    StratumTextSkeletonLength.half,
  ],
);

Widget _recipeScene(BuildContext context) => _article(
  context,
  section: _recipeSection,
  headline: StratumTextSkeletonLength.threeFifths,
  lengths: const [
    StratumTextSkeletonLength.full,
    StratumTextSkeletonLength.fourFifths,
    StratumTextSkeletonLength.full,
    StratumTextSkeletonLength.twoFifths,
  ],
);

Widget _mailScene(BuildContext context) => _article(
  context,
  section: _mailSection,
  headline: StratumTextSkeletonLength.half,
  lengths: const [
    StratumTextSkeletonLength.full,
    StratumTextSkeletonLength.threeFifths,
  ],
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _newsScenario, scene: _newsScene),
    ExampleScenario(name: _recipeScenario, scene: _recipeScene),
    ExampleScenario(name: _mailScenario, scene: _mailScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
