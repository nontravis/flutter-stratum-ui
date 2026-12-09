import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show ItemExtentBuilder, RenderSliverMultiBoxAdaptor, ScrollCacheExtent;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../fakes/fake_stratum_theme.dart';

const red = Color(0xFFFF0000);

/// Whether every [Harness] gives its list `findChildIndexCallback`, for the
/// groups that rerun with an app index.
bool harnessesUseAppIndex = false;

/// [child], 200 by 300, in an app with an overlay, localizations, and the
/// default keys, under the Stratum theme.
Widget app(
  Widget child, {
  TextDirection textDirection = TextDirection.ltr,
  StratumThemeData? theme,
}) {
  return MaterialApp(
    home: Material(
      child: themedHost(
        SizedBox(width: 200, height: 300, child: child),
        textDirection: textDirection,
        theme: theme,
      ),
    ),
  );
}

/// A reorderable list of [count] [Item]s whose ids start in order; it
/// applies every move to its ids.
class Harness extends StatefulWidget {
  const new({
    super.key,
    required this.count,
    this.axis = Axis.vertical,
    this.dragStyle,
    this.longPressDrag = true,
    this.handles = false,
    this.fieldAt,
    this.innerAt,
    this.itemsController,
    this.focusable,
    this.semanticsLabel,
    this.physics,
    this.itemExtent,
    this.itemTransitionBuilder,
    this.reverse = false,
    this.paintLog,
    this.itemExtentBuilder,
    this.prototypeItem,
    this.fillItems = false,
    this.onItemBuild,
    this.heights,
    this.widths,
    this.keepAliveIds,
    this.plainIds,
    this.scrollCacheExtent,
    this.appIndex = false,
    this.shrinkWrap = false,
    this.moveAnnouncement,
    this.atStartAnnouncement,
    this.atEndAnnouncement,
    this.boundaryAt,
    this.boundary,
  });

  final int count;
  final Axis axis;
  final WidgetStyle? dragStyle;
  final bool longPressDrag;

  /// Whether each item has a drag handle at its start.
  final bool handles;

  /// The id of the item that holds a text field.
  final int? fieldAt;

  /// The id of the item that holds a second focus node after its own.
  final int? innerAt;

  /// The controller the list animates inserts and removes through.
  final ReorderableItemsController? itemsController;

  /// The list's `focusable`; null keeps the platform default.
  final bool? focusable;

  /// The list's `semanticsLabel`; null keeps the list unlabeled.
  final String? semanticsLabel;

  /// The list's scroll physics, if any.
  final ScrollPhysics? physics;

  /// The list's fixed item extent, if any.
  final double? itemExtent;

  /// The list's caller transition for inserted and removed items.
  final Widget Function(
    BuildContext context,
    Animation<double> animation,
    Widget child,
  )?
  itemTransitionBuilder;

  /// Whether index 0 sits at the list's bottom.
  final bool reverse;

  /// Logs each item's id as it paints, in paint order.
  final List<int>? paintLog;

  /// The list's per-index item extent, if any.
  final ItemExtentBuilder? itemExtentBuilder;

  /// The item whose extent every slot takes, if any.
  final Widget? prototypeItem;

  /// Whether each item fills its slot around its 40 px box.
  final bool fillItems;

  /// Runs each time the list calls `itemBuilder`, with the context it gets.
  final void Function(BuildContext context)? onItemBuild;

  /// The height of an item by id, where it is not 40.
  final Map<int, double>? heights;

  /// The width of an item by id, where it is not 40.
  final Map<int, double>? widths;

  /// The ids of the items that keep themselves alive off screen.
  final Set<int>? keepAliveIds;

  /// The ids of the items that hold no focus node, as header rows do.
  final Set<int>? plainIds;

  /// The list's `scrollCacheExtent`; null keeps the default 250 px.
  final ScrollCacheExtent? scrollCacheExtent;

  /// Whether the list gets `findChildIndexCallback`, as under
  /// [harnessesUseAppIndex].
  final bool appIndex;

  /// The list's `shrinkWrap`.
  final bool shrinkWrap;

  /// The list's `moveAnnouncement`; null keeps the built-in text.
  final String Function(int position, int count)? moveAnnouncement;

  /// The list's `atStartAnnouncement`; null keeps the built-in text.
  final String? atStartAnnouncement;

