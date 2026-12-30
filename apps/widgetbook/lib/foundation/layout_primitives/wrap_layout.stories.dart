import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_group.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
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
import '../../kit/docs/usage_stand_ins.dart' show tags;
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
import 'wrap_layout_knobs.dart';

part 'wrap_layout.stories.g.dart';
part 'wrap_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => WrapLayout(
  gap: 8,
  maxRuns: 2,
  overflowBuilder: (context, hidden) => Text('+$hidden'),
  children: [for (final tag in tags) StratumTag(label: tag)],
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,

  dos: [
    'Use it for tags and chips that flow onto new runs.',
    'Set maxRuns or maxChildren with an overflowBuilder to cut the wrap and '
        'count the hidden items.',
    recipeWindowDo,
  ],
  donts: [
    'Combine a limit or overflowBuilder with scroll; the constructor '
        'asserts it, so the Playground drops the limits while a scroll is '
        'picked.',
    'Build a wrap from a raw Wrap; the layout carries the style, '
        'semantics, and focus group.',
  ],
  accessibility: [
    'A hidden item never takes focus or reaches a screen reader.',
    'The overflowBuilder item states the exact number of hidden items.',
  ],
);

const meta = Meta(WrapLayout.new, argsType: WrapLayoutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'WrapLayout',
  path: CatalogFolder.layoutPrimitives,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
WrapLayoutKnobsArgs _knobs() => WrapLayoutKnobsArgs(
  style: styleKnob(),
  transform: transformKnob(),
  transformAlignment: transformAlignmentKnob(),
  semantics: semanticsKnob(),
  interaction: interactionKnob(),
  scroll: scrollKnob(),
  focusGroup: focusGroupKnob(),
  overflowBuilder: presetKnob('overflowBuilder', _overflowBuilders),
  children: slotCountKnob('children', initial: 3),
);

final _overflowBuilders =
    <Preset<Widget Function(BuildContext context, int hiddenCount)>>[
      const Preset.none(),
      Preset(
        'Count slot',
        (_) =>
            (context, hiddenCount) => StratumSlot(name: '+$hiddenCount'),
      ),
    ];

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
WrapLayoutKnobsArgs _fixedKnobs() => WrapLayoutKnobsArgs.fixed(
  style: widgetStylePresets.first,
  transform: transformPresets.first,
  transformAlignment: alignmentPresets().first,
  semantics: semanticsPresets.first,
  interaction: interactionPresets.first,
  scroll: scrollPresets.first,
  focusGroup: focusGroupPresets.first,
  overflowBuilder: _overflowBuilders.first,
);

/// Three named slots in a wrap, the layout every frame story shows.
WrapLayout _sample(BuildContext context) =>
    WrapLayout(gap: context.theme.space.sm, children: slotChildren(3));

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
WrapLayout _frameChild(BuildContext context, WrapLayoutKnobsArgs args) =>
    _sample(context);

/// [value] raised to [minimum], since the constructor asserts a limit below
/// it; null stays null.
int? _atLeast(int? value, int minimum) =>
    value == null || value >= minimum ? value : minimum;

final $Playground = _Story(
  args: _knobs(),
  setup: fillingPlaygroundSetup,
  builder: (context, args) {
    final scroll = args.scroll.build(context);
    final cuts = scroll == null;
    return WrapLayout(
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
      direction: args.direction,
      alignment: args.alignment,
      gap: args.gap,
      runGap: args.runGap,
      runAlignment: args.runAlignment,
      crossAxisAlignment: args.crossAxisAlignment,
      textDirection: args.textDirection,
      verticalDirection: args.verticalDirection,
      clipBehavior: args.clipBehavior,
      focusGroup: args.focusGroup.build(context),
      maxRuns: cuts ? _atLeast(args.maxRuns, 1) : null,
      maxChildren: cuts ? _atLeast(args.maxChildren, 0) : null,
      extraHiddenCount: args.extraHiddenCount < 0 ? 0 : args.extraHiddenCount,
      overflowBuilder: cuts ? args.overflowBuilder.build(context) : null,
      children: slotChildren(args.children),
    );
  },
);

/// A wrap of five slots with the given props, each left at its default unless
/// named, in a box that gives its alignments room to show.
Widget _variantWrap(
  BuildContext context, {
  bool keepAlive = false,
  bool repaintBoundary = false,
  Axis direction = Axis.horizontal,
  WrapAlignment alignment = WrapAlignment.start,
  WrapAlignment runAlignment = WrapAlignment.start,
  WrapCrossAlignment crossAxisAlignment = WrapCrossAlignment.start,
  TextDirection? textDirection,
  VerticalDirection verticalDirection = VerticalDirection.down,
  Clip clipBehavior = Clip.none,
}) => fixedBox(
  width: 300,
  height: 220,
  child: WrapLayout(
    keepAlive: keepAlive,
    repaintBoundary: repaintBoundary,
    direction: direction,
    alignment: alignment,
    runAlignment: runAlignment,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: textDirection,
    verticalDirection: verticalDirection,
    clipBehavior: clipBehavior,
    gap: context.theme.space.sm,
    runGap: context.theme.space.sm,
    children: slotChildren(3),
  ),
);

/// One section per enum or bool prop, each value a wrap of three slots.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    boolSection(
      property: 'keepAlive',
      cell: (value) => _variantWrap(context, keepAlive: value),
    ),
    boolSection(
      property: 'repaintBoundary',
      cell: (value) => _variantWrap(context, repaintBoundary: value),
    ),
    enumSection(
      property: 'direction',
      values: Axis.values,
      cell: (value) => _variantWrap(context, direction: value),
    ),
    enumSection(
      property: 'alignment',
      values: WrapAlignment.values,
      cell: (value) => _variantWrap(context, alignment: value),
    ),
    enumSection(
      property: 'runAlignment',
      values: WrapAlignment.values,
      cell: (value) => _variantWrap(context, runAlignment: value),
    ),
    enumSection(
      property: 'crossAxisAlignment',
      values: WrapCrossAlignment.values,
      cell: (value) => _variantWrap(context, crossAxisAlignment: value),
    ),
    enumSection(
      property: 'textDirection',
      values: TextDirection.values,
      cell: (value) => _variantWrap(context, textDirection: value),
    ),
    enumSection(
      property: 'verticalDirection',
      values: VerticalDirection.values,
      cell: (value) => _variantWrap(context, verticalDirection: value),
    ),
    enumSection(
      property: 'clipBehavior',
      values: Clip.values,
      cell: (value) => _variantWrap(context, clipBehavior: value),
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

const _hotelScenario = 'Travel: hotel amenities';
const _jobScenario = 'Job board: required skills cut to two runs';
const _foodScenario = 'Food delivery: pick dietary filters';

const _breakfast = SampleText(th: 'อาหารเช้า', en: 'Breakfast');
const _pool = SampleText(th: 'สระว่ายน้ำ', en: 'Pool');
const _wifi = SampleText(th: 'ไวไฟฟรี', en: 'Free Wi-Fi');
const _parking = SampleText(th: 'ที่จอดรถ', en: 'Parking');

const _skillsTitle = SampleText(th: 'ทักษะที่ต้องการ', en: 'Required skills');
const _skills = [
  SampleText(th: 'Flutter', en: 'Flutter'),
  SampleText(th: 'Dart', en: 'Dart'),
  SampleText(th: 'Firebase', en: 'Firebase'),
  SampleText(th: 'REST API', en: 'REST API'),
  SampleText(th: 'Git', en: 'Git'),
  SampleText(th: 'CI/CD', en: 'CI/CD'),
  SampleText(th: 'SQL', en: 'SQL'),
  SampleText(th: 'Figma', en: 'Figma'),
  SampleText(th: 'Testing', en: 'Testing'),
  SampleText(th: 'Kotlin', en: 'Kotlin'),
];

const _halal = SampleText(th: 'ฮาลาล', en: 'Halal');
const _vegan = SampleText(th: 'มังสวิรัติ', en: 'Vegan');
const _noPeanuts = SampleText(th: 'ไม่ใส่ถั่ว', en: 'No peanuts');
const _mild = SampleText(th: 'เผ็ดน้อย', en: 'Mild spice');
const _dietaryFilters = [_halal, _vegan, _noPeanuts, _mild];

/// The width every scene wraps at, narrow enough for a second run.
const _sceneWidth = 260.0;

/// A rounded tag: an optional [icon] beside [label], which wraps when it is
/// wider than a run.
Widget _tag(BuildContext context, String label, {IconData? icon}) =>
    ContainerLayout(
      style: WidgetStyle(
        padding: EdgeInsets.all(context.theme.space.xs),
        borderRadius: BorderRadius.circular(context.theme.radius.lg),
        backgroundColor: context.theme.color.background.color.gray,
      ),
      child: RowLayout(
        mainAxisSize: MainAxisSize.min,
        gap: context.theme.space.xs,
        children: [
          ?icon == null ? null : Icon(icon),
          Flexible(child: Text(label)),
        ],
      ),
    );

Widget _hotelScene(BuildContext context) => Align(
  alignment: Alignment.topCenter,
  heightFactor: 1,
  child: SizedBox(
    width: _sceneWidth,
    child: ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: context.theme.space.sm,
      children: [
        const StratumSlot(name: 'hotel photo', height: 64),
        WrapLayout(
          gap: context.theme.space.sm,
          runGap: context.theme.space.sm,
          children: [
            _tag(
              context,
              _pool.of(context),
              icon: PhosphorIconsRegular.swimmingPool,
            ),
            _tag(
              context,
              _wifi.of(context),
              icon: PhosphorIconsRegular.wifiHigh,
            ),
            _tag(
              context,
              _breakfast.of(context),
              icon: PhosphorIconsRegular.coffee,
            ),
            _tag(context, _parking.of(context), icon: PhosphorIconsRegular.car),
          ],
        ),
      ],
    ),
  ),
);

