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
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/components/control/reorder_handle/reorder_handle.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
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
  RequiredPreset(
    'Two-line rows',
    (_) =>
        (context, index) => ColumnLayout(
          key: ValueKey('item ${index + 1}'),
          crossAxisAlignment: CrossAxisAlignment.start,
          style: WidgetStyle(
            padding: EdgeInsets.symmetric(vertical: context.theme.space.sm),
          ),
          children: [
            Text('${_rowTitle.of(context)} ${index + 1}', style: _titleStyle),
            Text(_rowDetail.of(context)),
          ],
        ),
  ),
];

const _rowTitle = SampleText(th: 'รายการที่', en: 'Item');
const _rowDetail = SampleText(th: 'ลากเพื่อย้าย', en: 'Drag to move');

final _itemExtentBuilders = <Preset<ItemExtentBuilder?>>[
  const Preset.none(),
  const Preset('Fixed 64 px', _fixed64),
];

ItemExtentBuilder? _fixed64(BuildContext context) =>
    (_, _) => 64;

/// `None`, then boxes the list measures its rows by: a short one and a tall
/// one, each far enough from the default 48 px slot item to show, and tall
/// enough to hold its label.
final _prototypeItems = <Preset<Widget>>[
  const Preset.none(),
  const Preset('Short 40 px', _short40),
  const Preset('Tall 96 px', _tall96),
];

Widget _short40(BuildContext context) => const SizedBox(height: 40);

Widget _tall96(BuildContext context) => const SizedBox(height: 96);

final _dragStyles = <Preset<WidgetStyle>>[
  const Preset.none(),
  liftedStylePreset,
  const Preset('Card', _liftedCard),
  Preset('Outlined', (context) => stylePreset('Outlined').build(context)),
];

/// The `Card` drag style: the lifted surface fill and shadow with the shared
/// card's padding, so the dragged item reads as a card inset in a raised layer.
WidgetStyle? _liftedCard(BuildContext context) => WidgetStyle(
  backgroundColor: context.theme.color.background.control.popover,
  borderRadius: BorderRadius.circular(context.theme.radius.lg),
  padding: EdgeInsets.all(context.theme.space.md),
  dropShadow: context.theme.shadow.level3,
);

/// `None`, then the controller of the Playground's list, which the Insert and
/// Remove buttons above the list call.
final _itemsControllers = <Preset<ReorderableItemsController>>[
  const Preset.none(),
  Preset(
    'Insert and remove',
    (context) => _PlaygroundItems.maybeOf(context)?.controller,
  ),
];

typedef _ItemTransition = Widget Function(
  BuildContext context,
  Animation<double> animation,
  Widget,
);

final _itemTransitionBuilders = <Preset<_ItemTransition?>>[
  const Preset.none(),
  const Preset('Fade', _fadeTransition),
  const Preset('Size', _sizeTransition),
];

_ItemTransition? _fadeTransition(BuildContext context) =>
    (context, animation, child) =>
        FadeTransition(opacity: animation, child: child);

_ItemTransition? _sizeTransition(BuildContext context) =>
    (context, animation, child) =>
        SizeTransition(sizeFactor: animation, child: child);

/// `None`, then a callback that finds a row by the key of its item in the
/// order the Playground keeps, so a moved item keeps its focus.
final _findChildIndexCallbacks = <Preset<ChildIndexGetter>>[
  const Preset.none(),
  Preset('By key', (context) {
    final order = _PlaygroundItems.maybeOf(context)?.order;
    return order == null ? null : (key) => _rowOfKey(order, key);
  }),
];