  /// The list's `atEndAnnouncement`; null keeps the built-in text.
  final String? atEndAnnouncement;

  /// The id of the item whose focusable content [boundary] wraps, so the
  /// moved or removed subtree holds its own semantics boundary.
  final int? boundaryAt;

  /// Wraps item [boundaryAt]'s focusable content in a nested semantics
  /// boundary; null keeps the plain content.
  final Widget Function(Widget child)? boundary;

  @override
  State<Harness> createState() => HarnessState();
}

class HarnessState extends State<Harness> {
  late final List<int> ids = [for (var i = 0; i < widget.count; i++) i];
  final moves = <(int, int)>[];
  final starts = <int>[];
  final ends = <int>[];

  /// Each `onReorderStart` and `onReorderEnd`, as `start <index>` or
  /// `end <index>`, in call order.
  final events = <String>[];

  /// Runs inside `onReorderStart`, after the start is logged.
  void Function(int index)? onStart;

  /// Runs inside `onReorderEnd`, after the end is logged.
  void Function(int index)? onEnd;

  /// Runs inside `onReorderItem`, after the move is applied.
  void Function(int from, int to)? onMove;

  /// Whether the item [Harness.innerAt] names still builds its inner node.
  bool innerShown = true;

  /// Stops building the inner node of item [Harness.innerAt], so that node
  /// leaves the tree while the item keeps its State.
  void hideInner() => setState(() => innerShown = false);

  /// Inserts [id] at [index] of the ids and animates it in.
  void insert(int index, int id) {
    setState(() => ids.insert(index, id));
    widget.itemsController!.insertItem(index);
  }

  /// Removes the id at [index] and animates it out, in the look [builder]
  /// makes when one is given.
  void remove(int index, {WidgetBuilder? builder}) {
    setState(() => ids.removeAt(index));
    widget.itemsController!.removeItem(index, builder: builder);
  }

  /// Moves the id at [from] to [to] of the ids and animates the move.
  void move(int from, int to) {
    setState(() => ids.insert(to, ids.removeAt(from)));
    widget.itemsController!.moveItem(from, to);
  }

  /// Inserts [id] at [index] of the ids with no controller call.
  void insertData(int index, int id) => setState(() => ids.insert(index, id));

  /// Removes the id at [index] with no controller call.
  void removeData(int index) => setState(() => ids.removeAt(index));

  /// Moves the id at [from] to [to] with no controller call.
  void moveData(int from, int to) =>
      setState(() => ids.insert(to, ids.removeAt(from)));

  /// Puts [id] in place of the id at [index] with no controller call.
  void replaceData(int index, int id) => setState(() => ids[index] = id);

  /// How many times the list called `findChildIndexCallback`.
  int indexCalls = 0;

  /// Replaces the index [indexOf] answers, when set.
  int? Function(Key key)? answer;

  /// The list's `findChildIndexCallback`: the key's index in [ids].
  int? indexOf(Key key) {
    indexCalls += 1;
    final answer = this.answer;
    if (answer != null) return answer(key);
    if (key is! ValueKey<int>) return null;
    final index = ids.indexOf(key.value);
    return index < 0 ? null : index;
  }

  @override
  Widget build(BuildContext context) {
    return ReorderableListViewLayout.builder(
      scrollDirection: widget.axis,
      itemCount: ids.length,
      dragStyle: widget.dragStyle,
      longPressDrag: widget.longPressDrag,
      itemsController: widget.itemsController,
      focusable: widget.focusable,
      semanticsLabel: widget.semanticsLabel,
      physics: widget.physics,
      itemExtent: widget.itemExtent,
      itemTransitionBuilder: widget.itemTransitionBuilder,
      reverse: widget.reverse,
      itemExtentBuilder: widget.itemExtentBuilder,
      prototypeItem: widget.prototypeItem,
      scrollCacheExtent: widget.scrollCacheExtent,
      findChildIndexCallback: widget.appIndex || harnessesUseAppIndex
          ? indexOf
          : null,
      shrinkWrap: widget.shrinkWrap,
      moveAnnouncement: widget.moveAnnouncement,
      atStartAnnouncement: widget.atStartAnnouncement,
      atEndAnnouncement: widget.atEndAnnouncement,
      onReorderStart: (index) {
        starts.add(index);
        events.add('start $index');
        onStart?.call(index);
      },
      onReorderEnd: (index) {
        ends.add(index);
        events.add('end $index');
        onEnd?.call(index);
      },
      onReorderItem: (from, to) {
        setState(() {
          moves.add((from, to));
          ids.insert(to, ids.removeAt(from));
        });
        onMove?.call(from, to);
      },
      itemBuilder: (context, index) {
        widget.onItemBuild?.call(context);
        return Item(
          key: ValueKey(ids[index]),
          id: ids[index],
          index: index,
          handle: widget.handles,
          field: widget.fieldAt == ids[index],
          inner: innerShown && widget.innerAt == ids[index],
          paintLog: widget.paintLog,
          fill: widget.fillItems,
          height: widget.heights?[ids[index]] ?? 40,
          width: widget.widths?[ids[index]] ?? 40,
          keepAlive: widget.keepAliveIds?.contains(ids[index]) ?? false,
          plain: widget.plainIds?.contains(ids[index]) ?? false,
          boundary: widget.boundaryAt == ids[index] ? widget.boundary : null,
        );
      },
    );
  }
}

