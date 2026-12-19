import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show ItemExtentBuilder, ScrollCacheExtent, SliverLayoutDimensions;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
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
import '../../kit/docs/usage_stand_ins.dart'
    show SettingTile, ref, settings, settingsProvider;
import '../../kit/example_scenario.dart';
import '../../kit/playground_frame.dart';
import '../../kit/preset.dart';
import '../../kit/sample_text.dart';
import '../../kit/slot_preset.dart';
import '../../kit/story_set.dart';
import '../../kit/style_presets.dart';
import '../../shell/catalog_section.dart';
import '../../layout/layout_page.dart';
import '../../kit/variants_grid.dart';
import 'primitive_variants.dart';
import 'recipes.dart';
import 'reorderable_list_view_layout_knobs.dart';

part 'reorderable_list_view_layout.stories.g.dart';
part 'reorderable_list_view_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => ReorderableListViewLayout.builder(
  itemCount: settings.length,
  itemBuilder: (context, index) =>
      SettingTile(key: ValueKey(settings[index].id), setting: settings[index]),
  onReorderItem: (oldIndex, newIndex) =>
      ref.read(settingsProvider).reorder(oldIndex, newIndex),
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Give every item a key that follows the data, not the index, so a moved '
        'item keeps its State and focus.',
    'Pick longPressDrag false to drag from handles only, with no drag on '
        'the rest of an item; keep it true to also drag an item by a long '
        'press.',
    'Reorder the data in onReorderItem exactly as it reports the indices.',
    recipeWindowDo,
  ],
  donts: [
    'Reorder the data with no moveItem call and no findChildIndexCallback; '
        'a live sync needs the callback so focus follows the item.',
    'Hand one ReorderableItemsController to two lists at once; hand it over '
        'only after the first list drops it.',
    'Set itemExtent beside itemExtentBuilder or prototypeItem; the sliver '
        'asserts on more than one, so the Playground keeps itemExtent, then '
        'itemExtentBuilder, and drops the rest.',
  ],
  accessibility: [
    'While the list holds focus, Alt and an arrow key move the focused '
        'item; the keys do nothing inside a text field.',
    'A screen reader reads the move actions; the announcement knobs '
        'replace what it hears after a move.',
  ],
);

