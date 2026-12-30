import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show ItemExtentBuilder, SliverLayoutDimensions;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../kit/accessibility_scenarios.dart';
import '../../kit/docs/catalog_docs.dart';
import '../../kit/docs/catalog_usage.dart';
import '../../kit/docs/stratum_docs.dart';
import '../../kit/docs/usage_example.dart';
import '../../kit/docs/usage_stand_ins.dart' show ItemTile, items;
import '../../kit/example_scenario.dart';
import '../../kit/playground_frame.dart';
import '../../kit/preset.dart';
import '../../kit/sample_text.dart';
import '../../kit/slot_preset.dart';
import '../../kit/story_set.dart';
import '../../kit/style_presets.dart';
import '../../kit/variants_grid.dart';
import '../../shell/catalog_section.dart';
import '../../layout/layout_page.dart';
import '../../layout/layout_slots.dart';
import 'list_view_layout_knobs.dart';
import 'primitive_variants.dart';
import 'recipes.dart';

part 'list_view_layout.stories.g.dart';
part 'list_view_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => ListViewLayout.builder(
  style: WidgetStyle(padding: EdgeInsets.all(16)),
  itemCount: items.length,
  itemBuilder: (context, index) => ItemTile(items[index]),
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Use it for every long list: it builds only the items near the viewport.',
    'Set gap instead of a spacer widget between the items.',
    'Give every item a key when the data can reorder behind the list.',
    recipeWindowDo,
  ],
  donts: [
    'Set gap without an itemCount, or beside itemExtent, itemExtentBuilder, '
        'prototypeItem, or semanticChildCount; the constructor asserts it, so '
        'the Playground drops the gap while those are set.',
    'Set primary beside an explicit controller, itemExtentBuilder beside '
        'itemExtent, prototypeItem beside either, or semanticChildCount '
        'above itemCount; the builders assert on each, so the Playground '
        'drops or clamps the losing knob. The item extent knobs win in the '
        'order itemExtent, itemExtentBuilder, prototypeItem.',
    'Put the list inside an unbounded height along its scroll direction; '
        'give the page or column a bounded height first.',
  ],
  accessibility: [
    'On web and desktop the list is a Tab stop while it can scroll; its '
        'arrows, Page Up, Page Down, Home, and End scroll it.',
    'On web and desktop, a page key at the end of the list, and a page key, '
        'Home, or End on a list that fits, goes on to the area around it; a '
        'held page key stops at the end.',
    'On Android and iOS the same holds when the list and the area around '
        'it are both set focusable: true.',
    'The semanticsLabel knob names the list for a screen reader.',
  ],
);