/// A 40 px item, or one [height] px tall, with a focus node labeled
/// `item <id>` and an `expanded` flag that lives in its State.
class Item extends StatefulWidget {
  const new({
    super.key,
    required this.id,
    required this.index,
    this.handle = false,
    this.field = false,
    this.inner = false,
    this.paintLog,
    this.fill = false,
    this.height = 40,
    this.width = 40,
    this.keepAlive = false,
    this.plain = false,
    this.boundary,
  });

  final int id;
  final int index;
  final bool handle;
  final bool field;

  /// Whether a second node, labeled `inner <id>`, follows the item's own
  /// node in Tab order, inside it.
  final bool inner;

  /// Logs [id] each time the item paints.
  final List<int>? paintLog;

  /// Whether the item stretches its box across the slot, so it needs a
  /// bounded main axis.
  final bool fill;

  /// The item's height, its main-axis extent in a vertical list.
  final double height;

  /// The item's width, its main-axis extent in a horizontal list and its
  /// cross-axis extent in a vertical one.
  final double width;

  /// Whether the item keeps itself alive when it leaves the built range.
  final bool keepAlive;

  /// Whether the item holds no focus node, only its label.
  final bool plain;

  /// Wraps the item's focusable content in a nested semantics boundary, for
  /// moved and removed item pins; null keeps the plain content.
  final Widget Function(Widget child)? boundary;

  @override
  State<Item> createState() => ItemState();
}

class ItemState extends State<Item> with AutomaticKeepAliveClientMixin {
  late final node = FocusNode(debugLabel: 'item ${widget.id}');
  late final inner = FocusNode(debugLabel: 'inner ${widget.id}');
  bool expanded = false;

  @override
  bool get wantKeepAlive => widget.keepAlive;

  @override
  void dispose() {
    node.dispose();
    inner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.field) {
      return SizedBox(width: 40, height: 40, child: TextField(focusNode: node));
    }
    final label = SizedBox(
      width: widget.width,
      height: widget.height,
      child: Text('${widget.id}'),
    );
    if (widget.plain) return label;
    Widget item = Focus(
      focusNode: node,
      child: widget.inner
          ? Row(
              children: [
                label,
                Focus(
                  focusNode: inner,
                  child: const SizedBox(width: 40, height: 40),
                ),
              ],
            )
          : label,
    );
    final boundary = widget.boundary;
    // A plain RenderObject between the moved subtree's reparenting key and
    // its semantics boundary, as a SizedBox(key: id) ... boundary wrapper
    // sits: `Semantics(container: true)` and a tappable surface beside a
    // spacer reproduce the bug only with one above them; a nested
    // ListView's own RenderObjects stand in for it.
    if (boundary != null) {
      item = SizedBox(height: widget.height, child: boundary(item));
    }
    if (widget.handle) {
      item = Row(
        children: [
          ReorderableDragStartListener(
            index: widget.index,
            child: SizedBox(
              key: ValueKey('handle ${widget.id}'),
              width: 20,
              height: 40,
              child: const ColoredBox(color: red),
            ),
          ),
          item,
        ],
      );
    }
    if (widget.fill) {
      item = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [item],
      );
    }
    final paintLog = widget.paintLog;
    if (paintLog != null) {
      item = CustomPaint(
        painter: PaintLogger(widget.id, paintLog),
        child: item,
      );
    }
    return item;
  }
}

