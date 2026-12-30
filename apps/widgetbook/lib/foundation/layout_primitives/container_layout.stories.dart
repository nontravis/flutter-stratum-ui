import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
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
import '../../kit/slot_preset.dart';
import '../../kit/story_set.dart';
import '../../kit/style_presets.dart';
import '../../shell/catalog_section.dart';
import 'container_layout_knobs.dart';
import '../../layout/layout_page.dart';
import '../../kit/variants_grid.dart';
import '../../layout/layout_slots.dart';
import 'primitive_variants.dart';
import 'recipes.dart';

part 'container_layout.stories.g.dart';
part 'container_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => ContainerLayout(
  style: WidgetStyle(padding: EdgeInsets.all(16)),
  child: Text('Content'),
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Use it for every box: fill, border, padding, size, and shadow all come '
        'from one WidgetStyle.',
    'Pass builder when the content follows hover, press, focus, or '
        'disabled.',
    recipeWindowDo,
  ],
  donts: [
    'Pass both child and builder; the constructor asserts it, so the '
        'Playground drops the child while a builder is picked.',
    'Combine fit with scroll; the constructor asserts it, so the Playground '
        'drops the fit while a scroll is picked.',
  ],
  accessibility: [
    'The semantics knob describes the visible box, inside its margin.',
    'A tappable box is one button for a screen reader.',
  ],
);

