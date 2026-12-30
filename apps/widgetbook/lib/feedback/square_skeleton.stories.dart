import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_length.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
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
import 'square_skeleton_knobs.dart';

part 'square_skeleton.stories.g.dart';
part 'square_skeleton.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumSquareSkeleton(dimension: 48);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3749-114151',
  ),
  usage: _$usage,
  dos: [
    'Match the shape to the dimensions of the final item, so nothing moves '
        'when it arrives.',
  ],
  donts: [
    'Use it for a round item; that takes the oval skeleton.',
    'Use it for lines of text; that takes the text skeleton.',
    'Use it for a whole list of rows; that takes the list skeleton.',
  ],
  accessibility: [
    'The shape stays out of the semantics tree; mark the region busy from '
        'the skeleton mode or from the app.',
    'The shimmer stops on the base color when motion is reduced.',
  ],
);

const meta = Meta(StratumSquareSkeleton.new, argsType: SquareSkeletonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Square skeleton',
  path: CatalogFolder.loading,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
SquareSkeletonKnobsArgs _knobs() => SquareSkeletonKnobsArgs(
  dimension: skeletonDimensionKnob(initial: 48),
  shimmerDuration: shimmerDurationKnob(),
  shimmerBand: shimmerBandKnob(),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SquareSkeletonKnobsArgs _fixedKnobs() => SquareSkeletonKnobsArgs.fixed();

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSquareSkeleton _frameChild(
  BuildContext context,
  SquareSkeletonKnobsArgs args,
) => const StratumSquareSkeleton(dimension: 48);

/// The shape that fills the box its story frame gives it.
Widget _filling(BuildContext context) =>
    fixedBox(width: 160, height: 96, child: const StratumSquareSkeleton());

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
            child: StratumSquareSkeleton(dimension: dimension.toDouble()),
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
            child: const StratumSquareSkeleton(),
          ),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  builder: (context, args) => StratumSquareSkeleton(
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

const _shopScenario = 'Shopping: loading a product card';
const _musicScenario = 'Music: loading an album';
const _galleryScenario = 'Photos: loading a gallery';

const _shopSection = SampleText(th: 'สินค้าแนะนำ', en: 'Recommended');
const _musicSection = SampleText(th: 'อัลบั้มล่าสุด', en: 'New albums');
const _gallerySection = SampleText(th: 'รูปภาพล่าสุด', en: 'Recent photos');

/// A square thumbnail of [dimension] beside two text bars, under [section].
Widget _thumbnailRow(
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
        StratumSquareSkeleton(dimension: dimension),
        const Expanded(
          child: ColumnLayout(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StratumTextSkeleton(
                fontSize: FontSize.s16,
                length: StratumTextSkeletonLength.fourFifths,
              ),
              StratumTextSkeleton(
                fontSize: FontSize.s12,
                length: StratumTextSkeletonLength.half,
              ),
            ],
          ),
        ),
      ],
    ),
  ],
);

Widget _shopScene(BuildContext context) =>
    _thumbnailRow(context, section: _shopSection, dimension: 56);

Widget _musicScene(BuildContext context) =>
    _thumbnailRow(context, section: _musicSection, dimension: 72);

Widget _galleryScene(BuildContext context) =>
    _thumbnailRow(context, section: _gallerySection, dimension: 40);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _musicScenario, scene: _musicScene),
    ExampleScenario(name: _galleryScenario, scene: _galleryScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