/// Adds [id] to [log] each time it paints, so a test reads paint order.
class PaintLogger extends CustomPainter {
  new(this.id, this.log);

  final int id;
  final List<int> log;

  @override
  void paint(Canvas canvas, Size size) => log.add(id);

  @override
  bool shouldRepaint(PaintLogger oldDelegate) => false;
}

HarnessState harnessOf(WidgetTester tester) =>
    tester.state<HarnessState>(find.byType(Harness));

ItemState itemState(WidgetTester tester, int id) =>
    tester.state<ItemState>(find.byKey(ValueKey(id), skipOffstage: false));

/// Focuses item [id] and returns its node.
Future<FocusNode> focusItem(WidgetTester tester, int id) async {
  final node = itemState(tester, id).node..requestFocus();
  await tester.pump();
  return node;
}

/// Performs the move action labeled [label] on item [id], as a screen
/// reader does.
Future<void> moveAction(WidgetTester tester, int id, String label) async {
  final node = tester.getSemantics(find.byKey(ValueKey(id)));
  node.owner!.performAction(
    node.id,
    SemanticsAction.customAction,
    CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: label)),
  );
  await tester.pumpAndSettle();
}

/// Whether item [id] lies wholly inside the list's viewport.
bool itemInView(WidgetTester tester, int id) {
  final view = tester.getRect(find.byType(Scrollable));
  final item = tester.getRect(find.byKey(ValueKey(id)));
  return view.intersect(item) == item;
}