const meta = Meta(ListViewLayout.builder, argsType: ListViewLayoutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'ListViewLayout',
  path: CatalogFolder.layoutPrimitives,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
ListViewLayoutKnobsArgs _knobs() => ListViewLayoutKnobsArgs(
  style: styleKnob(),
  controller: presetKnob('controller', scrollControllerPresets),
  physics: presetKnob('physics', scrollPhysicsPresets),
  prototypeItem: EnumArg<SlotPreset>(
    SlotPreset.none,
    name: 'prototypeItem',
    values: SlotPreset.values,
  ),
  itemExtentBuilder: presetKnob('itemExtentBuilder', _itemExtentBuilders),
  itemCount: slotCountKnob('itemCount', initial: 3),
  itemBuilder: presetKnob('itemBuilder', slotItemBuilders),
  findChildIndexCallback: presetKnob(
    'findChildIndexCallback',
    findChildIndexPresets,
  ),
  scrollCacheExtent: presetKnob('scrollCacheExtent', scrollCacheExtentPresets),
  semanticsLabel: presetKnob('semanticsLabel', scrollSemanticsLabelPresets),
  scrollFocusStyle: presetKnob('scrollFocusStyle', scrollFocusStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ListViewLayoutKnobsArgs _fixedKnobs() => ListViewLayoutKnobsArgs.fixed(
  style: widgetStylePresets.first,
  controller: scrollControllerPresets.first,
  physics: scrollPhysicsPresets.first,
  itemExtentBuilder: _itemExtentBuilders.first,
  itemBuilder: slotItemBuilders.first,
  findChildIndexCallback: findChildIndexPresets.first,
  scrollCacheExtent: scrollCacheExtentPresets.first,
  semanticsLabel: scrollSemanticsLabelPresets.first,
  scrollFocusStyle: scrollFocusStylePresets.first,
);

final _itemExtentBuilders = <Preset<ItemExtentBuilder?>>[
  const Preset.none(),
  const Preset('Fixed 64 px', _fixed64),
];

ItemExtentBuilder? _fixed64(BuildContext context) =>
    (_, _) => 64;

/// The height the scroll stories give the view, since a vertical scroll
/// needs a bounded height.
const _height = 320.0;

/// A lazy list of three slots in a bounded height, the layout every frame
/// story shows.
Widget _sample(BuildContext context) =>
    SizedBox(height: _height, child: _frameChild(context, _fixedKnobs()));

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
ListViewLayout _frameChild(
  BuildContext context,
  ListViewLayoutKnobsArgs args,
) => ListViewLayout.builder(
  itemCount: 3,
  itemBuilder: (context, index) =>
      slotItemBuilders.first.valueOf(context)(context, index),
);

final $Playground = _BuilderStory(
  args: _knobs(),
  setup: (context, child, args) =>
      LayoutStoryScope(child: fillingPlaygroundSetup(context, child, args)),
  builder: (context, args) {
    final itemBuilder = args.itemBuilder.build(context);
    final controller = args.controller.build(context);
    final picked = args.prototypeItem == SlotPreset.none
        ? null
        : args.prototypeItem;
    // One of the three item-extent knobs, by priority: itemExtent, then
    // itemExtentBuilder, then prototypeItem.
    final itemExtent = args.itemExtent;
    final itemExtentBuilder = itemExtent == null
        ? args.itemExtentBuilder.build(context)
        : null;
    final prototype = ScrollKnobGuards.prototypeItem(
      prototypeItem: picked,
      itemExtent: itemExtent,
      itemExtentBuilder: itemExtentBuilder,
    );
    final gap = ScrollKnobGuards.gap(
      gap: args.gap,
      itemExtent: itemExtent,
      itemExtentBuilder: itemExtentBuilder,
      prototypeItem: prototype,
      semanticChildCount: args.semanticChildCount,
    );
    return ListViewLayout.builder(
      style: args.style.build(context),
      gap: gap,
      scrollDirection: args.scrollDirection,
      reverse: args.reverse,
      controller: controller,
      primary: ScrollKnobGuards.primary(
        primary: args.primary,
        controller: controller,
      ),
      physics: args.physics.build(context),
      showScrollbar: args.showScrollbar,
      shrinkWrap: args.shrinkWrap,
      itemExtent: itemExtent,
      itemExtentBuilder: itemExtentBuilder,
      prototypeItem: slotFor(
        context,
        prototype ?? SlotPreset.none,
        name: 'prototypeItem',
      ),
      itemCount: args.itemCount,
      itemBuilder: itemBuilder ?? (_, _) => null,
      findChildIndexCallback: args.findChildIndexCallback.build(context),
      addAutomaticKeepAlives: args.addAutomaticKeepAlives,
      addRepaintBoundaries: args.addRepaintBoundaries,
      addSemanticIndexes: args.addSemanticIndexes,
      scrollCacheExtent: args.scrollCacheExtent.build(context),
      semanticChildCount: ScrollKnobGuards.semanticChildCount(
        count: args.semanticChildCount,
        itemCount: args.itemCount,
      ),
      dragStartBehavior: args.dragStartBehavior,
      keyboardDismissBehavior: args.keyboardDismissBehavior,
      restorationId: args.restorationId,
      clipBehavior: args.clipBehavior,
      focusable: args.focusable,
      semanticsLabel: args.semanticsLabel.build(context),
      scrollFocusStyle: args.scrollFocusStyle.build(context),
    );
  },
);

/// A list of three slots with the given props, each left at its default
/// unless named.
ListViewLayout _variantList({
  Axis scrollDirection = Axis.vertical,
  bool reverse = false,
  bool? primary,
  bool? showScrollbar,
  bool shrinkWrap = false,
  bool addAutomaticKeepAlives = true,
  bool addRepaintBoundaries = true,
  bool addSemanticIndexes = true,
  DragStartBehavior dragStartBehavior = DragStartBehavior.start,
  ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior,
  Clip clipBehavior = Clip.hardEdge,
  bool? focusable,
}) {
  final slots = slotChildren(3);
  return ListViewLayout.builder(
    scrollDirection: scrollDirection,
    reverse: reverse,
    primary: primary,
    showScrollbar: showScrollbar,
    shrinkWrap: shrinkWrap,
    itemCount: slots.length,
    itemBuilder: (_, index) => slots[index],
    addAutomaticKeepAlives: addAutomaticKeepAlives,
    addRepaintBoundaries: addRepaintBoundaries,
    addSemanticIndexes: addSemanticIndexes,
    dragStartBehavior: dragStartBehavior,
    keyboardDismissBehavior: keyboardDismissBehavior,
    clipBehavior: clipBehavior,
    focusable: focusable,
  );
}

/// A bounded box for a list, which a Variants section lays out in a column of
/// unbounded height.
Widget _variantBox(Widget list) =>
    fixedBox(width: 240, height: 160, child: list);

/// One section per enum or bool prop, each value a list of three slots.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    enumSection(
      property: 'scrollDirection',
      values: Axis.values,
      cell: (value) => _variantBox(_variantList(scrollDirection: value)),
    ),
    boolSection(
      property: 'reverse',
      cell: (value) => _variantBox(_variantList(reverse: value)),
    ),
    boolSection(
      property: 'primary',
      cell: (value) => _variantBox(_variantList(primary: value)),
    ),
    boolSection(
      property: 'showScrollbar',
      cell: (value) => _variantBox(_variantList(showScrollbar: value)),
    ),
    boolSection(
      property: 'shrinkWrap',
      cell: (value) => _variantBox(_variantList(shrinkWrap: value)),
    ),
    boolSection(
      property: 'addAutomaticKeepAlives',
      cell: (value) => _variantBox(_variantList(addAutomaticKeepAlives: value)),
    ),
    boolSection(
      property: 'addRepaintBoundaries',
      cell: (value) => _variantBox(_variantList(addRepaintBoundaries: value)),
    ),
    boolSection(
      property: 'addSemanticIndexes',
      cell: (value) => _variantBox(_variantList(addSemanticIndexes: value)),
    ),
    enumSection(
      property: 'dragStartBehavior',
      values: DragStartBehavior.values,
      cell: (value) => _variantBox(_variantList(dragStartBehavior: value)),
    ),
    enumSection(
      property: 'keyboardDismissBehavior',
      values: ScrollViewKeyboardDismissBehavior.values,
      cell: (value) =>
          _variantBox(_variantList(keyboardDismissBehavior: value)),
    ),
    enumSection(
      property: 'clipBehavior',
      values: Clip.values,
      cell: (value) => _variantBox(_variantList(clipBehavior: value)),
    ),
    boolSection(
      property: 'focusable',
      cell: (value) => _variantBox(_variantList(focusable: value)),
    ),
  ],
);

