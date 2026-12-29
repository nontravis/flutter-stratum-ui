import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../kit/accessibility_scenarios.dart';
import '../../kit/callback_report.dart';
import '../../kit/docs/catalog_docs.dart';
import '../../kit/docs/catalog_usage.dart';
import '../../kit/docs/stratum_docs.dart';
import '../../kit/docs/usage_example.dart';
import '../../kit/example_scenario.dart';
import '../../kit/playground_frame.dart';
import '../../kit/preset.dart';
import '../../kit/sample_text.dart';
import '../../kit/story_set.dart';
import '../../kit/style_presets.dart';
import '../../shell/catalog_section.dart';
import '../../layout/layout_page.dart';
import '../../layout/layout_slots.dart';
import '../../kit/variants_grid.dart';
import 'primitive_variants.dart';
import 'recipes.dart';
import 'stack_layout_knobs.dart';

part 'stack_layout.stories.g.dart';
part 'stack_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => StackLayout(
  alignment: AlignmentDirectional.bottomEnd,
  children: [Image.asset('assets/sample_image.png'), Text('Caption')],
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Use it to overlap children: a badge on an avatar, text on an image.',
    'Set alignment to place the children that have no Positioned.',
    recipeWindowDo,
  ],
  donts: [
    'Build a stack from a raw Stack; the layout carries the style, '
        'semantics, and scroll.',
    'Expect style.alignment to move the children; it places the whole '
        'stack inside the box.',
  ],
  accessibility: [
    'Children keep their own semantics, in paint order.',
    'The semantics knob adds a label to the whole stack.',
  ],
);