/// The row of [order] whose item the key [key] names, or null. A handle row
/// wraps the item's key in a key of its own, so it unwraps every layer.
int? _rowOfKey(List<int> order, Key key) {
  Object? name = key;
  while (name is ValueKey) {
    name = name.value;
  }
  final row = order.indexWhere((id) => name == 'item ${id + 1}');
  return row < 0 ? null : row;
}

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
      controller: presetKnob('controller', scrollControllerPresets),
      physics: presetKnob('physics', scrollPhysicsPresets),
      itemExtentBuilder: presetKnob('itemExtentBuilder', _itemExtentBuilders),
      prototypeItem: presetKnob('prototypeItem', _prototypeItems),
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
        _findChildIndexCallbacks,
      ),
      moveAnnouncement: presetKnob('moveAnnouncement', _moveAnnouncements),
      atStartAnnouncement: presetKnob(
        'atStartAnnouncement',
        _atStartAnnouncements,
      ),
      atEndAnnouncement: presetKnob('atEndAnnouncement', _atEndAnnouncements),
      reorderInput: EnumArg<ReorderInput>(
        ReorderInput.longPress,
        name: 'reorderInput',
        values: ReorderInput.values,
      ),
    );

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ReorderableListViewLayoutKnobsArgs _fixedKnobs() =>
    ReorderableListViewLayoutKnobsArgs.fixed(
      style: widgetStylePresets.first,
      controller: scrollControllerPresets.first,
      physics: scrollPhysicsPresets.first,
      itemBuilder: _itemBuilders.first,
      itemExtentBuilder: _itemExtentBuilders.first,
      prototypeItem: _prototypeItems.first,
      dragStyle: _dragStyles.first,
      itemsController: _itemsControllers.first,
      itemTransitionBuilder: _itemTransitionBuilders.first,
      scrollCacheExtent: scrollCacheExtentPresets.first,
      semanticsLabel: scrollSemanticsLabelPresets.first,
      scrollFocusStyle: scrollFocusStylePresets.first,
      findChildIndexCallback: _findChildIndexCallbacks.first,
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

const _editLabel = SampleText(th: 'แก้ไข', en: 'Edit');
const _doneLabel = SampleText(th: 'เสร็จ', en: 'Done');

/// The key of the Edit and Done button the edit mode draws.
const _editToggleKey = ValueKey('reorder edit toggle');

/// Whether the rows of an edit mode list draw their handle.
class _EditingScope extends InheritedWidget {
  const _EditingScope({required this.editing, required super.child});

  final bool editing;

  /// Whether a handle shows; true outside an edit mode list.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_EditingScope>()?.editing ??
      true;

  @override
  bool updateShouldNotify(_EditingScope oldWidget) =>
      editing != oldWidget.editing;
}

/// A row of [child] with a reorder handle before it, drawn unless an edit
/// mode list is not editing.
class _HandleRow extends StatelessWidget {
  const _HandleRow({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => RowLayout(
    children: [
      if (_EditingScope.of(context)) const StratumReorderHandle(),
      Flexible(child: child),
    ],
  );
}

/// [base] for the long press input, else [base] with a handle in each row.
Widget Function(BuildContext, int) _inputItemBuilder(
  Widget Function(BuildContext, int) base,
  ReorderInput input,
) => input == ReorderInput.longPress
    ? base
    : (context, index) {
        final item = base(context, index);
        return _HandleRow(key: ValueKey(item.key), child: item);
      };

/// An Edit button above [child], a list that shows its handles while the
/// button reads Done. Done moves focus to the button before the handles go,
/// so a focused handle leaves focus on a live control.
class _EditModeScene extends StatefulWidget {
  const _EditModeScene({required this.child});

  final Widget child;

  @override
  State<_EditModeScene> createState() => _EditModeSceneState();
}

class _EditModeSceneState extends State<_EditModeScene> {
  final _toggleFocus = FocusNode(debugLabel: 'reorder edit toggle');
  bool _editing = false;

  @override
  void dispose() {
    _toggleFocus.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_editing) _toggleFocus.requestFocus();
    setState(() => _editing = !_editing);
  }

  @override
  Widget build(BuildContext context) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      ButtonFocusNode(
        focusNode: _toggleFocus,
        child: StratumButton(
          key: _editToggleKey,
          label: (_editing ? _doneLabel : _editLabel).of(context),
          onPressed: _toggle,
        ),
      ),
      Expanded(
        child: _EditingScope(editing: _editing, child: widget.child),
      ),
    ],
  );
}

/// The items controller and the item order the Playground's order holder
/// shares with the presets of its list.
class _PlaygroundItems extends InheritedWidget {
  const _PlaygroundItems({
    required this.controller,
    required this.order,
    required super.child,
  });

  final ReorderableItemsController controller;

  /// The data id of each row, kept in place by the holder.
  final List<int> order;

  static _PlaygroundItems? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PlaygroundItems>();

  @override
  bool updateShouldNotify(_PlaygroundItems oldWidget) => true;
}

/// The key of the button that inserts an item through the items controller.
const _insertKey = ValueKey('reorder insert item');

/// The key of the button that removes an item through the items controller.
const _removeKey = ValueKey('reorder remove item');

const _insertLabel = SampleText(th: 'เพิ่มรายการ', en: 'Insert an item');
const _removeLabel = SampleText(th: 'ลบรายการแรก', en: 'Remove the first item');

/// Holds the item order the Playground list shows and applies each reorder
/// with `insert(to, removeAt(from))`, so a moved item stays where it lands. A
/// change of the item count starts the order again. While the list takes the
/// holder's items controller, two buttons insert an item at the top and remove
/// the first one through it, so the animated insert and remove show.
class _PlaygroundOrder extends StatefulWidget {
  const _PlaygroundOrder({required this.itemCount, required this.builder});

  final int itemCount;

  /// Builds the list from the number of items, a map of a row to its data
  /// index, and the reorder to apply.
  final ReorderableListViewLayout Function(
    BuildContext context,
    int count,
    int Function(int row) dataIndex,
    void Function(int from, int to) onMove,
  )
  builder;

  @override
  State<_PlaygroundOrder> createState() => _PlaygroundOrderState();
}

class _PlaygroundOrderState extends State<_PlaygroundOrder> {
  final _items = ReorderableItemsController();
  late List<int> _order = _initial();
  late int _nextId = widget.itemCount;

  List<int> _initial() => List.generate(widget.itemCount, (index) => index);