const meta = Meta(ContainerLayout.new, argsType: ContainerLayoutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'ContainerLayout',
  path: CatalogFolder.layoutPrimitives,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The slot every story but the example puts inside the container.
const _slotName = 'content';

/// A fresh set of knobs: one per constructor param, in constructor order.
ContainerLayoutKnobsArgs _knobs() => ContainerLayoutKnobsArgs(
  style: styleKnob(),
  transform: transformKnob(),
  transformAlignment: transformAlignmentKnob(),
  semantics: semanticsKnob(),
  interaction: interactionKnob(),
  scroll: scrollKnob(),
  builder: presetKnob('builder', _builders),
);

final _builders =
    <Preset<Widget Function(BuildContext context, InteractionState state)>>[
      const Preset.none(),
      Preset(
        'Slot builder',
        (_) =>
            (context, state) => const StratumSlot(name: 'builder content'),
      ),
    ];

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ContainerLayoutKnobsArgs _fixedKnobs() => ContainerLayoutKnobsArgs.fixed(
  style: widgetStylePresets.first,
  transform: transformPresets.first,
  transformAlignment: alignmentPresets().first,
  semantics: semanticsPresets.first,
  interaction: interactionPresets.first,
  scroll: scrollPresets.first,
  builder: _builders.first,
);

/// The container every frame story shows: the Card style around one slot.
ContainerLayout _sample(BuildContext context) => ContainerLayout(
  style: stylePreset('Card').build(context),
  child: const StratumSlot(name: _slotName),
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
ContainerLayout _frameChild(
  BuildContext context,
  ContainerLayoutKnobsArgs args,
) => _sample(context);

final $Playground = _Story(
  args: _knobs(),
  setup: fillingPlaygroundSetup,
  builder: (context, args) {
    final scroll = args.scroll.build(context);
    final builder = args.builder.build(context);
    return ContainerLayout(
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
      scroll: scroll,
      fit: scroll == null ? args.fit : null,
      builder: builder,
      child: builder == null
          ? slotFor(context, args.child, name: _slotName)
          : null,
    );
  },
);

/// A container of one slot with the given props, each left at its default
/// unless named, in a box that gives it room.
Widget _variantContainer({
  bool keepAlive = false,
  bool repaintBoundary = false,
  BoxFit? fit,
}) => fixedBox(
  width: 200,
  height: 120,
  child: ContainerLayout(
    keepAlive: keepAlive,
    repaintBoundary: repaintBoundary,
    fit: fit,
    child: slotChildren(1).first,
  ),
);

/// One section per enum or bool prop, each value a container of one slot.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    boolSection(
      property: 'keepAlive',
      cell: (value) => _variantContainer(keepAlive: value),
    ),
    boolSection(
      property: 'repaintBoundary',
      cell: (value) => _variantContainer(repaintBoundary: value),
    ),
    enumSection(
      property: 'fit',
      values: BoxFit.values,
      cell: (value) => _variantContainer(fit: value),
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

const _musicScenario = 'Music streaming: playlist cover with a track count';
const _bankScenario = 'Banking: promo banner on the home screen';
const _chatScenario = 'Chat: photo message in a conversation';

const _trackCount = SampleText(th: '24 เพลง', en: '24 tracks');
const _promoText = SampleText(
  th: 'ฝากประจำดอกเบี้ย 2.5% ต่อปี',
  en: 'Fixed deposit at 2.5% a year',
);
const _photoCaption = SampleText(
  th: 'ดูรูปนี้สิ ถึงแล้ว',
  en: 'Look, I am here',
);
const _photoTime = SampleText(th: '14:30', en: '14:30');

/// A wide cover fitted to a square box with `fit`, clipped to its rounded
/// corners, with the track count drawn over its corner.
Widget _musicScene(BuildContext context) => Align(
  alignment: Alignment.topCenter,
  heightFactor: 1,
  child: StackLayout(
    children: [
      ContainerLayout(
        fit: BoxFit.cover,
        style: WidgetStyle(
          width: 200,
          height: 200,
          borderRadius: BorderRadius.circular(context.theme.radius.lg),
          clipBehavior: Clip.hardEdge,
        ),
        child: const StratumSlot(
          name: 'playlist cover',
          width: 320,
          height: 200,
        ),
      ),
      PositionedDirectional(
        bottom: 8,
        end: 8,
        child: ContainerLayout(
          style: WidgetStyle(
            padding: EdgeInsets.all(context.theme.space.xs),
            borderRadius: BorderRadius.circular(context.theme.radius.lg),
            backgroundColor: context.theme.color.background.color.gray,
          ),
          child: Text(_trackCount.of(context)),
        ),
      ),
    ],
  ),
);

/// A strip tilted by its own `rotate`, with the rate beside the offer art.
Widget _bankScene(BuildContext context) => Align(
  alignment: Alignment.topCenter,
  heightFactor: 1,
  child: Padding(
    padding: EdgeInsets.all(context.theme.space.md * 2),
    child: ContainerLayout(
      rotate: -4,
      style: WidgetStyle(
        width: 280,
        padding: EdgeInsets.all(context.theme.space.sm),
        borderRadius: BorderRadius.circular(context.theme.radius.lg),
        backgroundColor: context.theme.color.background.color.gray,
      ),
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        children: [
          RowLayout(
            gap: context.theme.space.sm,
            children: [
              Flexible(child: Text(_promoText.of(context))),
              const StratumSlot(name: 'offer art', width: 72),
            ],
          ),
        ],
      ),
    ),
  ),
);

/// A bubble that wraps a photo, its caption, and its time at the end, kept to
/// a fixed width.
Widget _chatScene(BuildContext context) => Align(
  alignment: AlignmentDirectional.topStart,
  heightFactor: 1,
  child: ContainerLayout(
    style: WidgetStyle(
      maxWidth: 240,
      padding: EdgeInsets.all(context.theme.space.sm),
      borderRadius: BorderRadius.circular(context.theme.radius.lg),
      backgroundColor: context.theme.color.background.color.gray,
    ),
    child: ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      children: [
        const StratumSlot(name: 'photo', height: 120),
        Text(_photoCaption.of(context)),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(_photoTime.of(context)),
        ),
      ],
    ),
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _musicScenario, scene: _musicScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _chatScenario, scene: _chatScene),
    ...recipeScenarios(wholeStage: wholeStageRecipes),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