/// Pumps [harness], scrolls its list to [offset], focuses item [id], and in
/// one turn removes it and inserts it back at [slot] of the data.
Future<void> returnFocused(
  WidgetTester tester,
  Harness harness, {
  required double offset,
  required int id,
  required int slot,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  await tester.pumpWidget(app(harness, textDirection: textDirection));
  tester
      .state<ScrollableState>(find.byType(Scrollable))
      .position
      .jumpTo(offset);
  await tester.pump();
  await focusItem(tester, id);
  harnessOf(tester)
    ..remove(id)
    ..insert(slot, id);
}

/// Holds the list at [pixels]: each jump away springs back at once, and
/// [onSpringBack] counts it.
void pinScroll(
  WidgetTester tester,
  double pixels, {
  VoidCallback? onSpringBack,
}) {
  final position = tester
      .state<ScrollableState>(find.byType(Scrollable))
      .position;
  position.addListener(() {
    if (position.pixels == pixels) return;
    onSpringBack?.call();
    position.jumpTo(pixels);
  });
}

/// Presses [key] with Alt held and returns whether it was handled.
Future<bool> alt(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
  final handled = await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  await tester.pumpAndSettle();
  return handled;
}

/// The main-axis distance from item [from]'s top to item [to]'s top.
double offsetBetween(WidgetTester tester, int from, int to) =>
    tester.getTopLeft(find.byKey(ValueKey(to))).dy -
    tester.getTopLeft(find.byKey(ValueKey(from))).dy;

/// The main-axis distance from the list's top to item [id]'s top. An item
/// inside a running size transition sits centered in its clip, so read
/// only items that are not growing.
double topOf(WidgetTester tester, int id) =>
    tester.getTopLeft(find.byKey(ValueKey(id))).dy -
    tester.getTopLeft(find.byType(Scrollable)).dy;

/// The opacity of the nearest [FadeTransition] around item [id], or of a
/// subtype of it, as the built-in fade is.
double opacity(WidgetTester tester, int id) => tester
    .widget<FadeTransition>(
      find
          .ancestor(
            of: find.byKey(ValueKey(id)),
            matching: find.byWidgetPredicate(
              (widget) => widget is FadeTransition,
            ),
          )
          .first,
    )
    .opacity
    .value;

/// The opacity of the nearest [FadeTransition] around item [id], reached
/// even offstage: a zero-extent child at offset 0, as an item entering
/// slot 0 is, is offstage to the default finders.
double enteringOpacity(WidgetTester tester, int id) => tester
    .widget<FadeTransition>(
      find
          .ancestor(
            of: find.byKey(ValueKey(id), skipOffstage: false),
            matching: find.byWidgetPredicate(
              (widget) => widget is FadeTransition,
              skipOffstage: false,
            ),
          )
          .first,
    )
    .opacity
    .value;

/// The box item [id] grows or shrinks in: the parent of its built-in fade,
/// reached even offstage.
RenderBox sizeBox(WidgetTester tester, int id) =>
    tester
            .renderObject(
              find
                  .ancestor(
                    of: find.byKey(ValueKey(id), skipOffstage: false),
                    matching: find.byWidgetPredicate(
                      (widget) => widget is FadeTransition,
                      skipOffstage: false,
                    ),
                  )
                  .first,
            )
            .parent!
        as RenderBox;

/// [fakeTheme] with its `normal` level at [normal]; the reverse duration
/// keeps the package default's 64%, so 250 ms reverses in 160 ms.
StratumThemeData normalTheme(Duration normal) {
  final config = defaultThemeConfig.animation;
  return fakeTheme.copyWith(
    animation: StratumAnimation.fromConfig(
      StratumAnimationConfig(
        durations: {...config.durations, 'normal': normal},
        defaultLevel: config.defaultLevel,
        reverseRatio: config.reverseRatio,
        curves: config.curves,
      ),
    ),
  );
}

/// Half the forward duration of [theme]'s `normal` level: an insert's
/// midpoint.
Duration halfForward(StratumThemeData theme) =>
    (theme.animation.normal.duration ?? Duration.zero) ~/ 2;

/// The first and last slot the list's sliver laid out in the last frame,
/// and how many it laid out; a kept-alive item sits outside that list.
({int first, int last, int count}) laidOut(WidgetTester tester) {
  final sliver = tester.renderObject<RenderSliverMultiBoxAdaptor>(
    find.byWidgetPredicate(
      (widget) => widget is SliverMultiBoxAdaptorWidget,
      skipOffstage: false,
    ),
  );
  var first = -1;
  var last = -1;
  var count = 0;
  for (
    var child = sliver.firstChild;
    child != null;
    child = sliver.childAfter(child)
  ) {
    final index = sliver.indexOf(child);
    if (count == 0) first = index;
    last = index;
    count += 1;
  }
  return (first: first, last: last, count: count);
}

/// The States of item [id] the list holds, laid out or kept alive.
List<ItemState> statesOf(WidgetTester tester, int id) => tester
    .stateList<ItemState>(find.byKey(ValueKey(id), skipOffstage: false))
    .toList();

/// Whether item [id] is built and lies wholly inside the list's viewport.
bool builtInView(WidgetTester tester, int id) =>
    find.byKey(ValueKey(id)).evaluate().isNotEmpty && itemInView(tester, id);

/// Pumps [harness] in [app] and scrolls its list to [offset].
Future<ScrollPosition> pumpScrolled(
  WidgetTester tester,
  Harness harness, {
  double offset = 4000,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  await tester.pumpWidget(app(harness, textDirection: textDirection));
  final position =
      tester.state<ScrollableState>(find.byType(Scrollable)).position
        ..jumpTo(offset);
  await tester.pump();
  return position;
}

/// Presses [key] with Alt held and pumps no frame, so the move lands
/// before the next frame.
Future<void> altNow(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
}

/// The list's sliver: the widgets `SliverReorderableList` or a subtype of
/// it. `find.byType` matches the exact runtime type, so it would miss a
/// subtype.
Finder reorderSliver() =>
    find.byWidgetPredicate((widget) => widget is SliverReorderableList);

/// The size and fade transitions inside the list that are not at rest: at
/// rest every item sits inside a completed transition.
List<Widget> runningTransitions(WidgetTester tester) => [
  for (final widget in tester.widgetList(
    find.descendant(
      of: reorderSliver(),
      matching: find.byWidgetPredicate(
        (widget) => widget is SizeTransition || widget is FadeTransition,
        skipOffstage: false,
      ),
      skipOffstage: false,
    ),
  ))
    if (switch (widget) {
      SizeTransition(:final sizeFactor) => sizeFactor.value != 1,
      FadeTransition(:final opacity) => opacity.value != 1,
      _ => false,
    })
      widget,
];

/// Long-presses item [id] past the long-press delay and moves it [by] px
/// down: a drag of the item in progress.
Future<TestGesture> liftItem(
  WidgetTester tester,
  int id, {
  double by = 10,
}) async {
  final gesture = await tester.startGesture(tester.getCenter(find.text('$id')));
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
  await gesture.moveBy(Offset(0, by));
  await tester.pump();
  return gesture;
}

/// Steps a lifted item 0 down 10 px at a time, each step pumped over 16 ms
/// of real time, until item 1's top leaves 40: the SDK's own gap trigger is
/// a dead zone past a single big jump (it compares against each item's own
/// *current* target, not its original slot), so a slow drag finds the
/// crossing the way an EndUser's drag would. The step that crosses it also
/// delivers that gap controller's first real tick: reduced motion's seam
/// ends it there at once; plain motion leaves it partway, still sliding.
/// Fails, naming the cause, when 10 steps never cross.
Future<void> dragPastNeighbor(WidgetTester tester, TestGesture gesture) async {
  for (var i = 0; i < 10; i++) {
    await gesture.moveBy(const Offset(0, 10));
    await tester.pump(const Duration(milliseconds: 16));
    if (topOf(tester, 1) != 40) return;
  }
  fail(
    'dragPastNeighbor: item 1 stayed at 40 px over 10 steps of 10 px; the '
    "SDK's gap trigger never fired, so the drag crossed no neighbor",
  );
}

/// Drags item [id] by its handle past the touch slop, on [pointer] when
/// given.
Future<TestGesture> grabHandle(
  WidgetTester tester,
  int id, {
  int? pointer,
}) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.byKey(ValueKey('handle $id'))),
    pointer: pointer,
  );
  await tester.pump();
  await gesture.moveBy(const Offset(0, 20));
  await tester.pump();
  await gesture.moveBy(const Offset(0, 10));
  await tester.pump();
  return gesture;
}

