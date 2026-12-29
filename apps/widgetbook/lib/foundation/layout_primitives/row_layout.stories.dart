import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_group.dart';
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
import '../../kit/style_presets.dart';
import '../../kit/variants_grid.dart';
import '../../shell/catalog_section.dart';
import 'flex_axis_knobs.dart';
import '../../layout/layout_page.dart';
import '../../layout/layout_slots.dart';
import 'primitive_variants.dart';
import 'recipes.dart';

part 'row_layout.stories.g.dart';
part 'row_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) =>
    RowLayout(gap: 8, children: [Text('Title'), Text('Body')]);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Use it for every horizontal run of children; it takes the same style, interaction, '
        'and scroll as the other box layouts.',
    'Set gap for the space between children instead of a spacer widget.',
    recipeWindowDo,
  ],
  donts: [
    'Build a row from a raw Row; the layout carries the style, '
        'semantics, and focus group.',
    'Set a width in style and expect mainAxisSize.min; a width forces '
        'MainAxisSize.max.',
  ],
  accessibility: [
    'Its children keep their own semantics; the semantics knob adds a '
        'label to the whole row.',
    'A focus group makes the arrow keys move between its children.',
  ],
);

const meta = Meta(RowLayout.new, argsType: FlexAxisKnobs.new);

final componentMeta = ComponentMeta(
  name: 'RowLayout',
  path: CatalogFolder.layoutPrimitives,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The most slots a row draws without overflowing the phone-wide stage; a row
/// does not wrap, so a longer run needs the scroll knob.
const _fittingSlots = 5;

/// The most slots the `children` knob offers.
const _mostSlots = 8;

/// A fresh set of knobs: one per constructor param, in constructor order.
FlexAxisKnobsArgs _knobs() {
  final scroll = scrollKnob();
  return FlexAxisKnobsArgs(
    style: styleKnob(),
    transform: transformKnob(),
    transformAlignment: transformAlignmentKnob(),
    semantics: semanticsKnob(),
    interaction: interactionKnob(),
    scroll: scroll,
    focusGroup: focusGroupKnob(),
    children: _ChildrenArg(() => scroll.value),
  );
}

/// The `children` knob: offers only as many slots as the stage fits while
/// `scroll` is None, since a row does not wrap and overflows without it.
class _ChildrenArg extends IntArg {
  _ChildrenArg(this._scroll)
    : super(
        2,
        name: 'children',
        style: const SliderIntArgStyle(
          min: 1,
          max: _mostSlots,
          divisions: _mostSlots - 1,
        ),
      );

  final Preset<Scroll> Function() _scroll;

  @override
  Field<int> get field {
    final max = _slotLimit(_scroll());
    return IntSliderField(
      name: 'value',
      initialValue: math.min(value, max),
      min: 1,
      max: max,
      divisions: max - 1,
    );
  }
}

int _slotLimit(Preset<Scroll> scroll) =>
    scroll == scrollPresets.first ? _fittingSlots : _mostSlots;

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
FlexAxisKnobsArgs _fixedKnobs() => FlexAxisKnobsArgs.fixed(
  style: widgetStylePresets.first,
  transform: transformPresets.first,
  transformAlignment: alignmentPresets().first,
  semantics: semanticsPresets.first,
  interaction: interactionPresets.first,
  scroll: scrollPresets.first,
  focusGroup: focusGroupPresets.first,
);

/// Three named slots that share a row's width, the layout every frame story
/// shows; the watch window is narrower than three slots side by side.
RowLayout _sample(BuildContext context) => RowLayout(
  gap: context.theme.space.sm,
  children: [for (final slot in slotChildren(3)) Expanded(child: slot)],
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
RowLayout _frameChild(BuildContext context, FlexAxisKnobsArgs args) =>
    _sample(context);

final $Playground = _Story(
  args: _knobs(),
  setup: fillingPlaygroundSetup,
  builder: (context, args) => RowLayout(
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
    mainAxisAlignment: args.mainAxisAlignment,
    mainAxisSize: args.mainAxisSize,
    crossAxisAlignment: args.crossAxisAlignment,
    textDirection: args.textDirection,
    verticalDirection: args.verticalDirection,
    textBaseline: baselineFor(args.crossAxisAlignment, args.textBaseline),
    crossAxisIntrinsic: args.crossAxisIntrinsic,
    gap: args.gap,
    focusGroup: args.focusGroup.build(context),
    children: slotChildren(math.min(args.children, _slotLimit(args.scroll))),
  ),
);

/// A box that gives a row of slots the room its alignments need to show.
Widget _variantBox(BuildContext context, Widget row) =>
    scaledBox(context, width: 340, height: 120, child: row);

/// One section per enum or bool prop, each value a row of two slots.
Widget _variantsGrid(BuildContext context) {
  final gap = context.theme.space.sm;
  return VariantsGrid(
    sections: [
      boolSection(
        property: 'keepAlive',
        cell: (value) => _variantBox(
          context,
          RowLayout(keepAlive: value, gap: gap, children: compactSlots(2)),
        ),
      ),
      boolSection(
        property: 'repaintBoundary',
        cell: (value) => _variantBox(
          context,
          RowLayout(
            repaintBoundary: value,
            gap: gap,
            children: compactSlots(2),
          ),
        ),
      ),
      enumSection(
        property: 'mainAxisAlignment',
        values: MainAxisAlignment.values,
        cell: (value) => _variantBox(
          context,
          RowLayout(mainAxisAlignment: value, children: compactSlots(2)),
        ),
      ),
      enumSection(
        property: 'mainAxisSize',
        values: MainAxisSize.values,
        cell: (value) => looseBox(
          context,
          width: 340,
          height: 120,
          layout: RowLayout(
            mainAxisSize: value,
            gap: gap,
            children: compactSlots(2),
          ),
        ),
      ),
      enumSection(
        property: 'crossAxisAlignment',
        values: CrossAxisAlignment.values,
        cell: (value) => _variantBox(
          context,
          RowLayout(
            crossAxisAlignment: value,
            textBaseline: baselineFor(value, null),
            gap: gap,
            children: compactSlots(2),
          ),
        ),
      ),
      enumSection(
        property: 'textDirection',
        values: TextDirection.values,
        cell: (value) => _variantBox(
          context,
          RowLayout(textDirection: value, gap: gap, children: compactSlots(2)),
        ),
      ),
      enumSection(
        property: 'verticalDirection',
        values: VerticalDirection.values,
        cell: (value) => _variantBox(
          context,
          RowLayout(
            verticalDirection: value,
            crossAxisAlignment: CrossAxisAlignment.start,
            gap: gap,
            children: compactSlots(2),
          ),
        ),
      ),
      enumSection(
        property: 'textBaseline',
        values: TextBaseline.values,
        cell: (value) => _variantBox(
          context,
          RowLayout(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: value,
            gap: gap,
            children: compactSlots(2),
          ),
        ),
      ),
      boolSection(
        property: 'crossAxisIntrinsic',
        cell: (value) => _variantBox(
          context,
          RowLayout(
            crossAxisIntrinsic: value,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            gap: gap,
            children: compactSlots(2),
          ),
        ),
      ),
    ],
  );
}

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

const _rideScenario = 'Ride hailing: trip progress from pickup to drop-off';
const _shopScenario = 'E-commerce: price beside the old price';
const _fitnessScenario = 'Fitness: steps, calories, and distance';

const _pickup = SampleText(th: 'รับ 14:30', en: 'Pickup 14:30');
const _dropOff = SampleText(th: 'ถึงปลายทาง 14:55', en: 'Drop-off 14:55');

const _price = SampleText(th: '฿890', en: '฿890');
const _oldPrice = SampleText(th: '฿1,290', en: '฿1,290');
const _discount = SampleText(th: 'ลด 31%', en: '31% off');

const _stepsValue = SampleText(th: '8,420 ก้าว', en: '8,420 steps');
const _caloriesValue = SampleText(th: '312 แคลอรี่', en: '312 kcal');
const _distanceValue = SampleText(th: '5.6 กม.', en: '5.6 km');

/// The pickup time, a line with the car on it, and the drop-off time.
Widget _rideScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    RowLayout(
      gap: context.theme.space.sm,
      children: [
        Flexible(flex: 2, child: Text(_pickup.of(context))),
        Flexible(
          child: ContainerLayout(
            style: WidgetStyle(
              height: 4,
              backgroundColor: context.theme.color.border.color.gray,
            ),
          ),
        ),
        const Icon(PhosphorIconsRegular.car),
        Flexible(
          child: ContainerLayout(
            style: WidgetStyle(
              height: 4,
              backgroundColor: context.theme.color.border.color.gray,
            ),
          ),
        ),
        Flexible(
          flex: 2,
          child: Text(_dropOff.of(context), textAlign: TextAlign.end),
        ),
      ],
    ),
    const StratumSlot(name: 'route map', height: 96),
  ],
);