const meta = Meta(
  ReorderableListViewLayout.builder,
  argsType: ReorderableListViewLayoutKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'ReorderableListViewLayout',
  path: CatalogFolder.layoutPrimitives,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

final _controllers = <Preset<ScrollController>>[const Preset.none()];

/// The item builders this page offers: the default slot builder that names
/// and keys each item by its index.
final _itemBuilders = <RequiredPreset<Widget Function(BuildContext, int)>>[
  RequiredPreset(
    'Slot builder',
    (_) =>
        (context, index) => StratumSlot(
          key: ValueKey('item ${index + 1}'),
          name: 'item ${index + 1}',
        ),
  ),
];

final _itemExtentBuilders = <Preset<ItemExtentBuilder?>>[
  const Preset.none(),
  const Preset('Fixed 64 px', _fixed64),
];

ItemExtentBuilder? _fixed64(BuildContext context) =>
    (_, _) => 64;

final _dragStyles = <Preset<WidgetStyle>>[
  const Preset.none(),
  Preset('Card', (context) => stylePreset('Card').build(context)),
];

final _itemsControllers = <Preset<ReorderableItemsController>>[
  const Preset.none(),
];

final _itemTransitionBuilders =
    <Preset<Widget Function(BuildContext, Animation<double>, Widget)?>>[
      const Preset.none(),
    ];

/// The move announcements this page offers: null, then one in the toolbar
/// language.
final _moveAnnouncements = <Preset<String Function(int position, int count)>>[
  const Preset.none(),
  Preset(
    'Position of count',
    (context) =>
        (position, count) =>
            '$position / $count (${Localizations.localeOf(context).languageCode})',
  ),
];

final _atStartAnnouncements = <Preset<String>>[
  const Preset.none(),
  Preset('Close', (context) => SampleTexts.close.of(context)),
];

final _atEndAnnouncements = <Preset<String>>[
  const Preset.none(),
  Preset('Close', (context) => SampleTexts.close.of(context)),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
ReorderableListViewLayoutKnobsArgs _knobs() =>
    ReorderableListViewLayoutKnobsArgs(
      style: styleKnob(),
      controller: presetKnob('controller', _controllers),
      physics: presetKnob('physics', scrollPhysicsPresets),
      itemExtentBuilder: presetKnob('itemExtentBuilder', _itemExtentBuilders),
      prototypeItem: EnumArg<SlotPreset>(
        SlotPreset.none,
        name: 'prototypeItem',
        values: SlotPreset.values,
      ),
      itemCount: slotCountKnob('itemCount', initial: 3),
      itemBuilder: requiredPresetKnob('itemBuilder', _itemBuilders),
      dragStyle: presetKnob('dragStyle', _dragStyles),
      itemsController: presetKnob('itemsController', _itemsControllers),
      itemTransitionBuilder: presetKnob(
        'itemTransitionBuilder',
        _itemTransitionBuilders,
      ),
      scrollCacheExtent: presetKnob(
        'scrollCacheExtent',
        scrollCacheExtentPresets,
      ),
      semanticsLabel: presetKnob('semanticsLabel', scrollSemanticsLabelPresets),
      scrollFocusStyle: presetKnob('scrollFocusStyle', scrollFocusStylePresets),
      findChildIndexCallback: presetKnob(
        'findChildIndexCallback',
        findChildIndexPresets,
      ),
      moveAnnouncement: presetKnob('moveAnnouncement', _moveAnnouncements),
      atStartAnnouncement: presetKnob(
        'atStartAnnouncement',
        _atStartAnnouncements,
      ),
      atEndAnnouncement: presetKnob('atEndAnnouncement', _atEndAnnouncements),
    );

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ReorderableListViewLayoutKnobsArgs _fixedKnobs() =>
    ReorderableListViewLayoutKnobsArgs.fixed(
      style: widgetStylePresets.first,
      controller: _controllers.first,
      physics: scrollPhysicsPresets.first,
      itemBuilder: _itemBuilders.first,
      itemExtentBuilder: _itemExtentBuilders.first,
      dragStyle: _dragStyles.first,
      itemsController: _itemsControllers.first,
      itemTransitionBuilder: _itemTransitionBuilders.first,
      scrollCacheExtent: scrollCacheExtentPresets.first,
      semanticsLabel: scrollSemanticsLabelPresets.first,
      scrollFocusStyle: scrollFocusStylePresets.first,
      findChildIndexCallback: findChildIndexPresets.first,
      moveAnnouncement: _moveAnnouncements.first,
      atStartAnnouncement: _atStartAnnouncements.first,
      atEndAnnouncement: _atEndAnnouncements.first,
    );

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
ReorderableListViewLayout _frameChild(
  BuildContext context,
  ReorderableListViewLayoutKnobsArgs args,
) => _list(context, count: 3);

/// The height the scroll stories give the list, since a vertical scroll
/// needs a bounded height.
const _height = 320.0;

/// A reorderable list of [count] keyed slots in a bounded height, the
/// layout every frame story shows.
Widget _sample(BuildContext context) =>
    SizedBox(height: _height, child: _frameChild(context, _fixedKnobs()));

/// A reorderable list of [count] keyed slots.
ReorderableListViewLayout _list(BuildContext context, {required int count}) =>
    ReorderableListViewLayout.builder(
      itemCount: count,
      itemBuilder: _itemBuilders.first.valueOf(context),
      onReorderItem: (_, _) {},
    );

final $Playground = _BuilderStory(
  args: _knobs(),
  setup: fillingPlaygroundSetup,
  builder: (context, args) {
    final controller = args.controller.build(context);
    // One of the three item-extent knobs, by priority: itemExtent, then
    // itemExtentBuilder, then prototypeItem, since
    // `SliverReorderableList` asserts on more than one.
    final itemExtent = args.itemExtent;
    final itemExtentBuilder = itemExtent == null
        ? args.itemExtentBuilder.build(context)
        : null;
    final prototype = ScrollKnobGuards.prototypeItem(
      prototypeItem: args.prototypeItem,
      itemExtent: itemExtent,
      itemExtentBuilder: itemExtentBuilder,
    );
    return ReorderableListViewLayout.builder(
      style: args.style.build(context),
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
      itemBuilder: args.itemBuilder.valueOf(context),
      onReorderItem: (_, _) => CallbackReport.report(context, 'onReorderItem'),
      onReorderStart: (_) => CallbackReport.report(context, 'onReorderStart'),
      onReorderEnd: (_) => CallbackReport.report(context, 'onReorderEnd'),
      dragStyle: args.dragStyle.build(context),
      longPressDrag: args.longPressDrag,
      itemsController: args.itemsController.build(context),
      itemTransitionBuilder: args.itemTransitionBuilder.build(context),
      scrollCacheExtent: args.scrollCacheExtent.build(context),
      dragStartBehavior: args.dragStartBehavior,
      keyboardDismissBehavior: args.keyboardDismissBehavior,
      restorationId: args.restorationId,
      clipBehavior: args.clipBehavior,
      autoScrollerVelocityScalar: args.autoScrollerVelocityScalar,
      focusable: args.focusable,
      semanticsLabel: args.semanticsLabel.build(context),
      scrollFocusStyle: args.scrollFocusStyle.build(context),
      findChildIndexCallback: args.findChildIndexCallback.build(context),
      moveAnnouncement: args.moveAnnouncement.build(context),
      atStartAnnouncement: args.atStartAnnouncement.build(context),
      atEndAnnouncement: args.atEndAnnouncement.build(context),
    );
  },
);

/// A reorderable list of three keyed slots with the given props, each left at
/// its default unless named.
ReorderableListViewLayout _variantList(
  BuildContext context, {
  Axis scrollDirection = Axis.vertical,
  bool reverse = false,
  bool? primary,
  bool? showScrollbar,
  bool shrinkWrap = false,
  bool longPressDrag = true,
  DragStartBehavior dragStartBehavior = DragStartBehavior.start,
  ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior,
  Clip clipBehavior = Clip.hardEdge,
  bool? focusable,
}) => ReorderableListViewLayout.builder(
  scrollDirection: scrollDirection,
  reverse: reverse,
  primary: primary,
  showScrollbar: showScrollbar,
  shrinkWrap: shrinkWrap,
  itemCount: 3,
  itemBuilder: _itemBuilders.first.valueOf(context),
  onReorderItem: (_, _) {},
  longPressDrag: longPressDrag,
  dragStartBehavior: dragStartBehavior,
  keyboardDismissBehavior: keyboardDismissBehavior,
  clipBehavior: clipBehavior,
  focusable: focusable,
);

/// A bounded box for a list, which a Variants section lays out in a column of
/// unbounded height.
Widget _variantBox(Widget list) =>
    fixedBox(width: 240, height: 160, child: list);

/// One section per enum or bool prop, each value a reorderable list.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    enumSection(
      property: 'scrollDirection',
      values: Axis.values,
      cell: (value) =>
          _variantBox(_variantList(context, scrollDirection: value)),
    ),
    boolSection(
      property: 'reverse',
      cell: (value) => _variantBox(_variantList(context, reverse: value)),
    ),
    boolSection(
      property: 'primary',
      cell: (value) => _variantBox(_variantList(context, primary: value)),
    ),
    boolSection(
      property: 'showScrollbar',
      cell: (value) => _variantBox(_variantList(context, showScrollbar: value)),
    ),
    boolSection(
      property: 'shrinkWrap',
      cell: (value) => _variantBox(_variantList(context, shrinkWrap: value)),
    ),
    boolSection(
      property: 'longPressDrag',
      cell: (value) => _variantBox(_variantList(context, longPressDrag: value)),
    ),
    enumSection(
      property: 'dragStartBehavior',
      values: DragStartBehavior.values,
      cell: (value) =>
          _variantBox(_variantList(context, dragStartBehavior: value)),
    ),
    enumSection(
      property: 'keyboardDismissBehavior',
      values: ScrollViewKeyboardDismissBehavior.values,
      cell: (value) =>
          _variantBox(_variantList(context, keyboardDismissBehavior: value)),
    ),
    enumSection(
      property: 'clipBehavior',
      values: Clip.values,
      cell: (value) => _variantBox(_variantList(context, clipBehavior: value)),
    ),
    boolSection(
      property: 'focusable',
      cell: (value) => _variantBox(_variantList(context, focusable: value)),
    ),
  ],
);

