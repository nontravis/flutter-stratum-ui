import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/nested_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../kit/accessibility_scenarios.dart';
import '../../kit/docs/catalog_docs.dart';
import '../../kit/docs/catalog_usage.dart';
import '../../kit/docs/stratum_docs.dart';
import '../../kit/docs/usage_example.dart';
import '../../kit/docs/usage_stand_ins.dart' show PostTile, posts;
import '../../kit/example_scenario.dart';
import '../../kit/playground_frame.dart';
import '../../kit/preset.dart';
import '../../kit/sample_text.dart';
import '../../kit/scene_scale.dart';
import '../../kit/slot_preset.dart';
import '../../kit/story_set.dart';
import '../../kit/style_presets.dart';
import '../../shell/catalog_section.dart';
import '../../layout/layout_page.dart';
import 'nested_scroll_view_layout_knobs.dart';
import '../../kit/variants_grid.dart';
import 'primitive_variants.dart';
import 'recipes.dart';

part 'nested_scroll_view_layout.stories.g.dart';
part 'nested_scroll_view_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => NestedScrollViewLayout(
  headerSliverBuilder: (context, innerBoxIsScrolled) => [
    SliverAppBar(title: Text('Profile'), pinned: true),
  ],
  body: ListViewLayout.builder(
    itemCount: posts.length,
    itemBuilder: (context, index) => PostTile(posts[index]),
  ),
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Use it for a header that collapses while the body scrolls: a profile '
        'over a feed, a toolbar over a list.',
    'Build the body on a vertical layout scroll view, such as '
        'ListViewLayout, whose controller is null and whose primary is null '
        'or true, so it attaches to the inner controller.',
    recipeWindowDo,
  ],
  donts: [
    'Hand the body scroll view its own controller; it then scrolls on its '
        'own and the header stays put.',
    'Show a desktop scrollbar inside a TabBarView body; build those views '
        'with showScrollbar false, since a swipe attaches two of them to the '
        'controller it watches.',
  ],
  accessibility: [
    'The layout is not a Tab stop; a scroll view in the body is one while it '
        'or the header can scroll, and its keys scroll the header and the '
        'body as one range.',
    'An arrow or a page first collapses or expands the header and then '
        'scrolls the body; Home expands the header and returns the body to '
        'its start.',
    'On web and desktop, a page key goes on to the area around the layout '
        'only once the header and the body rest at that end.',
    'On Android and iOS the same holds when the body scroll view and the '
        'area around the layout are both set focusable: true.',
  ],
);

