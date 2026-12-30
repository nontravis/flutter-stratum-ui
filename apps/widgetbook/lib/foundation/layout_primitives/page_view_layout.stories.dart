import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_view_layout/implicit_scrolling.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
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
import '../../kit/docs/usage_stand_ins.dart' show StepPage, steps, updateDots;
import '../../kit/example_scenario.dart';
import '../../kit/playground_frame.dart';
import '../../kit/preset.dart';
import '../../kit/sample_text.dart';
import '../../kit/scene_scale.dart';
import '../../kit/story_set.dart';
import '../../kit/style_presets.dart';
import '../../shell/catalog_section.dart';
import '../../layout/layout_page.dart';
import 'page_view_layout_knobs.dart';
import '../../kit/variants_grid.dart';
import '../../layout/layout_slots.dart';
import 'primitive_variants.dart';
import 'recipes.dart';

part 'page_view_layout.stories.g.dart';
part 'page_view_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => PageViewLayout.builder(
  itemCount: steps.length,
  itemBuilder: (context, index) => StepPage(steps[index]),
  onPageChanged: (index) => updateDots(index),
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Use it for full-screen pages the EndUser swipes through: an onboarding '
        'flow, a photo carousel.',
    'Build previous and next buttons beside it: a mouse without a trackpad '
        'cannot swipe a page view on desktop.',
    'Pass a PageController with a viewportFraction below 1 to show the '
        'neighbor pages.',
    recipeWindowDo,
  ],
  donts: [
    'Build a carousel from a raw PageView; the layout carries the style, '
        'the scroll behavior, and the keyboard paging.',
    'Expect End to reach the last page without an itemCount; it needs a '
        'page count.',
  ],
  accessibility: [
    'On web and desktop a page view with another page is a Tab stop; '
        'its arrows page it, Page Up and Page Down go one page, Home and '
        'End go to the ends.',
    'With implicitScrolling a screen reader reaches the neighbor '
        'pages, and the view shows the page it entered whole.',
  ],
);