final $Variants = _BuilderStory(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

/// The list's drag order is also a pair of keys on the focused item.
const _dragAlternative = GestureAlternative(
  gesture: SampleText(
    th: 'ลากรายการเพื่อจัดลำดับ',
    en: 'Drag an item to reorder',
  ),
  alternative: SampleText(
    th: 'กด Alt+ลูกศรขึ้นหรือลง (Alt+Home หรือ Alt+End ไปต้นหรือท้าย) เมื่อโฟกัสอยู่ในรายการ',
    en: 'press Alt+Up or Alt+Down (Alt+Home or Alt+End for the start or end) while focus is inside the item',
  ),
);

final $Accessibility = _BuilderStory(
  scenarios: accessibilityScenarios(
    build: _sample,
    gestureAlternatives: const [_dragAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _queueScenario = 'Music streaming: reorder the play queue';
const _tripScenario = 'Travel: reorder the stops on a trip';
const _topicsScenario = 'News: reorder followed topics';
const _farMoveScenario = 'Podcast - send an episode to the end or the top';

const _sceneHeight = 360.0;

const _titleStyle = TextStyle(fontWeight: FontWeight.w600);

/// Tracks whether a drag runs that started on a drag handle, so the list
/// shows the grabbing cursor for it and never for a long-press row drag.
class _HandleDrag {
  final dragging = ValueNotifier<bool>(false);
  bool _pressedOnHandle = false;

  void press() => _pressedOnHandle = true;

  void release() => _pressedOnHandle = false;

  void start(int index) => dragging.value = _pressedOnHandle;

  void end(int index) {
    dragging.value = false;
    _pressedOnHandle = false;
  }

  void dispose() => dragging.dispose();
}

/// A drag handle for row [index]: the grab cursor on hover, and a mark on
/// [drag] while a pointer is down on it.
class _DragHandle extends StatelessWidget {
  const _DragHandle({required this.index, required this.drag});

  final int index;
  final _HandleDrag drag;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => drag.press(),
    onPointerUp: (_) => drag.release(),
    onPointerCancel: (_) => drag.release(),
    child: MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: ReorderableDragStartListener(
        index: index,
        child: const Icon(PhosphorIconsRegular.dotsSixVertical),
      ),
    ),
  );
}

/// Shows the grabbing cursor over [child], the list, while [drag] runs: the
/// lifted row is a still image in the overlay, so only a region that stays
/// under the pointer can hold the cursor.
class _GrabbingRegion extends StatelessWidget {
  const _GrabbingRegion({required this.drag, required this.child});

  final _HandleDrag drag;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: drag.dragging,
    child: child,
    builder: (context, dragging, child) => MouseRegion(
      cursor: dragging ? SystemMouseCursors.grabbing : MouseCursor.defer,
      child: child,
    ),
  );
}

/// A reorderable list under [title] whose rows come from [itemBuilder], given
/// each item and its row index. It holds the item order and applies each
/// drop in `onReorderItem` with `insert(to, removeAt(from))`, so a dropped
/// item stays where it lands.
class _ReorderableScene<T extends Object> extends StatefulWidget {
  const _ReorderableScene({
    required this.title,
    required this.items,
    required this.itemBuilder,
  });

  final SampleText title;
  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  @override
  State<_ReorderableScene<T>> createState() => _ReorderableSceneState<T>();
}

class _ReorderableSceneState<T extends Object>
    extends State<_ReorderableScene<T>> {
  late final List<T> _order = [...widget.items];
  final _drag = _HandleDrag();

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  void _move(int from, int to) =>
      setState(() => _order.insert(to, _order.removeAt(from)));

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _sceneHeight,
    child: ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        Text(widget.title.of(context), style: _titleStyle),
        Expanded(
          child: _GrabbingRegion(
            drag: _drag,
            child: ReorderableListViewLayout.builder(
              itemCount: _order.length,
              itemBuilder: (context, index) => ContainerLayout(
                key: ValueKey(_order[index]),
                style: WidgetStyle(
                  padding: EdgeInsets.symmetric(
                    vertical: context.theme.space.sm,
                  ),
                ),
                child: RowLayout(
                  gap: context.theme.space.md,
                  children: [
                    _DragHandle(index: index, drag: _drag),
                    Flexible(
                      child: widget.itemBuilder(context, _order[index], index),
                    ),
                  ],
                ),
              ),
              onReorderStart: _drag.start,
              onReorderEnd: _drag.end,
              onReorderItem: _move,
            ),
          ),
        ),
      ],
    ),
  );
}