/// The price, the struck old price, and the discount tag on one baseline.
Widget _shopScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    const StratumSlot(name: 'product photo', width: 160, height: 96),
    RowLayout(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      gap: context.theme.space.sm,
      children: [
        Flexible(child: Text(_price.of(context))),
        Flexible(
          child: Text(
            _oldPrice.of(context),
            style: const TextStyle(decoration: TextDecoration.lineThrough),
          ),
        ),
        Flexible(
          child: ContainerLayout(
            style: WidgetStyle(
              padding: EdgeInsets.all(context.theme.space.xs),
              borderRadius: BorderRadius.circular(context.theme.radius.lg),
              backgroundColor: context.theme.color.background.color.gray,
            ),
            child: Text(_discount.of(context)),
          ),
        ),
      ],
    ),
  ],
);

/// One stat: its icon over its value.
Widget _stat(BuildContext context, IconData icon, SampleText value) =>
    ColumnLayout(
      gap: context.theme.space.xs,
      mainAxisSize: MainAxisSize.min,
      children: [Icon(icon), Text(value.of(context))],
    );

/// The day's three stats side by side, over the week's chart.
Widget _fitnessScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    RowLayout(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Flexible(
          child: _stat(context, PhosphorIconsRegular.footprints, _stepsValue),
        ),
        Flexible(
          child: _stat(context, PhosphorIconsRegular.flame, _caloriesValue),
        ),
        Flexible(
          child: _stat(
            context,
            PhosphorIconsRegular.navigationArrow,
            _distanceValue,
          ),
        ),
      ],
    ),
    const StratumSlot(name: 'weekly chart', height: 80),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _rideScenario, scene: _rideScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _fitnessScenario, scene: _fitnessScene),
    ...recipeScenarios(wholeStage: wholeStageRecipes),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
