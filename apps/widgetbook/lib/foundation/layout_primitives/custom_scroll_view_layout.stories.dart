import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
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
import '../../kit/docs/usage_stand_ins.dart'
    show HeaderDelegate, ItemTile, items;
import '../../kit/example_scenario.dart';
import '../../kit/playground_frame.dart';
import '../../kit/preset.dart';
import '../../kit/sample_text.dart';
import '../../kit/scene_scale.dart';
import '../../kit/story_set.dart';
import '../../kit/style_presets.dart';
import '../../shell/catalog_section.dart';
import 'custom_scroll_view_layout_knobs.dart';
import '../../layout/layout_page.dart';
import '../../layout/layout_slots.dart';
import '../../kit/variants_grid.dart';
import 'primitive_variants.dart';
import 'recipes.dart';

part 'custom_scroll_view_layout.stories.g.dart';
part 'custom_scroll_view_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => CustomScrollViewLayout(
  slivers: [
    SliverPersistentHeader(delegate: HeaderDelegate()),
    SliverList.builder(
      itemCount: items.length,
      itemBuilder: (context, i) => ItemTile(items[i]),
    ),
  ],
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Use it when one scroll needs more than a list: a pinned header over a '
        'list, several lists under one scrollbar.',
    'Wrap the slivers in a SliverPadding yourself when you pass slivers; '
        'grouping slivers changes how pinned headers behave.',
    recipeWindowDo,
  ],
  donts: [
    'Pass both slivers and children; the constructor asserts it, so the '
        'Playground passes the slivers while their preset is set and the '
        'children count otherwise.',
    'Pass semanticChildCount beside children; the layout asserts it, so the '
        'Playground drops it while the children count is used.',
    'Give slivers a style with padding; the layout asserts it, so the '
        'Playground drops the style while a padded one is picked beside '
        'slivers.',
    'Build one long Column of everything; it lays out the whole content at '
        'once, where slivers build only what is near the viewport.',
  ],
  accessibility: [
    'On web and desktop the view is a Tab stop while it can scroll; its '
        'arrows, Page Up, Page Down, Home, and End scroll it.',
    'The semanticsLabel knob names the view for a screen reader.',
  ],
);