/// A two-line row: [title] over [detail].
Widget _twoLines(BuildContext context, SampleText title, SampleText detail) =>
    ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title.of(context), style: _titleStyle),
        Text(detail.of(context)),
      ],
    );

const _queueTitle = SampleText(th: 'คิวเพลงถัดไป', en: 'Up next');

class _Track {
  const _Track({required this.title, required this.artist});

  final SampleText title;
  final SampleText artist;
}

const _tracks = [
  _Track(
    title: SampleText(th: 'Midnight Train', en: 'Midnight Train'),
    artist: SampleText(th: 'วงลมหนาว', en: 'Cool Wind Band'),
  ),
  _Track(
    title: SampleText(th: 'Golden Hour', en: 'Golden Hour'),
    artist: SampleText(th: 'นางสาวมะลิ', en: 'Mali'),
  ),
  _Track(
    title: SampleText(th: 'Riverside', en: 'Riverside'),
    artist: SampleText(th: 'วงลมหนาว', en: 'Cool Wind Band'),
  ),
  _Track(
    title: SampleText(th: 'Neon Rain', en: 'Neon Rain'),
    artist: SampleText(th: 'ดีเจเมฆ', en: 'DJ Mek'),
  ),
  _Track(
    title: SampleText(th: 'Slow Dance', en: 'Slow Dance'),
    artist: SampleText(th: 'นางสาวมะลิ', en: 'Mali'),
  ),
];