final $Variants = _BuilderStory(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _BuilderStory(
  scenarios: accessibilityScenarios(build: _sample),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _chatScenario = 'Chat: conversation history';
const _newsScenario = 'News: endless article feed';
const _bankScenario = 'Banking: transactions grouped by day';

/// The height every Example scene gives its list, since a vertical scroll
/// needs a bounded height.
const _sceneHeight = 360.0;

const _titleStyle = TextStyle(fontWeight: FontWeight.w600);

/// A scene: [title] over [list], which takes the rest of the height.
Widget _titled(BuildContext context, SampleText title, Widget list) => SizedBox(
  height: _sceneHeight,
  child: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(title.of(context), style: _titleStyle),
      Expanded(child: list),
    ],
  ),
);

const _chatTitle = SampleText(
  th: 'แชทกับร้านป้าแดง',
  en: 'Chat with Pa Daeng shop',
);
const _you = SampleText(th: 'คุณ', en: 'You');
const _daeng = SampleText(th: 'พี่แดง', en: 'Daeng');

class _Message {
  const _Message({required this.text, required this.time, required this.mine});

  final SampleText text;
  final SampleText time;
  final bool mine;
}

const _messages = [
  _Message(
    text: SampleText(
      th: 'ข้าวมันไก่พร้อมแล้วนะคะ',
      en: 'Your chicken rice is ready',
    ),
    time: SampleText(th: '14:02', en: '14:02'),
    mine: false,
  ),
  _Message(
    text: SampleText(
      th: 'ขอบคุณค่ะ เดี๋ยวไปรับ',
      en: 'Thank you, I will pick it up',
    ),
    time: SampleText(th: '14:03', en: '14:03'),
    mine: true,
  ),
  _Message(
    text: SampleText(
      th: 'รับที่หน้าร้านได้เลยค่ะ',
      en: 'You can pick it up at the counter',
    ),
    time: SampleText(th: '14:05', en: '14:05'),
    mine: false,
  ),
  _Message(
    text: SampleText(
      th: 'ขออีกหนึ่งกล่องได้ไหมคะ',
      en: 'Could I have one more box?',
    ),
    time: SampleText(th: '14:06', en: '14:06'),
    mine: true,
  ),
  _Message(
    text: SampleText(th: 'ได้ค่ะ ฿60 นะคะ', en: 'Sure, that is ฿60'),
    time: SampleText(th: '14:07', en: '14:07'),
    mine: false,
  ),
  _Message(
    text: SampleText(th: 'โอนแล้วนะคะ', en: 'I have transferred it'),
    time: SampleText(th: '14:08', en: '14:08'),
    mine: true,
  ),
];