/// Wraps [child] in a nested horizontal [ListView], one child wide, so the
/// moved or removed subtree holds its own semantics boundary (the base
/// case: a `RenderViewportBase` sets `isSemanticBoundary`).
Widget nestedListBoundary(Widget child) => SizedBox(
  width: 40,
  height: 40,
  child: ListView(scrollDirection: Axis.horizontal, children: [child]),
);

/// Pumps [harness] scrolled to [offset], focuses item [id], and returns
/// its State and the list's position.
Future<(ItemState, ScrollPosition)> pumpFocusedItem(
  WidgetTester tester,
  Harness harness, {
  int id = 103,
  double offset = 4000,
}) async {
  final position = await pumpScrolled(tester, harness, offset: offset);
  final state = itemState(tester, id);
  await focusItem(tester, id);
  return (state, position);
}

/// The label of the node that holds primary focus.
String? focusedLabel() => FocusManager.instance.primaryFocus?.debugLabel;

/// Each primary focus from now on, by label, every change once.
List<String?> focusLog() {
  final log = <String?>[];
  void record() {
    final label = focusedLabel();
    if (log.isEmpty || log.last != label) log.add(label);
  }

  FocusManager.instance.addListener(record);
  addTearDown(() => FocusManager.instance.removeListener(record));
  return log;
}

/// Runs a test once without and once with the app index.
final appIndexVariant = ValueVariant<bool>({false, true});

/// The list's own position: the first [Scrollable], even when an item
/// nests a ListView of its own.
ScrollPosition positionOf(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable).first).position;

/// Item [id] kept [state], its expanded flag, and, when [node] is
/// given, primary focus on it.
void expectKept(
  WidgetTester tester,
  int id,
  ItemState state, {
  FocusNode? node,
}) {
  expect(tester.takeException(), isNull);
  expect(statesOf(tester, id), [same(state)]);
  expect(state.expanded, isTrue);
  if (node != null) {
    expect(FocusManager.instance.primaryFocus, same(node));
  }
}

/// Performs the move action labeled [label] on item [id] with no
/// frame, reaching an item the cache band holds past the viewport.
void moveActionNow(WidgetTester tester, int id, String label) {
  final node = tester.getSemantics(
    find
        .ancestor(
          of: find.byKey(ValueKey(id), skipOffstage: false),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics &&
                widget.properties.customSemanticsActions != null,
            skipOffstage: false,
          ),
        )
        .first,
  );
  node.owner!.performAction(
    node.id,
    SemanticsAction.customAction,
    CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: label)),
  );
}