const meta = Meta(PageViewLayout.builder, argsType: PageViewLayoutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'PageViewLayout',
  path: CatalogFolder.layoutPrimitives,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The page controllers this page offers: the default null, then one held by
/// the story that starts on the second page.
final _controllers = <Preset<PageController>>[
  const Preset.none(),
  Preset(
    'Start at page 2',
    (context) =>
        LayoutStoryScope.held(context, () => PageController(initialPage: 1)),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
PageViewLayoutKnobsArgs _knobs() => PageViewLayoutKnobsArgs(
  style: styleKnob(),
  controller: presetKnob('controller', _controllers),
  physics: presetKnob('physics', scrollPhysicsPresets),
  itemBuilder: presetKnob('itemBuilder', slotItemBuilders),
  findChildIndexCallback: presetKnob(
    'findChildIndexCallback',
    findChildIndexPresets,
  ),
  itemCount: slotCountKnob('itemCount', initial: 3),
  implicitScrolling: presetKnob('implicitScrolling', implicitScrollingPresets),
  semanticsLabel: presetKnob('semanticsLabel', scrollSemanticsLabelPresets),
  scrollFocusStyle: presetKnob('scrollFocusStyle', scrollFocusStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
PageViewLayoutKnobsArgs _fixedKnobs() => PageViewLayoutKnobsArgs.fixed(
  style: widgetStylePresets.first,
  controller: _controllers.first,
  physics: scrollPhysicsPresets.first,
  itemBuilder: slotItemBuilders.first,
  findChildIndexCallback: findChildIndexPresets.first,
  implicitScrolling: implicitScrollingPresets.first,
  semanticsLabel: scrollSemanticsLabelPresets.first,
  scrollFocusStyle: scrollFocusStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
PageViewLayout _frameChild(
  BuildContext context,
  PageViewLayoutKnobsArgs args,
) => PageViewLayout.builder(
  itemCount: 3,
  itemBuilder: (context, index) =>
      slotItemBuilders.first.valueOf(context)(context, index),
);

/// A page view of three slot pages in a bounded height, the layout every
/// frame story shows.
Widget _sample(BuildContext context) =>
    SizedBox(height: 240, child: _frameChild(context, _fixedKnobs()));

final $Playground = _BuilderStory(
  args: _knobs(),
  setup: (context, child, args) =>
      LayoutStoryScope(child: fillingPlaygroundSetup(context, child, args)),
  builder: (context, args) => PageViewLayout.builder(
    style: args.style.build(context),
    scrollDirection: args.scrollDirection,
    reverse: args.reverse,
    controller: args.controller.build(context),
    physics: args.physics.build(context),
    pageSnapping: args.pageSnapping,
    onPageChanged: reportValue<int>(context, 'onPageChanged'),
    itemBuilder: args.itemBuilder.build(context) ?? (_, _) => null,
    findChildIndexCallback: args.findChildIndexCallback.build(context),
    itemCount: args.itemCount,
    dragStartBehavior: args.dragStartBehavior,
    implicitScrolling: args.implicitScrolling.build(context),
    restorationId: args.restorationId,
    clipBehavior: args.clipBehavior,
    hitTestBehavior: args.hitTestBehavior,
    padEnds: args.padEnds,
    showScrollbar: args.showScrollbar,
    focusable: args.focusable,
    semanticsLabel: args.semanticsLabel.build(context),
    scrollFocusStyle: args.scrollFocusStyle.build(context),
  ),
);

/// A page view of three slot pages with the given props, each left at its
/// default unless named.
PageViewLayout _variantPages({
  Axis scrollDirection = Axis.horizontal,
  bool reverse = false,
  bool pageSnapping = true,
  DragStartBehavior dragStartBehavior = DragStartBehavior.start,
  Clip clipBehavior = Clip.hardEdge,
  HitTestBehavior hitTestBehavior = HitTestBehavior.opaque,
  bool padEnds = true,
  bool? showScrollbar,
  bool? focusable,
}) {
  final slots = slotChildren(3);
  return PageViewLayout.builder(
    scrollDirection: scrollDirection,
    reverse: reverse,
    pageSnapping: pageSnapping,
    itemCount: slots.length,
    itemBuilder: (_, index) => slots[index],
    dragStartBehavior: dragStartBehavior,
    clipBehavior: clipBehavior,
    hitTestBehavior: hitTestBehavior,
    padEnds: padEnds,
    showScrollbar: showScrollbar,
    focusable: focusable,
  );
}

/// A bounded box for a page view, which a Variants section lays out in a
/// column of unbounded height.
Widget _variantBox(Widget pages) =>
    fixedBox(width: 240, height: 120, child: pages);

/// One section per enum or bool prop, each value a page view of three slots.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    enumSection(
      property: 'scrollDirection',
      values: Axis.values,
      cell: (value) => _variantBox(_variantPages(scrollDirection: value)),
    ),
    boolSection(
      property: 'reverse',
      cell: (value) => _variantBox(_variantPages(reverse: value)),
    ),
    boolSection(
      property: 'pageSnapping',
      cell: (value) => _variantBox(_variantPages(pageSnapping: value)),
    ),
    enumSection(
      property: 'dragStartBehavior',
      values: DragStartBehavior.values,
      cell: (value) => _variantBox(_variantPages(dragStartBehavior: value)),
    ),
    enumSection(
      property: 'clipBehavior',
      values: Clip.values,
      cell: (value) => _variantBox(_variantPages(clipBehavior: value)),
    ),
    enumSection(
      property: 'hitTestBehavior',
      values: HitTestBehavior.values,
      cell: (value) => _variantBox(_variantPages(hitTestBehavior: value)),
    ),
    boolSection(
      property: 'padEnds',
      cell: (value) => _variantBox(_variantPages(padEnds: value)),
    ),
    boolSection(
      property: 'showScrollbar',
      cell: (value) => _variantBox(_variantPages(showScrollbar: value)),
    ),
    boolSection(
      property: 'focusable',
      cell: (value) => _variantBox(_variantPages(focusable: value)),
    ),
  ],
);

final $Variants = _BuilderStory(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

/// How many pages the Accessibility scenarios' page view holds.
const _scenarioPageCount = 3;

/// Jumps to the next page, and back to the first after the last, each time
/// [triggered] flips.
///
/// The Reduced motion scenario alone fires it, always under reduced motion,
/// and the page view's own reduced-motion page change sits behind its keys,
/// so the trigger jumps as that change does.
class _NextPageOnTrigger extends StatefulWidget {
  const _NextPageOnTrigger({required this.triggered});

  final bool triggered;

  @override
  State<_NextPageOnTrigger> createState() => _NextPageOnTriggerState();
}

class _NextPageOnTriggerState extends State<_NextPageOnTrigger> {
  final _controller = PageController();

  @override
  void didUpdateWidget(_NextPageOnTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.triggered == widget.triggered) return;
    final page = ((_controller.page ?? 0).round() + 1) % _scenarioPageCount;
    _controller.jumpToPage(page);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 240,
    child: PageViewLayout.builder(
      controller: _controller,
      itemCount: _scenarioPageCount,
      itemBuilder: (context, index) =>
          slotItemBuilders.first.valueOf(context)(context, index),
    ),
  );
}

const _nextPageTrigger = MotionTrigger(
  label: SampleText(th: 'ไปหน้าถัดไป', en: 'Go to the next page'),
  build: _nextPageBuild,
);

Widget _nextPageBuild(BuildContext context, bool triggered) =>
    _NextPageOnTrigger(triggered: triggered);

/// The page view's only gesture is the swipe between pages.
const _swipeAlternative = GestureAlternative(
  gesture: SampleText(th: 'ปัดไปหน้าอื่น', en: 'Swipe to another page'),
  alternative: SampleText(
    th: 'กดลูกศรตามทิศทางของหน้า, Page Up, Page Down, Home หรือ End เมื่อโฟกัสอยู่ที่มุมมองหน้า',
    en: 'press the arrow along the pages, Page Up, Page Down, Home, or End while the page view has focus',
  ),
);

final $Accessibility = _BuilderStory(
  scenarios: accessibilityScenarios(
    build: _sample,
    motionTrigger: _nextPageTrigger,
    gestureAlternatives: const [_swipeAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _hotelScenario = 'Travel: swipe through hotel photos';
const _storiesScenario = 'News: swipe between top stories';
const _goalsScenario = 'Fitness: onboarding goal pages';

/// The height every page draws in at the default text size.
const _sceneHeight = 280.0;

const _titleStyle = TextStyle(fontWeight: FontWeight.w600);

/// [pages] swiped in a bounded height that grows with the text, each page
/// drawn by [pageBuilder] with its `n / total` position.
Widget _pagedScene<T>(
  BuildContext context, {
  required List<T> pages,
  required Widget Function(BuildContext context, T page, String position)
  pageBuilder,
}) => SizedBox(
  height: _sceneHeight * sceneTextScale(context),
  child: PageViewLayout.builder(
    itemCount: pages.length,
    itemBuilder: (context, index) => ContainerLayout(
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      child: pageBuilder(
        context,
        pages[index],
        '${index + 1} / ${pages.length}',
      ),
    ),
  ),
);

class _HotelPhoto {
  const _HotelPhoto({required this.caption, required this.detail});

  final SampleText caption;
  final SampleText detail;
}

const _hotelPhotos = [
  _HotelPhoto(
    caption: SampleText(th: 'ล็อบบี้', en: 'Lobby'),
    detail: SampleText(th: 'ล็อบบี้เปิด 24 ชั่วโมง', en: 'Lobby open 24 hours'),
  ),
  _HotelPhoto(
    caption: SampleText(th: 'ห้องพักวิวแม่น้ำ', en: 'River view room'),
    detail: SampleText(
      th: 'ห้องดีลักซ์วิวแม่น้ำ ฿1,850 / คืน',
      en: 'Deluxe river view room ฿1,850 / night',
    ),
  ),
  _HotelPhoto(
    caption: SampleText(th: 'สระว่ายน้ำ', en: 'Pool'),
    detail: SampleText(
      th: 'สระว่ายน้ำเปิด 07:00 – 20:00',
      en: 'Pool open 07:00 – 20:00',
    ),
  ),
  _HotelPhoto(
    caption: SampleText(th: 'ห้องอาหารเช้า', en: 'Breakfast room'),
    detail: SampleText(
      th: 'อาหารเช้ารวมในราคาห้อง',
      en: 'Breakfast included in the room rate',
    ),
  ),
];

Widget _hotelScene(BuildContext context) => _pagedScene(
  context,
  pages: _hotelPhotos,
  pageBuilder: (context, photo, position) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    children: [
      const Expanded(child: StratumSlot(name: 'hotel photo')),
      Text('${photo.caption.of(context)} · $position', style: _titleStyle),
      Text(photo.detail.of(context)),
    ],
  ),
);

class _TopStory {
  const _TopStory({
    required this.headline,
    required this.summary,
    required this.caption,
  });

  final SampleText headline;
  final SampleText summary;
  final SampleText caption;
}

const _topStories = [
  _TopStory(
    headline: SampleText(
      th: 'รถไฟฟ้าสายใหม่เปิดทดลองวิ่งสัปดาห์หน้า',
      en: 'New metro line opens for trial runs next week',
    ),
    summary: SampleText(
      th: 'ผู้โดยสารนั่งฟรีตลอดช่วงทดลอง 2 สัปดาห์',
      en: 'Riders travel free during the two-week trial',
    ),
    caption: SampleText(th: '14:30', en: '14:30'),
  ),
  _TopStory(
    headline: SampleText(
      th: 'ราคาทองปรับลง ฿150 ในรอบวัน',
      en: 'Gold price drops ฿150 in a day',
    ),
    summary: SampleText(
      th: 'นักวิเคราะห์คาดว่าราคาจะนิ่งในสัปดาห์นี้',
      en: 'Analysts expect the price to hold this week',
    ),
    caption: SampleText(th: '12:45', en: '12:45'),
  ),
  _TopStory(
    headline: SampleText(
      th: 'ฝนตกหนักในกรุงเทพฯ เตือนน้ำท่วมขัง',
      en: 'Heavy rain in Bangkok, flooding warned',
    ),
    summary: SampleText(
      th: 'กรมอุตุฯ เตือนฝนต่อเนื่องถึงเย็น',
      en: 'The weather office warns of rain until evening',
    ),
    caption: SampleText(th: '11:20', en: '11:20'),
  ),
];

Widget _storiesScene(BuildContext context) => _pagedScene(
  context,
  pages: _topStories,
  pageBuilder: (context, story, position) => ColumnLayout(
    scroll: const Scroll(),
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    children: [
      const StratumSlot(name: 'story image', height: 96),
      Text(story.headline.of(context), style: _titleStyle),
      Text(story.summary.of(context)),
      Text('${story.caption.of(context)} · $position'),
    ],
  ),
);

class _Goal {
  const _Goal({required this.title, required this.hint, required this.icon});

  final SampleText title;
  final SampleText hint;
  final IconData icon;
}

const _goals = [
  _Goal(
    title: SampleText(th: 'ลดน้ำหนัก', en: 'Lose weight'),
    hint: SampleText(
      th: 'เดินและเล่นคาร์ดิโอสัปดาห์ละ 4 วัน',
      en: 'Walk and do cardio 4 days a week',
    ),
    icon: PhosphorIconsRegular.fire,
  ),
  _Goal(
    title: SampleText(th: 'สร้างกล้ามเนื้อ', en: 'Build muscle'),
    hint: SampleText(
      th: 'ยกน้ำหนักสัปดาห์ละ 3 วัน',
      en: 'Lift weights 3 days a week',
    ),
    icon: PhosphorIconsRegular.barbell,
  ),
  _Goal(
    title: SampleText(th: 'วิ่ง 5 กิโลเมตร', en: 'Run 5 km'),
    hint: SampleText(
      th: 'เริ่มจากวิ่งสลับเดิน 20 นาที',
      en: 'Start with 20 minutes of run and walk',
    ),
    icon: PhosphorIconsRegular.personSimpleRun,
  ),
];

Widget _goalsScene(BuildContext context) => _pagedScene(
  context,
  pages: _goals,
  pageBuilder: (context, goal, position) => ColumnLayout(
    scroll: const Scroll(),
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.md,
    children: [
      Icon(goal.icon),
      Text(goal.title.of(context), style: _titleStyle),
      Text(goal.hint.of(context)),
      Text(position),
    ],
  ),
);

final $Example = _BuilderStory(
  scenarios: exampleScenarios([
    ExampleScenario(name: _hotelScenario, scene: _hotelScene),
    ExampleScenario(name: _storiesScenario, scene: _storiesScene),
    ExampleScenario(name: _goalsScenario, scene: _goalsScene),
    ...recipeScenarios(wholeStage: wholeStageRecipes),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