Widget _bubble(BuildContext context, _Message message) => Align(
  alignment: message.mine
      ? AlignmentDirectional.centerEnd
      : AlignmentDirectional.centerStart,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 280),
    child: ContainerLayout(
      style: WidgetStyle(
        padding: EdgeInsets.all(context.theme.space.sm),
        backgroundColor: context.theme.color.background.color.gray,
      ),
      child: ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${(message.mine ? _you : _daeng).of(context)} ${message.time.of(context)}',
            style: _titleStyle,
          ),
          Text(message.text.of(context)),
        ],
      ),
    ),
  ),
);

Widget _chatScene(BuildContext context) => _titled(
  context,
  _chatTitle,
  ListViewLayout.builder(
    gap: context.theme.space.sm,
    itemCount: _messages.length,
    itemBuilder: (context, index) => _bubble(context, _messages[index]),
  ),
);

const _newsTitle = SampleText(th: 'ข่าวล่าสุด', en: 'Latest news');

class _Article {
  const _Article({
    required this.headline,
    required this.source,
    required this.time,
  });

  final SampleText headline;
  final SampleText source;
  final SampleText time;
}

const _morningDaily = SampleText(th: 'ข่าวเช้า', en: 'Morning Daily');
const _cityToday = SampleText(th: 'เมืองไทยวันนี้', en: 'City Today');

const _articles = [
  _Article(
    headline: SampleText(
      th: 'ค่าไฟเดือนหน้าคงที่ ไม่ปรับขึ้น',
      en: 'Electricity rate holds next month',
    ),
    source: _morningDaily,
    time: SampleText(th: '14:30', en: '14:30'),
  ),
  _Article(
    headline: SampleText(
      th: 'รถไฟฟ้าสายใหม่เปิดทดลองวิ่งสัปดาห์หน้า',
      en: 'New metro line opens for trial runs next week',
    ),
    source: _cityToday,
    time: SampleText(th: '13:10', en: '13:10'),
  ),
  _Article(
    headline: SampleText(
      th: 'ราคาทองปรับลง ฿150 ในรอบวัน',
      en: 'Gold price drops ฿150 in a day',
    ),
    source: SampleText(th: 'ตลาดการเงิน', en: 'Market Wire'),
    time: SampleText(th: '12:45', en: '12:45'),
  ),
  _Article(
    headline: SampleText(
      th: 'ฝนตกหนักในกรุงเทพฯ เตือนน้ำท่วมขังบางพื้นที่',
      en: 'Heavy rain in Bangkok, flooding warned in some areas',
    ),
    source: _morningDaily,
    time: SampleText(th: '11:20', en: '11:20'),
  ),
  _Article(
    headline: SampleText(
      th: 'ทีมชาติไทยชนะ 2-1 ในนัดเปิดสนาม',
      en: 'Thailand wins 2-1 in the opening match',
    ),
    source: SampleText(th: 'กีฬาสด', en: 'Sport Live'),
    time: SampleText(th: '10:05', en: '10:05'),
  ),
  _Article(
    headline: SampleText(
      th: 'งานเทศกาลอาหารริมทางเริ่มวันศุกร์',
      en: 'Street food festival starts on Friday',
    ),
    source: _cityToday,
    time: SampleText(th: '09:30', en: '09:30'),
  ),
  _Article(
    headline: SampleText(
      th: 'แอปจองคิวโรงพยาบาลเปิดให้ใช้ทั่วประเทศ',
      en: 'Hospital queue app opens nationwide',
    ),
    source: SampleText(th: 'เทคไทม์', en: 'Tech Time'),
    time: SampleText(th: '09:00', en: '09:00'),
  ),
  _Article(
    headline: SampleText(
      th: 'อุณหภูมิลดลง อากาศเย็นสบายช่วงเช้า',
      en: 'Cooler mornings as the temperature falls',
    ),
    source: _morningDaily,
    time: SampleText(th: '08:15', en: '08:15'),
  ),
];

Widget _articleRow(BuildContext context, _Article article) => ContainerLayout(
  style: WidgetStyle(
    padding: EdgeInsets.symmetric(vertical: context.theme.space.sm),
  ),
  child: RowLayout(
    gap: context.theme.space.sm,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const StratumSlot(name: 'article image', width: 80, height: 64),
      Flexible(
        child: ColumnLayout(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(article.headline.of(context), style: _titleStyle),
            Text('${article.source.of(context)} · ${article.time.of(context)}'),
          ],
        ),
      ),
    ],
  ),
);