const meta = Meta(
  NestedScrollViewLayout.new,
  argsType: NestedScrollViewLayoutKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'NestedScrollViewLayout',
  path: CatalogFolder.layoutPrimitives,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The header sliver builders this page offers: the default one that builds
/// a `SliverToBoxAdapter` of a named slot.
final _headerBuilders = <RequiredPreset<NestedScrollViewHeaderSliversBuilder>>[
  RequiredPreset(
    'Slot builder',
    (_) =>
        (context, innerBoxIsScrolled) => [
          const SliverToBoxAdapter(child: StratumSlot(name: 'header')),
        ],
  ),
  RequiredPreset(
    'Second slot',
    (_) =>
        (context, innerBoxIsScrolled) => [
          const SliverToBoxAdapter(child: StratumSlot(name: 'second header')),
        ],
  ),
];

final _controllers = <Preset<ScrollController>>[const Preset.none()];

/// A fresh set of knobs: one per constructor param, in constructor order.
NestedScrollViewLayoutKnobsArgs _knobs() => NestedScrollViewLayoutKnobsArgs(
  style: styleKnob(),
  controller: presetKnob('controller', _controllers),
  physics: presetKnob('physics', scrollPhysicsPresets),
  headerSliverBuilder: requiredPresetKnob(
    'headerSliverBuilder',
    _headerBuilders,
  ),
  body: EnumArg<SlotPreset>(
    SlotPreset.slot,
    name: 'body',
    values: SlotPreset.values,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
NestedScrollViewLayoutKnobsArgs _fixedKnobs() =>
    NestedScrollViewLayoutKnobsArgs.fixed(
      style: widgetStylePresets.first,
      controller: _controllers.first,
      physics: scrollPhysicsPresets.first,
      headerSliverBuilder: _headerBuilders.first,
    );

/// A collapsing header slot over a list of item slots in a bounded height,
/// the layout every frame story shows.
Widget _sample(BuildContext context) =>
    SizedBox(height: 280, child: _frameChild(context, _fixedKnobs()));

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
NestedScrollViewLayout _frameChild(
  BuildContext context,
  NestedScrollViewLayoutKnobsArgs args,
) => NestedScrollViewLayout(
  headerSliverBuilder: _headerBuilders.first.valueOf(context),
  body: _body(context),
);

/// The body the frame stories scroll: a list of three item slots.
Widget _body(BuildContext context) => ListViewLayout.builder(
  itemCount: 3,
  itemBuilder: (context, index) =>
      slotItemBuilders.first.valueOf(context)(context, index),
);

final $Playground = _Story(
  args: _knobs(),
  setup: fillingPlaygroundSetup,
  builder: (context, args) => NestedScrollViewLayout(
    style: args.style.build(context),
    controller: args.controller.build(context),
    scrollDirection: args.scrollDirection,
    reverse: args.reverse,
    physics: args.physics.build(context),
    showScrollbar: args.showScrollbar,
    headerSliverBuilder: args.headerSliverBuilder.valueOf(context),
    body: slotFor(context, args.body, name: 'body') ?? const SizedBox.shrink(),
    dragStartBehavior: args.dragStartBehavior,
    floatHeaderSlivers: args.floatHeaderSlivers,
    clipBehavior: args.clipBehavior,
    hitTestBehavior: args.hitTestBehavior,
    restorationId: args.restorationId,
  ),
);

/// A nested scroll view with the given props, each left at its default unless
/// named: a header slot over a list of item slots.
Widget _variantNested(
  BuildContext context, {
  Axis scrollDirection = Axis.vertical,
  bool reverse = false,
  bool? showScrollbar,
  DragStartBehavior dragStartBehavior = DragStartBehavior.start,
  bool floatHeaderSlivers = false,
  Clip clipBehavior = Clip.hardEdge,
  HitTestBehavior hitTestBehavior = HitTestBehavior.opaque,
}) => fixedBox(
  width: 240,
  height: 200,
  child: NestedScrollViewLayout(
    scrollDirection: scrollDirection,
    reverse: reverse,
    showScrollbar: showScrollbar,
    headerSliverBuilder: _headerBuilders.first.valueOf(context),
    body: _body(context),
    dragStartBehavior: dragStartBehavior,
    floatHeaderSlivers: floatHeaderSlivers,
    clipBehavior: clipBehavior,
    hitTestBehavior: hitTestBehavior,
  ),
);

/// One section per enum or bool prop, each value a nested scroll view.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    enumSection(
      property: 'scrollDirection',
      values: Axis.values,
      cell: (value) => _variantNested(context, scrollDirection: value),
    ),
    boolSection(
      property: 'reverse',
      cell: (value) => _variantNested(context, reverse: value),
    ),
    boolSection(
      property: 'showScrollbar',
      cell: (value) => _variantNested(context, showScrollbar: value),
    ),
    enumSection(
      property: 'dragStartBehavior',
      values: DragStartBehavior.values,
      cell: (value) => _variantNested(context, dragStartBehavior: value),
    ),
    boolSection(
      property: 'floatHeaderSlivers',
      cell: (value) => _variantNested(context, floatHeaderSlivers: value),
    ),
    enumSection(
      property: 'clipBehavior',
      values: Clip.values,
      cell: (value) => _variantNested(context, clipBehavior: value),
    ),
    enumSection(
      property: 'hitTestBehavior',
      values: HitTestBehavior.values,
      cell: (value) => _variantNested(context, hitTestBehavior: value),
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

const _socialScenario =
    'Social media: profile header that collapses over posts';
const _hotelScenario = 'Hotel booking: photos that collapse over the details';
const _podcastScenario = 'Podcast: show header that collapses over episodes';

const _sceneHeight = 360.0;

const _titleStyle = TextStyle(fontWeight: FontWeight.w600);

/// A row of the body list: [title] and a [detail] such as a time or price.
class _Item {
  const _Item({required this.title, required this.detail});

  final SampleText title;
  final SampleText detail;
}

/// A header that shrinks from [maxExtent] to [minExtent] while the body
/// scrolls, then stays pinned; [alignment] picks the part of [child] that
/// stays in view.
class _CollapsingHeader extends SliverPersistentHeaderDelegate {
  const _CollapsingHeader({
    required this.child,
    required this.alignment,
    required this.minExtent,
    required this.maxExtent,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  final double minExtent;

  @override
  final double maxExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ClipRect(
    child: OverflowBox(
      alignment: alignment,
      minHeight: 0,
      maxHeight: maxExtent,
      child: child,
    ),
  );

  @override
  bool shouldRebuild(_CollapsingHeader oldDelegate) =>
      child != oldDelegate.child;
}

Widget _itemRow(BuildContext context, _Item item) => ContainerLayout(
  style: WidgetStyle(
    padding: EdgeInsets.symmetric(
      horizontal: context.theme.space.md,
      vertical: context.theme.space.sm,
    ),
  ),
  child: RowLayout(
    gap: context.theme.space.md,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(child: Text(item.title.of(context))),
      Flexible(
        child: Text(
          item.detail.of(context),
          style: _titleStyle,
          textAlign: TextAlign.end,
        ),
      ),
    ],
  ),
);

/// A scene: [header] collapsing from [maxExtent] to [minExtent] over a list
/// of [items]. The extents and the scene's height grow with the text scale,
/// since the header's text sets its height.
Widget _nestedScene(
  BuildContext context, {
  required Widget header,
  required AlignmentGeometry alignment,
  required double minExtent,
  required double maxExtent,
  required List<_Item> items,
}) {
  final scale = sceneTextScale(context);
  return SizedBox(
    height: _sceneHeight * scale,
    child: NestedScrollViewLayout(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        SliverPersistentHeader(
          pinned: true,
          delegate: _CollapsingHeader(
            child: ContainerLayout(
              style: WidgetStyle(
                padding: EdgeInsets.all(context.theme.space.md),
                backgroundColor: context.theme.color.background.color.gray,
              ),
              child: header,
            ),
            alignment: alignment,
            minExtent: minExtent * scale,
            maxExtent: maxExtent * scale,
          ),
        ),
      ],
      body: ListViewLayout.builder(
        itemCount: items.length,
        itemBuilder: (context, index) => _itemRow(context, items[index]),
      ),
    ),
  );
}

const _profileName = SampleText(th: 'คุณสมศรี ใจดี', en: 'Somsri Jaidee');
const _profileCounts = SampleText(
  th: 'โพสต์ 128 · ผู้ติดตาม 2,450 · กำลังติดตาม 310',
  en: 'Posts 128 · Followers 2,450 · Following 310',
);

const _posts = [
  _Item(
    title: SampleText(
      th: 'ไปเที่ยวเชียงใหม่มา อากาศดีมาก',
      en: 'Back from Chiang Mai, the weather was lovely',
    ),
    detail: SampleText(th: '14:30', en: '14:30'),
  ),
  _Item(
    title: SampleText(
      th: 'ลองทำข้าวมันไก่ครั้งแรก อร่อยเกินคาด',
      en: 'First try at chicken rice, better than expected',
    ),
    detail: SampleText(th: 'เมื่อวาน', en: 'Yesterday'),
  ),
  _Item(
    title: SampleText(
      th: 'วิ่งครบ 5 กิโลเมตรแล้ว',
      en: 'Finished my first 5 km run',
    ),
    detail: SampleText(th: '24 พ.ย.', en: '24 Nov'),
  ),
  _Item(
    title: SampleText(
      th: 'ขอบคุณทุกคนที่มางานวันเกิด',
      en: 'Thank you all for coming to the birthday party',
    ),
    detail: SampleText(th: '22 พ.ย.', en: '22 Nov'),
  ),
  _Item(
    title: SampleText(
      th: 'หนังสือเล่มใหม่มาถึงแล้ว',
      en: 'My new book has arrived',
    ),
    detail: SampleText(th: '20 พ.ย.', en: '20 Nov'),
  ),
  _Item(
    title: SampleText(
      th: 'ฝนตกอีกแล้ววันนี้ ใครมีร่มบ้าง',
      en: 'Raining again today, who has an umbrella?',
    ),
    detail: SampleText(th: '18 พ.ย.', en: '18 Nov'),
  ),
];

Widget _socialScene(BuildContext context) => _nestedScene(
  context,
  header: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    children: [
      RowLayout(
        gap: context.theme.space.md,
        children: [
          const StratumSlot(name: 'avatar', width: 56, height: 56),
          Flexible(child: Text(_profileName.of(context), style: _titleStyle)),
        ],
      ),
      Text(_profileCounts.of(context)),
    ],
  ),
  alignment: AlignmentDirectional.topStart,
  minExtent: 96,
  maxExtent: 184,
  items: _posts,
);

const _hotelName = SampleText(th: 'โรงแรมริมแม่น้ำ', en: 'Riverside Hotel');

const _rooms = [
  _Item(
    title: SampleText(
      th: 'ห้องดีลักซ์ เตียงเดี่ยว 2 เตียง',
      en: 'Deluxe twin room',
    ),
    detail: SampleText(th: '฿1,850 / คืน', en: '฿1,850 / night'),
  ),
  _Item(
    title: SampleText(
      th: 'ห้องซูพีเรียร์ เตียงคู่',
      en: 'Superior double room',
    ),
    detail: SampleText(th: '฿1,450 / คืน', en: '฿1,450 / night'),
  ),
  _Item(
    title: SampleText(th: 'ห้องแฟมิลี่ 4 ท่าน', en: 'Family room for 4'),
    detail: SampleText(th: '฿2,900 / คืน', en: '฿2,900 / night'),
  ),
  _Item(
    title: SampleText(th: 'ห้องสวีทวิวแม่น้ำ', en: 'River view suite'),
    detail: SampleText(th: '฿4,200 / คืน', en: '฿4,200 / night'),
  ),
  _Item(
    title: SampleText(th: 'เช็คอิน', en: 'Check-in'),
    detail: SampleText(th: '14:00', en: '14:00'),
  ),
  _Item(
    title: SampleText(th: 'เช็คเอาท์', en: 'Check-out'),
    detail: SampleText(th: '12:00', en: '12:00'),
  ),
];

Widget _hotelScene(BuildContext context) => _nestedScene(
  context,
  header: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    children: [
      const StratumSlot(name: 'hotel photo', height: 64),
      Text(_hotelName.of(context), style: _titleStyle),
    ],
  ),
  alignment: AlignmentDirectional.bottomStart,
  minExtent: 72,
  maxExtent: 168,
  items: _rooms,
);

const _showName = SampleText(
  th: 'พอดแคสต์ชวนคุยเรื่องกิน',
  en: 'The Food Talk Podcast',
);
const _showHost = SampleText(th: 'โดย คุณสมชาย', en: 'Hosted by Somchai');

const _episodes = [
  _Item(
    title: SampleText(
      th: 'ตอนที่ 12 ก๋วยเตี๋ยวเรือ',
      en: 'Ep. 12 Boat noodles',
    ),
    detail: SampleText(th: '42 นาที', en: '42 min'),
  ),
  _Item(
    title: SampleText(
      th: 'ตอนที่ 11 อาหารเช้าริมทาง',
      en: 'Ep. 11 Street breakfast',
    ),
    detail: SampleText(th: '35 นาที', en: '35 min'),
  ),
  _Item(
    title: SampleText(
      th: 'ตอนที่ 10 ขนมไทยโบราณ',
      en: 'Ep. 10 Old Thai sweets',
    ),
    detail: SampleText(th: '48 นาที', en: '48 min'),
  ),
  _Item(
    title: SampleText(th: 'ตอนที่ 9 ครัวบ้านยาย', en: 'Ep. 9 Grandma kitchen'),
    detail: SampleText(th: '51 นาที', en: '51 min'),
  ),
  _Item(
    title: SampleText(th: 'ตอนที่ 8 ตลาดนัดกลางคืน', en: 'Ep. 8 Night markets'),
    detail: SampleText(th: '39 นาที', en: '39 min'),
  ),
  _Item(
    title: SampleText(
      th: 'ตอนที่ 7 กาแฟดริปเชียงใหม่',
      en: 'Ep. 7 Chiang Mai drip coffee',
    ),
    detail: SampleText(th: '44 นาที', en: '44 min'),
  ),
];

Widget _podcastScene(BuildContext context) => _nestedScene(
  context,
  header: RowLayout(
    gap: context.theme.space.md,
    children: [
      const StratumSlot(name: 'show cover', width: 72, height: 72),
      Flexible(
        child: ColumnLayout(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_showName.of(context), style: _titleStyle),
            Text(_showHost.of(context)),
          ],
        ),
      ),
    ],
  ),
  alignment: AlignmentDirectional.topStart,
  minExtent: 80,
  maxExtent: 132,
  items: _episodes,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _socialScenario,
      scene: _socialScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _hotelScenario,
      scene: _hotelScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _podcastScenario,
      scene: _podcastScene,
      needsWholeStage: true,
    ),
    ...recipeScenarios(wholeStage: wholeStageRecipes),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