Widget _queueScene(BuildContext context) => _ReorderableScene<_Track>(
  title: _queueTitle,
  items: _tracks,
  itemBuilder: (context, track, _) =>
      _twoLines(context, track.title, track.artist),
);

const _tripTitle = SampleText(
  th: 'ทริปภาคกลาง 3 วัน',
  en: '3-day central trip',
);

const _stops = [
  SampleText(th: 'กรุงเทพฯ', en: 'Bangkok'),
  SampleText(th: 'อยุธยา', en: 'Ayutthaya'),
  SampleText(th: 'ลพบุรี', en: 'Lopburi'),
];

/// The day of the trip a stop at row [index] falls on: the rows read in
/// visiting order, so a drag renumbers them.
SampleText _dayOf(int index) =>
    SampleText(th: 'วันที่ ${index + 1}', en: 'Day ${index + 1}');

Widget _tripScene(BuildContext context) => _ReorderableScene<SampleText>(
  title: _tripTitle,
  items: _stops,
  itemBuilder: (context, place, index) =>
      _twoLines(context, place, _dayOf(index)),
);

const _topicsTitle = SampleText(
  th: 'หัวข้อข่าวที่ติดตาม',
  en: 'Followed topics',
);

const _topics = [
  SampleText(th: 'เศรษฐกิจ', en: 'Economy'),
  SampleText(th: 'กีฬา', en: 'Sport'),
  SampleText(th: 'เทคโนโลยี', en: 'Tech'),
  SampleText(th: 'สภาพอากาศ', en: 'Weather'),
];

Widget _topicsScene(BuildContext context) => _ReorderableScene<SampleText>(
  title: _topicsTitle,
  items: _topics,
  itemBuilder: (context, topic, _) => Text(topic.of(context)),
);

const _farMoveTitle = SampleText(
  th: 'เพลย์ลิสต์ 100 เพลง',
  en: '100-track playlist',
);

const _farMoveToEnd = SampleText(
  th: 'ย้ายรายการแรกบนจอไปท้ายสุด',
  en: 'Move first on screen to the end',
);

const _farMoveToTop = SampleText(
  th: 'ย้ายรายการสุดท้ายขึ้นบนสุด',
  en: 'Move last to the top',
);

