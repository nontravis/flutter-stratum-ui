import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/flex_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_group.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/story_set.dart';
import '../kit/style_presets.dart';
import '../shell/catalog_section.dart';
import 'flex_layout_knobs.dart';
import 'layout_page.dart';
import 'layout_slots.dart';
import 'recipes.dart';

part 'flex_layout.stories.g.dart';
part 'flex_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => FlexLayout(
  direction: Axis.vertical,
  gap: 8,
  children: [Text('Title'), Text('Body')],
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Use it when the direction changes at run time; the children keep their '
        'State across the change.',
    'Use ColumnLayout or RowLayout when the direction never changes.',
    recipeWindowDo,
  ],
  donts: [
    'Build a flex from a raw Flex; the layout carries the style, semantics, '
        'and focus group.',
    'Set a main-axis size in style and expect mainAxisSize.min; it forces '
        'MainAxisSize.max.',
  ],
  accessibility: [
    'Its children keep their own semantics; the semantics knob adds a '
        'label to the whole layout.',
    'A focus group makes the arrow keys move between its children.',
  ],
);

const meta = Meta(FlexLayout.new, argsType: FlexLayoutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'FlexLayout',
  path: CatalogSection.layout.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
FlexLayoutKnobsArgs _knobs() => FlexLayoutKnobsArgs(
  style: styleKnob(),
  transform: transformKnob(),
  transformAlignment: transformAlignmentKnob(),
  semantics: semanticsKnob(),
  interaction: interactionKnob(),
  scroll: scrollKnob(),
  focusGroup: focusGroupKnob(),
  children: slotCountKnob('children', initial: 3),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
FlexLayoutKnobsArgs _fixedKnobs() => FlexLayoutKnobsArgs.fixed(
  style: widgetStylePresets.first,
  transform: transformPresets.first,
  transformAlignment: alignmentPresets().first,
  semantics: semanticsPresets.first,
  interaction: interactionPresets.first,
  scroll: scrollPresets.first,
  focusGroup: focusGroupPresets.first,
);

/// Three named slots in a flex, the layout every frame story shows.
FlexLayout _sample(BuildContext context) => FlexLayout(
  direction: Axis.vertical,
  gap: context.theme.space.sm,
  children: slotChildren(3),
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
FlexLayout _frameChild(BuildContext context, FlexLayoutKnobsArgs args) =>
    _sample(context);

final $Playground = _Story(
  args: _knobs(),
  setup: fillingPlaygroundSetup,
  builder: (context, args) => FlexLayout(
    direction: args.direction,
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
    children: slotChildren(args.children),
  ),
);

final $RecipeFormRow = _Story(
  name: StoryNames.recipes[0],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => recipeFrame(const FormRowRecipe()),
);

final $RecipeCard = _Story(
  name: StoryNames.recipes[1],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => recipeFrame(const CardRecipe()),
);

final $RecipeListItem = _Story(
  name: StoryNames.recipes[2],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => recipeFrame(const ListItemRecipe()),
);

final $RecipeToolbar = _Story(
  name: StoryNames.recipes[3],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => recipeFrame(const ToolbarRecipe()),
);

final $RecipePageWithDrawer = _Story(
  name: StoryNames.recipes[4],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => recipeFrame(const PageWithDrawerRecipe()),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _sample),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _cartScenario = 'E-commerce: cart items beside the order total';
const _newsScenario = 'News: article with related stories';
const _hotelScenario =
    'Hotel booking: price breakdown beside the cancellation policy';

/// One priced line of a scene: a name and its price.
class _PriceLine {
  const _PriceLine(this.name, this.price);

  final SampleText name;
  final SampleText price;
}

const _cartLines = [
  _PriceLine(
    SampleText(th: 'เสื้อยืดคอกลม', en: 'Crew neck tee'),
    SampleText(th: '฿890', en: '฿890'),
  ),
  _PriceLine(
    SampleText(th: 'ถุงผ้า', en: 'Tote bag'),
    SampleText(th: '฿350', en: '฿350'),
  ),
];
const _cartTotal = SampleText(th: 'ยอดรวม ฿1,240', en: 'Total ฿1,240');

const _headline = SampleText(
  th: 'ทีมชาติไทยชนะ 2-1 ในนัดสุดท้าย',
  en: 'Thailand win 2-1 in the final match',
);
const _relatedTitle = SampleText(
  th: 'ข่าวที่เกี่ยวข้อง',
  en: 'Related stories',
);
const _relatedStories = [
  SampleText(th: 'โค้ชเผยแผนเกมรับ', en: 'Coach explains the defence'),
  SampleText(th: 'แฟนบอลเต็มสนาม', en: 'Fans fill the stadium'),
];

const _roomLines = [
  _PriceLine(
    SampleText(th: 'ค่าห้อง 2 คืน', en: 'Room, 2 nights'),
    SampleText(th: '฿3,600', en: '฿3,600'),
  ),
  _PriceLine(
    SampleText(th: 'ภาษีและค่าบริการ', en: 'Tax and service'),
    SampleText(th: '฿540', en: '฿540'),
  ),
];
const _policyTitle = SampleText(
  th: 'นโยบายการยกเลิก',
  en: 'Cancellation policy',
);
const _policyText = SampleText(
  th: 'ยกเลิกฟรีก่อน 12:00 ของวันเข้าพัก',
  en: 'Free cancellation before 12:00 on check-in day',
);

/// Panels sit side by side from the tablet window size up, and stack below.
Axis _axisOf(BuildContext context) =>
    WindowSizeScope.of(context).index < WindowSize.tablet.index
    ? Axis.vertical
    : Axis.horizontal;

/// One priced line: the name at the start, the price at the end.
Widget _priceLine(BuildContext context, _PriceLine line) => RowLayout(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  gap: context.theme.space.sm,
  children: [
    Flexible(child: Text(line.name.of(context))),
    Text(line.price.of(context)),
  ],
);

/// A bordered panel: side by side it takes its [flex] share of the width;
/// stacked it takes its content's height, so its text never runs past a
/// share of the window height.
Widget _panel(BuildContext context, List<Widget> children, {int flex = 1}) {
  final panel = ContainerLayout(
    style: WidgetStyle(
      padding: EdgeInsets.all(context.theme.space.sm),
      borderRadius: BorderRadius.circular(context.theme.radius.lg),
      backgroundColor: context.theme.color.background.color.gray,
    ),
    child: ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      children: children,
    ),
  );
  return _axisOf(context) == Axis.horizontal
      ? Flexible(flex: flex, child: panel)
      : panel;
}

Widget _cartScene(BuildContext context) => FlexLayout(
  direction: _axisOf(context),
  gap: context.theme.space.md,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    _panel(context, [
      for (final line in _cartLines) _priceLine(context, line),
    ], flex: 2),
    _panel(context, [
      Text(_cartTotal.of(context)),
      const StratumSlot(name: 'promo code'),
    ]),
  ],
);

Widget _newsScene(BuildContext context) => FlexLayout(
  direction: _axisOf(context),
  gap: context.theme.space.md,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    _panel(context, [
      const StratumSlot(name: 'article photo', height: 80),
      Text(_headline.of(context)),
    ], flex: 2),
    _panel(context, [
      Text(_relatedTitle.of(context)),
      for (final story in _relatedStories) Text(story.of(context)),
    ]),
  ],
);

Widget _hotelScene(BuildContext context) => FlexLayout(
  direction: _axisOf(context),
  gap: context.theme.space.md,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    _panel(context, [for (final line in _roomLines) _priceLine(context, line)]),
    _panel(context, [
      Text(_policyTitle.of(context)),
      Text(_policyText.of(context)),
      const StratumSlot(name: 'cancellation timeline', height: 40),
    ]),
  ],
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _cartScenario, scene: _cartScene),
    ExampleScenario(name: _newsScenario, scene: _newsScene),
    ExampleScenario(name: _hotelScenario, scene: _hotelScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