const meta = Meta(
  CustomScrollViewLayout.new,
  argsType: CustomScrollViewLayoutKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'CustomScrollViewLayout',
  path: CatalogFolder.layoutPrimitives,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The slivers a slivers preset builds: `SliverToBoxAdapter`s of named
/// slots; `None` keeps the children mode.
final _sliversBuilders = <Preset<List<Widget>?>>[
  const Preset.none(),
  const Preset('Header and slots', _slotSlivers),
];

List<Widget>? _slotSlivers(BuildContext context) => const [
  SliverToBoxAdapter(child: StratumSlot(name: 'header')),
  SliverToBoxAdapter(child: StratumSlot(name: 'body')),
  SliverToBoxAdapter(child: StratumSlot(name: 'footer')),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
CustomScrollViewLayoutKnobsArgs _knobs() => CustomScrollViewLayoutKnobsArgs(
  style: styleKnob(),
  slivers: presetKnob('slivers', _sliversBuilders),
  children: slotCountKnob('children', initial: 3),
  controller: presetKnob('controller', scrollControllerPresets),
  physics: presetKnob('physics', scrollPhysicsPresets),
  semanticsLabel: presetKnob('semanticsLabel', scrollSemanticsLabelPresets),
  scrollFocusStyle: presetKnob('scrollFocusStyle', scrollFocusStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
CustomScrollViewLayoutKnobsArgs _fixedKnobs() =>
    CustomScrollViewLayoutKnobsArgs.fixed(
      style: widgetStylePresets.first,
      slivers: _sliversBuilders.first,
      controller: scrollControllerPresets.first,
      physics: scrollPhysicsPresets.first,
      semanticsLabel: scrollSemanticsLabelPresets.first,
      scrollFocusStyle: scrollFocusStylePresets.first,
    );

/// The height the scroll stories give the view, since a vertical scroll
/// needs a bounded height.
const _height = 320.0;

/// The height of each slot child, tall enough that six overflow the view.
const _childHeight = 48.0;

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
CustomScrollViewLayout _frameChild(
  BuildContext context,
  CustomScrollViewLayoutKnobsArgs args,
) => CustomScrollViewLayout(children: slotChildren(6, height: _childHeight));

/// A list of six slots in a bounded height, the layout every frame story
/// shows.
Widget _sample(BuildContext context) =>
    SizedBox(height: _height, child: _frameChild(context, _fixedKnobs()));

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) =>
      LayoutStoryScope(child: fillingPlaygroundSetup(context, child, args)),
  builder: (context, args) {
    final slivers = args.slivers.build(context);
    return CustomScrollViewLayout(
      style: ScrollKnobGuards.style(
        style: args.style.build(context),
        slivers: slivers,
      ),
      slivers: slivers,
      controller: args.controller.build(context),
      scrollDirection: args.scrollDirection,
      reverse: args.reverse,
      shrinkWrap: args.shrinkWrap,
      semanticChildCount: slivers == null ? null : args.semanticChildCount,
      physics: args.physics.build(context),
      showScrollbar: args.showScrollbar,
      focusable: args.focusable,
      semanticsLabel: args.semanticsLabel.build(context),
      scrollFocusStyle: args.scrollFocusStyle.build(context),
      children: slivers == null
          ? slotChildren(args.children, height: _childHeight)
          : null,
    );
  },
);

/// A scroll view of six slots with the given props, each left at its default
/// unless named.
CustomScrollViewLayout _variantScroll({
  Axis scrollDirection = Axis.vertical,
  bool reverse = false,
  bool shrinkWrap = false,
  bool? showScrollbar,
  bool? focusable,
}) => CustomScrollViewLayout(
  scrollDirection: scrollDirection,
  reverse: reverse,
  shrinkWrap: shrinkWrap,
  showScrollbar: showScrollbar,
  focusable: focusable,
  children: slotChildren(6, height: _childHeight),
);

/// A bounded box for a scroll view, which a Variants section lays out in a
/// column of unbounded height.
Widget _variantBox(Widget scroll) =>
    fixedBox(width: 240, height: 160, child: scroll);

/// One section per enum or bool prop, each value a scroll view of six slots.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    enumSection(
      property: 'scrollDirection',
      values: Axis.values,
      cell: (value) => _variantBox(_variantScroll(scrollDirection: value)),
    ),
    boolSection(
      property: 'reverse',
      cell: (value) => _variantBox(_variantScroll(reverse: value)),
    ),
    boolSection(
      property: 'shrinkWrap',
      cell: (value) => _variantBox(_variantScroll(shrinkWrap: value)),
    ),
    boolSection(
      property: 'showScrollbar',
      cell: (value) => _variantBox(_variantScroll(showScrollbar: value)),
    ),
    boolSection(
      property: 'focusable',
      cell: (value) => _variantBox(_variantScroll(focusable: value)),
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

const _menuScenario = 'Food delivery: menu with pinned categories';
const _agendaScenario = 'Calendar: agenda with pinned day headers';
const _albumScenario = 'Music streaming: album page with a large cover';

const _titleStyle = TextStyle(fontWeight: FontWeight.w600);

/// The height of a pinned header at the default text scale.
const _headerHeight = 40.0;

/// A row of a scene's list: [title] and a [detail] such as a price or time.
class _Entry {
  const _Entry({required this.title, required this.detail});

  final SampleText title;
  final SampleText detail;
}

/// A titled run of entries whose header pins over them.
class _Group {
  const _Group({required this.title, required this.entries});

  final SampleText title;
  final List<_Entry> entries;
}

/// A header that stays at the top of the view while its group scrolls under
/// it.
class _PinnedHeader extends SliverPersistentHeaderDelegate {
  const _PinnedHeader(this.child, this.extent);

  final Widget child;

  /// The height of the header, grown with the text scale.
  final double extent;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => child;

  @override
  bool shouldRebuild(_PinnedHeader oldDelegate) =>
      child != oldDelegate.child || extent != oldDelegate.extent;
}

EdgeInsets _rowPadding(BuildContext context) => EdgeInsets.symmetric(
  horizontal: context.theme.space.md,
  vertical: context.theme.space.sm,
);

Widget _entryRow(
  BuildContext context,
  _Entry entry, {
  required bool detailFirst,
}) {
  final detail = Text(entry.detail.of(context), style: _titleStyle);
  final title = Flexible(child: Text(entry.title.of(context)));
  return ContainerLayout(
    style: WidgetStyle(padding: _rowPadding(context)),
    child: RowLayout(
      gap: context.theme.space.md,
      mainAxisAlignment: detailFirst
          ? MainAxisAlignment.start
          : MainAxisAlignment.spaceBetween,
      children: detailFirst ? [detail, title] : [title, detail],
    ),
  );
}

/// One [group]: its header pinned over its entries.
Widget _group(BuildContext context, _Group group, {required bool detailFirst}) {
  final scale = sceneTextScale(context);
  return SliverMainAxisGroup(
    slivers: [
      SliverPersistentHeader(
        pinned: true,
        delegate: _PinnedHeader(
          ContainerLayout(
            style: WidgetStyle(
              padding: EdgeInsets.symmetric(horizontal: context.theme.space.md),
              backgroundColor: context.theme.color.background.color.gray,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(group.title.of(context), style: _titleStyle),
            ),
          ),
          _headerHeight * scale,
        ),
      ),
      SliverList.builder(
        itemCount: group.entries.length,
        itemBuilder: (context, index) =>
            _entryRow(context, group.entries[index], detailFirst: detailFirst),
      ),
    ],
  );
}

/// A scene's first sliver: [title] above an optional [lead] part.
Widget _intro(BuildContext context, SampleText title, {Widget? lead}) =>
    SliverToBoxAdapter(
      child: ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.sm,
        style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
        children: [
          ?lead,
          Text(title.of(context), style: _titleStyle),
        ],
      ),
    );

Widget _scrollScene(List<Widget> slivers) => SizedBox(
  height: _height,
  child: CustomScrollViewLayout(slivers: slivers),
);

const _shopName = SampleText(
  th: 'ร้านข้าวมันไก่ป้าแดง',
  en: 'Pa Daeng Chicken Rice',
);

const _menu = [
  _Group(
    title: SampleText(th: 'อาหารจานเดียว', en: 'Single dishes'),
    entries: [
      _Entry(
        title: SampleText(th: 'ข้าวมันไก่ต้ม', en: 'Boiled chicken rice'),
        detail: SampleText(th: '฿60', en: '฿60'),
      ),
      _Entry(
        title: SampleText(th: 'ข้าวมันไก่ทอด', en: 'Fried chicken rice'),
        detail: SampleText(th: '฿65', en: '฿65'),
      ),
      _Entry(
        title: SampleText(th: 'ข้าวมันไก่รวม', en: 'Mixed chicken rice'),
        detail: SampleText(th: '฿70', en: '฿70'),
      ),
    ],
  ),
  _Group(
    title: SampleText(th: 'เครื่องดื่ม', en: 'Drinks'),
    entries: [
      _Entry(
        title: SampleText(th: 'ชาเย็น', en: 'Thai iced tea'),
        detail: SampleText(th: '฿35', en: '฿35'),
      ),
      _Entry(
        title: SampleText(th: 'น้ำเก๊กฮวย', en: 'Chrysanthemum tea'),
        detail: SampleText(th: '฿30', en: '฿30'),
      ),
      _Entry(
        title: SampleText(th: 'น้ำเปล่า', en: 'Water'),
        detail: SampleText(th: '฿10', en: '฿10'),
      ),
    ],
  ),
  _Group(
    title: SampleText(th: 'ของหวาน', en: 'Desserts'),
    entries: [
      _Entry(
        title: SampleText(th: 'ข้าวเหนียวมะม่วง', en: 'Mango sticky rice'),
        detail: SampleText(th: '฿90', en: '฿90'),
      ),
      _Entry(
        title: SampleText(th: 'กล้วยบวชชี', en: 'Bananas in coconut milk'),
        detail: SampleText(th: '฿45', en: '฿45'),
      ),
      _Entry(
        title: SampleText(th: 'ไอศกรีมกะทิ', en: 'Coconut ice cream'),
        detail: SampleText(th: '฿40', en: '฿40'),
      ),
    ],
  ),
];

Widget _menuScene(BuildContext context) => _scrollScene([
  _intro(context, _shopName),
  for (final group in _menu) _group(context, group, detailFirst: false),
]);

const _agendaTitle = SampleText(th: 'นัดหมายสัปดาห์นี้', en: 'This week');

const _agenda = [
  _Group(
    title: SampleText(th: 'จันทร์ที่ 1 ธ.ค.', en: 'Mon, 1 Dec'),
    entries: [
      _Entry(
        title: SampleText(th: 'ประชุมทีมรายสัปดาห์', en: 'Weekly team meeting'),
        detail: SampleText(th: '09:00', en: '09:00'),
      ),
      _Entry(
        title: SampleText(th: 'พบทันตแพทย์', en: 'Dentist visit'),
        detail: SampleText(th: '13:30', en: '13:30'),
      ),
    ],
  ),
  _Group(
    title: SampleText(th: 'อังคารที่ 2 ธ.ค.', en: 'Tue, 2 Dec'),
    entries: [
      _Entry(
        title: SampleText(th: 'ส่งงานให้ลูกค้า', en: 'Deliver work to client'),
        detail: SampleText(th: '10:00', en: '10:00'),
      ),
      _Entry(
        title: SampleText(th: 'ออกกำลังกายกับเพื่อน', en: 'Gym with friends'),
        detail: SampleText(th: '18:30', en: '18:30'),
      ),
    ],
  ),
  _Group(
    title: SampleText(th: 'พุธที่ 3 ธ.ค.', en: 'Wed, 3 Dec'),
    entries: [
      _Entry(
        title: SampleText(
          th: 'ไปรับพ่อที่สนามบิน',
          en: 'Pick up Dad at the airport',
        ),
        detail: SampleText(th: '08:00', en: '08:00'),
      ),
      _Entry(
        title: SampleText(th: 'ข้าวกลางวันกับทีม', en: 'Team lunch'),
        detail: SampleText(th: '12:00', en: '12:00'),
      ),
      _Entry(
        title: SampleText(
          th: 'ชำระค่าประกัน ฿4,200',
          en: 'Pay insurance ฿4,200',
        ),
        detail: SampleText(th: '16:30', en: '16:30'),
      ),
    ],
  ),
];

Widget _agendaScene(BuildContext context) => _scrollScene([
  _intro(context, _agendaTitle),
  for (final group in _agenda) _group(context, group, detailFirst: true),
]);

const _albumTitle = SampleText(
  th: 'ราตรีกรุงเทพ · วงลมหนาว',
  en: 'Bangkok Nights · Cool Wind Band',
);

const _tracks = [
  _Entry(
    title: SampleText(th: 'Midnight Train', en: 'Midnight Train'),
    detail: SampleText(th: '3:45', en: '3:45'),
  ),
  _Entry(
    title: SampleText(th: 'Golden Hour', en: 'Golden Hour'),
    detail: SampleText(th: '4:12', en: '4:12'),
  ),
  _Entry(
    title: SampleText(th: 'Riverside', en: 'Riverside'),
    detail: SampleText(th: '3:28', en: '3:28'),
  ),
  _Entry(
    title: SampleText(th: 'Neon Rain', en: 'Neon Rain'),
    detail: SampleText(th: '5:02', en: '5:02'),
  ),
  _Entry(
    title: SampleText(th: 'Slow Dance', en: 'Slow Dance'),
    detail: SampleText(th: '3:56', en: '3:56'),
  ),
  _Entry(
    title: SampleText(th: 'Last Bus Home', en: 'Last Bus Home'),
    detail: SampleText(th: '4:30', en: '4:30'),
  ),
  _Entry(
    title: SampleText(th: 'Paper Lanterns', en: 'Paper Lanterns'),
    detail: SampleText(th: '3:10', en: '3:10'),
  ),
  _Entry(
    title: SampleText(th: 'Morning Light', en: 'Morning Light'),
    detail: SampleText(th: '4:48', en: '4:48'),
  ),
];

Widget _albumScene(BuildContext context) => _scrollScene([
  _intro(
    context,
    _albumTitle,
    lead: const StratumSlot(name: 'album cover', height: 180),
  ),
  SliverList.builder(
    itemCount: _tracks.length,
    itemBuilder: (context, index) =>
        _entryRow(context, _tracks[index], detailFirst: false),
  ),
]);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _menuScenario,
      scene: _menuScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _agendaScenario,
      scene: _agendaScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _albumScenario,
      scene: _albumScene,
      needsWholeStage: true,
    ),
    ...recipeScenarios(wholeStage: wholeStageRecipes),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