const _farMoveBelowViewToEnd = SampleText(
  th: 'ย้ายรายการใต้จอไปท้ายสุด',
  en: 'Move a row below the view to the end',
);

const _farMoveTrack = SampleText(th: 'เพลงที่', en: 'Track');

const _farMoveRowExtent = 48.0;
const _farMoveCount = 100;

/// A 100-row list with three buttons that move a row to an off-screen slot
/// through `moveItem`. The rows have no fixed extent and the buttons stay
/// enabled, so a press during a motion chains another call.
class _FarMoveScene extends StatefulWidget {
  const _FarMoveScene();

  @override
  State<_FarMoveScene> createState() => _FarMoveSceneState();
}

class _FarMoveSceneState extends State<_FarMoveScene> {
  final _order = List<int>.generate(_farMoveCount, (id) => id + 1);
  final _scroll = ScrollController();
  final _items = ReorderableItemsController();
  final _drag = _HandleDrag();

  @override
  void dispose() {
    _drag.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _move(int from, int to) {
    setState(() => _order.insert(to, _order.removeAt(from)));
    _items.moveItem(from, to);
  }

  void _moveFirstShownToEnd() {
    final offset = _scroll.hasClients ? _scroll.offset : 0.0;
    final first = (offset / _farMoveRowExtent).floor().clamp(
      0,
      _order.length - 1,
    );
    _move(first, _order.length - 1);
  }

  void _moveBelowViewToEnd() {
    final position = _scroll.hasClients ? _scroll.position : null;
    final bottom =
        (position?.pixels ?? 0.0) + (position?.viewportDimension ?? 0.0);
    final first = (bottom / _farMoveRowExtent).ceil().clamp(
      0,
      _order.length - 1,
    );
    _move(first, _order.length - 1);
  }

  void _moveLastToTop() => _move(_order.length - 1, 0);

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _sceneHeight,
    child: ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: _sceneHeight / 2),
          child: SingleChildScrollView(
            primary: false,
            child: ColumnLayout(
              crossAxisAlignment: CrossAxisAlignment.start,
              gap: context.theme.space.sm,
              children: [
                Text(_farMoveTitle.of(context), style: _titleStyle),
                RowLayout(
                  gap: context.theme.space.sm,
                  children: [
                    Flexible(
                      child: StratumButton(
                        label: _farMoveToEnd.of(context),
                        onPressed: _moveFirstShownToEnd,
                      ),
                    ),
                    Flexible(
                      child: StratumButton(
                        label: _farMoveBelowViewToEnd.of(context),
                        onPressed: _moveBelowViewToEnd,
                      ),
                    ),
                    Flexible(
                      child: StratumButton(
                        label: _farMoveToTop.of(context),
                        onPressed: _moveLastToTop,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: _GrabbingRegion(
            drag: _drag,
            child: ReorderableListViewLayout.builder(
              controller: _scroll,
              itemsController: _items,
              itemCount: _order.length,
              itemBuilder: (context, index) => ContainerLayout(
                key: ValueKey(_order[index]),
                style: const WidgetStyle(
                  height: _farMoveRowExtent,
                  alignment: Alignment.centerLeft,
                ),
                child: RowLayout(
                  gap: context.theme.space.md,
                  children: [
                    _DragHandle(index: index, drag: _drag),
                    Flexible(
                      child: Text(
                        '${_farMoveTrack.of(context)} ${_order[index]}',
                      ),
                    ),
                  ],
                ),
              ),
              onReorderStart: _drag.start,
              onReorderEnd: _drag.end,
              onReorderItem: (from, to) =>
                  setState(() => _order.insert(to, _order.removeAt(from))),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _farMoveScene(BuildContext context) => const _FarMoveScene();

final $Example = _BuilderStory(
  scenarios: [
    ExampleScenario(name: _queueScenario, scene: _queueScene),
    ExampleScenario(name: _tripScenario, scene: _tripScene),
    ExampleScenario(name: _topicsScenario, scene: _topicsScene),
    ExampleScenario(name: _farMoveScenario, scene: _farMoveScene),
    ...recipeScenarios(),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