const meta = Meta(StackLayout.new, argsType: StackLayoutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'StackLayout',
  path: CatalogFolder.layoutPrimitives,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
StackLayoutKnobsArgs _knobs() => StackLayoutKnobsArgs(
  style: styleKnob(),
  transform: transformKnob(),
  transformAlignment: transformAlignmentKnob(),
  semantics: semanticsKnob(),
  interaction: interactionKnob(),
  scroll: scrollKnob(),
  alignment: stackAlignmentKnob(),
  children: slotCountKnob('children', initial: 3),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
StackLayoutKnobsArgs _fixedKnobs() => StackLayoutKnobsArgs.fixed(
  style: widgetStylePresets.first,
  transform: transformPresets.first,
  transformAlignment: alignmentPresets().first,
  semantics: semanticsPresets.first,
  interaction: interactionPresets.first,
  scroll: scrollPresets.first,
  alignment: alignmentPresets(initial: AlignmentDirectional.topStart).first,
);

/// Three named slots in a stack, the layout every frame story shows.
StackLayout _sample(BuildContext context) =>
    StackLayout(children: slotChildren(3));

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StackLayout _frameChild(BuildContext context, StackLayoutKnobsArgs args) =>
    _sample(context);

final $Playground = _Story(
  args: _knobs(),
  setup: fillingPlaygroundSetup,
  builder: (context, args) => StackLayout(
    style: args.style.build(context),
    ratio: args.ratio,
    rotate: args.rotate,
    transform: args.transform.build(context),
    transformAlignment: args.transformAlignment.build(context),
    keepAlive: args.keepAlive,
    repaintBoundary: args.repaintBoundary,
    semantics: args.semantics.build(context),
    onEndAnimate: reportCallback(context, 'onEndAnimate'),
    interaction: args.interaction.build(context),
    scroll: args.scroll.build(context),
    alignment: args.alignment.build(context) ?? AlignmentDirectional.topStart,
    fit: args.fit,
    textDirection: args.textDirection,
    clipBehavior: args.clipBehavior,
    children: slotChildren(args.children),
  ),
);

/// A stack of three slots with the given props, each left at its default
/// unless named, in a box that gives it room.
Widget _variantStack({
  bool keepAlive = false,
  bool repaintBoundary = false,
  StackFit fit = StackFit.loose,
  TextDirection? textDirection,
  Clip clipBehavior = Clip.hardEdge,
}) => fixedBox(
  width: 240,
  height: 140,
  child: StackLayout(
    alignment: AlignmentDirectional.topStart,
    keepAlive: keepAlive,
    repaintBoundary: repaintBoundary,
    fit: fit,
    textDirection: textDirection,
    clipBehavior: clipBehavior,
    children: slotChildren(3),
  ),
);

/// One section per enum or bool prop, each value a stack of three slots.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    boolSection(
      property: 'keepAlive',
      cell: (value) => _variantStack(keepAlive: value),
    ),
    boolSection(
      property: 'repaintBoundary',
      cell: (value) => _variantStack(repaintBoundary: value),
    ),
    enumSection(
      property: 'fit',
      values: StackFit.values,
      cell: (value) => _variantStack(fit: value),
    ),
    enumSection(
      property: 'textDirection',
      values: TextDirection.values,
      cell: (value) => _variantStack(textDirection: value),
    ),
    enumSection(
      property: 'clipBehavior',
      values: Clip.values,
      cell: (value) => _variantStack(clipBehavior: value),
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _sample),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _socialScenario = 'Social media: unread count on a profile photo';
const _videoScenario = 'Video streaming: duration over a thumbnail';
const _estateScenario = 'Real estate: price tag over a listing photo';

const _profileName = SampleText(th: 'สมศรี ใจดี', en: 'Somsri Jaidee');
const _unreadCount = SampleText(th: '12', en: '12');
const _videoTitle = SampleText(
  th: 'สอนทำข้าวมันไก่ใน 15 นาที',
  en: 'Chicken rice in 15 minutes',
);
const _videoDuration = SampleText(th: '12:45', en: '12:45');
const _listingTitle = SampleText(
  th: 'คอนโดใกล้รถไฟฟ้า 2 ห้องนอน',
  en: 'Two-bedroom condo near the skytrain',
);
const _listingPrice = SampleText(th: '฿4.5M', en: '฿4.5M');

/// A small rounded label drawn over a corner of a photo.
Widget _overlayLabel(BuildContext context, String text) => ContainerLayout(
  style: WidgetStyle(
    padding: EdgeInsets.all(context.theme.space.xs),
    borderRadius: BorderRadius.circular(context.theme.radius.lg),
    backgroundColor: context.theme.color.background.color.gray,
  ),
  child: Text(text),
);

/// A profile photo with its unread count pinned to the top corner.
Widget _socialScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    StackLayout(
      clipBehavior: Clip.none,
      children: [
        const StratumSlot(name: 'profile photo', width: 64, height: 64),
        PositionedDirectional(
          top: -8,
          end: -8,
          child: _overlayLabel(context, _unreadCount.of(context)),
        ),
      ],
    ),
    Text(_profileName.of(context)),
  ],
);

/// A thumbnail with the play icon centered and the duration at its corner.
Widget _videoScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    StackLayout(
      children: [
        const StratumSlot(name: 'thumbnail', width: 240, height: 135),
        const Positioned.fill(
          child: Center(child: Icon(PhosphorIconsRegular.playCircle)),
        ),
        PositionedDirectional(
          bottom: 8,
          end: 8,
          child: _overlayLabel(context, _videoDuration.of(context)),
        ),
      ],
    ),
    Text(_videoTitle.of(context)),
  ],
);

/// A listing photo with its price tag at the top start corner.
Widget _estateScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    StackLayout(
      children: [
        const StratumSlot(name: 'listing photo', width: 260, height: 160),
        PositionedDirectional(
          top: 8,
          start: 8,
          child: _overlayLabel(context, _listingPrice.of(context)),
        ),
      ],
    ),
    Text(_listingTitle.of(context)),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _socialScenario, scene: _socialScene),
    ExampleScenario(name: _videoScenario, scene: _videoScene),
    ExampleScenario(name: _estateScenario, scene: _estateScene),
    ...recipeScenarios(wholeStage: wholeStageRecipes),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
