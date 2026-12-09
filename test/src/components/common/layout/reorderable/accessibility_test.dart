import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show RenderProxyBox, RenderSliverMultiBoxAdaptor;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../fakes/assertion_matchers.dart';
import '../../fakes/fake_stratum_theme.dart';
import 'reorderable_test_helpers.dart';

/// The text of each announcement the app sends from now on.
List<String> _announcements(WidgetTester tester) {
  final log = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger
    ..setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, (
      message,
    ) async {
      final event = message as Map<Object?, Object?>;
      if (event['type'] == 'announce') {
        final data = event['data']! as Map<Object?, Object?>;
        log.add(data['message']! as String);
      }
      return null;
    });
  addTearDown(
    () => messenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      null,
    ),
  );
  return log;
}

/// Wraps [child] in its own semantics boundary with no nested scrollable.
Widget _semanticsContainerBoundary(Widget child) =>
    Semantics(container: true, child: child);

/// Wraps [child] in a tappable [StratumInkWell] that holds the whole item,
/// so the surface is item 100's root and joins the item's node, not its
/// own.
Widget _inkWellBoundary(Widget child) =>
    StratumInkWell(onTap: () {}, child: child);

/// Wraps [child] in a tappable [StratumInkWell] beside a spacer, so the
/// surface does not hold the whole item and keeps its own container node
/// itself.
Widget _innerInkWellBoundary(Widget child) => RowLayout(
  children: [
    const SizedBox(width: 4, height: 4),
    StratumInkWell(onTap: () {}, child: child),
  ],
);

/// The move labels the item-root pins count, in either axis.
const _moveLabels = {
  'Move to the start',
  'Move up',
  'Move down',
  'Move left',
  'Move right',
  'Move to the end',
};

/// What the item-root pins' row and delete taps ran, in order.
final _rootLog = <String>[];

/// Records a tap on the item-root pins' delete button.
void _tapDelete() => _rootLog.add('delete');

/// Whether the base component at item 2 is disabled.
final _tileDisabled = ValueNotifier<bool>(true);

/// Whether a flip pin's sibling shows; reset in the item-root group's
/// `tearDown`.
final _extra = ValueNotifier<bool>(false);

/// Records a tap on the item-root flip pins' sibling.
void _tapExtra() => _rootLog.add('extra');

/// A `const` tap surface, the same instance across rebuilds, for a flip
/// pin's sibling test.
Widget _constSurface() =>
    const StratumInkWell(onTap: _tapRow, child: Text('Item 2'));

/// A sibling beside [surface] that shows [extra] while [_extra] is true,
/// so a flip pin can join and split the item's root on the same item
/// (the one-frame window).
class _Sibling extends StatelessWidget {
  const new({required this.surface, this.extra = const Text('Extra')});

  /// Builds the item's root surface; a closure, not a widget, so a
  /// non-`const` caller builds a fresh one on each rebuild.
  final Widget Function() surface;

  /// The sibling [surface] joins or splits from on each [_extra] flip.
  final Widget extra;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: _extra,
    builder: (context, show, _) => ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      children: [surface(), if (show) extra],
    ),
  );
}

/// [child], 300 by 600, in an app with an overlay, under the Stratum theme.
Widget _rootApp(Widget child) => MaterialApp(
  home: Material(
    child: themedHost(SizedBox(width: 300, height: 600, child: child)),
  ),
);

/// The move labels on [data], in [_moveLabels]'s words.
List<String> _rootMoves(SemanticsData data) => [
  for (final id in data.customSemanticsActionIds ?? const <int>[])
    if (_moveLabels.contains(CustomSemanticsAction.getAction(id)!.label))
      CustomSemanticsAction.getAction(id)!.label!,
];

/// The labels of every custom action on [data], as a set so a pin does not
/// depend on their order.
Set<String?> _customLabels(SemanticsData data) => {
  for (final id in data.customSemanticsActionIds ?? const <int>[])
    CustomSemanticsAction.getAction(id)?.label,
};

/// [node] as one line, the spike's vocabulary.
String _shape(SemanticsNode node) {
  final data = node.getSemanticsData();
  return 'label=${data.label.replaceAll('\n', '|')} '
      'tap=${data.hasAction(SemanticsAction.tap)} '
      'button=${data.flagsCollection.isButton} '
      'enabled=${data.flagsCollection.isEnabled.name} '
      'moves=${_rootMoves(data).length}';
}

/// [text]'s own semantics node, the item-root pins' vocabulary.
SemanticsNode _rootNode(WidgetTester tester, String text) =>
    tester.getSemantics(find.text(text));

/// [text]'s own semantics node, walked from the live tree's root:
/// [WidgetTester.getSemantics] climbs `RenderObject.debugSemantics`
/// instead, which still names a node a config-only merge conflict
/// (`ui/semantics.dart:1633@3.47.7`) split off a frame or more after the
/// conflict clears and the live tree has merged it back (the re-flag pin).
SemanticsNode _liveRootNode(WidgetTester tester, String text) {
  SemanticsNode? found;
  bool visit(SemanticsNode node) {
    if (node.label == text) found = node;
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found ?? (throw StateError('No semantics node labeled "$text".'));
}

/// Runs the custom action [label] names on [node]: a move, or the root's
/// secondary tap.
void _rootMove(SemanticsNode node, String label) => node.owner!.performAction(
  node.id,
  SemanticsAction.customAction,
  CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: label)),
);

/// The item-root pins' list ids, in their current order.
List<int> _rootIds(WidgetTester tester) => _RootListState.ids;

/// The row for item [id]: its label and a delete button beside it.
Widget _row(int id) => RowLayout(
  children: [
    Text('Item $id'),
    StratumInkWell(onTap: _tapDelete, child: Text('Delete $id')),
  ],
);

/// Records a tap on the item-root pins' root row.
void _tapRow() => _rootLog.add('row');

/// What a joined root row's node reads: label, tap, button, enabled, and
/// the item's 4 move actions.
const String _joined =
    'label=Item 2 tap=true button=true enabled=isTrue moves=4';

/// What a root row's own, still-split node reads, with none of the item's
/// moves: the target every kept-split case holds.
const String _own = 'label=Item 2 tap=true button=true enabled=isTrue moves=0';

/// Whether the run-time disable pin's root is disabled; reset in the
/// item-root group's `tearDown`.
final ValueNotifier<bool> _rowDisabled = ValueNotifier(false);

/// The label the run-time relabel pin sets; reset in the item-root
/// group's `tearDown`.
final ValueNotifier<String> _rowLabel = ValueNotifier('Item 2');

/// Whether the run-time secondary-tap pin's root has `onSecondaryTap`;
/// reset in the item-root group's `tearDown`.
final ValueNotifier<bool> _rowSecondary = ValueNotifier(false);

/// Whether the blocking pins' app wrapper blocks the root; reset in the
/// item-root group's `tearDown`.
final ValueNotifier<bool> _rowBlocked = ValueNotifier(true);

/// The run-time `excludeFromSemantics` of the exclusion pin's root; reset
/// in the item-root group's `tearDown`.
final ValueNotifier<bool> _rowExcluded = ValueNotifier(false);

/// The run-time `secondaryTapSemanticsLabel` of the relabel pin's root;
/// reset in the item-root group's `tearDown`.
final ValueNotifier<String> _rowMenuLabel = ValueNotifier('Row options');