/// An endless feed: no `itemCount`, so the list asks for the next article
/// as the reader scrolls and the data wraps around.
Widget _newsScene(BuildContext context) => _titled(
  context,
  _newsTitle,
  ListViewLayout.builder(
    itemCount: null,
    itemBuilder: (context, index) =>
        _articleRow(context, _articles[index % _articles.length]),
  ),
);

const _bankTitle = SampleText(th: 'รายการเดินบัญชี', en: 'Account activity');

sealed class _BankRow {
  const _BankRow();
}

class _Day extends _BankRow {
  const _Day(this.label);

  final SampleText label;
}

class _Transaction extends _BankRow {
  const _Transaction({
    required this.name,
    required this.time,
    required this.amount,
    required this.incoming,
  });

  final SampleText name;
  final SampleText time;
  final SampleText amount;
  final bool incoming;
}

const _bankRows = <_BankRow>[
  _Day(SampleText(th: 'วันนี้', en: 'Today')),
  _Transaction(
    name: SampleText(th: 'เงินเดือน', en: 'Salary'),
    time: SampleText(th: '09:00', en: '09:00'),
    amount: SampleText(th: '+฿28,500', en: '+฿28,500'),
    incoming: true,
  ),
  _Transaction(
    name: SampleText(th: 'ร้านกาแฟมุมถนน', en: 'Corner Coffee'),
    time: SampleText(th: '08:40', en: '08:40'),
    amount: SampleText(th: '-฿85', en: '-฿85'),
    incoming: false,
  ),
  _Day(SampleText(th: 'เมื่อวาน', en: 'Yesterday')),
  _Transaction(
    name: SampleText(th: 'ค่ารถไฟฟ้า', en: 'Metro fare'),
    time: SampleText(th: '18:10', en: '18:10'),
    amount: SampleText(th: '-฿44', en: '-฿44'),
    incoming: false,
  ),
  _Transaction(
    name: SampleText(th: 'ตลาดสดบางกะปิ', en: 'Bangkapi Market'),
    time: SampleText(th: '12:30', en: '12:30'),
    amount: SampleText(th: '-฿320', en: '-฿320'),
    incoming: false,
  ),
  _Transaction(
    name: SampleText(th: 'โอนจากคุณสมศรี', en: 'Transfer from Somsri'),
    time: SampleText(th: '10:15', en: '10:15'),
    amount: SampleText(th: '+฿1,250', en: '+฿1,250'),
    incoming: true,
  ),
  _Day(SampleText(th: 'จันทร์ที่ 24 พ.ย.', en: 'Mon, 24 Nov')),
  _Transaction(
    name: SampleText(th: 'ค่าน้ำประปา', en: 'Water bill'),
    time: SampleText(th: '16:00', en: '16:00'),
    amount: SampleText(th: '-฿186', en: '-฿186'),
    incoming: false,
  ),
  _Transaction(
    name: SampleText(th: 'ร้านข้าวมันไก่ป้าแดง', en: 'Pa Daeng Chicken Rice'),
    time: SampleText(th: '12:05', en: '12:05'),
    amount: SampleText(th: '-฿120', en: '-฿120'),
    incoming: false,
  ),
];

Widget _bankRow(BuildContext context, _BankRow row) => switch (row) {
  _Day(:final label) => Text(label.of(context), style: _titleStyle),
  _Transaction(:final name, :final time, :final amount, :final incoming) =>
    RowLayout(
      gap: context.theme.space.sm,
      children: [
        Icon(
          incoming
              ? PhosphorIconsRegular.arrowDownLeft
              : PhosphorIconsRegular.arrowUpRight,
        ),
        Flexible(
          child: ColumnLayout(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [Text(name.of(context)), Text(time.of(context))],
          ),
        ),
        Text(amount.of(context), style: _titleStyle),
      ],
    ),
};

Widget _bankScene(BuildContext context) => _titled(
  context,
  _bankTitle,
  ListViewLayout.builder(
    gap: context.theme.space.sm,
    itemCount: _bankRows.length,
    itemBuilder: (context, index) => _bankRow(context, _bankRows[index]),
  ),
);

final $Example = _BuilderStory(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _chatScenario,
      scene: _chatScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _newsScenario,
      scene: _newsScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _bankScenario,
      scene: _bankScene,
      needsWholeStage: true,
    ),
    ...recipeScenarios(wholeStage: wholeStageRecipes),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