Widget _jobScene(BuildContext context) => Align(
  alignment: Alignment.topCenter,
  heightFactor: 1,
  child: SizedBox(
    width: _sceneWidth,
    child: ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: context.theme.space.sm,
      children: [
        const StratumSlot(name: 'company logo', height: 48),
        Text(_skillsTitle.of(context)),
        WrapLayout(
          gap: context.theme.space.sm,
          runGap: context.theme.space.sm,
          maxRuns: 2,
          overflowBuilder: (context, hiddenCount) => _tag(
            context,
            SampleText(th: '+$hiddenCount', en: '+$hiddenCount').of(context),
          ),
          children: [
            for (final skill in _skills) _tag(context, skill.of(context)),
          ],
        ),
      ],
    ),
  ),
);

/// The dietary filters a shopper picks: a tap picks a filter or drops it. A
/// picked filter shows a check and reads as selected to a screen reader, so
/// the pick never rests on color alone.
class _DietaryFilters extends StatefulWidget {
  const _DietaryFilters();

  @override
  State<_DietaryFilters> createState() => _DietaryFiltersState();
}

class _DietaryFiltersState extends State<_DietaryFilters> {
  final _picked = <SampleText>{};

  @override
  Widget build(BuildContext context) => WrapLayout(
    gap: context.theme.space.sm,
    runGap: context.theme.space.sm,
    children: [
      for (final filter in _dietaryFilters)
        StratumInkWell(
          semantics: SemanticsProperties(selected: _picked.contains(filter)),
          onTap: () => _toggle(filter),
          child: _tag(
            context,
            filter.of(context),
            icon: _picked.contains(filter) ? PhosphorIconsRegular.check : null,
          ),
        ),
    ],
  );

  void _toggle(SampleText filter) => setState(() {
    if (!_picked.remove(filter)) _picked.add(filter);
  });
}

Widget _foodScene(BuildContext context) => Align(
  alignment: Alignment.topCenter,
  heightFactor: 1,
  child: const SizedBox(width: _sceneWidth, child: _DietaryFilters()),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _hotelScenario, scene: _hotelScene),
    ExampleScenario(name: _jobScenario, scene: _jobScene),
    ExampleScenario(name: _foodScenario, scene: _foodScene),
    ...recipeScenarios(wholeStage: wholeStageRecipes),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
