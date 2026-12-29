import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_length.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/oval_skeleton/oval_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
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
import 'loading_range_knob.dart';
import 'oval_skeleton_knobs.dart';

part 'oval_skeleton.stories.g.dart';
part 'oval_skeleton.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumOvalSkeleton(dimension: 48);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3749-114152',
  ),
  usage: _$usage,
  dos: [
    'Match the shape to the dimensions of the final item, so nothing moves '
        'when it arrives.',
  ],
  donts: [
    'Use it for a square or rectangular item; that takes the square skeleton.',
    'Use it for lines of text; that takes the text skeleton.',
    'Use it for a whole list of rows; that takes the list skeleton.',
  ],
  accessibility: [
    'The shape stays out of the semantics tree; mark the region busy from '
        'the skeleton mode or from the app.',
    'The shimmer stops on the base color when motion is reduced.',
  ],
);

const meta = Meta(StratumOvalSkeleton.new, argsType: OvalSkeletonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Oval skeleton',
  path: CatalogFolder.loading,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
OvalSkeletonKnobsArgs _knobs() => OvalSkeletonKnobsArgs(
  dimension: skeletonDimensionKnob(initial: 48),
  shimmerDuration: shimmerDurationKnob(),
  shimmerBand: shimmerBandKnob(),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
OvalSkeletonKnobsArgs _fixedKnobs() => OvalSkeletonKnobsArgs.fixed();

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumOvalSkeleton _frameChild(
  BuildContext context,
  OvalSkeletonKnobsArgs args,
) => const StratumOvalSkeleton(dimension: 48);

/// The shape that fills the box its story frame gives it.
Widget _filling(BuildContext context) =>
    fixedBox(width: 160, height: 96, child: const StratumOvalSkeleton());

/// Every dimension of the Figma set, in logical px.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'dimension',
      cells: [
        for (final dimension in const [
          12,
          16,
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
            child: StratumOvalSkeleton(dimension: dimension.toDouble()),
          ),
      ],
    ),
    VariantSection(
      title: 'box',
      cells: [
        VariantCell(
          caption: 'Free',
          child: fixedBox(
            width: 240,
            height: 96,
            child: const StratumOvalSkeleton(),
          ),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  builder: (context, args) => StratumOvalSkeleton(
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

const _socialScenario = 'Social: loading a profile';
const _chatScenario = 'Chat: loading a conversation';
const _hrScenario = 'Team directory: loading a colleague';

const _socialSection = SampleText(th: 'โปรไฟล์ของฉัน', en: 'My profile');
const _chatSection = SampleText(th: 'แชตล่าสุด', en: 'Recent chats');
const _hrSection = SampleText(th: 'ทีมออกแบบ', en: 'Design team');

/// An avatar of [dimension] beside two text bars, under [section].
Widget _avatarRow(
  BuildContext context, {
  required SampleText section,
  required double dimension,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(section.of(context)),
    RowLayout(
      gap: context.theme.space.md,
      children: [
        StratumOvalSkeleton(dimension: dimension),
        const Expanded(
          child: ColumnLayout(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StratumTextSkeleton(
                fontSize: FontSize.s16,
                length: StratumTextSkeletonLength.threeFifths,
              ),
              StratumTextSkeleton(
                fontSize: FontSize.s12,
                length: StratumTextSkeletonLength.twoFifths,
              ),
            ],
          ),
        ),
      ],
    ),
  ],
);

Widget _socialScene(BuildContext context) =>
    _avatarRow(context, section: _socialSection, dimension: 64);

Widget _chatScene(BuildContext context) =>
    _avatarRow(context, section: _chatSection, dimension: 48);

Widget _hrScene(BuildContext context) =>
    _avatarRow(context, section: _hrSection, dimension: 40);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _socialScenario, scene: _socialScene),
    ExampleScenario(name: _chatScenario, scene: _chatScene),
    ExampleScenario(name: _hrScenario, scene: _hrScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