  @override
  void didUpdateWidget(_PlaygroundOrder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemCount != widget.itemCount) {
      _order = _initial();
      _nextId = widget.itemCount;
    }
  }

  void _move(int from, int to) =>
      setState(() => _order.insert(to, _order.removeAt(from)));

  void _insert() {
    setState(() => _order.insert(0, _nextId++));
    _items.insertItem(0);
  }

  void _remove() {
    setState(() => _order.removeAt(0));
    _items.removeItem(0);
  }

  Widget _buttons(BuildContext context) => RowLayout(
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      StratumButton(
        key: _insertKey,
        label: _insertLabel.of(context),
        onPressed: _insert,
      ),
      StratumButton(
        key: _removeKey,
        label: _removeLabel.of(context),
        onPressed: _order.isEmpty ? null : _remove,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => _PlaygroundItems(
    controller: _items,
    order: _order,
    child: Builder(
      builder: (context) {
        final list = widget.builder(
          context,
          _order.length,
          (row) => _order[row],
          _move,
        );
        if (list.itemsController != _items) return list;
        return ColumnLayout(
          children: [
            _buttons(context),
            Expanded(child: list),
          ],
        );
      },
    ),
  );
}

/// The Playground list with each row mapped to its data index by [dataIndex]
/// and each reorder passed to [onMove].
ReorderableListViewLayout _playgroundList(
  BuildContext context,
  ReorderableListViewLayoutKnobsArgs args,
  int count,
  int Function(int row) dataIndex,
  void Function(int from, int to) onMove,
) {
  final controller = args.controller.build(context);
  // One of the three item-extent knobs, by priority: itemExtent, then
  // itemExtentBuilder, then prototypeItem, since
  // `SliverReorderableList` asserts on more than one.
  final itemExtent = args.itemExtent;
  final itemExtentBuilder = itemExtent == null
      ? args.itemExtentBuilder.build(context)
      : null;
  final prototype = ScrollKnobGuards.prototypeItem(
    prototypeItem: args.prototypeItem.build(context),
    itemExtent: itemExtent,
    itemExtentBuilder: itemExtentBuilder,
  );
  final baseBuilder = args.itemBuilder.valueOf(context);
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
    prototypeItem: prototype,
    itemCount: count,
    itemBuilder: _inputItemBuilder(
      (context, row) => baseBuilder(context, dataIndex(row)),
      args.reorderInput,
    ),
    onReorderItem: (from, to) {
      onMove(from, to);
      CallbackReport.report(context, 'onReorderItem');
    },
    onReorderStart: (_) => CallbackReport.report(context, 'onReorderStart'),
    onReorderEnd: (_) => CallbackReport.report(context, 'onReorderEnd'),
    dragStyle: args.dragStyle.build(context),
    longPressDrag: args.reorderInput == ReorderInput.longPress,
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
}

/// The Playground shows its own list through `setup`, which keeps the item
/// order a reorder makes; the builder's list is the page widget Widgetbook
/// asks for and `setup` drops it.
final $Playground = _BuilderStory(
  args: _knobs(),
  setup: (context, _, args) {
    final list = _PlaygroundOrder(
      itemCount: args.itemCount,
      builder: (context, count, dataIndex, onMove) =>
          _playgroundList(context, args, count, dataIndex, onMove),
    );
    return LayoutStoryScope(
      child: fillingPlaygroundSetup(
        context,
        args.reorderInput == ReorderInput.editMode
            ? _EditModeScene(child: list)
            : list,
        args,
      ),
    );
  },
  builder: (context, args) =>
      _playgroundList(context, args, args.itemCount, (row) => row, (_, _) {}),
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
    enumSection(
      property: 'reorderInput',
      values: ReorderInput.values,
      cell: (value) => _variantBox(
        _variantList(context, longPressDrag: value == ReorderInput.longPress),
      ),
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
          child: ReorderableListViewLayout.builder(
            itemCount: _order.length,
            itemBuilder: (context, index) => ContainerLayout(
              key: ValueKey(_order[index]),
              style: WidgetStyle(
                padding: EdgeInsets.symmetric(vertical: context.theme.space.sm),
              ),
              child: RowLayout(
                gap: context.theme.space.md,
                children: [
                  const StratumReorderHandle(),
                  Flexible(
                    child: widget.itemBuilder(context, _order[index], index),
                  ),
                ],
              ),
            ),
            onReorderItem: _move,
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

  @override
  void dispose() {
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
                  const StratumReorderHandle(),
                  Flexible(
                    child: Text(
                      '${_farMoveTrack.of(context)} ${_order[index]}',
                    ),
                  ),
                ],
              ),
            ),
            onReorderItem: (from, to) =>
                setState(() => _order.insert(to, _order.removeAt(from))),
          ),
        ),
      ],
    ),
  );
}

Widget _farMoveScene(BuildContext context) => const _FarMoveScene();

final $Example = _BuilderStory(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _queueScenario,
      scene: _queueScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _tripScenario,
      scene: _tripScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _topicsScenario,
      scene: _topicsScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _farMoveScenario,
      scene: _farMoveScene,
      needsWholeStage: true,
    ),
    ...recipeScenarios(wholeStage: wholeStageRecipes),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