/// Every label in the live semantics tree, walked from the root as
/// [_liveRootNode] does.
List<String> _liveLabels(WidgetTester tester) {
  final labels = <String>[];
  bool visit(SemanticsNode node) {
    labels.add(node.label);
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return labels;
}

/// The label a root surface's secondary-tap action reads under
/// [_rootApp]'s Material localizations (`showMenuTooltip`).
const String _secondaryLabel = 'Show menu';

/// Records a secondary tap on the item-root pins' root row.
void _secondaryTapRow() => _rootLog.add('secondary');

/// Expects the root labelled [label] to read as it did before the item
/// node carried its actions: its own node holds the secondary-tap action,
/// with none of the item's moves, the one node that carries it (the
/// one-frame window).
void _expectSecondarySplit(
  WidgetTester tester, {
  String label = 'Item 2',
  String? reason,
}) {
  final carrying = _liveNodesWithAction(tester, _secondaryLabel);
  expect(carrying.map((node) => node.label), [label], reason: reason);
  expect(_rootMoves(carrying.single.getSemanticsData()), isEmpty);
}

/// Every node of the live semantics tree whose custom actions include
/// [label], walked from the root as [_liveRootNode] does.
List<SemanticsNode> _liveNodesWithAction(WidgetTester tester, String label) {
  final found = <SemanticsNode>[];
  bool visit(SemanticsNode node) {
    final ids =
        node.getSemanticsData().customSemanticsActionIds ?? const <int>[];
    if (ids.any((id) => CustomSemanticsAction.getAction(id)?.label == label)) {
      found.add(node);
    }
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

/// Expects item 2 to read [shape] at one stop that also holds the root's
/// secondary-tap action, one of the [carriers] nodes in the live tree
/// that carry it, one per item with a secondary tap
/// (the identity-sliver obligation).
void _expectSecondaryJoined(
  WidgetTester tester, {
  String shape = _joined,
  int carriers = 1,
  String? reason,
}) {
  final node = _liveRootNode(tester, 'Item 2');
  expect(_shape(node), shape, reason: reason);
  final carrying = _liveNodesWithAction(tester, _secondaryLabel);
  expect(carrying, contains(node), reason: reason);
  expect(carrying, hasLength(carriers), reason: reason);
}

/// Pumps a five-item [_RootList] of [item], expects item 2's node to read
/// [expected] in the mount frame, or [frames] frames after it, and, when
/// that node holds 4 moves,
/// "Move up" on it, settled, gives `_rootIds` `[0, 2, 1, 3, 4]`; when the
/// node, read again, holds a tap action, a tap on it, after clearing
/// `_rootLog`, leaves it `['row']`.
Future<void> _expectJoined(
  WidgetTester tester,
  Widget Function(int id) item, {
  String expected = _joined,
  int frames = 0,
}) async {
  await tester.pumpWidget(_rootApp(_RootList(item: item)));
  for (var i = 0; i < frames; i += 1) {
    await tester.pump();
  }
  expect(_shape(_rootNode(tester, 'Item 2')), expected);
  if (_rootMoves(_rootNode(tester, 'Item 2').getSemanticsData()).length == 4) {
    _rootMove(_rootNode(tester, 'Item 2'), 'Move up');
    await tester.pumpAndSettle();
    expect(_rootIds(tester), [0, 2, 1, 3, 4]);
  }
  final node = _rootNode(tester, 'Item 2');
  if (node.getSemanticsData().hasAction(SemanticsAction.tap)) {
    _rootLog.clear();
    node.owner!.performAction(node.id, SemanticsAction.tap);
    await tester.pump();
    expect(_rootLog, ['row']);
  }
}

/// Pumps a five-item [_RootList] of [item], then checks item 2's shape
/// [frames] after the frame of each change, past the one-frame window:
/// joined at mount, its own node once a sibling joins
/// (with the sibling's own node holding the item's moves), joined again
/// once the sibling leaves, then that "Move up" settles and its tap still
/// runs the row (the item-root flip pins).
Future<void> expectFlips(
  WidgetTester tester,
  Widget Function(int id) item, {
  int frames = 1,
}) async {
  Future<void> settle() async {
    for (var i = 0; i < frames; i += 1) {
      await tester.pump();
    }
  }

  await tester.pumpWidget(_rootApp(_RootList(item: item)));
  await settle();
  expect(_shape(_rootNode(tester, 'Item 2')), _joined, reason: 'mount');
  _extra.value = true;
  await tester.pump();
  await settle();
  expect(_shape(_rootNode(tester, 'Item 2')), _own, reason: 'sibling added');
  expect(
    _rootMoves(_rootNode(tester, 'Extra').getSemanticsData()),
    hasLength(4),
  );
  _extra.value = false;
  await tester.pump();
  await settle();
  expect(
    _shape(_rootNode(tester, 'Item 2')),
    _joined,
    reason: 'sibling removed',
  );
  _rootMove(_rootNode(tester, 'Item 2'), 'Move up');
  await tester.pumpAndSettle();
  expect(_rootIds(tester), [0, 2, 1, 3, 4]);
  final moved = _rootNode(tester, 'Item 2');
  _rootLog.clear();
  moved.owner!.performAction(moved.id, SemanticsAction.tap);
  expect(_rootLog, ['row']);
}

/// A reorderable list of five items the item-root pins reorder, each item
/// built by [item].
class _RootList extends StatefulWidget {
  const new({
    required this.item,
    this.scrollDirection = Axis.vertical,
    this.itemsController,
    this.itemTransitionBuilder,
  });

  final Widget Function(int id) item;

  /// The list's scroll axis; horizontal names its moves left and right.
  final Axis scrollDirection;

  /// Drives the removal pins' `remove` and the move pin's `move`; null for
  /// every other pin.
  final ReorderableItemsController? itemsController;

  /// The list's caller transition, which sits between the item's node and
  /// its marker; null keeps the built-in one.
  final Widget Function(
    BuildContext context,
    Animation<double> animation,
    Widget child,
  )?
  itemTransitionBuilder;

  @override
  State<_RootList> createState() => _RootListState();
}

class _RootListState extends State<_RootList> {
  /// The list's ids, in their current order; the item-root group's
  /// `tearDown` resets this to `[0, 1, 2, 3, 4]` after every test.
  static List<int> ids = [0, 1, 2, 3, 4];

  /// Removes `ids[index]` and tells [_RootList.itemsController] in the
  /// same turn (the removal pin, the leaving item's inactive marker).
  void remove(int index) {
    setState(() => ids.removeAt(index));
    widget.itemsController!.removeItem(index);
  }

  /// Moves `ids[from]` to [to] and tells [_RootList.itemsController] in
  /// the same turn (the app-driven move pin).
  void move(int from, int to) {
    setState(() => ids.insert(to, ids.removeAt(from)));
    widget.itemsController!.moveItem(from, to);
  }

  @override
  Widget build(BuildContext context) => ReorderableListViewLayout.builder(
    scrollDirection: widget.scrollDirection,
    itemCount: ids.length,
    itemsController: widget.itemsController,
    itemTransitionBuilder: widget.itemTransitionBuilder,
    onReorderItem: (from, to) =>
        setState(() => ids.insert(to, ids.removeAt(from))),
    itemBuilder: (context, index) =>
        KeyedSubtree(key: ValueKey(ids[index]), child: widget.item(ids[index])),
  );
}

/// [child], keeping the list item it sits in alive off screen, wherever
/// a [GlobalKey] moves it.
class _KeptAlive extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_KeptAlive> createState() => _KeptAliveState();
}

class _KeptAliveState extends State<_KeptAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// A render object that counts how often anything describes its
/// semantics config, so a pin can tell whether a walk passed it.
class _DescribeCounter extends SingleChildRenderObjectWidget {
  const new({super.child});

  /// The describe calls every [_DescribeCounter] took since the last
  /// reset; reset in the item-root group's `tearDown`.
  static int describes = 0;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderDescribeCounter();
}

/// The render object [_DescribeCounter] builds.
class _RenderDescribeCounter extends RenderProxyBox {
  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    _DescribeCounter.describes += 1;
  }
}

/// A test-only component on the stateless widget base, so a toggle on it pins
/// the re-flag of the pass node.
class _Tile extends StratumStatelessWidget {
  const new({required this.child, super.disabled});

  /// What the base wraps in its disabled look.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Records a tap on the nested-list pin's inner row.
void _tapInner() => _rootLog.add('inner');

/// Which widget the type-swap pin builds for item 2's root: 0 and 2 a
/// `StratumInkWell`, 1 a bare `Text`, so the swap forces an attach and
/// detach cycle rather than `updateRenderObject`; reset in the item-root
/// group's `tearDown`.
final ValueNotifier<int> _rootShape = ValueNotifier<int>(0);

void main() {
  group('ReorderableListViewLayout keys', () {
    for (final (axis, back, forth) in const [
      (Axis.vertical, LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown),
      (
        Axis.horizontal,
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
      ),
    ]) {
      testWidgets(
        'pointer and drag: $axis: Alt and the axis arrows, Home, and End move '
        'the focused item',
        (tester) async {
          await tester.pumpWidget(app(Harness(count: 4, axis: axis)));
          await focusItem(tester, 1);

          expect(await alt(tester, forth), isTrue);
          expect(harnessOf(tester).ids, [0, 2, 1, 3]);
          expect(await alt(tester, back), isTrue);
          expect(harnessOf(tester).ids, [0, 1, 2, 3]);
          expect(await alt(tester, LogicalKeyboardKey.end), isTrue);
          expect(harnessOf(tester).ids, [0, 2, 3, 1]);
          expect(await alt(tester, LogicalKeyboardKey.home), isTrue);
          expect(harnessOf(tester).ids, [1, 0, 2, 3]);
          expect(harnessOf(tester).moves, [(1, 2), (2, 1), (1, 3), (3, 0)]);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }

    testWidgets('Alt+Left moves an item forward under right-to-left text', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const Harness(count: 3, axis: Axis.horizontal),
          textDirection: TextDirection.rtl,
        ),
      );
      await focusItem(tester, 0);

      expect(await alt(tester, LogicalKeyboardKey.arrowLeft), isTrue);
      expect(harnessOf(tester).ids, [1, 0, 2]);
      expect(await alt(tester, LogicalKeyboardKey.arrowRight), isTrue);
      expect(harnessOf(tester).ids, [0, 1, 2]);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets(
      'an arrow across the axis, and a list of one item, are not handled',
      (tester) async {
        await tester.pumpWidget(app(const Harness(count: 3)));
        await focusItem(tester, 0);

        expect(await alt(tester, LogicalKeyboardKey.arrowLeft), isFalse);
        expect(harnessOf(tester).moves, isEmpty);

        await tester.pumpWidget(app(const Harness(key: Key('one'), count: 1)));
        await focusItem(tester, 0);
        expect(await alt(tester, LogicalKeyboardKey.arrowDown), isFalse);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'Alt+Left on the first item and Alt+Right on the last item of a '
      'horizontal list are handled and move nothing',
      (tester) async {
        await tester.pumpWidget(
          app(const Harness(count: 3, axis: Axis.horizontal)),
        );
        await focusItem(tester, 0);
        expect(await alt(tester, LogicalKeyboardKey.arrowLeft), isTrue);
        await focusItem(tester, 2);
        expect(await alt(tester, LogicalKeyboardKey.arrowRight), isTrue);

        expect(harnessOf(tester).moves, isEmpty);
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets('Alt+Up on the first item and Alt+Down on the last item of a '
        'vertical list are handled and move nothing', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 3)));
      await focusItem(tester, 0);
      expect(await alt(tester, LogicalKeyboardKey.arrowUp), isTrue);
      await focusItem(tester, 2);
      expect(await alt(tester, LogicalKeyboardKey.arrowDown), isTrue);

      expect(harnessOf(tester).moves, isEmpty);
    }, variant: TargetPlatformVariant.all());

    testWidgets('Alt+Home on the first item and Alt+End on the last item are '
        'handled and move nothing', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 3)));
      await focusItem(tester, 0);
      expect(await alt(tester, LogicalKeyboardKey.home), isTrue);
      await focusItem(tester, 2);
      expect(await alt(tester, LogicalKeyboardKey.end), isTrue);

      expect(harnessOf(tester).moves, isEmpty);
    }, variant: TargetPlatformVariant.all());

    testWidgets('Alt+Left in a horizontal list is handled, so a browser '
        'does not go back', (tester) async {
      await tester.pumpWidget(
        app(const Harness(count: 3, axis: Axis.horizontal)),
      );
      await focusItem(tester, 1);

      // Flutter on the web calls preventDefault for a handled key.
      expect(await alt(tester, LogicalKeyboardKey.arrowLeft), isTrue);
      expect(harnessOf(tester).ids, [1, 0, 2]);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('reorder keys do nothing inside a TextField item', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 3, fieldAt: 1)));
      final field = await focusItem(tester, 1);

      await alt(tester, LogicalKeyboardKey.arrowUp);
      await alt(tester, LogicalKeyboardKey.arrowDown);

      expect(harnessOf(tester).moves, isEmpty);
      expect(field.hasPrimaryFocus, isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets(
      'after Alt+Up the moved item keeps its State and focus stays on the '
      'same node',
      (tester) async {
        await tester.pumpWidget(app(const Harness(count: 4)));
        final state = itemState(tester, 2)..expanded = true;
        final node = await focusItem(tester, 2);

        await alt(tester, LogicalKeyboardKey.arrowUp);

        expect(harnessOf(tester).ids, [0, 2, 1, 3]);
        expect(identical(itemState(tester, 2), state), isTrue);
        expect(state.expanded, isTrue);
        expect(node.hasPrimaryFocus, isTrue);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'pointer and drag: a "Move up" semantics action keeps the moved '
      "item's State",
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(app(const Harness(count: 4)));
        final state = itemState(tester, 2)..expanded = true;

        final node = tester.getSemantics(find.byKey(const ValueKey(2)));
        node.owner!.performAction(
          node.id,
          SemanticsAction.customAction,
          CustomSemanticsAction.getIdentifier(
            const CustomSemanticsAction(label: 'Move up'),
          ),
        );
        await tester.pumpAndSettle();

        expect(harnessOf(tester).ids, [0, 2, 1, 3]);
        expect(identical(itemState(tester, 2), state), isTrue);
        expect(state.expanded, isTrue);
        handle.dispose();
      },
    );

    testWidgets(
      'a "Move to the end" semantics action in a lazy list of 200 keeps '
      "the moved item's State and shows it",
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(app(const Harness(count: 200)));
        final state = itemState(tester, 0)..expanded = true;

        await moveAction(tester, 0, 'Move to the end');

        expect(harnessOf(tester).ids.last, 0);
        expect(identical(itemState(tester, 0), state), isTrue);
        expect(state.expanded, isTrue);
        expect(itemInView(tester, 0), isTrue);
        handle.dispose();
      },
    );

    testWidgets(
      'a "Move to the start" semantics action in a lazy list of 200 keeps '
      "the moved item's State and shows it",
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(app(const Harness(count: 200)));
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
        final state = itemState(tester, 199)..expanded = true;

        await moveAction(tester, 199, 'Move to the start');

        expect(harnessOf(tester).ids.first, 199);
        expect(identical(itemState(tester, 199), state), isTrue);
        expect(state.expanded, isTrue);
        expect(itemInView(tester, 199), isTrue);
        handle.dispose();
      },
    );

    testWidgets('a "Move down" semantics action reveals the moved item', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const Harness(count: 20)));
      // Item 6 fills 240 to 280 of the 300 px viewport; slot 7 runs past it.
      expect(itemInView(tester, 6), isTrue);

      await moveAction(tester, 6, 'Move down');

      expect(harnessOf(tester).ids.indexOf(6), 7);
      expect(itemInView(tester, 6), isTrue);
      handle.dispose();
    });

    testWidgets(
      'Alt+Right reveals the moved item by the edge of each viewport: the '
      'end of the list and the start of the page',
      (tester) async {
        final page = ScrollController();
        addTearDown(page.dispose);
        // Ten 40 px items in a 200 px horizontal list at 300 to 340 of a
        // vertical page, between two 300 px fillers.
        await tester.pumpWidget(
          app(
            SingleChildScrollView(
              controller: page,
              child: const Column(
                children: [
                  SizedBox(height: 300),
                  SizedBox(
                    width: 200,
                    height: 40,
                    child: Harness(count: 10, axis: Axis.horizontal),
                  ),
                  SizedBox(height: 300),
                ],
              ),
            ),
          ),
        );
        // Item 4 fills the list's last 40 px; the page shows 320 to 620,
        // so the list extends past the page's top.
        page.jumpTo(320);
        await tester.pump();
        await focusItem(tester, 4);

        await alt(tester, LogicalKeyboardKey.arrowRight);

        expect(harnessOf(tester).ids.indexOf(4), 5);
        final list = tester.getRect(
          find.descendant(
            of: find.byType(ReorderableListViewLayout),
            matching: find.byType(Scrollable),
          ),
        );
        final item = tester.getRect(find.byKey(const ValueKey(4)));
        expect(list.intersect(item), item);
        expect(page.offset, 300);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'Alt+End moves an item to the end of a lazy list of 200 and keeps its '
      'focus in view',
      (tester) async {
        await tester.pumpWidget(app(const Harness(count: 200)));
        final state = itemState(tester, 0);
        final node = await focusItem(tester, 0);

        await alt(tester, LogicalKeyboardKey.end);

        expect(harnessOf(tester).ids.last, 0);
        expect(identical(itemState(tester, 0), state), isTrue);
        expect(node.hasPrimaryFocus, isTrue);
        expect(find.text('0'), findsOneWidget);
        await alt(tester, LogicalKeyboardKey.home);
        expect(harnessOf(tester).ids.first, 0);
        expect(node.hasPrimaryFocus, isTrue);
        expect(find.text('0'), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets('(pin) every item carries the four move actions', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const Harness(count: 3)));

      expect(
        tester.getSemantics(find.byKey(const ValueKey(1))),
        isSemantics(
          customActions: const [
            CustomSemanticsAction(label: 'Move to the start'),
            CustomSemanticsAction(label: 'Move up'),
            CustomSemanticsAction(label: 'Move down'),
            CustomSemanticsAction(label: 'Move to the end'),
          ],
        ),
      );
      handle.dispose();
    });

    testWidgets('the list is a Tab stop whose arrows scroll it', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 50)));
      await focusItem(tester, 0);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'ScrollFocus');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();

      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      expect(position.pixels, 50);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });

  group('ReorderableListViewLayout reparents an item holding its own semantics '
      'boundary into a hidden branch', () {
    /// Pumps a 200-item [Harness] whose item [boundaryAt] wraps in
    /// [boundary], scrolled to 4000 px, with item 100 focused unless [focus]
    /// is false.
    Future<void> pumpBoundary(
      WidgetTester tester, {
      required Widget Function(Widget child) boundary,
      int boundaryAt = 100,
      bool focus = true,
      Widget Function(BuildContext, Animation<double>, Widget)?
      itemTransitionBuilder,
      Map<int, double>? heights,
    }) async {
      await tester.pumpWidget(
        app(
          Harness(
            count: 200,
            itemsController: ReorderableItemsController(),
            boundaryAt: boundaryAt,
            boundary: boundary,
            itemTransitionBuilder: itemTransitionBuilder,
            heights: heights,
          ),
        ),
      );
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(4000);
      await tester.pump();
      if (focus) await focusItem(tester, 100);
    }

    final ownBoundaries = ValueVariant<String>({
      'nested horizontal ListView',
      'nested Semantics(container: true)',
    });
    testWidgets('a far move of an item holding its own semantics boundary '
        'lands in semantics with no assert', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpBoundary(
        tester,
        boundary: ownBoundaries.currentValue == 'nested horizontal ListView'
            ? nestedListBoundary
            : _semanticsContainerBoundary,
      );

      harnessOf(tester).move(100, 150);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      handle.dispose();
    }, variant: ownBoundaries);

    testWidgets('a near move of an item whose first Tab stop sits in '
        'a nested horizontal ListView lands in semantics with no assert', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpBoundary(tester, boundary: nestedListBoundary);

      harnessOf(tester).move(100, 103);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('a far move of an item under '
        'a root StratumInkWell lands in semantics with no assert, split by '
        "the item's own Focus", (tester) async {
      final handle = tester.ensureSemantics();
      await pumpBoundary(tester, boundary: _inkWellBoundary);

      harnessOf(tester).move(100, 150);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // The root StratumInkWell joins at its new slot, but
      // `Item`'s own per-item Focus and the surface's Focus both set the
      // focused tristate, which Flutter refuses to merge
      // (hasConflictingFlags, ui/semantics.dart:1630-1633@3.47.7): the row
      // still reads split, label and tap below the conflict, button and
      // the moves above it on the node's parent.
      final node = tester.getSemantics(find.text('100'));
      final data = node.getSemanticsData();
      expect(data.label, '100');
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      expect(_rootMoves(node.parent!.getSemanticsData()), hasLength(4));
      handle.dispose();
    });

    final inkWellBoundaries = ValueVariant<String>({
      'a root StratumInkWell',
      'a StratumInkWell inside the row',
    });
    testWidgets('removeItem of an item whose StratumInkWell sits at the root '
        'or inside the row exits with no assert', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpBoundary(
        tester,
        boundary: inkWellBoundaries.currentValue == 'a root StratumInkWell'
            ? _inkWellBoundary
            : _innerInkWellBoundary,
        focus: false,
      );

      harnessOf(tester).remove(100);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      handle.dispose();
    }, variant: inkWellBoundaries);

    testWidgets('a far move of an item whose '
        'StratumInkWell sits inside the row lands in semantics with no '
        "assert, on the surface's own node", (tester) async {
      final handle = tester.ensureSemantics();
      await pumpBoundary(tester, boundary: _innerInkWellBoundary);

      harnessOf(tester).move(100, 150);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final node = tester.getSemantics(find.text('100'));
      final data = node.getSemanticsData();
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      expect(_rootMoves(data), isEmpty);
      // `Item`'s own per-item Focus and the surface's Focus both set the
      // focused tristate, which Flutter refuses to merge
      // (hasConflictingFlags, ui/semantics.dart:1630-1633@3.47.7), so the
      // moves land two ancestors up, not on the surface's own parent.
      expect(_rootMoves(node.parent!.parent!.getSemanticsData()), hasLength(4));
      handle.dispose();
    });

    testWidgets('removeItem then insertItem of the same id, around an '
        'item whose first Tab stop sits in a nested horizontal ListView, '
        'exits with no assert', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpBoundary(tester, boundary: nestedListBoundary, focus: false);

      harnessOf(tester).remove(100);
      await tester.pump();
      harnessOf(tester).insert(100, 100);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('two moveItem calls on one key in one turn, around an '
        'item whose first Tab stop sits in a nested horizontal ListView, land '
        'it in semantics with no assert', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpBoundary(tester, boundary: nestedListBoundary);

      harnessOf(tester)
        ..move(100, 150)
        ..move(150, 160);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids[160], 100);
      handle.dispose();
    });

    // The identity sliver lands a parked item with no
    // global-key retake.
    testWidgets('a far move whose jump misses the new slot, '
        'past taller items, of an item whose first Tab stop sits in a nested '
        'horizontal ListView lands with no assert', (tester) async {
      final handle = tester.ensureSemantics();
      // Items past 100 are three times as tall as the ones the list laid
      // out, so the frame-start jump estimate falls short of slot 150 and
      // the move's frame parks the item.
      await pumpBoundary(
        tester,
        boundary: nestedListBoundary,
        heights: {for (var id = 101; id < 200; id++) id: 120},
      );

      harnessOf(tester).move(100, 150);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    // The identity sliver lands a parked item with no
    // global-key retake.
    testWidgets('a far move while the app holds the scroll, '
        'of an item whose first Tab stop sits in a nested horizontal ListView, '
        'lands with no assert', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpBoundary(tester, boundary: nestedListBoundary);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      position.addListener(() {
        if (position.pixels != 4000) position.jumpTo(4000);
      });

      harnessOf(tester).move(100, 150);
      await tester.pump();

      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('moveItem then removeItem of one key in '
        'one turn, around an item whose first Tab stop sits in a nested '
        'horizontal ListView, leaves with no assert', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpBoundary(tester, boundary: nestedListBoundary);

      harnessOf(tester)
        ..move(100, 103)
        ..remove(103);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids.contains(100), isFalse);
      handle.dispose();
    });

    testWidgets('removeItem of an item whose first Tab '
        'stop sits in a nested horizontal ListView, then a far moveItem of '
        'the neighbor it leaves beside, in one turn, settles with no assert', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpBoundary(tester, boundary: nestedListBoundary, focus: false);

      // Item 100 leaves before item 101, which hosts its exit; the move
      // of 101 ends the exits beside it (`_endExitsBeside`).
      harnessOf(tester)
        ..remove(100)
        ..move(100, 150);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids[150], 101);
      handle.dispose();
    });

    final reducedOps = ValueVariant<String>({'far move', 'removeItem'});
    testWidgets("reduced motion: under the platform's "
        'disableAnimations flag, an item whose first Tab stop sits in a '
        'nested horizontal ListView lands in semantics with no assert', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final handle = tester.ensureSemantics();
      final move = reducedOps.currentValue == 'far move';
      await pumpBoundary(tester, boundary: nestedListBoundary, focus: move);

      if (move) {
        harnessOf(tester).move(100, 150);
      } else {
        harnessOf(tester).remove(100);
      }
      await tester.pump();
      // The item's size and its place in the list's own extent, so the
      // reveal scroll that follows a move does not move the probe.
      final probed = find.byKey(ValueKey(move ? 100 : 101));
      final scroll = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      Rect inContent() =>
          tester.getRect(probed).shift(Offset(0, scroll.pixels));
      final afterOnePump = inContent();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(inContent(), afterOnePump);
      handle.dispose();
    }, variant: reducedOps);

    final midOps = ValueVariant<String>({'far move', 'removeItem'});
    testWidgets(
      'semantics that turns on after the '
      'landing frame, mid-animation, finds an item whose first Tab stop '
      'sits in a nested horizontal ListView with no assert',
      semanticsEnabled: false,
      (tester) async {
        final move = midOps.currentValue == 'far move';
        await pumpBoundary(tester, boundary: nestedListBoundary, focus: move);

        if (move) {
          harnessOf(tester).move(100, 150);
        } else {
          harnessOf(tester).remove(100);
        }
        await tester.pump();
        expect(tester.binding.renderViews.first.owner!.semanticsOwner, isNull);
        final handle = tester.ensureSemantics();
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        handle.dispose();
      },
      variant: midOps,
    );

    // The chain never re-parents the item, so a caller fade
    // through 0 asserts nothing.
    testWidgets('a caller '
        'itemTransitionBuilder that fades through 0, around an item holding '
        'its own semantics boundary, lands with no assert', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpBoundary(
        tester,
        boundary: nestedListBoundary,
        itemTransitionBuilder: (context, animation, child) =>
            FadeTransition(opacity: animation, child: child),
      );

      harnessOf(tester).move(100, 150);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('an insertItem grow-in under a caller '
        'itemTransitionBuilder that fades through 0, of an item holding its '
        'own semantics boundary, lands with no assert', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpBoundary(
        tester,
        boundary: nestedListBoundary,
        boundaryAt: 1000,
        focus: false,
        itemTransitionBuilder: (context, animation, child) =>
            FadeTransition(opacity: animation, child: child),
      );

      harnessOf(tester).insert(102, 1000);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  });

  group('ReorderableListViewLayout screen reader', () {
    testWidgets('a screen reader reads the item count, also '
        'after an insert and a remove', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: ReorderableItemsController())),
      );

      SemanticsNode scrollNode() => find.semantics
          .byFlag(SemanticsFlag.hasImplicitScrolling)
          .evaluate()
          .single;

      expect(scrollNode().scrollChildCount, 5);

      harnessOf(tester).insert(0, 9);
      await tester.pumpAndSettle();
      expect(scrollNode().scrollChildCount, 6);

      harnessOf(tester).remove(0);
      await tester.pump();
      // A leaving item counts no more: `itemCount` drops to the new data
      // count before the item's own removal animation ends.
      expect(scrollNode().scrollChildCount, 5);
      await tester.pumpAndSettle();
      expect(scrollNode().scrollChildCount, 5);

      handle.dispose();
    });

    final moveWays = ValueVariant<String>({'key', 'action', 'drop'});
    testWidgets('a reorder key, a screen-reader action, '
        'and a drop each announce the new position', (tester) async {
      final handle = moveWays.currentValue == 'action'
          ? tester.ensureSemantics()
          : null;
      await tester.pumpWidget(app(const Harness(count: 5)));
      final log = _announcements(tester);

      switch (moveWays.currentValue) {
        case 'key':
          await focusItem(tester, 2);
          await altNow(tester, LogicalKeyboardKey.arrowDown);
          // The move lands in this turn and is heard after its frame.
          expect(log, isEmpty);
          await tester.pump();
          expect(log, ['Moved to position 4 of 5']);
        case 'action':
          await moveAction(tester, 2, 'Move down');
          expect(log, ['Moved to position 4 of 5']);
        case 'drop':
          final gesture = await liftItem(tester, 0);
          await dragPastNeighbor(tester, gesture);
          await tester.pumpAndSettle();
          await gesture.up();
          await tester.pumpAndSettle();
          expect(log, ['Moved to position 2 of 5']);
      }
      handle?.dispose();
    }, variant: moveWays);

    final layouts = ValueVariant<String>({'vertical', 'horizontal rtl'});
    testWidgets('a reorder key past either end '
        'announces the end the item holds', (tester) async {
      final horizontal = layouts.currentValue == 'horizontal rtl';
      await tester.pumpWidget(
        horizontal
            ? app(
                const Harness(count: 3, axis: Axis.horizontal),
                textDirection: TextDirection.rtl,
              )
            : app(const Harness(count: 5)),
      );
      final log = _announcements(tester);

      await focusItem(tester, 0);
      // Toward the item's start on screen: right in a right-to-left row.
      await alt(
        tester,
        horizontal ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowUp,
      );
      await focusItem(tester, horizontal ? 2 : 4);
      await alt(
        tester,
        horizontal ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.end,
      );

      expect(log, [
        'Already at the start of the list',
        'Already at the end of the list',
      ]);
      expect(harnessOf(tester).moves, isEmpty);
    }, variant: layouts);

    testWidgets('a reorder key held past an end '
        'announces once, on its key-down', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 5)));
      final log = _announcements(tester);
      await focusItem(tester, 0);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
      for (var repeat = 0; repeat < 3; repeat += 1) {
        await tester.pump(const Duration(milliseconds: 33));
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowUp);
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();

      expect(log, ['Already at the start of the list']);
      expect(harnessOf(tester).moves, isEmpty);
    });

    testWidgets('a reorder key held down announces once, '
        'where the item ends, when the key is let go', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 10)));
      final log = _announcements(tester);
      await focusItem(tester, 2);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      for (var repeat = 0; repeat < 3; repeat += 1) {
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
      }
      // Each repeat moved the item, and the key is still down.
      expect(harnessOf(tester).moves, [(2, 3), (3, 4), (4, 5), (5, 6)]);
      expect(log, isEmpty);

      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();

      expect(log, ['Moved to position 7 of 10']);
    });

    // Where the text goes, and the two moves that land in one frame.
    final frameMoves = ValueVariant<({bool live, String moves})>({
      for (final live in [false, true])
        for (final moves in ['two actions', 'a key and an action', 'two items'])
          (live: live, moves: moves),
    });
    testWidgets('two moves that land in one frame '
        'announce once, where the last one put its item', (tester) async {
      final (:live, :moves) = frameMoves.currentValue!;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(supportsAnnounce: !live),
              child: const Harness(count: 10),
            ),
          ),
        ),
      );
      final log = _announcements(tester);

      /// Performs the move action [label] on item [id] with no frame.
      void act(int id, String label) {
        final node = tester.getSemantics(find.byKey(ValueKey(id)));
        node.owner!.performAction(
          node.id,
          SemanticsAction.customAction,
          CustomSemanticsAction.getIdentifier(
            CustomSemanticsAction(label: label),
          ),
        );
      }

      switch (moves) {
        case 'two actions':
          act(2, 'Move down');
          act(2, 'Move down');
        case 'a key and an action':
          await focusItem(tester, 2);
          await altNow(tester, LogicalKeyboardKey.arrowDown);
          act(2, 'Move down');
        default:
          act(2, 'Move down');
          act(6, 'Move down');
      }
      await tester.pumpAndSettle();

      final last = moves == 'two items'
          ? 'Moved to position 8 of 10'
          : 'Moved to position 5 of 10';
      final spoken = find.semantics.byLabel(RegExp('^Moved to position'));
      if (live) {
        expect(log, isEmpty);
        expect(spoken, findsOne);
        expect(spoken.evaluate().single.label, last);
      } else {
        expect(log, [last]);
        expect(spoken, findsNothing);
      }
      handle.dispose();
    }, variant: frameMoves);

    // How the hold ends: which key is let go first, or an app insert while
    // the key is still down.
    final overlaps = ValueVariant<String>({
      'Up let go first',
      'Down let go first',
      'insert while held',
    });
    testWidgets('reorder keys held over each other, or a '
        'call during a hold, announce once where the item ends', (
      tester,
    ) async {
      final overlap = overlaps.currentValue!;
      await tester.pumpWidget(
        app(Harness(count: 10, itemsController: ReorderableItemsController())),
      );
      final log = _announcements(tester);
      await focusItem(tester, 3);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      if (overlap == 'insert while held') {
        harnessOf(tester).insert(0, 99);
        await tester.pump();
        await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
      } else {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        final (first, second) = overlap == 'Up let go first'
            ? (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown)
            : (LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowUp);
        await tester.sendKeyUpEvent(first);
        await tester.pump();
        await tester.sendKeyUpEvent(second);
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();

      if (overlap == 'insert while held') {
        expect(harnessOf(tester).moves, [(3, 4)]);
        expect(log, ['Moved to position 6 of 11']);
      } else {
        expect(harnessOf(tester).moves, [(3, 4), (4, 3)]);
        expect(log, ['Moved to position 4 of 10']);
      }
    }, variant: overlaps);

    final appMoves = ValueVariant<String>({
      'moveItem',
      'data move',
      'drag ended',
    });
    testWidgets('a moveItem, a data move the app index reports, and a '
        'drag a data change ends announce nothing', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(switch (appMoves.currentValue) {
          'moveItem' => Harness(count: 5, itemsController: controller),
          'data move' => const Harness(count: 5, appIndex: true),
          _ => const Harness(count: 5),
        }),
      );
      final log = _announcements(tester);

      TestGesture? gesture;
      switch (appMoves.currentValue) {
        case 'moveItem':
          harnessOf(tester).move(1, 3);
        case 'data move':
          await focusItem(tester, 1);
          harnessOf(tester).moveData(1, 3);
        case 'drag ended':
          gesture = await liftItem(tester, 0);
          harnessOf(tester).insertData(0, 9);
      }
      await tester.pumpAndSettle();

      expect(log, isEmpty);
      await gesture?.up();
    }, variant: appMoves);

    testWidgets('a drop that leaves the item at its slot announces '
        'nothing', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 5)));
      final log = _announcements(tester);

      final gesture = await liftItem(tester, 0);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(log, isEmpty);
      expect(harnessOf(tester).moves, isEmpty);
    });

    testWidgets('each override replaces its text', (tester) async {
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            moveAnnouncement: (position, count) => 'Row $position of $count',
            atStartAnnouncement: 'Top',
            atEndAnnouncement: 'Bottom',
          ),
        ),
      );
      final log = _announcements(tester);

      await focusItem(tester, 0);
      await alt(tester, LogicalKeyboardKey.arrowUp);
      await focusItem(tester, 4);
      await alt(tester, LogicalKeyboardKey.arrowDown);
      await focusItem(tester, 0);
      await alt(tester, LogicalKeyboardKey.arrowDown);

      expect(log, ['Top', 'Bottom', 'Row 2 of 5']);
    });

    final emptyTexts = ValueVariant<String>({
      'atStartAnnouncement',
      'atEndAnnouncement',
      'semanticsLabel',
      'moveAnnouncement',
    });
    testWidgets('an empty announcement text asserts in debug builds', (
      tester,
    ) async {
      final prop = emptyTexts.currentValue;
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            atStartAnnouncement: prop == 'atStartAnnouncement' ? '' : null,
            atEndAnnouncement: prop == 'atEndAnnouncement' ? '' : null,
            semanticsLabel: prop == 'semanticsLabel' ? '' : null,
            moveAnnouncement: prop == 'moveAnnouncement'
                ? (position, count) => ''
                : null,
          ),
        ),
      );
      if (prop == 'moveAnnouncement') {
        expect(tester.takeException(), isNull);
        await focusItem(tester, 0);
        await alt(tester, LogicalKeyboardKey.arrowDown);
      }

      expect(
        tester.takeException(),
        isAssertionNaming('ReorderableListViewLayout.$prop'),
      );
    }, variant: emptyTexts);

    testWidgets('where the platform discourages announcements, each one '
        'is a new live-region node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(supportsAnnounce: false),
              child: const Harness(count: 5),
            ),
          ),
        ),
      );
      final log = _announcements(tester);
      const atStart = 'Already at the start of the list';

      await focusItem(tester, 0);
      await alt(tester, LogicalKeyboardKey.arrowUp);
      expect(log, isEmpty);
      // The semantics tree, not a render object's node: an empty node
      // drops out of the tree the platform reads.
      final first = find.semantics.byLabel(atStart).evaluate().single;
      expect(first, isSemantics(isLiveRegion: true));

      await alt(tester, LogicalKeyboardKey.arrowUp);
      final again = find.semantics.byLabel(atStart).evaluate().single;
      expect(again, isSemantics(isLiveRegion: true));
      expect(again.id, isNot(first.id));

      await alt(tester, LogicalKeyboardKey.arrowDown);
      expect(
        find.semantics.byLabel('Moved to position 2 of 5').evaluate().single,
        isSemantics(isLiveRegion: true),
      );
      expect(find.semantics.byLabel(atStart), findsNothing);
      handle.dispose();
    });

    testWidgets('the live-region node leaves the tree '
        '4 s after its announcement, so a later swipe never reads it', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(supportsAnnounce: false),
              child: const Harness(count: 5),
            ),
          ),
        ),
      );
      const atStart = 'Already at the start of the list';
      final state = itemState(tester, 0);
      await focusItem(tester, 0);

      await alt(tester, LogicalKeyboardKey.arrowUp);
      await tester.pump(const Duration(seconds: 3));
      expect(find.semantics.byLabel(atStart), findsOne);

      await tester.pump(const Duration(seconds: 1));
      expect(find.semantics.byLabel(atStart), findsNothing);
      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 0), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      handle.dispose();
    });

    testWidgets("under the platform's reduced motion, which reports no "
        'announce support, a key move speaks through one live node', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const Harness(count: 5)));
      final log = _announcements(tester);

      await focusItem(tester, 1);
      await alt(tester, LogicalKeyboardKey.arrowDown);

      expect(log, isEmpty);
      expect(find.semantics.byLabel(RegExp('^Moved to position')), findsOne);
      handle.dispose();
    });

    testWidgets('under th the announcement reads the Thai '
        'entry', (tester) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => Localizations.override(
              context: context,
              locale: const Locale('th'),
              child: const Harness(count: 5),
            ),
          ),
        ),
      );
      final log = _announcements(tester);

      await focusItem(tester, 2);
      await alt(tester, LogicalKeyboardKey.arrowDown);

      expect(log, ['ย้ายไปลำดับที่ 4 จาก 5']);
    });
  });

  group('ReorderableListViewLayout far moves, drops, and focus by input', () {
    testWidgets("the item's own shortcut on the same "
        'Alt key wins over the reorder key', (tester) async {
      var hits = 0;
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            boundaryAt: 2,
            boundary: (child) => CallbackShortcuts(
              bindings: {
                const SingleActivator(
                  LogicalKeyboardKey.arrowDown,
                  alt: true,
                ): () =>
                    hits += 1,
              },
              child: child,
            ),
          ),
        ),
      );
      await focusItem(tester, 2);

      expect(await alt(tester, LogicalKeyboardKey.arrowDown), isTrue);

      expect(hits, 1);
      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ids, [0, 1, 2, 3, 4]);
    });

    testWidgets('in a reversed list Alt+Up moves the '
        'focused item up on screen, to the next index', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 5, reverse: true)));
      await focusItem(tester, 2);

      expect(await alt(tester, LogicalKeyboardKey.arrowUp), isTrue);

      expect(harnessOf(tester).moves, [(2, 3)]);
    });

    // (text direction, reverse).
    final directions = ValueVariant<(TextDirection, bool)>({
      (TextDirection.ltr, false),
      (TextDirection.rtl, false),
      (TextDirection.ltr, true),
      (TextDirection.rtl, true),
    });
    testWidgets('in a horizontal list "Move left" and '
        '"Move right" move the item by screen direction', (tester) async {
      final handle = tester.ensureSemantics();
      final (direction, reverse) = directions.currentValue!;
      await tester.pumpWidget(
        app(
          Harness(count: 5, axis: Axis.horizontal, reverse: reverse),
          textDirection: direction,
        ),
      );
      double left() => tester.getTopLeft(find.byKey(const ValueKey(2))).dx;
      final start = left();

      await moveAction(tester, 2, 'Move left');
      expect(left(), start - 40);
      await moveAction(tester, 2, 'Move right');
      expect(left(), start);

      // Index 0 sits at the left when the axis runs to the right.
      final runsRight = (direction == TextDirection.ltr) != reverse;
      expect(
        harnessOf(tester).moves,
        runsRight ? [(2, 1), (1, 2)] : [(2, 3), (3, 2)],
      );
      handle.dispose();
    }, variant: directions);

    testWidgets('in a reversed list "Move up" and '
        '"Move down" move the item by screen direction', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const Harness(count: 5, reverse: true)));
      double top() => tester.getTopLeft(find.byKey(const ValueKey(2))).dy;
      final start = top();

      await moveAction(tester, 2, 'Move up');
      expect(top(), start - 40);
      await moveAction(tester, 2, 'Move down');
      expect(top(), start);

      expect(harnessOf(tester).moves, [(2, 3), (3, 2)]);
      handle.dispose();
    });
  });

  group('ReorderableListViewLayout reduced motion', () {
    final motion = ValueVariant<String>({'no', 'app', 'platform'});

    testWidgets('reduced motion: a neighbor a drag passes '
        'takes its slot at once only under reduced motion', (tester) async {
      if (motion.currentValue == 'platform') {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      await tester.pumpWidget(
        motion.currentValue == 'app'
            ? app(
                Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(disableAnimations: true),
                    child: const Harness(count: 5),
                  ),
                ),
              )
            : app(const Harness(count: 5)),
      );

      final gesture = await liftItem(tester, 0);
      await dragPastNeighbor(tester, gesture);

      if (motion.currentValue == 'no') {
        expect(topOf(tester, 1), allOf(greaterThan(0), lessThan(40)));
      } else {
        expect(topOf(tester, 1), 0);
      }

      await gesture.up();
      await tester.pumpAndSettle();
    }, variant: motion);

    testWidgets('reduced motion: a dropped item settles at '
        'once only under reduced motion', (tester) async {
      if (motion.currentValue == 'platform') {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      await tester.pumpWidget(
        motion.currentValue == 'app'
            ? app(
                Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(disableAnimations: true),
                    child: const Harness(count: 5),
                  ),
                ),
              )
            : app(const Harness(count: 5)),
      );

      final gesture = await liftItem(tester, 0);
      await dragPastNeighbor(tester, gesture);
      await tester.pumpAndSettle();

      await gesture.up();
      await tester.pump();
      // `onReorderEnd` always fires at once (`_endDrag`), so it
      // cannot tell reduced motion from plain; the drop's own settle, over
      // the theme's normal level, ticked on the same seamed State as the
      // gap reflow, only lands `onReorderItem` (`moves`) once it ends.
      expect(
        harnessOf(tester).moves,
        motion.currentValue == 'no' ? isEmpty : [(0, 1)],
      );

      await tester.pumpAndSettle();
      expect(harnessOf(tester).ends, isNotEmpty);
      expect(harnessOf(tester).moves, [(0, 1)]);
    }, variant: motion);

    testWidgets('reduced motion: turning reduced motion on and off '
        'keeps a kept-alive item that holds its own semantics boundary, with '
        'its State and no assert', (tester) async {
      final handle = tester.ensureSemantics();
      Widget host({required bool reduced}) => app(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
            child: const Harness(
              count: 200,
              keepAliveIds: {100},
              boundaryAt: 100,
              boundary: nestedListBoundary,
            ),
          ),
        ),
      );
      await tester.pumpWidget(host(reduced: false));
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable).first).position
            ..jumpTo(4000);
      await tester.pump();
      final state = itemState(tester, 100)..expanded = true;
      position.jumpTo(0);
      await tester.pump();

      for (final reduced in [true, false]) {
        await tester.pumpWidget(host(reduced: reduced));
        expect(tester.takeException(), isNull);
        expect(statesOf(tester, 100), [same(state)]);
      }
      position.jumpTo(4000);
      await tester.pump();

      expect(statesOf(tester, 100), [same(state)]);
      expect(state.expanded, isTrue);

      await tester.pumpWidget(host(reduced: true));
      final item = find.byKey(const ValueKey(100));
      final afterOnePump = tester.getRect(item);
      await tester.pumpAndSettle();
      expect(tester.getRect(item), afterOnePump);
      handle.dispose();
    });
  });

  group('ReorderableListViewLayout accessibility gate', () {
    void useTraditionalHighlight() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
    }

    /// The color of the ring the list's [StratumFocusBorder] paints, the
    /// `#drawDRRect` under the `DecoratedBox` below it, as `_painted` in
    /// `focus_border_test.dart` reads it.
    Color ringColor(WidgetTester tester) {
      late Color color;
      expect(
        tester.renderObject(
          find
              .descendant(
                of: find.byType(StratumFocusBorder),
                matching: find.byType(DecoratedBox),
              )
              .first,
        ),
        paints..something((method, arguments) {
          if (method != #drawDRRect) return false;
          color = (arguments[2] as Paint).color;
          return true;
        }),
      );
      return color;
    }

    /// The WCAG 1.4.11 contrast ratio between [a] and [b].
    double contrast(Color a, Color b) {
      final luminanceA = a.computeLuminance();
      final luminanceB = b.computeLuminance();
      return (math.max(luminanceA, luminanceB) + 0.05) /
          (math.min(luminanceA, luminanceB) + 0.05);
    }

    /// [child] under the package default's high-contrast theme of
    /// [themeMode], light by default, under a [MaterialApp] so the list finds
    /// an overlay.
    Widget highContrastHost(
      Widget child, {
      ThemeMode themeMode = ThemeMode.light,
    }) => MaterialApp(
      home: Material(
        child: StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: themeMode,
          highContrast: StratumHighContrastMode.on,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: child),
          ),
        ),
      ),
    );

    testWidgets(
      'keyboard and focus: Tab reaches the list and changes its look',
      (tester) async {
        useTraditionalHighlight();
        final before = FocusNode();
        addTearDown(before.dispose);
        await tester.pumpWidget(
          app(
            Column(
              children: [
                Focus(
                  focusNode: before,
                  child: const SizedBox(width: 40, height: 20),
                ),
                const Expanded(child: Harness(count: 50, focusable: true)),
              ],
            ),
          ),
        );
        before.requestFocus();
        await tester.pump();
        final idle = ringColor(tester);
        expect(idle.a, 0);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(ringColor(tester), isNot(isSameColorAs(idle)));
      },
    );

    testWidgets(
      'keyboard and focus: an item at rest whose StratumInkWell '
      'paints its focus ring outside its box sits under no clip of the list',
      (tester) async {
        await tester.pumpWidget(
          app(
            const Harness(count: 5, boundaryAt: 2, boundary: _inkWellBoundary),
          ),
        );

        var child = tester.renderObject(find.byKey(const ValueKey(2)));
        final clips = <String>[];
        for (
          var parent = child.parent;
          parent != null && parent is! RenderSliverMultiBoxAdaptor;
          parent = parent.parent
        ) {
          if (parent.describeApproximatePaintClip(child) != null) {
            clips.add('${parent.runtimeType}');
          }
          child = parent;
        }
        expect(clips, isEmpty);
      },
    );

    final insertMotion = ValueVariant<String>({'no', 'app', 'platform'});
    testWidgets(
      'reduced motion: with <no, app, platform> reduced motion one frame after '
      'an insert the new item <still grows, takes its size> and its '
      'fade still runs',
      (tester) async {
        final reduced = insertMotion.currentValue != 'no';
        if (insertMotion.currentValue == 'platform') {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        final controller = ReorderableItemsController();
        final theme = normalTheme(const Duration(milliseconds: 250));
        await tester.pumpWidget(
          app(
            Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  disableAnimations: insertMotion.currentValue == 'app',
                ),
                child: Harness(count: 5, itemsController: controller),
              ),
            ),
            theme: theme,
          ),
        );

        harnessOf(tester).insert(1, 9);
        await tester.pump();
        final gap = offsetBetween(tester, 0, 1);
        reduced ? expect(gap, 80) : expect(gap, lessThan(80));

        await tester.pump(halfForward(theme));
        expect(enteringOpacity(tester, 9), allOf(greaterThan(0), lessThan(1)));
      },
      variant: insertMotion,
    );

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: const Harness(count: 20),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'screen reader: the list node reads its label, count, and focus state, '
      'and an item reads its child with its valid move actions',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          app(
            const Harness(count: 5, focusable: true, semanticsLabel: 'Tasks'),
          ),
        );

        expect(
          tester.getSemantics(find.bySemanticsLabel('Tasks')),
          matchesSemantics(
            label: 'Tasks',
            isFocusable: true,
            hasFocusAction: true,
          ),
        );
        final scrollNode = find.semantics
            .byFlag(SemanticsFlag.hasImplicitScrolling)
            .evaluate()
            .single;
        expect(scrollNode.scrollChildCount, 5);
        expect(
          tester.getSemantics(find.byKey(const ValueKey(0))),
          matchesSemantics(
            label: '0',
            isFocusable: true,
            hasFocusAction: true,
            customActions: const [
              CustomSemanticsAction(label: 'Move down'),
              CustomSemanticsAction(label: 'Move to the end'),
            ],
          ),
        );
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: an app-wide StratumFocusBorder style replaces '
      'the list ring color',
      (tester) async {
        useTraditionalHighlight();
        final before = FocusNode();
        addTearDown(before.dispose);
        await tester.pumpWidget(
          app(
            StratumComponentDefaults(
              styles: const {},
              parts: const {
                StratumFocusBorder: StratumFocusBorderStyle(
                  color: WidgetStatePropertyAll(Color(0xFF2563EB)),
                ),
              },
              child: Column(
                children: [
                  Focus(
                    focusNode: before,
                    child: const SizedBox(width: 40, height: 20),
                  ),
                  const Expanded(child: Harness(count: 5, focusable: true)),
                ],
              ),
            ),
          ),
        );
        before.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(ringColor(tester), isSameColorAs(const Color(0xFF2563EB)));
      },
    );

    final ringModes = ValueVariant<ThemeMode>({
      ThemeMode.light,
      ThemeMode.dark,
    });
    testWidgets('contrast in every theme: under high contrast, light and '
        'dark, the list ring holds 3:1 on the page and on a surface', (
      tester,
    ) async {
      useTraditionalHighlight();
      final mode = ringModes.currentValue!;
      await tester.pumpWidget(
        highContrastHost(
          const Harness(count: 20, focusable: true),
          themeMode: mode,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      final dark = mode == ThemeMode.dark;
      final highContrast =
          (dark
                  ? defaultThemeSet.highContrastDark!
                  : defaultThemeSet.highContrastLight!)
              .color;
      final ring = highContrast.border.subtle.blue;
      // palette.blue.600 in light, palette.blue.400 in dark.
      expect(
        ring,
        isSameColorAs(dark ? const Color(0xFF51A2FF) : const Color(0xFF155DFC)),
      );
      expect(ringColor(tester), isSameColorAs(ring));
      final backgrounds = highContrast.background.defaults;
      for (final background in [backgrounds.normal, backgrounds.surface]) {
        expect(contrast(ring, background), greaterThanOrEqualTo(3));
      }
    }, variant: ringModes);

    testWidgets(
      'color-only meaning: the focused list shows its ring shape under high '
      'contrast',
      (tester) async {
        useTraditionalHighlight();
        await tester.pumpWidget(
          highContrastHost(const Harness(count: 20, focusable: true)),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(ringColor(tester).a, greaterThan(0));
        late RRect outer;
        late RRect inner;
        expect(
          tester.renderObject(
            find
                .descendant(
                  of: find.byType(StratumFocusBorder),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          ),
          paints..something((method, arguments) {
            if (method != #drawDRRect) return false;
            outer = arguments[0] as RRect;
            inner = arguments[1] as RRect;
            return true;
          }),
        );
        expect(inner.width, lessThan(outer.width));
        expect(inner.height, lessThan(outer.height));
      },
    );

    testWidgets('color-only meaning: under high contrast a lifted item still '
        'shows its place under the pointer, drawn over the list', (
      tester,
    ) async {
      await tester.pumpWidget(highContrastHost(const Harness(count: 5)));
      final start = tester.getCenter(find.text('0'));
      final topLeft = tester.getTopLeft(find.byKey(const ValueKey(0)));

      final gesture = await tester.startGesture(start);
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      await tester.pump();

      // The drag proxy floats a raster of the item in the overlay,
      // outside the list's own tree, under the pointer.
      final lifted = find.byType(RawImage);
      expect(lifted, findsOne);
      expect(
        find.ancestor(
          of: lifted,
          matching: find.byType(ReorderableListViewLayout),
        ),
        findsNothing,
      );
      expect(tester.getTopLeft(lifted), topLeft + const Offset(0, 30));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    group('item root', () {
      tearDown(() {
        _rootLog.clear();
        _RootListState.ids = [0, 1, 2, 3, 4];
      });

      testWidgets('screen reader: a root row reads '
          'its label, button role, enabled state, tap, and moves on one node', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _rootApp(
            _RootList(
              item: (id) => ContainerLayout(
                interaction: const Interaction(onTap: _tapRow),
                child: Text('Item $id'),
              ),
            ),
          ),
        );
        final node = _rootNode(tester, 'Item 2');
        expect(
          node,
          isSemantics(
            label: 'Item 2',
            value: '',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
          ),
        );
        expect(_rootMoves(node.getSemanticsData()).toSet(), {
          'Move to the start',
          'Move up',
          'Move down',
          'Move to the end',
        });
        handle.dispose();
      });

      testWidgets('keyboard and focus: Tab reaches a root row, its ring '
          'shows, Enter taps it, and Alt+Up moves it with focus on its one '
          'node', (tester) async {
        useTraditionalHighlight();
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _rootApp(
            _RootList(
              item: (id) => ContainerLayout(
                interaction: const Interaction(onTap: _tapRow),
                child: Text('Item $id'),
              ),
            ),
          ),
        );
        // `Focus.of` from the row's child gives the surface's inner node,
        // so the focused node is matched by the surface above it.
        bool rowHoldsPrimaryFocus() =>
            FocusManager.instance.primaryFocus?.context
                ?.findAncestorWidgetOfExactType<StratumInkWell>() ==
            tester.widget(
              find
                  .ancestor(
                    of: find.text('Item 2'),
                    matching: find.byType(StratumInkWell),
                  )
                  .first,
            );
        for (var i = 0; i < 8; i++) {
          if (rowHoldsPrimaryFocus()) break;
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        expect(rowHoldsPrimaryFocus(), isTrue);
        expect(
          tester
              .widget<StratumFocusBorder>(
                find.descendant(
                  of: find.byKey(const ValueKey(2)),
                  matching: find.byType(StratumFocusBorder),
                ),
              )
              .state,
          FullWidgetState.focused,
        );
        expect(
          _rootNode(tester, 'Item 2'),
          isSemantics(label: 'Item 2', isFocused: true),
        );
        expect(
          _rootMoves(_rootNode(tester, 'Item 2').getSemanticsData()),
          hasLength(4),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(_rootLog, ['row']);
        // Space, not only Enter, runs the row's tap.
        _rootLog.clear();
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(_rootLog, ['row']);

        expect(await alt(tester, LogicalKeyboardKey.arrowUp), isTrue);
        expect(_rootIds(tester), [0, 2, 1, 3, 4]);
        expect(
          _rootNode(tester, 'Item 2'),
          isSemantics(label: 'Item 2', isFocused: true),
        );
        expect(
          _rootMoves(_rootNode(tester, 'Item 2').getSemanticsData()),
          hasLength(4),
        );
        handle.dispose();
      });

      testWidgets("pointer and drag: the move actions on a root row's "
          'labeled node move it with no drag', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _rootApp(
            _RootList(
              item: (id) => ContainerLayout(
                interaction: const Interaction(onTap: _tapRow),
                child: Text('Item $id'),
              ),
            ),
          ),
        );
        _rootMove(_rootNode(tester, 'Item 2'), 'Move down');
        await tester.pumpAndSettle();
        expect(_rootIds(tester), [0, 1, 3, 2, 4]);
        _rootMove(_rootNode(tester, 'Item 2'), 'Move to the start');
        await tester.pumpAndSettle();
        expect(_rootIds(tester), [2, 0, 1, 3, 4]);
        handle.dispose();
      });

      testWidgets('target size: joining moves no hit area: root rows '
          'meet the platform tap target and a tap at a row runs it', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _rootApp(
            _RootList(
              item: (id) => ContainerLayout(
                interaction: const Interaction(onTap: _tapRow),
                child: Text('Item $id'),
              ),
            ),
          ),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await tester.tap(find.text('Item 2'));
        await tester.pump();
        expect(_rootLog, ['row']);
        handle.dispose();
      });

      testWidgets('color-only meaning: under high contrast a '
          'disabled root reads dimmed on the item node and keeps its named '
          'moves', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          highContrastHost(
            SizedBox(
              width: 300,
              height: 600,
              child: _RootList(
                item: (id) => switch (id) {
                  2 => StratumInkWell(
                    onTap: _tapRow,
                    disabled: true,
                    child: Text('Item $id'),
                  ),
                  3 => _Tile(
                    disabled: true,
                    child: StratumInkWell(
                      onTap: _tapRow,
                      child: Text('Item $id'),
                    ),
                  ),
                  _ => StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
                },
              ),
            ),
          ),
        );
        for (final label in ['Item 2', 'Item 3']) {
          final node = _rootNode(tester, label);
          expect(
            node,
            isSemantics(
              label: label,
              isButton: true,
              hasEnabledState: true,
              isEnabled: false,
            ),
          );
          expect(_rootMoves(node.getSemanticsData()).toSet(), {
            'Move to the start',
            'Move up',
            'Move down',
            'Move to the end',
          });
        }
        handle.dispose();
      });
    });
  });

  group('ReorderableListViewLayout item root', () {
    tearDown(() {
      _rootLog.clear();
      _tileDisabled.value = true;
      _rowDisabled.value = false;
      _rowLabel.value = 'Item 2';
      _rowSecondary.value = false;
      _rowBlocked.value = true;
      _rowExcluded.value = false;
      _rowMenuLabel.value = 'Row options';
      _DescribeCounter.describes = 0;
      _extra.value = false;
      _rootShape.value = 0;
      _RootListState.ids = [0, 1, 2, 3, 4];
    });

    final rootBuilders = <String, Widget Function(int id)>{
      'StratumInkWell': (id) =>
          StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
      'ContainerLayout interaction': (id) => ContainerLayout(
        interaction: const Interaction(onTap: _tapRow),
        child: Text('Item $id'),
      ),
      'inside Padding': (id) => Padding(
        padding: const EdgeInsets.all(4),
        child: StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
      ),
      'inside a Dismissible at rest': (id) => Dismissible(
        key: ValueKey('d$id'),
        child: StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
      ),
    };
    final rootKinds = ValueVariant<String>(rootBuilders.keys.toSet());
    testWidgets(
      'a root <StratumInkWell, ContainerLayout interaction, inside Padding, '
      'inside a Dismissible at rest> joins the item node',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _expectJoined(tester, rootBuilders[rootKinds.currentValue]!);
        handle.dispose();
      },
      variant: rootKinds,
    );

    testWidgets('a root '
        'StratumInkWell with a caller identifier joins the item node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _expectJoined(
        tester,
        (id) => StratumInkWell(
          onTap: _tapRow,
          semantics: SemanticsProperties(identifier: 'item-$id'),
          child: Text('Item $id'),
        ),
      );
      final data = _rootNode(tester, 'Item 2').getSemanticsData();
      expect(data.identifier, 'item-2');
      expect(_rootMoves(data), hasLength(4));
      handle.dispose();
    });

    testWidgets("a root surface's caller custom actions "
        'join the item node', (tester) async {
      final handle = tester.ensureSemantics();
      await _expectJoined(
        tester,
        (id) => StratumInkWell(
          onTap: _tapRow,
          semantics: SemanticsProperties(
            customSemanticsActions: {
              const CustomSemanticsAction(label: 'Archive'): () {},
            },
          ),
          child: Text('Item $id'),
        ),
        // The caller's actions make the surface carried, so the link lands
        // one frame after mount.
        frames: 1,
      );
      final data = _rootNode(tester, 'Item 2').getSemanticsData();
      expect(_rootMoves(data), hasLength(4));
      expect(_customLabels(data), contains('Archive'));
      handle.dispose();
    });

    testWidgets("a root surface's caller custom actions "
        'and secondary tap join the item node', (tester) async {
      final handle = tester.ensureSemantics();
      await _expectJoined(
        tester,
        (id) => StratumInkWell(
          onTap: _tapRow,
          onSecondaryTap: _secondaryTapRow,
          semantics: SemanticsProperties(
            customSemanticsActions: {
              const CustomSemanticsAction(label: 'Archive'): () {},
            },
          ),
          child: Text('Item $id'),
        ),
        frames: 1,
      );
      final data = _rootNode(tester, 'Item 2').getSemanticsData();
      expect(_rootMoves(data), hasLength(4));
      expect(
        _customLabels(data),
        containsAll(<String>['Archive', _secondaryLabel]),
      );
      handle.dispose();
    });

    testWidgets('a root row '
        'joins and its delete keeps its own node', (tester) async {
      final handle = tester.ensureSemantics();
      await _expectJoined(
        tester,
        (id) => ContainerLayout(
          interaction: const Interaction(onTap: _tapRow),
          child: _row(id),
        ),
      );
      final item2 = _rootNode(tester, 'Item 2');
      final delete2 = _rootNode(tester, 'Delete 2');
      expect(identical(item2, delete2), isFalse);
      expect(
        _shape(delete2),
        'label=Delete 2 tap=true button=true enabled=isTrue moves=0',
      );
      // The delete tap never sees the row's own tap in its log.
      _rootLog.clear();
      await tester.tap(find.text('Delete 2'));
      await tester.pump();
      expect(_rootLog, ['delete']);
      handle.dispose();
    });

    testWidgets('a row with no '
        'root tap keeps its moves on its label', (tester) async {
      final handle = tester.ensureSemantics();
      await _expectJoined(
        tester,
        _row,
        expected:
            'label=Item 2 tap=false button=false enabled=none '
            'moves=4',
      );
      expect(
        _shape(_rootNode(tester, 'Delete 2')),
        'label=Delete 2 tap=true button=true enabled=isTrue moves=0',
      );
      handle.dispose();
    });

    testWidgets('a sibling '
        'from the first build keeps the surface apart', (tester) async {
      final handle = tester.ensureSemantics();
      await _expectJoined(
        tester,
        (id) => id == 2
            ? const ColumnLayout(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StratumInkWell(onTap: _tapRow, child: Text('Item 2')),
                  Text('Extra'),
                ],
              )
            : Text('Item $id'),
        expected: _own,
      );
      expect(
        _rootMoves(_rootNode(tester, 'Extra').getSemanticsData()),
        hasLength(4),
      );
      handle.dispose();
    });

    testWidgets('a disabled '
        'root reads dimmed with its moves and no tap', (tester) async {
      final handle = tester.ensureSemantics();
      await _expectJoined(
        tester,
        (id) => StratumInkWell(
          onTap: _tapRow,
          disabled: true,
          child: Text('Item $id'),
        ),
        expected:
            'label=Item 2 tap=false button=true enabled=isFalse '
            'moves=4',
      );
      handle.dispose();
    });

    testWidgets('an app '
        'container node keeps the root apart', (tester) async {
      final handle = tester.ensureSemantics();
      await _expectJoined(
        tester,
        (id) => Semantics(
          container: true,
          child: StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
        ),
        expected: _own,
      );
      final parent = _rootNode(tester, 'Item 2').parent!;
      expect(
        _shape(parent),
        'label= tap=false button=false enabled=none moves=0',
      );
      expect(_rootMoves(parent.parent!.getSemanticsData()), hasLength(4));
      handle.dispose();
    });

    testWidgets('a surface '
        'outside any reorder list keeps its own node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _rootApp(
          Semantics(
            container: true,
            label: 'Host',
            child: const StratumInkWell(onTap: _tapRow, child: Text('Solo')),
          ),
        ),
      );
      final solo = _rootNode(tester, 'Solo');
      expect(
        _shape(solo),
        'label=Solo tap=true button=true enabled=isTrue moves=0',
      );
      expect(solo.parent!.getSemanticsData().label, 'Host');
      handle.dispose();
    });

    testWidgets('a root with '
        'onSecondaryTap joins the item node with its secondary-tap action '
        'from the frame after mount', (tester) async {
      final handle = tester.ensureSemantics();
      await _expectJoined(
        tester,
        (id) => StratumInkWell(
          onTap: _tapRow,
          onSecondaryTap: () {},
          child: Text('Item $id'),
        ),
        frames: 1,
      );
      _expectSecondaryJoined(tester, carriers: 5);
      handle.dispose();
    });

    testWidgets('the secondary-tap action on the '
        "item's stop runs the root's onSecondaryTap", (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => StratumInkWell(
              onTap: _tapRow,
              onSecondaryTap: _secondaryTapRow,
              child: Text('Item $id'),
            ),
          ),
        ),
      );
      await tester.pump();
      final stop = _liveRootNode(tester, 'Item 2');
      expect(_rootMoves(stop.getSemanticsData()), hasLength(4));
      _rootMove(stop, _secondaryLabel);
      expect(_rootLog, ['secondary']);
      handle.dispose();
    });

    testWidgets('a root whose onSecondaryTap turns on '
        'and off at run time stays one stop in every frame', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? ValueListenableBuilder<bool>(
                    valueListenable: _rowSecondary,
                    builder: (context, on, _) => StratumInkWell(
                      onTap: _tapRow,
                      onSecondaryTap: on ? _secondaryTapRow : null,
                      child: const Text('Item 2'),
                    ),
                  )
                : StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
          ),
        ),
      );
      expect(_shape(_liveRootNode(tester, 'Item 2')), _joined);
      expect(_liveNodesWithAction(tester, _secondaryLabel), isEmpty);

      _rowSecondary.value = true;
      await tester.pump();
      _expectSecondaryJoined(tester, reason: 'turned on');
      _rootMove(_liveRootNode(tester, 'Item 2'), _secondaryLabel);
      expect(_rootLog, ['secondary']);

      _rowSecondary.value = false;
      await tester.pump();
      expect(
        _shape(_liveRootNode(tester, 'Item 2')),
        _joined,
        reason: 'turned off',
      );
      expect(_liveNodesWithAction(tester, _secondaryLabel), isEmpty);

      _rowSecondary.value = true;
      await tester.pump();
      _expectSecondaryJoined(tester, reason: 'turned on again');
      handle.dispose();
    });

    testWidgets('a disabled base '
        'component over a root with onSecondaryTap reads no secondary-tap '
        'action, and joins with it the frame after it enables', (tester) async {
      final handle = tester.ensureSemantics();
      const off =
          'label=Item 2 tap=false button=true enabled=isFalse '
          'moves=4';
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? ValueListenableBuilder<bool>(
                    valueListenable: _tileDisabled,
                    builder: (context, disabled, _) => _Tile(
                      disabled: disabled,
                      child: const StratumInkWell(
                        onTap: _tapRow,
                        onSecondaryTap: _secondaryTapRow,
                        child: Text('Item 2'),
                      ),
                    ),
                  )
                : StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
          ),
        ),
      );
      expect(_shape(_liveRootNode(tester, 'Item 2')), off);
      expect(_liveNodesWithAction(tester, _secondaryLabel), isEmpty);

      // The base's own IgnorePointer blocks the root while disabled, so
      // the item node links it only once enabled.
      _tileDisabled.value = false;
      await tester.pump();
      _expectSecondarySplit(tester, reason: 'the frame it enables');
      await tester.pump();
      _expectSecondaryJoined(tester, reason: 'enabled');

      _tileDisabled.value = true;
      await tester.pump();
      expect(
        _shape(_liveRootNode(tester, 'Item 2')),
        off,
        reason: 'disabled again',
      );
      expect(_liveNodesWithAction(tester, _secondaryLabel), isEmpty);
      handle.dispose();
    });

    testWidgets('an app GlobalKey moving a root with '
        'onSecondaryTap to another live item moves its secondary-tap action '
        "to that item's stop", (tester) async {
      final handle = tester.ensureSemantics();
      const moved = 'label=Moving tap=true button=true enabled=isTrue moves=4';
      final target = ValueNotifier<int>(2);
      final movingKey = GlobalKey(debugLabel: 'moving secondary surface');
      Widget moving() => KeyedSubtree(
        key: movingKey,
        child: const StratumInkWell(
          onTap: _tapRow,
          onSecondaryTap: _secondaryTapRow,
          child: Text('Moving'),
        ),
      );
      Widget item(int id) => (id == 2 || id == 3)
          ? ValueListenableBuilder<int>(
              valueListenable: target,
              builder: (context, current, _) =>
                  id == current ? moving() : Text('Item $id'),
            )
          : Text('Item $id');
      await tester.pumpWidget(_rootApp(_RootList(item: item)));
      await tester.pump();
      expect(_liveNodesWithAction(tester, _secondaryLabel), [
        _liveRootNode(tester, 'Moving'),
      ]);

      target.value = 3;
      await tester.pump();
      _expectSecondarySplit(
        tester,
        label: 'Moving',
        reason: 'the frame of the move',
      );
      // The new item node links the root in that frame's flush, which
      // lands one frame later.
      await tester.pump();
      final carrying = _liveNodesWithAction(tester, _secondaryLabel);
      expect(carrying, [_liveRootNode(tester, 'Moving')]);
      expect(_shape(carrying.single), moved);
      _rootMove(carrying.single, _secondaryLabel);
      expect(_rootLog, ['secondary']);
      handle.dispose();
    });

    testWidgets('removing a kept-alive item off screen '
        'whose root an app GlobalKey moved into another item leaves that item '
        'joined with its secondary-tap action', (tester) async {
      final handle = tester.ensureSemantics();
      _RootListState.ids = [for (var id = 0; id < 30; id += 1) id];
      final target = ValueNotifier<int>(2);
      final movingKey = GlobalKey(debugLabel: 'kept-alive moving surface');
      Widget moving() => KeyedSubtree(
        key: movingKey,
        child: const StratumInkWell(
          onTap: _tapRow,
          onSecondaryTap: _secondaryTapRow,
          child: _KeptAlive(child: Text('Moving')),
        ),
      );
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            itemsController: ReorderableItemsController(),
            item: (id) => (id == 2 || id == 20)
                ? ValueListenableBuilder<int>(
                    valueListenable: target,
                    builder: (context, current, _) => id == current
                        ? moving()
                        : _KeptAlive(child: Text('Item $id')),
                  )
                : StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
          ),
        ),
      );
      await tester.pump();
      expect(_liveNodesWithAction(tester, _secondaryLabel), [
        _liveRootNode(tester, 'Moving'),
      ]);

      // Item 2 leaves the view; its root keeps it alive, so its marker's
      // own walk stops running.
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(16 * 48);
      await tester.pump();
      expect(find.text('Moving', skipOffstage: false), findsOneWidget);

      target.value = 20;
      await tester.pump();
      await tester.pump();
      var carrying = _liveNodesWithAction(tester, _secondaryLabel);
      expect(carrying.map((node) => node.label), ['Moving']);
      expect(_rootMoves(carrying.single.getSemanticsData()), hasLength(4));

      tester.state<_RootListState>(find.byType(_RootList)).remove(2);
      await tester.pump();
      carrying = _liveNodesWithAction(tester, _secondaryLabel);
      expect(carrying.map((node) => node.label), [
        'Moving',
      ], reason: 'the frame item 2 leaves');
      expect(
        _rootMoves(carrying.single.getSemanticsData()),
        hasLength(4),
        reason: 'the frame item 2 leaves',
      );
      handle.dispose();
    });

    testWidgets('a root with onSecondaryTap swapped '
        "for a plain row takes its secondary-tap action off the item's stop "
        'in the same frame', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? ValueListenableBuilder<int>(
                    valueListenable: _rootShape,
                    builder: (context, shape, _) => shape == 1
                        ? const Text('Item 2')
                        : const StratumInkWell(
                            onTap: _tapRow,
                            onSecondaryTap: _secondaryTapRow,
                            child: Text('Item 2'),
                          ),
                  )
                : Text('Item $id'),
          ),
        ),
      );
      await tester.pump();
      _expectSecondaryJoined(tester, reason: 'mount');

      _rootShape.value = 1;
      await tester.pump();
      expect(
        _shape(_liveRootNode(tester, 'Item 2')),
        'label=Item 2 tap=false button=false enabled=none moves=4',
      );
      expect(_liveNodesWithAction(tester, _secondaryLabel), isEmpty);

      _rootShape.value = 2;
      await tester.pump();
      _expectSecondarySplit(tester, reason: 'the frame it is back');
      await tester.pump();
      _expectSecondaryJoined(tester, reason: 'back');
      handle.dispose();
    });

    testWidgets('removing a root with '
        'onSecondaryTap leaves no node and no secondary-tap action in any '
        'exit frame', (tester) async {
      final handle = tester.ensureSemantics();
      final itemsController = ReorderableItemsController();
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            itemsController: itemsController,
            item: (id) => id == 2
                ? const StratumInkWell(
                    onTap: _tapRow,
                    onSecondaryTap: _secondaryTapRow,
                    child: Text('Item 2'),
                  )
                : StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
          ),
        ),
      );
      await tester.pump();
      _expectSecondaryJoined(tester, reason: 'before the remove');

      tester.state<_RootListState>(find.byType(_RootList)).remove(2);
      for (var frame = 0; frame < 20; frame += 1) {
        await tester.pump(const Duration(milliseconds: 25));
        expect(
          _liveNodesWithAction(tester, _secondaryLabel),
          isEmpty,
          reason: 'exit frame $frame',
        );
        expect(
          _liveLabels(tester).where((label) => label.contains('Item 2')),
          isEmpty,
          reason: 'exit frame $frame',
        );
      }
      await tester.pumpAndSettle();
      expect(find.text('Item 2'), findsNothing);
      expect(_rootLog, isEmpty);
      handle.dispose();
    });

    // The app's wrapper that blocks the root's user actions.
    final blockers = ValueVariant<String>({'AbsorbPointer', 'IgnorePointer'});
    testWidgets('an app wrapper that blocks a root '
        'with onSecondaryTap at run time keeps its secondary-tap action on '
        "the root's own node as Flutter does, and the action never runs while "
        'blocked', (tester) async {
      final handle = tester.ensureSemantics();
      final blocker = blockers.currentValue!;
      Widget blocking(bool blocked, Widget child) => blocker == 'AbsorbPointer'
          ? AbsorbPointer(absorbing: blocked, child: child)
          : IgnorePointer(ignoring: blocked, child: child);
      // Flutter's own blocked shape: the root's node lists the action
      // and offers no custom action to run it.
      void expectBlocked(String reason) {
        _expectSecondarySplit(tester, reason: reason);
        final root = _liveNodesWithAction(tester, _secondaryLabel).single;
        expect(
          root.getSemanticsData().hasAction(SemanticsAction.customAction),
          isFalse,
          reason: reason,
        );
      }

      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? ValueListenableBuilder<bool>(
                    valueListenable: _rowBlocked,
                    builder: (context, blocked, _) => blocking(
                      blocked,
                      const StratumInkWell(
                        onTap: _tapRow,
                        onSecondaryTap: _secondaryTapRow,
                        child: Text('Item 2'),
                      ),
                    ),
                  )
                : StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
          ),
        ),
      );
      // Blocked, Flutter keeps the root's action ids on its own node and
      // masks the custom action, so the item's moves stay on the item's
      // node apart from it (`semantics/semantics.dart:3969@3.47.7`).
      for (var frame = 0; frame < 3; frame += 1) {
        expectBlocked('blocked, frame $frame');
        await tester.pump();
      }

      _rowBlocked.value = false;
      await tester.pump();
      _expectSecondarySplit(tester, reason: 'the frame it unblocks');
      await tester.pump();
      _expectSecondaryJoined(tester, reason: 'unblocked');

      // The block reaches the item node one frame late; its
      // action asks again when it runs, so it never runs then.
      _rowBlocked.value = true;
      await tester.pump();
      for (final node in _liveNodesWithAction(tester, _secondaryLabel)) {
        _rootMove(node, _secondaryLabel);
      }
      expect(_rootLog, isEmpty, reason: 'the frame it blocks');
      await tester.pump();
      expectBlocked('blocked again');
      handle.dispose();
    }, variant: blockers);

    // The app's wrapper that leaves the root out of semantics.
    final excluders = ValueVariant<String>({
      'ExcludeSemantics',
      'Offstage',
      'Opacity 0',
    });
    testWidgets('a root with onSecondaryTap mounted '
        'under an app wrapper that leaves it out of semantics puts no '
        'secondary-tap action on any node, from the mount frame on', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final excluder = excluders.currentValue!;
      const surface = StratumInkWell(
        onTap: _tapRow,
        onSecondaryTap: _secondaryTapRow,
        child: Text('Item 2'),
      );
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? switch (excluder) {
                    'ExcludeSemantics' => const ExcludeSemantics(
                      child: surface,
                    ),
                    'Offstage' => const Offstage(child: surface),
                    _ => const Opacity(opacity: 0, child: surface),
                  }
                : StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
          ),
        ),
      );
      for (var frame = 0; frame < 3; frame += 1) {
        expect(
          _liveNodesWithAction(tester, _secondaryLabel),
          isEmpty,
          reason: 'frame $frame',
        );
        await tester.pump();
      }
      handle.dispose();
    }, variant: excluders);

    testWidgets(
      'a root with onSecondaryTap mounted '
      'before the screen reader turns on walks nothing above its marker '
      'until then, and joins with its action once semantics turns on',
      semanticsEnabled: false,
      (tester) async {
        expect(tester.binding.semanticsEnabled, isFalse);
        await tester.pumpWidget(
          _rootApp(
            _RootList(
              itemTransitionBuilder: (context, animation, child) =>
                  _DescribeCounter(child: child),
              item: (id) => StratumInkWell(
                onTap: _tapRow,
                onSecondaryTap: _secondaryTapRow,
                child: Text('Item $id'),
              ),
            ),
          ),
        );
        // One describe each, the SDK's own at attach
        // (`rendering/object.dart:2507@3.47.7`): no link walk ran.
        expect(_DescribeCounter.describes, 5, reason: 'semantics off');

        final handle = tester.ensureSemantics();
        await tester.pump();
        // The first flush links; the link lands one frame later.
        await tester.pump();
        _expectSecondaryJoined(tester, carriers: 5);
        handle.dispose();
      },
    );

    testWidgets('a linked root whose '
        'excludeFromSemantics turns on takes its secondary-tap action off '
        "the item's stop in that frame, and joins again once it turns off", (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? ValueListenableBuilder<bool>(
                    valueListenable: _rowExcluded,
                    builder: (context, excluded, _) => StratumInkWell(
                      onTap: _tapRow,
                      onSecondaryTap: _secondaryTapRow,
                      excludeFromSemantics: excluded,
                      child: const Text('Item 2'),
                    ),
                  )
                : StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
          ),
        ),
      );
      await tester.pump();
      _expectSecondaryJoined(tester, reason: 'mount');

      _rowExcluded.value = true;
      await tester.pump();
      expect(
        _liveNodesWithAction(tester, _secondaryLabel),
        isEmpty,
        reason: 'the frame it is excluded',
      );

      _rowExcluded.value = false;
      await tester.pump();
      _expectSecondarySplit(tester, reason: 'the frame it is back');
      await tester.pump();
      _expectSecondaryJoined(tester, reason: 'back');
      handle.dispose();
    });

    testWidgets('of two surfaces with onSecondaryTap '
        "in one row only the root's action joins the item's stop; the inner "
        'one keeps its own node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? const StratumInkWell(
                    onTap: _tapRow,
                    onSecondaryTap: _secondaryTapRow,
                    child: RowLayout(
                      children: [
                        Text('Item 2'),
                        StratumInkWell(
                          onTap: _tapDelete,
                          onSecondaryTap: _tapDelete,
                          secondaryTapSemanticsLabel: 'Delete options',
                          child: Text('Delete 2'),
                        ),
                      ],
                    ),
                  )
                : StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
          ),
        ),
      );
      await tester.pump();
      _expectSecondaryJoined(tester);
      final inner = _liveNodesWithAction(tester, 'Delete options');
      expect(inner.map((node) => node.label), ['Delete 2']);
      expect(_rootMoves(inner.single.getSemanticsData()), isEmpty);
      _rootMove(inner.single, 'Delete options');
      _rootMove(_liveRootNode(tester, 'Item 2'), _secondaryLabel);
      expect(_rootLog, ['delete', 'secondary']);
      handle.dispose();
    });

    testWidgets('a root with '
        'onSecondaryTap moved by a drag keeps its secondary-tap action on '
        "the item's stop", (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => StratumInkWell(
              onTap: _tapRow,
              onSecondaryTap: _secondaryTapRow,
              child: Text('Item $id'),
            ),
          ),
        ),
      );
      await tester.pump();
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Item 2')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      for (var step = 0; step < 5; step += 1) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_rootIds(tester), [0, 1, 3, 2, 4]);
      _expectSecondaryJoined(tester, carriers: 5);
      _rootMove(_liveRootNode(tester, 'Item 2'), _secondaryLabel);
      expect(_rootLog, ['secondary']);
      handle.dispose();
    });

    testWidgets('a root with '
        'onSecondaryTap moved by moveItem keeps its secondary-tap action on '
        "the item's stop", (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            itemsController: ReorderableItemsController(),
            item: (id) => StratumInkWell(
              onTap: _tapRow,
              onSecondaryTap: _secondaryTapRow,
              child: Text('Item $id'),
            ),
          ),
        ),
      );
      await tester.pump();
      tester.state<_RootListState>(find.byType(_RootList)).move(2, 3);
      await tester.pumpAndSettle();
      expect(_rootIds(tester), [0, 1, 3, 2, 4]);
      _expectSecondaryJoined(tester, carriers: 5);
      _rootMove(_liveRootNode(tester, 'Item 2'), _secondaryLabel);
      expect(_rootLog, ['secondary']);
      handle.dispose();
    });

    testWidgets('relabeling a linked '
        "root's secondary tap at run time relabels the action on the item's "
        'stop in that frame, with no copy under the old label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? ValueListenableBuilder<String>(
                    valueListenable: _rowMenuLabel,
                    builder: (context, label, _) => StratumInkWell(
                      onTap: _tapRow,
                      onSecondaryTap: _secondaryTapRow,
                      secondaryTapSemanticsLabel: label,
                      child: const Text('Item 2'),
                    ),
                  )
                : StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
          ),
        ),
      );
      await tester.pump();
      final stop = _liveRootNode(tester, 'Item 2');
      expect(_liveNodesWithAction(tester, 'Row options'), [stop]);

      _rowMenuLabel.value = 'More';
      await tester.pump();
      final relabeled = _liveRootNode(tester, 'Item 2');
      expect(_shape(relabeled), _joined);
      expect(_liveNodesWithAction(tester, 'More'), [relabeled]);
      expect(_liveNodesWithAction(tester, 'Row options'), isEmpty);
      handle.dispose();
    });

    testWidgets("in Flutter's own "
        'ReorderableListView a root keeps its own node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _rootApp(
          ReorderableListView(
            onReorderItem: (_, _) {},
            children: [
              for (var id = 0; id < 5; id += 1)
                StratumInkWell(
                  key: ValueKey(id),
                  onTap: _tapRow,
                  child: Text('Item $id'),
                ),
            ],
          ),
        ),
      );
      expect(_shape(_rootNode(tester, 'Item 2')), _own);
      expect(
        _rootMoves(_rootNode(tester, 'Item 2').parent!.getSemanticsData()),
        hasLength(4),
      );
      handle.dispose();
    });

    final disabledLayers = ValueVariant<String>({
      'one disabled layer',
      'two stacked disabled layers',
    });
    testWidgets('<one disabled layer, two stacked disabled layers> over a '
        'root surface hide and flip the surface in every frame of a toggle', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final stacked =
          disabledLayers.currentValue == 'two stacked disabled layers';
      const off =
          'label=Item 2 tap=false button=true enabled=isFalse '
          'moves=4';
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? ValueListenableBuilder<bool>(
                    valueListenable: _tileDisabled,
                    builder: (context, disabled, _) => _Tile(
                      disabled: disabled,
                      child: stacked
                          ? const _Tile(
                              disabled: false,
                              child: StratumInkWell(
                                onTap: _tapRow,
                                child: Text('Item 2'),
                              ),
                            )
                          : const StratumInkWell(
                              onTap: _tapRow,
                              child: Text('Item 2'),
                            ),
                    ),
                  )
                : _Tile(
                    child: StratumInkWell(
                      onTap: _tapRow,
                      child: Text('Item $id'),
                    ),
                  ),
          ),
        ),
      );
      expect(_shape(_rootNode(tester, 'Item 2')), off);

      _tileDisabled.value = false;
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), _joined);
      // The enabled frame's joined node still runs the row's tap.
      final enabledNode = _rootNode(tester, 'Item 2');
      _rootLog.clear();
      enabledNode.owner!.performAction(enabledNode.id, SemanticsAction.tap);
      await tester.pump();
      expect(_rootLog, ['row']);

      _tileDisabled.value = true;
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), off);
      _rootMove(_rootNode(tester, 'Item 2'), 'Move up');
      await tester.pumpAndSettle();
      expect(_rootIds(tester), [0, 2, 1, 3, 4]);
      handle.dispose();
    }, variant: disabledLayers);

    testWidgets('a caller '
        'semantics label reads on the joined node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? const ContainerLayout(
                    semantics: SemanticsProperties(label: 'Row 2'),
                    interaction: Interaction(onTap: _tapRow),
                    child: SizedBox(width: 20, height: 20),
                  )
                : Text('Item $id'),
          ),
        ),
      );
      final node = tester.getSemantics(find.byKey(const ValueKey(2)));
      expect(
        node,
        isSemantics(label: 'Row 2', isButton: true, hasTapAction: true),
      );
      expect(_rootMoves(node.getSemanticsData()), hasLength(4));
      handle.dispose();
    });

    testWidgets('disable and '
        'relabel a root row at run time', (tester) async {
      final handle = tester.ensureSemantics();
      await _expectJoined(
        tester,
        (id) => id == 2
            ? ValueListenableBuilder<bool>(
                valueListenable: _rowDisabled,
                builder: (context, disabled, _) => ContainerLayout(
                  interaction: Interaction(onTap: _tapRow, disabled: disabled),
                  child: ValueListenableBuilder<String>(
                    valueListenable: _rowLabel,
                    builder: (context, label, _) => Text(label),
                  ),
                ),
              )
            : ContainerLayout(
                interaction: const Interaction(onTap: _tapRow),
                child: Text('Item $id'),
              ),
      );

      _rowLabel.value = 'Item 2b';
      await tester.pump();
      // The relabel is read by its new text.
      expect(
        _shape(_rootNode(tester, 'Item 2b')),
        'label=Item 2b tap=true button=true enabled=isTrue moves=4',
      );

      _rowDisabled.value = true;
      await tester.pump();
      expect(
        _shape(_rootNode(tester, 'Item 2b')),
        'label=Item 2b tap=false button=true enabled=isFalse moves=4',
      );

      _rowDisabled.value = false;
      await tester.pump();
      expect(
        _shape(_rootNode(tester, 'Item 2b')),
        'label=Item 2b tap=true button=true enabled=isTrue moves=4',
      );
      handle.dispose();
    });

    testWidgets('a horizontal '
        'list names the moves left and right', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            scrollDirection: Axis.horizontal,
            item: (id) =>
                StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
          ),
        ),
      );
      final node = _rootNode(tester, 'Item 2');
      expect(
        node,
        isSemantics(label: 'Item 2', isButton: true, hasTapAction: true),
      );
      expect(_rootMoves(node.getSemanticsData()).toSet(), {
        'Move to the start',
        'Move left',
        'Move right',
        'Move to the end',
      });
      handle.dispose();
    });

    testWidgets(''
        'a disabled base component with no tap surface at the item root '
        'joins the item node in every frame of a toggle', (tester) async {
      final handle = tester.ensureSemantics();
      const off = 'label=Item 2 tap=false button=false enabled=isFalse moves=4';
      const on = 'label=Item 2 tap=false button=false enabled=none moves=4';
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? ValueListenableBuilder<bool>(
                    valueListenable: _tileDisabled,
                    builder: (context, disabled, _) =>
                        _Tile(disabled: disabled, child: _row(id)),
                  )
                : _row(id),
          ),
        ),
      );
      expect(_shape(_rootNode(tester, 'Item 2')), off);
      expect(
        _shape(_rootNode(tester, 'Delete 2')),
        'label=Delete 2 tap=false button=true enabled=isFalse moves=0',
      );
      // The flag sits on the item's node, never on the list's.
      for (
        var node = _rootNode(tester, 'Item 2').parent;
        node != null;
        node = node.parent
      ) {
        expect(node.getSemanticsData().flagsCollection.isEnabled.name, 'none');
      }

      _tileDisabled.value = false;
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), on);
      expect(
        _shape(_rootNode(tester, 'Delete 2')),
        'label=Delete 2 tap=true button=true enabled=isTrue moves=0',
      );

      _tileDisabled.value = true;
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), off);
      _rootMove(_rootNode(tester, 'Item 2'), 'Move up');
      await tester.pumpAndSettle();
      expect(_rootIds(tester), [0, 2, 1, 3, 4]);
      handle.dispose();
    });

    testWidgets('a sibling beside a const '
        'surface flips the join within one frame', (tester) async {
      final handle = tester.ensureSemantics();
      Widget item(int id) =>
          id == 2 ? const _Sibling(surface: _constSurface) : Text('Item $id');
      await expectFlips(tester, item);
      handle.dispose();
    });

    testWidgets('a sibling beside a fresh '
        'surface flips the join within one frame', (tester) async {
      final handle = tester.ensureSemantics();
      Widget item(int id) => id == 2
          ? _Sibling(
              surface: () =>
                  StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
            )
          : Text('Item $id');
      await expectFlips(tester, item);
      handle.dispose();
    });

    testWidgets('a const surface read two '
        'frames after each change', (tester) async {
      final handle = tester.ensureSemantics();
      Widget item(int id) =>
          id == 2 ? const _Sibling(surface: _constSurface) : Text('Item $id');
      // Each shape still holds a frame later than the sibling reads it, with
      // no further flip back.
      await expectFlips(tester, item, frames: 2);
      handle.dispose();
    });

    testWidgets('an inner control keeps its '
        'node id across each flip', (tester) async {
      final handle = tester.ensureSemantics();
      Widget item(int id) => id == 2
          ? _Sibling(
              surface: () => ContainerLayout(
                interaction: const Interaction(onTap: _tapRow),
                child: _row(2),
              ),
            )
          : Text('Item $id');
      await tester.pumpWidget(_rootApp(_RootList(item: item)));
      await tester.pump();
      final id0 = _rootNode(tester, 'Delete 2').id;
      expect(_shape(_rootNode(tester, 'Item 2')), _joined);

      _extra.value = true;
      await tester.pump();
      expect(_rootNode(tester, 'Delete 2').id, id0);
      await tester.pump();
      expect(_rootNode(tester, 'Delete 2').id, id0);
      expect(_shape(_rootNode(tester, 'Item 2')), _own);

      _extra.value = false;
      await tester.pump();
      expect(_rootNode(tester, 'Delete 2').id, id0);
      await tester.pump();
      expect(_rootNode(tester, 'Delete 2').id, id0);
      expect(_shape(_rootNode(tester, 'Item 2')), _joined);

      expect(
        _shape(_rootNode(tester, 'Delete 2')),
        'label=Delete 2 tap=true button=true enabled=isTrue moves=0',
      );
      handle.dispose();
    });

    testWidgets('inside the one-frame window a '
        "tappable sibling's label may read with the row, and its tap "
        'never joins the row node', (tester) async {
      final handle = tester.ensureSemantics();
      Widget item(int id) => id == 2
          ? _Sibling(
              surface: _constSurface,
              extra: GestureDetector(
                onTap: _tapExtra,
                child: const Text('Extra'),
              ),
            )
          : Text('Item $id');
      await tester.pumpWidget(_rootApp(_RootList(item: item)));
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), _joined);

      _extra.value = true;
      await tester.pump();
      final windowRow = _rootNode(tester, 'Item 2');
      expect(
        windowRow.getSemanticsData().label,
        anyOf('Item 2', 'Item 2\nExtra'),
      );
      final windowExtra = _rootNode(tester, 'Extra');
      expect(identical(windowRow, windowExtra), isFalse);
      _rootLog.clear();
      windowRow.owner!.performAction(windowRow.id, SemanticsAction.tap);
      windowExtra.owner!.performAction(windowExtra.id, SemanticsAction.tap);
      expect(_rootLog, ['row', 'extra']);

      await tester.pump();
      final itemNode = _rootNode(tester, 'Item 2');
      expect(_shape(itemNode), _own);
      final extraNode = itemNode.parent!;
      expect(identical(extraNode, itemNode), isFalse);
      // Self-verifying: the lookup must land on the node that actually
      // merged Extra's label, never pass on another ancestor.
      expect(extraNode.getSemanticsData().label, contains('Extra'));
      expect(_rootMoves(extraNode.getSemanticsData()), hasLength(4));
      _rootLog.clear();
      extraNode.owner!.performAction(extraNode.id, SemanticsAction.tap);
      expect(_rootLog, ['extra']);

      _extra.value = false;
      await tester.pump();
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), _joined);
      handle.dispose();
    });

    testWidgets('a moving Dismissible reads as '
        'two stops and joins again at rest', (tester) async {
      final handle = tester.ensureSemantics();
      Widget item(int id) => id == 2
          ? const Dismissible(
              key: ValueKey('d2'),
              background: ColoredBox(color: red),
              child: StratumInkWell(onTap: _tapRow, child: Text('Item 2')),
            )
          : StratumInkWell(onTap: _tapRow, child: Text('Item $id'));
      await tester.pumpWidget(_rootApp(_RootList(item: item)));
      expect(_shape(_rootNode(tester, 'Item 2')), _joined);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Item 2')),
      );
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), _own);
      expect(
        _rootMoves(_rootNode(tester, 'Item 2').parent!.getSemanticsData()),
        hasLength(4),
      );

      await gesture.up();
      await tester.pumpAndSettle();
      await tester.pump();
      // Limit tripwire, not a loosened pin: a Dismissible keeps its
      // background child after a snap-back
      // (`widgets/dismissible.dart:539-545@3.47.7`), so the row stays
      // split at rest; flips to `_joined` if Flutter rebuilds it; owner
      // ruling pending.
      expect(_shape(_rootNode(tester, 'Item 2')), _own);
      handle.dispose();
    });

    testWidgets('a disabled base '
        'component at the root flips with its surface on a sibling add '
        'and remove', (tester) async {
      final handle = tester.ensureSemantics();
      const mount =
          'label=Item 2 tap=false button=true enabled=isFalse moves=4';
      const added =
          'label=Item 2 tap=false button=true enabled=isFalse moves=0';
      Widget item(int id) => id == 2
          ? _Sibling(
              surface: () => const _Tile(
                disabled: true,
                child: StratumInkWell(onTap: _tapRow, child: Text('Item 2')),
              ),
            )
          : Text('Item $id');
      await tester.pumpWidget(_rootApp(_RootList(item: item)));
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), mount);

      _extra.value = true;
      await tester.pump();
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), added);
      expect(
        _rootMoves(_rootNode(tester, 'Extra').getSemanticsData()),
        hasLength(4),
      );

      _extra.value = false;
      await tester.pump();
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), mount);
      handle.dispose();
    });

    testWidgets('removing a root row exits with no '
        'assert and the rows beside it stay joined', (tester) async {
      final handle = tester.ensureSemantics();
      final itemsController = ReorderableItemsController();
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            itemsController: itemsController,
            item: (id) =>
                StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
          ),
        ),
      );
      tester.state<_RootListState>(find.byType(_RootList)).remove(2);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Item 2'), findsNothing);
      expect(
        _shape(_rootNode(tester, 'Item 3')),
        'label=Item 3 tap=true button=true enabled=isTrue moves=4',
      );
      handle.dispose();
    });

    testWidgets('a '
        'ReorderableListViewLayout nested inside a row of another one keeps '
        'the outer and inner rows each joined to their own item root', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final innerIds = [0, 1];
      Widget inner() => SizedBox(
        height: 60,
        child: ReorderableListViewLayout.builder(
          itemExtent: 24,
          itemCount: innerIds.length,
          onReorderItem: (from, to) =>
              innerIds.insert(to, innerIds.removeAt(from)),
          itemBuilder: (context, index) => KeyedSubtree(
            key: ValueKey('inner${innerIds[index]}'),
            child: StratumInkWell(
              onTap: _tapInner,
              child: Text('Inner ${innerIds[index]}'),
            ),
          ),
        ),
      );
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? StratumInkWell(
                    onTap: _tapRow,
                    child: ColumnLayout(
                      mainAxisSize: MainAxisSize.min,
                      children: [const Text('Item 2'), inner()],
                    ),
                  )
                : Text('Item $id'),
          ),
        ),
      );
      expect(_shape(_rootNode(tester, 'Item 2')), _joined);
      expect(
        _rootNode(tester, 'Inner 0'),
        isSemantics(label: 'Inner 0', isButton: true, hasTapAction: true),
      );
      expect(
        _rootNode(tester, 'Inner 1'),
        isSemantics(label: 'Inner 1', isButton: true, hasTapAction: true),
      );
      _rootLog.clear();
      await tester.tap(find.text('Inner 0'));
      await tester.pump();
      expect(_rootLog, ['inner']);
      final rowNode = _rootNode(tester, 'Item 2');
      rowNode.owner!.performAction(rowNode.id, SemanticsAction.tap);
      await tester.pump();
      expect(_rootLog, ['inner', 'row']);
      handle.dispose();
    });

    testWidgets('removing a root row while its '
        'flip is still pending from the same frame throws no assert', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final itemsController = ReorderableItemsController();
      Widget item(int id) => id == 2
          ? const _Sibling(surface: _constSurface)
          : StratumInkWell(onTap: _tapRow, child: Text('Item $id'));
      await tester.pumpWidget(
        _rootApp(_RootList(itemsController: itemsController, item: item)),
      );
      // _Sibling's ValueListenableBuilder settles one frame after mount,
      // as expectFlips's own settle() already accounts for.
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), _joined);

      _extra.value = true;
      tester.state<_RootListState>(find.byType(_RootList)).remove(2);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Item 2'), findsNothing);
      expect(
        _shape(_rootNode(tester, 'Item 3')),
        'label=Item 3 tap=true button=true enabled=isTrue moves=4',
      );
      handle.dispose();
    });

    testWidgets('a root '
        'surface that swaps widget type across a rebuild still joins once a '
        'surface is back', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? ValueListenableBuilder<int>(
                    valueListenable: _rootShape,
                    builder: (context, shape, _) => shape == 1
                        ? const Text('Item 2')
                        : const StratumInkWell(
                            onTap: _tapRow,
                            child: Text('Item 2'),
                          ),
                  )
                : Text('Item $id'),
          ),
        ),
      );
      expect(_shape(_rootNode(tester, 'Item 2')), _joined);

      _rootShape.value = 1;
      await tester.pump();
      expect(
        _shape(_rootNode(tester, 'Item 2')),
        'label=Item 2 tap=false button=false enabled=none moves=4',
      );

      _rootShape.value = 2;
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), _joined);
      final node = _rootNode(tester, 'Item 2');
      _rootLog.clear();
      node.owner!.performAction(node.id, SemanticsAction.tap);
      await tester.pump();
      expect(_rootLog, ['row']);
      handle.dispose();
    });

    final callbackOnlys = ValueVariant<String>({'onHover', 'onFocusChange'});
    testWidgets('a disabled base component over a root surface with only '
        '<onHover, onFocusChange> reads disabled in every frame of a '
        'toggle', (tester) async {
      final handle = tester.ensureSemantics();
      final interaction = callbackOnlys.currentValue == 'onHover'
          ? Interaction(onHover: (_) {})
          : Interaction(onFocusChange: (_) {});
      const off = 'label=Item 2 tap=false button=false enabled=isFalse moves=4';
      const on = 'label=Item 2 tap=false button=false enabled=none moves=4';
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? ValueListenableBuilder<bool>(
                    valueListenable: _tileDisabled,
                    builder: (context, disabled, _) => _Tile(
                      disabled: disabled,
                      child: ContainerLayout(
                        interaction: interaction,
                        child: const Text('Item 2'),
                      ),
                    ),
                  )
                : _Tile(child: Text('Item $id')),
          ),
        ),
      );
      expect(_shape(_rootNode(tester, 'Item 2')), off);

      _tileDisabled.value = false;
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), on);

      _tileDisabled.value = true;
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), off);
      handle.dispose();
    }, variant: callbackOnlys);

    testWidgets('mounted before the '
        'screen reader turns on reads disabled once semantics turns on', (
      tester,
    ) async {
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? const _Tile(
                    disabled: true,
                    child: StratumInkWell(
                      onTap: _tapRow,
                      child: Text('Item 2'),
                    ),
                  )
                : _Tile(
                    child: StratumInkWell(
                      onTap: _tapRow,
                      child: Text('Item $id'),
                    ),
                  ),
          ),
        ),
      );
      final handle = tester.ensureSemantics();
      await tester.pump();
      await tester.pump();
      expect(
        _shape(_rootNode(tester, 'Item 2')),
        'label=Item 2 tap=false button=true enabled=isFalse moves=4',
      );
      handle.dispose();
    });

    testWidgets('mounted before '
        'the screen reader turns on still joins once semantics turns on', (
      tester,
    ) async {
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) =>
                StratumInkWell(onTap: _tapRow, child: Text('Item $id')),
          ),
        ),
      );
      final handle = tester.ensureSemantics();
      await tester.pump();
      await tester.pump();
      expect(_shape(_rootNode(tester, 'Item 2')), _joined);
      handle.dispose();
    });

    testWidgets('an app GlobalKey '
        'moving a root surface from one live item to another still joins', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final target = ValueNotifier<int>(2);
      final movingKey = GlobalKey(debugLabel: 'm1 moving surface');
      Widget moving() => KeyedSubtree(
        key: movingKey,
        child: const StratumInkWell(onTap: _tapRow, child: Text('Moving')),
      );
      Widget item(int id) => (id == 2 || id == 3)
          ? ValueListenableBuilder<int>(
              valueListenable: target,
              builder: (context, current, _) =>
                  id == current ? moving() : Text('Item $id'),
            )
          : Text('Item $id');
      await tester.pumpWidget(_rootApp(_RootList(item: item)));
      expect(
        _shape(_rootNode(tester, 'Moving')),
        'label=Moving tap=true button=true enabled=isTrue moves=4',
      );

      target.value = 3;
      await tester.pump();
      expect(
        _shape(_rootNode(tester, 'Moving')),
        'label=Moving tap=true button=true enabled=isTrue moves=4',
      );
      // The flip the marker scheduled lands one frame later.
      await tester.pump();
      expect(
        _shape(_rootNode(tester, 'Moving')),
        'label=Moving tap=true button=true enabled=isTrue moves=4',
      );
      handle.dispose();
    });

    testWidgets('a run-time '
        'activation toggle under a disabled base component re-flags the '
        'pass node', (tester) async {
      final handle = tester.ensureSemantics();
      final tap = ValueNotifier<bool>(false);
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => id == 2
                ? _Tile(
                    disabled: true,
                    child: ValueListenableBuilder<bool>(
                      valueListenable: tap,
                      builder: (context, canTap, _) => ContainerLayout(
                        interaction: Interaction(
                          onHover: (_) {},
                          onTap: canTap ? _tapRow : null,
                        ),
                        child: const Text('Item 2'),
                      ),
                    ),
                  )
                : _Tile(child: Text('Item $id')),
          ),
        ),
      );
      expect(
        _shape(_rootNode(tester, 'Item 2')),
        'label=Item 2 tap=false button=false enabled=isFalse moves=4',
      );

      tap.value = true;
      await tester.pump();
      await tester.pump();
      expect(
        _shape(_liveRootNode(tester, 'Item 2')),
        'label=Item 2 tap=false button=true enabled=isFalse moves=4',
      );

      tap.value = false;
      await tester.pump();
      await tester.pump();
      expect(
        _shape(_liveRootNode(tester, 'Item 2')),
        'label=Item 2 tap=false button=false enabled=isFalse moves=4',
      );
      handle.dispose();
    });
  });

  group('ReorderableListViewLayout root row activation keys', () {
    tearDown(() {
      _rootLog.clear();
      _RootListState.ids = [0, 1, 2, 3, 4];
    });

    testWidgets('space and enter on a focused root row run its tap once on '
        'key up and move nothing', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _rootApp(
          _RootList(
            item: (id) => StratumInkWell(
              onTap: _tapRow,
              focusNode: id == 2 ? node : null,
              child: Text('Item $id'),
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      expect(node.hasPrimaryFocus, isTrue);

      for (final key in [LogicalKeyboardKey.space, LogicalKeyboardKey.enter]) {
        _rootLog.clear();
        await tester.sendKeyDownEvent(key);
        expect(_rootLog, isEmpty);
        await tester.sendKeyUpEvent(key);
        await tester.pumpAndSettle();
        expect(_rootLog, ['row']);
        expect(_rootIds(tester), [0, 1, 2, 3, 4]);
      }
    });

    final aloneRows = <String, StratumInkWell Function(FocusNode)>{
      'double-tap': (node) => StratumInkWell(
        onDoubleTap: _tapRow,
        focusNode: node,
        child: const Text('Item 2'),
      ),
      'long-press': (node) => StratumInkWell(
        onLongPress: _tapRow,
        focusNode: node,
        child: const Text('Item 2'),
      ),
    };

    for (final entry in aloneRows.entries) {
      testWidgets('a root row with only a ${entry.key} callback reads at one '
          'stop, and the semantic tap and enter run it once', (tester) async {
        final handle = tester.ensureSemantics();
        final node = FocusNode();
        addTearDown(node.dispose);
        await tester.pumpWidget(
          _rootApp(
            _RootList(
              item: (id) => id == 2
                  ? entry.value(node)
                  : StratumInkWell(child: Text('Item $id')),
            ),
          ),
        );

        expect(find.semantics.byLabel('Item 2').evaluate(), hasLength(1));
        expect(
          _shape(_rootNode(tester, 'Item 2')),
          'label=Item 2 tap=true button=true enabled=isTrue moves=4',
        );

        final row = _rootNode(tester, 'Item 2');
        row.owner!.performAction(row.id, SemanticsAction.tap);
        await tester.pump();
        expect(_rootLog, ['row']);

        _rootLog.clear();
        node.requestFocus();
        await tester.pump();
        await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
        expect(_rootLog, isEmpty);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(_rootLog, ['row']);
        handle.dispose();
      });
    }
  });
}
