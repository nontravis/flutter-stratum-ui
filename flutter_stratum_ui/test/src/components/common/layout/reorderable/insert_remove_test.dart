import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show
        ContainerLayer,
        Layer,
        RenderRepaintBoundary,
        RenderSliverMultiBoxAdaptor,
        SliverLayoutDimensions;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/reorder_handle/reorder_handle.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../fakes/fake_stratum_theme.dart';
import 'reorderable_test_helpers.dart';

/// Half the reverse duration of [theme]'s `normal` level, as the list
/// reads it: a remove's midpoint.
Duration _halfReverse(StratumThemeData theme) {
  final normal = theme.animation.normal;
  return (normal.reverseDuration ?? normal.duration ?? Duration.zero) ~/ 2;
}

/// The ids among [ids] in the order the list composites them, back to
/// front: each item paints into its own repaint boundary, so the
/// order of those layers is its paint order.
List<int> _compositeOrder(WidgetTester tester, List<int> ids) {
  final byLayer = <Layer, int>{};
  for (final id in ids) {
    RenderObject? node = tester.renderObject(
      find.byKey(ValueKey(id), skipOffstage: false),
    );
    while (node != null && node is! RenderRepaintBoundary) {
      node = node.parent;
    }
    final layer = node?.debugLayer;
    if (layer != null) byLayer[layer] = id;
  }
  final order = <int>[];
  void visit(Layer layer) {
    final id = byLayer[layer];
    if (id != null) order.add(id);
    if (layer is ContainerLayer) {
      for (
        var child = layer.firstChild;
        child != null;
        child = child.nextSibling
      ) {
        visit(child);
      }
    }
  }

  visit(tester.binding.renderViews.first.debugLayer!);
  return order;
}

/// Whether a node labeled [label] sits in the live semantics tree, walked
/// from the root. `find.bySemanticsLabel` reads `RenderObject.debugSemantics`
/// instead, which keeps a stale node once its subtree stops rebuilding
/// (`ExcludeSemantics`), so it answers the landing frame only.
bool _liveSemanticsLabel(WidgetTester tester, String label) {
  var found = false;
  bool visit(SemanticsNode node) {
    if (node.label == label) found = true;
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

/// A layout of a shrink-wrapped list.
enum _ShrinkWrapLayout {
  vertical(Axis.vertical, reverse: false),
  reversed(Axis.vertical, reverse: true),
  horizontal(Axis.horizontal, reverse: false);

  new(this.axis, {required this.reverse});

  final Axis axis;
  final bool reverse;
}

/// A shrink-wrapped [layout] whose fixed extent [extent] names.
class _ShrinkWrapCase {
  const new(this.layout, this.extent);

  final _ShrinkWrapLayout layout;
  final String extent;

  @override
  String toString() => '${layout.name}, $extent';
}

/// A layout of a long list a focused item returns into.
enum _ReturnLayout {
  vertical(Axis.vertical, TextDirection.ltr, reverse: false),
  reversed(Axis.vertical, TextDirection.ltr, reverse: true),
  horizontal(Axis.horizontal, TextDirection.ltr, reverse: false),
  horizontalRtl(Axis.horizontal, TextDirection.rtl, reverse: false);

  new(this.axis, this.textDirection, {required this.reverse});

  final Axis axis;
  final TextDirection textDirection;
  final bool reverse;
}

/// A focused item put back at [slot] of a list laid out as [layout].
class _UnbuiltReturn {
  const new(this.layout, this.slot);

  final _ReturnLayout layout;
  final int slot;

  @override
  String toString() => '${layout.name}, slot $slot';
}

void main() {
  void insertAndRemoveTests() {
    testWidgets('an out-of-range index fails a debug assert', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 3, itemsController: controller)),
      );

      expect(() => controller.insertItem(4), throwsAssertionError);
      expect(() => controller.insertItem(-1), throwsAssertionError);
      expect(() => controller.removeItem(3), throwsAssertionError);
      expect(() => controller.removeItem(-1), throwsAssertionError);
      await tester.pump();
      expect(harnessOf(tester).ids, [0, 1, 2]);
    });

    testWidgets('one controller on two lists at once fails a debug '
        'assert', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Column(
            children: [
              Expanded(child: Harness(count: 2, itemsController: controller)),
              Expanded(child: Harness(count: 2, itemsController: controller)),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('a call on a controller attached to no list fails a '
        'debug assert', (tester) async {
      final controller = ReorderableItemsController();
      expect(() => controller.insertItem(0), throwsAssertionError);
      expect(() => controller.removeItem(0), throwsAssertionError);

      await tester.pumpWidget(
        app(Harness(count: 2, itemsController: controller)),
      );
      await tester.pumpWidget(app(const SizedBox()));

      expect(() => controller.insertItem(0), throwsAssertionError);
    });

    testWidgets('a controller handed to another list detaches from the '
        'first', (tester) async {
      final first = ReorderableItemsController();
      final second = ReorderableItemsController();
      await tester.pumpWidget(app(Harness(count: 3, itemsController: first)));
      await tester.pumpWidget(app(Harness(count: 3, itemsController: second)));

      expect(() => first.insertItem(0), throwsAssertionError);
      harnessOf(tester).insert(0, 9);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids, [9, 0, 1, 2]);
    });

    testWidgets('without an itemsController an added item shows at once', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 3)));

      harnessOf(tester).insertData(1, 9);
      await tester.pump();

      expect(offsetBetween(tester, 0, 1), 80);
      // At rest every item sits inside a completed transition.
      expect(runningTransitions(tester), isEmpty);
    });

    testWidgets('an added item grows into its slot and fades in over the '
        'normal level', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(count: 3, itemsController: controller),
          theme: normalTheme(const Duration(milliseconds: 250)),
        ),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).insert(1, 9);
      await tester.pump();
      expect(offsetBetween(tester, 0, 1), 40);
      expect(opacity(tester, 9), 0);

      await tester.pump(const Duration(milliseconds: 125));
      expect(offsetBetween(tester, 0, 1), moreOrLessEquals(40 + 40 * mid));
      expect(opacity(tester, 9), moreOrLessEquals(mid));

      await tester.pump(const Duration(milliseconds: 125));
      expect(offsetBetween(tester, 0, 1), 80);
      await tester.pumpAndSettle();
      // At rest every item sits inside a completed transition.
      expect(runningTransitions(tester), isEmpty);
    });

    testWidgets('a removed item shrinks and fades out while its gap closes', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller), theme: theme),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).remove(2);
      await tester.pump();
      expect(offsetBetween(tester, 1, 3), 80);
      expect(opacity(tester, 2), 1);

      await tester.pump(_halfReverse(theme));
      expect(offsetBetween(tester, 1, 3), moreOrLessEquals(40 + 40 * mid));
      expect(opacity(tester, 2), moreOrLessEquals(mid));

      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(2)), findsNothing);
      expect(offsetBetween(tester, 1, 3), 40);
      expect(harnessOf(tester).ids, [0, 1, 3, 4]);
    });

    testWidgets('an insert or a remove the app defers from inside a '
        'build to after the frame animates as calls made outside', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      final mid = Curves.easeInOutSine.transform(0.5);
      // Which deferred call the next build schedules: the insert from the
      // first build, the remove once the test asks for it after the
      // insert has settled.
      var deferredInsert = false;
      var deferredRemove = false;
      Widget buildApp() => app(
        Harness(
          count: 3,
          itemsController: controller,
          onItemBuild: (context) {
            if (!deferredInsert) {
              deferredInsert = true;
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => harnessOf(tester).insert(1, 9),
              );
            } else if (deferredRemove) {
              deferredRemove = false;
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => harnessOf(tester).remove(2),
              );
            }
          },
        ),
        theme: theme,
      );
      await tester.pumpWidget(buildApp());

      // The deferred insert ran after the first frame, with its data
      // change, and then grew and faded in as an outside call does.
      await tester.pump();
      expect(offsetBetween(tester, 0, 1), 40);
      expect(opacity(tester, 9), 0);

      await tester.pump(const Duration(milliseconds: 125));
      expect(offsetBetween(tester, 0, 1), moreOrLessEquals(40 + 40 * mid));
      expect(opacity(tester, 9), moreOrLessEquals(mid));

      await tester.pumpAndSettle();
      expect(harnessOf(tester).ids, [0, 9, 1, 2]);

      // A later build defers a remove the same way; ids now hold
      // [0, 9, 1, 2], so index 2 is item 1, between items 9 and 2.
      deferredRemove = true;
      await tester.pumpWidget(buildApp());
      await tester.pump();
      expect(offsetBetween(tester, 9, 2), 80);
      expect(opacity(tester, 1), 1);

      await tester.pump(_halfReverse(theme));
      expect(offsetBetween(tester, 9, 2), moreOrLessEquals(40 + 40 * mid));
      expect(opacity(tester, 1), moreOrLessEquals(mid));

      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(1)), findsNothing);
      expect(offsetBetween(tester, 9, 2), 40);
      expect(harnessOf(tester).ids, [0, 9, 2]);
    });

    testWidgets("insert and remove take the theme's normal level", (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 3, itemsController: controller)),
      );

      harnessOf(tester).insert(1, 9);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 199));
      expect(opacity(tester, 9), lessThan(1));
      await tester.pump(const Duration(milliseconds: 1));
      expect(opacity(tester, 9), 1);
      await tester.pumpAndSettle();

      harnessOf(tester).remove(1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 127));
      expect(opacity(tester, 9), greaterThan(0));
      await tester.pump(const Duration(milliseconds: 1));
      expect(opacity(tester, 9), 0);
      await tester.pumpAndSettle();
    });

    testWidgets('a removed item keeps the look and State it had at '
        'removeItem', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final state = itemState(tester, 2)..expanded = true;

      harnessOf(tester).remove(2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('2'), findsOneWidget);
      expect(identical(itemState(tester, 2), state), isTrue);
      expect(state.expanded, isTrue);
      await tester.pumpAndSettle();
      expect(find.text('2'), findsNothing);
    });

    testWidgets('a removeItem builder replaces the look', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      harnessOf(tester).remove(
        2,
        builder: (context) => const SizedBox(
          key: ValueKey('gone'),
          height: 40,
          child: Text('gone'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('gone'), findsOneWidget);
      expect(find.text('2'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('gone'), findsNothing);
    });

    testWidgets('adding back the key of a leaving item ends its old copy at '
        'once, and the new item takes the State', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final state = itemState(tester, 2);

      harnessOf(tester).remove(2);
      await tester.pump();
      harnessOf(tester).insert(0, 2);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('2', skipOffstage: false), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);
      expect(harnessOf(tester).ids, [2, 0, 1, 3, 4]);
      expect(identical(itemState(tester, 2), state), isTrue);
    });

    testWidgets('a list unmounted mid-animation leaves no running ticker', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      harnessOf(tester)
        ..insert(0, 9)
        ..remove(3);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpWidget(app(const SizedBox()));

      expect(tester.takeException(), isNull);
    });

    testWidgets('a count change with no call ends the running '
        'animations and shows the data at once', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      harnessOf(tester).remove(2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('2'), findsOneWidget);

      harnessOf(tester).insertData(0, 9);
      await tester.pump();
      expect(find.text('2'), findsNothing);
      expect(offsetBetween(tester, 9, 0), 40);
      // At rest every item sits inside a completed transition.
      expect(runningTransitions(tester), isEmpty);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('calls in one turn take indices of the data the calls '
        'before them left', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      harnessOf(tester)
        ..remove(1)
        ..remove(2)
        ..insert(0, 9);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('1'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(harnessOf(tester).ids, [9, 0, 2, 4]);
      await tester.pumpAndSettle();
      expect(find.text('1'), findsNothing);
      expect(find.text('3'), findsNothing);
    });

    testWidgets('removing an item still growing in shrinks it from where it '
        'stands', (tester) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(Harness(count: 3, itemsController: controller), theme: theme),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).insert(1, 9);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      final grown = offsetBetween(tester, 0, 1) - 40;
      expect(grown, moreOrLessEquals(40 * mid));

      harnessOf(tester).remove(1);
      await tester.pump();
      expect(offsetBetween(tester, 0, 1) - 40, moreOrLessEquals(grown));
      await tester.pump(_halfReverse(theme));
      expect(offsetBetween(tester, 0, 1), 40);
      await tester.pumpAndSettle();
      expect(find.text('9'), findsNothing);
    });

    testWidgets('the last item left in a list shrinks out too', (tester) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(Harness(count: 1, itemsController: controller), theme: theme),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).remove(0);
      await tester.pump();
      expect(sizeBox(tester, 0).size.height, 40);
      await tester.pump(_halfReverse(theme));
      expect(find.text('0'), findsOneWidget);
      expect(sizeBox(tester, 0).size.height, moreOrLessEquals(40 * mid));

      await tester.pumpAndSettle();
      expect(find.text('0'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a horizontal list shrinks a removed item along its width', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(
          Harness(count: 4, axis: Axis.horizontal, itemsController: controller),
          theme: theme,
        ),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).remove(1);
      await tester.pump();
      await tester.pump(_halfReverse(theme));

      final left = tester.getTopLeft(find.byKey(const ValueKey(0))).dx;
      final right = tester.getTopLeft(find.byKey(const ValueKey(2))).dx;
      expect(right - left, moreOrLessEquals(40 + 40 * mid));
      await tester.pumpAndSettle();
    });

    testWidgets('items removed bottom-up in two turns leave in list order', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      harnessOf(tester).remove(2);
      await tester.pump();
      harnessOf(tester).remove(1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));

      expect(offsetBetween(tester, 1, 2), greaterThan(0));
      expect(offsetBetween(tester, 2, 3), greaterThan(0));
      await tester.pumpAndSettle();
      expect(harnessOf(tester).ids, [0, 3, 4]);
    });

    testWidgets('items removed bottom-up in one turn leave in list order', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      harnessOf(tester)
        ..remove(2)
        ..remove(1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));

      expect(offsetBetween(tester, 1, 2), greaterThan(0));
      expect(offsetBetween(tester, 2, 3), greaterThan(0));
      await tester.pumpAndSettle();
      expect(harnessOf(tester).ids, [0, 3, 4]);
    });

    testWidgets("an item added at a leaving item's gap in a later turn "
        'lands after it', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      harnessOf(tester).remove(2);
      await tester.pump();
      harnessOf(tester).insert(2, 9);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(offsetBetween(tester, 2, 9), greaterThan(0));
      expect(offsetBetween(tester, 9, 3), greaterThan(0));
      await tester.pumpAndSettle();
      expect(harnessOf(tester).ids, [0, 1, 9, 3, 4]);
    });

    testWidgets("reduced motion: under the app's reduced motion the gap closes "
        'at once and the removed item fades out', (tester) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: Harness(count: 5, itemsController: controller),
            ),
          ),
          theme: theme,
        ),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).remove(2);
      await tester.pump();
      expect(offsetBetween(tester, 1, 3), 40);
      await tester.pump(_halfReverse(theme));
      expect(offsetBetween(tester, 1, 3), 40);
      expect(opacity(tester, 2), moreOrLessEquals(mid));

      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(2)), findsNothing);
    });

    testWidgets("reduced motion: under the platform's reduced motion an "
        'added item takes its size at once and fades in', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(count: 3, itemsController: controller),
          theme: normalTheme(const Duration(milliseconds: 250)),
        ),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).insert(1, 9);
      await tester.pump();
      expect(offsetBetween(tester, 0, 1), 80);
      expect(opacity(tester, 9), 0);
      await tester.pump(const Duration(milliseconds: 125));
      expect(opacity(tester, 9), moreOrLessEquals(mid));

      await tester.pumpAndSettle();
    });

    testWidgets('an itemTransitionBuilder replaces the size and fade on '
        'insert and remove', (tester) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      Animation<double>? received;
      await tester.pumpWidget(
        app(
          Harness(
            count: 3,
            itemsController: controller,
            itemTransitionBuilder: (context, animation, child) {
              // The builder wraps every item, at rest with a
              // completed animation; the entering or leaving one runs.
              if (animation != kAlwaysCompleteAnimation) received = animation;
              return ScaleTransition(scale: animation, child: child);
            },
          ),
          theme: theme,
        ),
      );
      final mid = Curves.easeInOutSine.transform(0.5);
      // A subtype counts: the built-in fade is one of FadeTransition.
      Finder inList<T extends Widget>() => find.descendant(
        of: reorderSliver(),
        matching: find.byWidgetPredicate((widget) => widget is T),
      );
      // The caller's own transition around the item that moves.
      final running = find.descendant(
        of: reorderSliver(),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ScaleTransition &&
              widget.scale != kAlwaysCompleteAnimation,
        ),
      );
      // The extent of the box around the caller's transition: no size of
      // the list's own grows or shrinks the item inside it.
      double callerBox() =>
          (tester.renderObject(running).parent! as RenderBox).size.height;

      harnessOf(tester).insert(1, 9);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      expect(running, findsOneWidget);
      expect(inList<FadeTransition>(), findsNothing);
      expect(callerBox(), 40);
      expect(offsetBetween(tester, 0, 1), 80);
      expect(received!.value, moreOrLessEquals(mid));
      await tester.pumpAndSettle();

      harnessOf(tester).remove(1);
      await tester.pump();
      expect(received!.value, 1);
      await tester.pump(_halfReverse(theme));
      expect(running, findsOneWidget);
      expect(callerBox(), 40);
      expect(received!.value, moreOrLessEquals(mid));
      await tester.pumpAndSettle();
    });

    testWidgets('under reduced motion an itemTransitionBuilder gets the '
        'animation unchanged', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final controller = ReorderableItemsController();
      Animation<double>? received;
      await tester.pumpWidget(
        app(
          Harness(
            count: 3,
            itemsController: controller,
            itemTransitionBuilder: (context, animation, child) {
              // The builder wraps every item, at rest with a
              // completed animation; the entering or leaving one runs.
              if (animation != kAlwaysCompleteAnimation) received = animation;
              return SizeTransition(sizeFactor: animation, child: child);
            },
          ),
          theme: normalTheme(const Duration(milliseconds: 250)),
        ),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).insert(1, 9);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));

      expect(received!.value, moreOrLessEquals(mid));
      expect(offsetBetween(tester, 0, 1), moreOrLessEquals(40 + 40 * mid));
      await tester.pumpAndSettle();
    });

    testWidgets('with a fixed item extent the size jumps and the fade '
        'plays', (tester) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(
          Harness(count: 5, itemsController: controller, itemExtent: 40),
          theme: theme,
        ),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).remove(2);
      await tester.pump();
      await tester.pump(_halfReverse(theme));
      expect(tester.takeException(), isNull);
      expect(offsetBetween(tester, 1, 3), 40);
      expect(opacity(tester, 2), moreOrLessEquals(mid));
      await tester.pumpAndSettle();

      harnessOf(tester).insert(1, 9);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      expect(offsetBetween(tester, 0, 1), 80);
      expect(opacity(tester, 9), moreOrLessEquals(mid));
      await tester.pumpAndSettle();
    });

    testWidgets('under reduced motion a removed item paints over the '
        'item that takes its place, and a removed last item just past it', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final controller = ReorderableItemsController();
      final painted = <int>[];
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller, paintLog: painted)),
      );

      harnessOf(tester)
        ..remove(2)
        ..remove(3);
      painted.clear();
      await tester.pump();

      // Each item composites in its own repaint boundary, so the
      // order of their layers is the paint order.
      expect(_compositeOrder(tester, [2, 3, 4]), [3, 2, 4]);
      final host = tester.getRect(find.byKey(const ValueKey(3)));
      expect(tester.getRect(find.byKey(const ValueKey(2))), host);
      expect(
        tester.getRect(find.byKey(const ValueKey(4))),
        host.translate(0, 40),
      );
      expect(offsetBetween(tester, 1, 3), 40);
      await tester.pumpAndSettle();
      expect(harnessOf(tester).ids, [0, 1, 3]);
    });

    testWidgets('in a reversed list under reduced motion a removed item '
        "lies over its host from the host's edge nearest index 0", (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller, reverse: true)),
      );

      harnessOf(tester).remove(
        2,
        builder: (context) => const SizedBox(
          key: ValueKey('gone'),
          height: 20,
          child: Text('gone'),
        ),
      );
      await tester.pump();

      final host = tester.getRect(find.byKey(const ValueKey(3)));
      final gone = tester.getRect(find.byKey(const ValueKey('gone')));
      expect(gone.bottom, host.bottom);
      expect(gone.height, 20);
      expect(offsetBetween(tester, 3, 1), 40);
      await tester.pumpAndSettle();
      expect(find.text('gone'), findsNothing);
    });

    testWidgets('with a fixed item extent a removed last item leaves at '
        'once and a quick insert never shows it again', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(count: 5, itemsController: controller, itemExtent: 40),
          theme: normalTheme(const Duration(milliseconds: 250)),
        ),
      );
      final four = find.byKey(const ValueKey(4), skipOffstage: false);

      harnessOf(tester).remove(4);
      await tester.pump();
      expect(four, findsNothing);
      await tester.pump(const Duration(milliseconds: 50));
      harnessOf(tester).insert(4, 9);
      await tester.pump();
      expect(four, findsNothing);
      await tester.pump(const Duration(milliseconds: 50));
      expect(four, findsNothing);

      await tester.pumpAndSettle();
      expect(four, findsNothing);
      expect(harnessOf(tester).ids, [0, 1, 2, 3, 9]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('with a fixed item extent a removed item takes no room '
        'under a caller transition, along a horizontal list too', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(
            count: 4,
            axis: Axis.horizontal,
            itemsController: controller,
            itemExtent: 40,
            itemTransitionBuilder: (context, animation, child) =>
                ScaleTransition(scale: animation, child: child),
          ),
        ),
      );

      harnessOf(tester).remove(1);
      await tester.pump();

      final host = tester.getRect(find.byKey(const ValueKey(2)));
      final left = tester.getTopLeft(find.byKey(const ValueKey(0))).dx;
      expect(host.left - left, 40);
      expect(tester.getRect(find.byKey(const ValueKey(1))), host);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(1)), findsNothing);
    });

    // How the extent is fixed.
    final shrinkWrapExtents = ValueVariant<String>({
      'itemExtent',
      'itemExtentBuilder',
      'prototypeItem',
    });

    /// A shrink-wrapped [Harness] of [count] items with the fixed extent
    /// of 40 that [extent] names (the current [shrinkWrapExtents] value
    /// when null), laid along [axis] in a scroll view unbounded on that axis.
    Widget shrinkWrapped({
      required int count,
      Axis axis = Axis.vertical,
      bool reverse = false,
      String? extent,
    }) {
      final shape = extent ?? shrinkWrapExtents.currentValue!;
      return app(
        SingleChildScrollView(
          scrollDirection: axis,
          child: Harness(
            count: count,
            axis: axis,
            reverse: reverse,
            shrinkWrap: true,
            itemsController: ReorderableItemsController(),
            itemExtent: shape == 'itemExtent' ? 40 : null,
            itemExtentBuilder: shape == 'itemExtentBuilder'
                ? (index, dimensions) => 40
                : null,
            prototypeItem: shape == 'prototypeItem'
                ? (axis == Axis.vertical
                      ? const SizedBox(height: 40)
                      : const SizedBox(width: 40))
                : null,
          ),
        ),
        theme: normalTheme(const Duration(milliseconds: 250)),
      );
    }

    /// Pumps through an animated change to settled, failing on any
    /// exception a frame of it throws.
    Future<void> settleClean(WidgetTester tester) async {
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    // Each layout of a shrink-wrapped list under each way to fix the extent.
    final shrinkWrapCases = ValueVariant<_ShrinkWrapCase>({
      for (final layout in _ShrinkWrapLayout.values)
        for (final extent in shrinkWrapExtents.values)
          _ShrinkWrapCase(layout, extent),
    });
    testWidgets('a shrink-wrapped list with a fixed item extent in '
        'an unbounded scroll view lays out through a move, an insert, and a '
        'remove', (tester) async {
      final shape = shrinkWrapCases.currentValue!;
      final layout = shape.layout;
      await tester.pumpWidget(
        shrinkWrapped(
          count: 6,
          axis: layout.axis,
          reverse: layout.reverse,
          extent: shape.extent,
        ),
      );
      expect(tester.takeException(), isNull);
      double along(int id) {
        final corner = tester.getTopLeft(find.byKey(ValueKey(id)));
        return layout.axis == Axis.vertical ? corner.dy : corner.dx;
      }

      // Index 0 sits at the start of the axis, the bottom of a reversed
      // list: each later index lies 40 farther along its reading direction.
      final sign = layout.reverse ? -1 : 1;
      final start = along(0);
      expect(sign * (along(5) - start), 200);

      // The leaving item takes a slot of the plan while it leaves; under
      // a fixed extent the move's old slot closes at once.
      harnessOf(tester)
        ..move(0, 3)
        ..insert(1, 9)
        ..remove(5);
      await settleClean(tester);

      final ids = harnessOf(tester).ids;
      expect(ids, [1, 9, 2, 3, 0, 5]);
      for (var index = 0; index < ids.length; index += 1) {
        expect(sign * (along(ids[index]) - start), index * 40);
      }
    }, variant: shrinkWrapCases);

    testWidgets(
      'an empty shrink-wrapped list with a fixed item '
      'extent in an unbounded scroll view lays out, and then takes an insert',
      (tester) async {
        await tester.pumpWidget(shrinkWrapped(count: 0));
        expect(tester.takeException(), isNull);

        harnessOf(tester).insert(0, 7);
        await settleClean(tester);
        expect(harnessOf(tester).ids, [7]);
        expect(tester.getSize(find.byKey(const ValueKey(7))).height, 40);
      },
      variant: shrinkWrapExtents,
    );

    testWidgets('a shrink-wrapped list with a fixed item extent '
        'of one item in an unbounded scroll view lays out through a remove '
        'and an insert', (tester) async {
      await tester.pumpWidget(shrinkWrapped(count: 1));
      expect(tester.takeException(), isNull);

      harnessOf(tester).remove(0);
      await settleClean(tester);
      expect(harnessOf(tester).ids, isEmpty);
      harnessOf(tester).insert(0, 9);
      await settleClean(tester);
      expect(harnessOf(tester).ids, [9]);
    }, variant: shrinkWrapExtents);

    testWidgets(
      'a shrink-wrapped list with a fixed item extent '
      'in an unbounded scroll view lays out while every item leaves at once',
      (tester) async {
        await tester.pumpWidget(shrinkWrapped(count: 3));
        expect(tester.takeException(), isNull);

        harnessOf(tester)
          ..remove(2)
          ..remove(1)
          ..remove(0);
        await settleClean(tester);
        expect(harnessOf(tester).ids, isEmpty);
        for (final id in const [0, 1, 2]) {
          expect(find.byKey(ValueKey(id)), findsNothing);
        }
      },
      variant: shrinkWrapExtents,
    );

    final fixedBy = ValueVariant<String>({
      'itemExtent',
      'itemExtentBuilder',
      'prototypeItem',
    });
    testWidgets('itemExtent, itemExtentBuilder, and prototypeItem each lay a '
        'removed item over the slot it fills', (tester) async {
      final shape = fixedBy.currentValue!;
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            itemsController: controller,
            itemExtent: shape == 'itemExtent' ? 56 : null,
            itemExtentBuilder: shape == 'itemExtentBuilder'
                ? (index, dimensions) => 56
                : null,
            prototypeItem: shape == 'prototypeItem'
                ? const SizedBox(height: 56)
                : null,
            fillItems: true,
          ),
          theme: theme,
        ),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).remove(2);
      await tester.pump();
      await tester.pump(_halfReverse(theme));

      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byKey(const ValueKey(3))).height, 56);
      expect(offsetBetween(tester, 1, 3), 56);
      expect(
        tester.getRect(find.byKey(const ValueKey(2))),
        tester.getRect(find.byKey(const ValueKey(3))),
      );
      expect(opacity(tester, 2), moreOrLessEquals(mid));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(2)), findsNothing);
    }, variant: fixedBy);

    testWidgets('under reduced motion a removed item keeps its room '
        'under a caller transition, which gets the animation unchanged', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      Animation<double>? received;
      await tester.pumpWidget(
        app(
          Harness(
            count: 3,
            itemsController: controller,
            itemTransitionBuilder: (context, animation, child) {
              // The builder wraps every item, at rest with a
              // completed animation; the entering or leaving one runs.
              if (animation != kAlwaysCompleteAnimation) received = animation;
              return SizeTransition(sizeFactor: animation, child: child);
            },
          ),
          theme: theme,
        ),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).remove(1);
      await tester.pump();
      expect(received!.value, 1);
      expect(offsetBetween(tester, 0, 2), 80);
      await tester.pump(_halfReverse(theme));

      expect(received!.value, moreOrLessEquals(mid));
      expect(offsetBetween(tester, 0, 2), moreOrLessEquals(40 + 40 * mid));
      await tester.pumpAndSettle();
      expect(offsetBetween(tester, 0, 2), 40);
    });

    testWidgets('a leaving item takes no pointer and starts no drag', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            handles: true,
            longPressDrag: false,
            itemsController: controller,
          ),
          theme: normalTheme(const Duration(seconds: 2)),
        ),
      );

      harnessOf(tester).remove(2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.byKey(const ValueKey('handle 2')).hitTestable(),
        findsNothing,
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const ValueKey('handle 2'))),
      );
      await tester.pump();
      for (var i = 0; i < 5; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(harnessOf(tester).starts, isEmpty);
      expect(harnessOf(tester).moves, isEmpty);
    });

    testWidgets('a leaving item takes no focus and has no screen-reader '
        'node from its first frame', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(count: 5, itemsController: controller),
          theme: normalTheme(const Duration(seconds: 2)),
        ),
      );
      expect(find.bySemanticsLabel('2'), findsOneWidget);

      harnessOf(tester).remove(2);
      await tester.pump();
      // The removeItem frame: the leaving item keeps its own sliver child,
      // so no subtree moves and no landing frame is needed.
      expect(_liveSemanticsLabel(tester, '2'), isFalse);
      await tester.pump(const Duration(milliseconds: 16));
      // `find.bySemanticsLabel` would still match here: it reads a
      // RenderObject's own cached node, which a subtree that stops
      // rebuilding never refreshes. The live tree is the live answer.
      expect(_liveSemanticsLabel(tester, '2'), isFalse);
      await tester.pump(const Duration(milliseconds: 100));
      final node = itemState(tester, 2).node..requestFocus();
      await tester.pump();

      expect(node.hasFocus, isFalse);
      expect(find.text('2'), findsOneWidget);
      expect(_liveSemanticsLabel(tester, '2'), isFalse);
      await tester.pumpAndSettle();
      handle.dispose();
    });

    testWidgets('removeItem and a reorder key skip a leaving item', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(count: 5, itemsController: controller),
          theme: normalTheme(const Duration(seconds: 2)),
        ),
      );

      harnessOf(tester).remove(1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      harnessOf(tester).remove(1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(harnessOf(tester).ids, [0, 3, 4]);

      await focusItem(tester, 0);
      await alt(tester, LogicalKeyboardKey.arrowDown);

      expect(harnessOf(tester).moves, [(0, 1)]);
      expect(harnessOf(tester).ids, [3, 0, 4]);
    });

    testWidgets('focus on a removed item moves to the first control of the '
        'item after it', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      await focusItem(tester, 2);

      harnessOf(tester).remove(2);
      await tester.pumpAndSettle();

      expect(itemState(tester, 3).node.hasPrimaryFocus, isTrue);
    });

    testWidgets('with no item after it, focus moves to the item before', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      await focusItem(tester, 4);

      harnessOf(tester).remove(4);
      await tester.pumpAndSettle();

      expect(itemState(tester, 3).node.hasPrimaryFocus, isTrue);
    });

    testWidgets("with no other item, focus moves to the list's own Tab "
        'stop', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 1, itemsController: controller, focusable: true)),
      );
      await focusItem(tester, 0);

      harnessOf(tester).remove(0);
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus?.debugLabel, 'ScrollFocus');
    });

    testWidgets('the item that takes focus from a removed item shows on '
        'screen', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      // Item 7 runs from 280 to 320 of the 300 px viewport; item 8 lies
      // below it, off screen but built in the cache extent.
      await focusItem(tester, 7);
      expect(find.byKey(const ValueKey(8)), findsNothing);

      harnessOf(tester).remove(7);
      await tester.pumpAndSettle();

      expect(itemState(tester, 8).node.hasPrimaryFocus, isTrue);
      expect(itemInView(tester, 8), isTrue);
    });

    testWidgets('a tap on a fixed-extent slot reaches the item under a '
        'leaving item, past the caller transition', (tester) async {
      final controller = ReorderableItemsController();
      var transitionTaps = 0;
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            itemsController: controller,
            itemExtent: 40,
            itemTransitionBuilder: (context, animation, child) =>
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  // The caller wraps the host too; count the leaving
                  // item's wrapper only.
                  onTap: () {
                    if (animation != kAlwaysCompleteAnimation) {
                      transitionTaps += 1;
                    }
                  },
                  child: FadeTransition(opacity: animation, child: child),
                ),
          ),
          theme: normalTheme(const Duration(seconds: 2)),
        ),
      );
      final host = find.byKey(const ValueKey(3));

      harnessOf(tester).remove(2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester.getRect(find.byKey(const ValueKey(2))),
        tester.getRect(host),
      );
      await tester.tapAt(tester.getCenter(host));
      await tester.pump();

      expect(transitionTaps, 0);
      expect(host.hitTestable(), findsOneWidget);
      await tester.pumpAndSettle();
    });

    // A second call in the turn that removes focused item 3, and the id of
    // the item that takes focus after it.
    const takesFocus = {
      'remove before': 4,
      'insert before': 4,
      'remove at the gap': 5,
      'insert at the gap': 9,
    };
    final secondCall = ValueVariant<String>(takesFocus.keys.toSet());
    testWidgets('focus goes to the item after a removed one as the '
        'later calls of the same turn leave it', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 6, itemsController: controller)),
      );
      await focusItem(tester, 3);

      harnessOf(tester).remove(3);
      switch (secondCall.currentValue) {
        case 'remove before':
          harnessOf(tester).remove(0);
        case 'insert before':
          harnessOf(tester).insert(0, 9);
        case 'remove at the gap':
          harnessOf(tester).remove(3);
        case 'insert at the gap':
          harnessOf(tester).insert(3, 9);
      }
      await tester.pumpAndSettle();

      final id = takesFocus[secondCall.currentValue]!;
      expect(itemState(tester, id).node.hasPrimaryFocus, isTrue);
    }, variant: secondCall);

    testWidgets('a removal during a drag ends the drag with the dragged item '
        'back in its slot', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final top = tester.getTopLeft(find.byKey(const ValueKey(0))).dy;

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      expect(harnessOf(tester).starts, [0]);

      harnessOf(tester).remove(3);
      expect(harnessOf(tester).ends, [0]);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ends, [0]);
      expect(harnessOf(tester).ids, [0, 1, 2, 4]);
      expect(tester.getTopLeft(find.byKey(const ValueKey(0))).dy, top);
    });

    testWidgets('an insert during a drag ends the drag first', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();

      harnessOf(tester).insert(1, 9);
      expect(harnessOf(tester).ends, [0]);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ends, [0]);
      expect(harnessOf(tester).ids, [0, 9, 1, 2, 3, 4]);
    });

    testWidgets('a drag its gesture canceled fires one onReorderEnd, '
        'and none at a later removal', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(harnessOf(tester).starts, [0]);
      expect(harnessOf(tester).ends, [0]);

      harnessOf(tester).remove(3);
      await tester.pumpAndSettle();

      expect(harnessOf(tester).ends, [0]);
      expect(harnessOf(tester).ids, [0, 1, 2, 4]);
    });

    testWidgets('a count change with no call ends a drag with one '
        'onReorderEnd, and a removal while the pointer stays down fires none', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      // The app drops the dragged item with no call: the SDK cancels the
      // drag on the count change, and the list reports its end.
      harnessOf(tester).removeData(0);
      await tester.pump();
      expect(harnessOf(tester).starts, [0]);
      expect(harnessOf(tester).ends, [0]);

      harnessOf(tester).remove(2);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(harnessOf(tester).ends, [0]);
      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ids, [1, 2, 4]);
    });

    testWidgets('a removal while a dropped item settles ends the drop '
        'with no onReorderItem and no second onReorderEnd', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 100));
      // The lift and the drop's settle each run over the theme's 200 ms
      // normal level.
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await tester.pump();
      final ends = [...harnessOf(tester).ends];
      expect(ends, hasLength(1));
      // 50 ms of the settle left: less than the next frame's step.
      await tester.pump(const Duration(milliseconds: 150));

      harnessOf(tester).remove(3);
      await tester.pumpAndSettle();

      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ends, ends);
      expect(harnessOf(tester).ids, [0, 1, 2, 4]);
    });

    testWidgets('a count change with no call while a dropped item '
        'settles fires no second onReorderEnd', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 100));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await tester.pump();
      final ends = [...harnessOf(tester).ends];
      expect(ends, hasLength(1));
      await tester.pump(const Duration(milliseconds: 100));

      // With no call, the build of the next frame ends the drop: that frame
      // must come before the settle does.
      harnessOf(tester).removeData(3);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ends, ends);
      expect(harnessOf(tester).ids, [0, 1, 2, 4]);
    });

    testWidgets('removing the dragged item ends the drag, then the item '
        'leaves from its slot', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final slot = tester.getTopLeft(find.byKey(const ValueKey(0)));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();

      harnessOf(tester).remove(0);
      expect(harnessOf(tester).ends, [0]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('0'), findsOneWidget);
      // The box it shrinks in; the item itself stays centered in it.
      expect(sizeBox(tester, 0).localToGlobal(Offset.zero), slot);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.text('0'), findsNothing);
      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ends, [0]);
      expect(harnessOf(tester).ids, [1, 2, 3, 4]);
    });

    testWidgets("reduced motion: under the platform's disableAnimations "
        "flag an insert and a remove still fade over the theme's durations", (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(Harness(count: 3, itemsController: controller), theme: theme),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).insert(1, 9);
      await tester.pump();
      await tester.pump(halfForward(theme));
      expect(opacity(tester, 9), moreOrLessEquals(mid));
      await tester.pumpAndSettle();

      harnessOf(tester).remove(1);
      await tester.pump();
      await tester.pump(_halfReverse(theme));
      expect(opacity(tester, 9), moreOrLessEquals(mid));
      await tester.pumpAndSettle();
      expect(find.text('9'), findsNothing);
    });

    testWidgets('a removal in the turn of a move with no call ends the '
        'leaving copy of an item the data still holds', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 4, itemsController: controller)),
      );

      // The move gives index 2 to item 1, which the app removes; the last
      // build drew item 2 there, so its copy is the one that leaves.
      harnessOf(tester)
        ..moveData(3, 0)
        ..remove(2);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('2'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('1'), findsNothing);
      expect(harnessOf(tester).ids, [3, 0, 2]);
    });

    testWidgets('adding back the key of an item that leaves in a '
        'builder look keeps that look leaving', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      harnessOf(tester).remove(
        2,
        builder: (context) => const SizedBox(
          key: ValueKey('gone'),
          height: 40,
          child: Text('gone'),
        ),
      );
      await tester.pump();
      harnessOf(tester).insert(0, 2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.takeException(), isNull);
      expect(find.text('gone'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('gone'), findsNothing);
    });

    testWidgets('a leaving key the data holds again with no insertItem '
        'fails a debug assert when its item builds', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(count: 30, itemsController: controller),
          theme: normalTheme(const Duration(seconds: 2)),
        ),
      );

      harnessOf(tester).remove(2);
      await tester.pump();
      // Index 28 lies far past the items the last build drew.
      harnessOf(tester).replaceData(28, 2);
      await tester.pump();
      expect(tester.takeException(), isNull);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();

      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('focus the app moves in the turn of a removal stays '
        'where the app put it', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller, fieldAt: 4)),
      );
      await focusItem(tester, 2);
      final field = itemState(tester, 4).node;

      harnessOf(tester).remove(2);
      field.requestFocus();
      await tester.pumpAndSettle();

      expect(field.hasPrimaryFocus, isTrue);
    });

    testWidgets('a focused item removed and inserted back at its index '
        'with its key in one turn keeps its State and focus', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final state = itemState(tester, 2);
      final focused = await focusItem(tester, 2);

      harnessOf(tester)
        ..remove(2)
        ..insert(2, 2);
      await tester.pumpAndSettle();

      expect(itemState(tester, 2), same(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    testWidgets(
      'a focused item removed in a builder look and inserted '
      'back at its index with its key in one turn keeps its State and focus',
      (tester) async {
        final controller = ReorderableItemsController();
        await tester.pumpWidget(
          app(Harness(count: 5, itemsController: controller)),
        );
        final state = itemState(tester, 2);
        final focused = await focusItem(tester, 2);

        harnessOf(tester)
          ..remove(
            2,
            builder: (context) => const SizedBox(
              key: ValueKey('gone'),
              height: 40,
              child: Text('gone'),
            ),
          )
          ..insert(2, 2);
        await tester.pumpAndSettle();

        expect(itemState(tester, 2), same(state));
        expect(FocusManager.instance.primaryFocus, same(focused));
      },
    );

    // Where focused item 2 of five goes back, after its removal leaves four.
    final returnsAt = ValueVariant<int>({0, 4});
    testWidgets('a focused item removed and inserted back at another '
        'index with its key in one turn keeps its State and focus', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final state = itemState(tester, 2);
      final focused = await focusItem(tester, 2);

      harnessOf(tester)
        ..remove(2)
        ..insert(returnsAt.currentValue!, 2);
      await tester.pumpAndSettle();

      expect(itemState(tester, 2), same(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
    }, variant: returnsAt);

    testWidgets('a focused node inside an item removed and inserted '
        'back at its index with its key in one turn keeps focus', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller, innerAt: 2)),
      );
      final state = itemState(tester, 2);
      final focused = state.inner..requestFocus();
      await tester.pump();
      expect(focused.hasPrimaryFocus, isTrue);

      harnessOf(tester)
        ..remove(2)
        ..insert(2, 2);
      await tester.pumpAndSettle();

      expect(itemState(tester, 2), same(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    // Where focused item 60 of 200 goes back once the list shows it at its
    // top: slot 0 and slot 40 lie far before the viewport and its cache
    // extent, so the list has not built them.
    final returnsUnbuilt = ValueVariant<_UnbuiltReturn>({
      const _UnbuiltReturn(_ReturnLayout.vertical, 0),
      const _UnbuiltReturn(_ReturnLayout.vertical, 40),
      const _UnbuiltReturn(_ReturnLayout.reversed, 0),
      const _UnbuiltReturn(_ReturnLayout.reversed, 40),
      const _UnbuiltReturn(_ReturnLayout.horizontal, 0),
      const _UnbuiltReturn(_ReturnLayout.horizontal, 40),
      const _UnbuiltReturn(_ReturnLayout.horizontalRtl, 40),
    });
    testWidgets('a focused item put back with its key at a slot the list has '
        'not built takes focus and shows on screen', (tester) async {
      final shape = returnsUnbuilt.currentValue!;
      await returnFocused(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          reverse: shape.layout.reverse,
          axis: shape.layout.axis,
        ),
        offset: 2400,
        id: 60,
        slot: shape.slot,
        textDirection: shape.layout.textDirection,
      );
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 60');
      expect(itemInView(tester, 60), isTrue);
    }, variant: returnsUnbuilt);

    testWidgets('a focused item removed and inserted back with its key '
        'in one turn at a slot built past the viewport keeps its State and '
        'focus and shows on screen', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      final state = itemState(tester, 2);
      final focused = await focusItem(tester, 2);

      // Slot 10 runs from 400 to 440: past the 300 px viewport, inside
      // its cache extent.
      harnessOf(tester)
        ..remove(2)
        ..insert(10, 2);
      await tester.pumpAndSettle();

      expect(itemState(tester, 2), same(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(itemInView(tester, 2), isTrue);
    });

    testWidgets('a focused node inside an item removed and inserted '
        'back with its key in one turn, gone while the item keeps its State, '
        "hands focus to the item's first node", (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller, innerAt: 2)),
      );
      final state = itemState(tester, 2);
      state.inner.requestFocus();
      await tester.pump();
      expect(state.inner.hasPrimaryFocus, isTrue);

      harnessOf(tester)
        ..remove(2)
        ..insert(4, 2)
        ..hideInner();
      await tester.pumpAndSettle();

      expect(itemState(tester, 2), same(state));
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(itemInView(tester, 2), isTrue);
    });

    testWidgets('focus the app moves in the turn it removes a focused '
        'item and inserts it back stays where the app put it', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller, fieldAt: 4)),
      );
      await focusItem(tester, 2);
      final field = itemState(tester, 4).node;

      harnessOf(tester)
        ..remove(2)
        ..insert(0, 2);
      field.requestFocus();
      await tester.pumpAndSettle();

      expect(field.hasPrimaryFocus, isTrue);
    });

    testWidgets('a button inside an item the app takes out and puts back at '
        'the fifth slot keeps focus, and the item shows there', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller, innerAt: 2)),
      );
      final button = itemState(tester, 2).inner..requestFocus();
      await tester.pump();

      harnessOf(tester)
        ..remove(2)
        ..insert(4, 2);
      await tester.pumpAndSettle();

      expect(harnessOf(tester).ids, [0, 1, 3, 4, 2]);
      expect(FocusManager.instance.primaryFocus, same(button));
      expect(offsetBetween(tester, 0, 2), 160);
      expect(itemInView(tester, 2), isTrue);
    });

    testWidgets('in a list of varied item extents the list jumps again '
        'after a missed estimate and reaches the slot', (tester) async {
      // Slots before index 50 are 80 px and the rest 40 px, so the items
      // built around index 50 put slot 10 too far down; the items built
      // after that first jump are all 80 px and land it.
      await returnFocused(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          itemExtentBuilder: (index, dimensions) => index < 50 ? 80 : 40,
        ),
        offset: 4000,
        id: 50,
        slot: 10,
      );
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 50');
      expect(itemInView(tester, 50), isTrue);
    });

    testWidgets('the list calls itemBuilder only inside a build while '
        'it reaches an unbuilt slot', (tester) async {
      var outside = 0;
      await returnFocused(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          onItemBuild: (context) {
            if (!context.owner!.debugBuilding) outside += 1;
          },
        ),
        offset: 2400,
        id: 60,
        slot: 0,
      );
      await tester.pumpAndSettle();

      expect(outside, 0);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 60');
    });

    testWidgets('a node that takes focus while the list reaches a slot '
        'ends the reach and keeps that focus', (tester) async {
      await returnFocused(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 2400,
        id: 60,
        slot: 0,
      );
      pinScroll(tester, 2400);
      await tester.pump();
      final other = itemState(tester, 65).node..requestFocus();
      await tester.pumpAndSettle();

      expect(other.hasPrimaryFocus, isTrue);
    });

    testWidgets('an insert while the list reaches a slot puts another '
        'key there, so the list returns to its offset and hands focus to the '
        'item after the gap', (tester) async {
      await returnFocused(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 2400,
        id: 60,
        slot: 0,
      );
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      var lowest = position.pixels;
      position.addListener(() {
        if (position.pixels < lowest) lowest = position.pixels;
      });
      await tester.pump();
      harnessOf(tester).insert(0, 500);
      await tester.pumpAndSettle();

      // The reach jumped to slot 0, found item 500 there, and returned to
      // 2400. The insert at index 0 moved the gap from index 61 to
      // 62, where item 61 still follows it.
      expect(lowest, 0);
      expect(position.pixels, 2400);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 61');
    });

    testWidgets('a slot the list does not reach in 4 frames hands focus '
        'on from the gap', (tester) async {
      var jumps = 0;
      await returnFocused(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 2400,
        id: 60,
        slot: 0,
      );
      // Every jump of the reach springs back, so slot 0 is never built.
      pinScroll(tester, 2400, onSpringBack: () => jumps += 1);
      await tester.pumpAndSettle();

      expect(jumps, 4);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 61');
    });

    testWidgets('focus Flutter hands back to an item focused earlier '
        'does not end the reach', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 200, itemsController: controller)),
      );
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(2400);
      await tester.pump();
      // Item 59 sits in the cache extent just above the viewport.
      await focusItem(tester, 59);
      await focusItem(tester, 60);

      harnessOf(tester)
        ..remove(60)
        ..insert(0, 60);
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 60');
      expect(itemInView(tester, 60), isTrue);
    });

    testWidgets('a list taken out of the tree while it reaches a slot '
        'stops reaching', (tester) async {
      await returnFocused(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 2400,
        id: 60,
        slot: 0,
      );
      await tester.pump();
      await tester.pumpWidget(app(const SizedBox()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    // A physics the list can tell apart from the platform default by type, so
    // a rebuild that swaps it in makes the Scrollable replace and dispose the
    // position the reach in flight still holds.
    const swapPhysics = NeverScrollableScrollPhysics();

    testWidgets("a reach that gives up after the app swaps the list's "
        'scroll physics returns on the live position and hands focus off with '
        'no exception', (tester) async {
      // Slots before index 50 are 80 px and the rest 40 px, so the jump in
      // the call turn misses slot 10 and the State is lost.
      final controller = ReorderableItemsController();
      double? extents(int index, SliverLayoutDimensions dimensions) =>
          index < 50 ? 80 : 40;
      await tester.pumpWidget(
        app(
          Harness(
            count: 200,
            itemsController: controller,
            itemExtentBuilder: extents,
          ),
        ),
      );
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(4000);
      await tester.pump();
      await focusItem(tester, 50);

      harnessOf(tester).move(50, 10);
      final landing = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .pixels;
      // The frame that builds the move also swaps the physics, which
      // replaces and disposes the position the reach's return still holds.
      // This frame's post-frame callbacks pin the new position: each jump
      // of the reach springs back to the landing, so it gives up after its
      // 4 jumps, and the return jump, the fifth, passes through.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position;
        var springs = 0;
        position.addListener(() {
          if (springs == 4 || position.pixels == landing) return;
          springs += 1;
          position.jumpTo(landing);
        });
      });
      await tester.pumpWidget(
        app(
          Harness(
            count: 200,
            itemsController: controller,
            physics: swapPhysics,
            itemExtentBuilder: extents,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The list returned to its offset from before the move on the live
      // position and handed focus on from the gap.
      expect(tester.takeException(), isNull);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      expect(position.pixels, 4000);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 51');
    });

    testWidgets('a button inside the first item of a long list the app '
        'takes out and puts back at the last slot: the list scrolls there, the '
        'button keeps focus, and the item shows on screen', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 40, itemsController: controller, innerAt: 0)),
      );
      final state = itemState(tester, 0);
      state.inner.requestFocus();
      await tester.pump();

      harnessOf(tester)
        ..remove(0)
        ..insert(39, 0);
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus?.debugLabel, 'inner 0');
      expect(statesOf(tester, 0), [same(state)]);
      expect(itemInView(tester, 0), isTrue);
    });

    testWidgets('a reorder key on the item a leaving item is drawn beside '
        'ends that leaving item at once', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(count: 5, itemsController: controller),
          theme: normalTheme(const Duration(seconds: 2)),
        ),
      );
      harnessOf(tester).remove(2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('2'), findsOneWidget);
      await focusItem(tester, 3);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pump();

      expect(harnessOf(tester).ids, [0, 1, 4, 3]);
      expect(find.text('2'), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('in a reversed list a removed item shrinks out below the '
        'item after it', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller, reverse: true)),
      );

      harnessOf(tester).remove(2);
      await tester.pump();

      final host = tester.getRect(find.byKey(const ValueKey(3)));
      final exit = tester.getRect(find.byKey(const ValueKey(2)));
      expect(exit.top, host.bottom);
      expect(tester.getRect(find.byKey(const ValueKey(1))).top, exit.bottom);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(2)), findsNothing);
    });

    testWidgets('in a horizontal right-to-left list under reduced '
        "motion a removed item lies from its host's right edge, and a removed "
        'last item just left of it', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(count: 5, axis: Axis.horizontal, itemsController: controller),
          textDirection: TextDirection.rtl,
        ),
      );

      harnessOf(tester)
        ..remove(
          2,
          builder: (context) => const SizedBox(
            key: ValueKey('gone'),
            width: 20,
            child: Text('gone'),
          ),
        )
        ..remove(3);
      await tester.pump();

      final host = tester.getRect(find.byKey(const ValueKey(3)));
      final gone = tester.getRect(find.byKey(const ValueKey('gone')));
      expect(tester.getRect(find.byKey(const ValueKey(1))).left, host.right);
      expect(gone.right, host.right);
      expect(gone.width, 20);
      expect(tester.getRect(find.byKey(const ValueKey(4))).right, host.left);
      await tester.pumpAndSettle();
      expect(harnessOf(tester).ids, [0, 1, 3]);
    });

    testWidgets('an insert from onReorderStart ends the drag it starts, '
        'the dragged item keeping its State', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final state = itemState(tester, 0)..expanded = true;
      harnessOf(tester).onStart = (_) => harnessOf(tester).insert(0, 9);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(harnessOf(tester).starts, [0]);
      expect(harnessOf(tester).ends, [0]);
      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ids, [9, 0, 1, 2, 3, 4]);
      expect(identical(itemState(tester, 0), state), isTrue);
      expect(state.expanded, isTrue);
    });

    testWidgets('a remove and an insert from onReorderStart end the drag '
        'they start, so the drop moves nothing', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      // The item count stays the same, so only the calls end the drag.
      harnessOf(tester).onStart = (_) => harnessOf(tester)
        ..remove(4)
        ..insert(4, 9);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 100));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(harnessOf(tester).starts, [0]);
      expect(harnessOf(tester).ends, [0]);
      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ids, [0, 1, 2, 3, 9]);
    });

    testWidgets('a drag that starts between a call and its frame ends '
        'at once, and a later removal fires no second onReorderEnd', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout - const Duration(milliseconds: 50));
      // The long press starts a drag after the call and before the frame.
      harnessOf(tester).insert(4, 9);
      await tester.pump(const Duration(milliseconds: 100));
      expect(harnessOf(tester).starts, [0]);
      expect(harnessOf(tester).ends, [0]);

      harnessOf(tester).remove(2);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(harnessOf(tester).ends, [0]);
      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ids, [0, 1, 3, 9, 4]);
    });

    testWidgets('a drag that starts between the removal of its item and '
        'the frame ends at once, the item leaving from its slot', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('2')),
      );
      await tester.pump(kLongPressTimeout - const Duration(milliseconds: 50));
      // The long press lifts item 2 after its removal and before the frame
      // that builds its leaving copy.
      harnessOf(tester).remove(2);
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).starts, [2]);
      expect(harnessOf(tester).ends, [2]);
      expect(find.text('2'), findsOneWidget);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.text('2'), findsNothing);
      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ends, [2]);
      expect(harnessOf(tester).ids, [0, 1, 3, 4]);
    });

    testWidgets('a drag that starts between an insert and the frame ends '
        'at once when its slot holds a leaving item', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(count: 5, itemsController: controller),
          theme: normalTheme(const Duration(seconds: 2)),
        ),
      );
      final state = itemState(tester, 2)..expanded = true;
      // Item 1 leaves inside the slot of item 2, which a lift takes whole.
      harnessOf(tester).remove(1);
      await tester.pump();
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('2')),
      );
      await tester.pump(kLongPressTimeout - const Duration(milliseconds: 50));
      harnessOf(tester).insert(4, 9);
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).starts, [1]);
      expect(harnessOf(tester).ends, [1]);
      expect(find.text('1'), findsOneWidget);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.text('1'), findsNothing);
      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ids, [0, 2, 3, 4, 9]);
      expect(identical(itemState(tester, 2), state), isTrue);
      expect(state.expanded, isTrue);
    });
  }

  void insertAndRemoveOnceTests() {
    testWidgets('adding back a GlobalKey item while its old copy leaves '
        'raises no duplicate key', (tester) async {
      final controller = ReorderableItemsController();
      final keys = [
        for (var id = 0; id < 3; id++) GlobalKey(debugLabel: 'item $id'),
      ];
      final ids = [0, 1, 2];
      late StateSetter setIds;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) {
              setIds = setState;
              return ReorderableListViewLayout.builder(
                itemCount: ids.length,
                itemsController: controller,
                onReorderItem: (from, to) {},
                itemBuilder: (context, index) => SizedBox(
                  key: keys[ids[index]],
                  height: 40,
                  child: Text('${ids[index]}'),
                ),
              );
            },
          ),
        ),
      );

      setIds(() => ids.removeAt(1));
      controller.removeItem(1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      setIds(() => ids.insert(0, 1));
      controller.insertItem(0);
      await tester.pump();

      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('drag chrome that the app hides in onReorderEnd goes '
        'after a count change with no call', (tester) async {
      final ids = [0, 1, 2, 3, 4];
      final ends = <int>[];
      var dragging = false;
      late StateSetter setApp;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) {
              setApp = setState;
              return Column(
                children: [
                  if (dragging) const Text('dragging'),
                  Expanded(
                    child: ReorderableListViewLayout.builder(
                      itemCount: ids.length,
                      onReorderItem: (from, to) {},
                      onReorderStart: (_) => setState(() => dragging = true),
                      onReorderEnd: (index) => setState(() {
                        dragging = false;
                        ends.add(index);
                      }),
                      itemBuilder: (context, index) => SizedBox(
                        key: ValueKey(ids[index]),
                        height: 40,
                        child: Text('${ids[index]}'),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('1')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      expect(find.text('dragging'), findsOneWidget);

      setApp(() => ids.insert(0, 9));
      await tester.pump();
      expect(ends, [1]);
      await tester.pump();

      expect(find.text('dragging'), findsNothing);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(ends, [1]);
    });

    testWidgets('adding back an item whose look holds an app GlobalKey ends '
        'its leaving copy at once', (tester) async {
      final controller = ReorderableItemsController();
      final rows = [
        for (var id = 0; id < 3; id++) GlobalKey(debugLabel: 'row $id'),
      ];
      final ids = [0, 1, 2];
      late StateSetter setIds;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) {
              setIds = setState;
              return ReorderableListViewLayout.builder(
                itemCount: ids.length,
                itemsController: controller,
                onReorderItem: (from, to) {},
                itemBuilder: (context, index) => KeyedSubtree(
                  key: ValueKey(ids[index]),
                  child: SizedBox(
                    key: rows[ids[index]],
                    height: 40,
                    child: Text('${ids[index]}'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      setIds(() => ids.removeAt(1));
      controller.removeItem(1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      setIds(() => ids.insert(0, 1));
      controller.insertItem(0);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('1', skipOffstage: false), findsOneWidget);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('under an itemExtentBuilder a removed item keeps its '
        'own extent, clipped to the slot it fades over', (tester) async {
      final controller = ReorderableItemsController();
      final ids = [0, 1, 2, 3];
      late StateSetter setIds;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) {
              setIds = setState;
              return ReorderableListViewLayout.builder(
                itemCount: ids.length,
                itemsController: controller,
                // Item 1 is a header twice the height of a row.
                itemExtentBuilder: (index, dimensions) =>
                    index < ids.length && ids[index] == 1 ? 80 : 40,
                onReorderItem: (from, to) {},
                itemBuilder: (context, index) => SizedBox(
                  key: ValueKey(ids[index]),
                  child: Text('${ids[index]}'),
                ),
              );
            },
          ),
        ),
      );

      setIds(() => ids.removeAt(1));
      controller.removeItem(1);
      await tester.pump();

      expect(tester.takeException(), isNull);
      final host = tester.getRect(find.byKey(const ValueKey(2)));
      expect(host.height, 40);
      expect(
        tester.getRect(find.byKey(const ValueKey(1))),
        Rect.fromLTWH(host.left, host.top, host.width, 80),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(1)), findsNothing);
    });
  }

  group('ReorderableListViewLayout insert and remove', () {
    testWidgets("focus of the last removed item goes to the list's own node, "
        'not to the list around it', (tester) async {
      final ids = [0];
      final controller = ReorderableItemsController();
      final item = FocusNode(debugLabel: 'item');
      addTearDown(item.dispose);
      late StateSetter setIds;
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: themedHost(
            SizedBox(
              width: 200,
              height: 300,
              child: ListViewLayout.builder(
                itemCount: 10,
                itemBuilder: (_, index) => SizedBox(
                  height: 100,
                  child: index != 0
                      ? null
                      : StatefulBuilder(
                          builder: (context, setState) {
                            setIds = setState;
                            return ReorderableListViewLayout.builder(
                              itemCount: ids.length,
                              itemsController: controller,
                              onReorderItem: (from, to) {},
                              itemBuilder: (context, index) => SizedBox(
                                key: ValueKey(ids[index]),
                                height: 40,
                                child: Focus(
                                  focusNode: item,
                                  child: const SizedBox(height: 20),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      item.requestFocus();
      await tester.pump();

      setIds(ids.clear);
      controller.removeItem(0);
      await tester.pumpAndSettle();

      final focused = FocusManager.instance.primaryFocus!;
      expect(focused.debugLabel, 'ScrollFocus');
      expect(
        focused.context!
            .findAncestorWidgetOfExactType<ReorderableListViewLayout>(),
        isNotNull,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    insertAndRemoveTests();
    insertAndRemoveOnceTests();
  });

  group('ReorderableListViewLayout given findChildIndexCallback', () {
    setUp(() => harnessesUseAppIndex = true);
    tearDown(() => harnessesUseAppIndex = false);
    group('insert and remove', insertAndRemoveTests);
  });

  group('ReorderableListViewLayout far moves, drops, and focus by input', () {
    testWidgets('an insert beside an item still growing in counts the '
        'growing item in its index', (tester) async {
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: ReorderableItemsController())),
      );
      final harness = harnessOf(tester)..insert(1, 9);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      harness.insert(2, 10);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ids, [0, 9, 10, 1, 2, 3, 4]);
      expect(offsetBetween(tester, 0, 9), 40);
      expect(offsetBetween(tester, 9, 10), 40);
      expect(offsetBetween(tester, 10, 1), 40);
    });

    testWidgets('a moved item grows in with its '
        'render object under the same parent as at rest', (tester) async {
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: ReorderableItemsController())),
      );
      final box = tester.renderObject(find.byKey(const ValueKey(2)));
      final parent = box.parent;

      harnessOf(tester).move(2, 0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.renderObject(find.byKey(const ValueKey(2))), same(box));
      expect(box.parent, same(parent));
      await tester.pumpAndSettle();
      expect(box.parent, same(parent));
    });

    testWidgets('a caller itemTransitionBuilder wraps every item, '
        'an item at rest with a completed animation', (tester) async {
      final received = <Animation<double>>[];
      await tester.pumpWidget(
        app(
          Harness(
            count: 3,
            itemsController: ReorderableItemsController(),
            itemTransitionBuilder: (context, animation, child) {
              received.add(animation);
              return child;
            },
          ),
        ),
      );

      expect(received, hasLength(greaterThanOrEqualTo(3)));
      expect(
        received.every(
          (animation) => animation.isCompleted && animation.value == 1,
        ),
        isTrue,
      );
    });

    testWidgets(
      'under a fixed extent, a moved item sits in the live '
      'screen-reader tree from the frame it lands, while its fade starts at 0',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          app(
            Harness(
              count: 5,
              itemExtent: 40,
              itemsController: ReorderableItemsController(),
            ),
          ),
        );

        harnessOf(tester).move(3, 1);
        await tester.pump();

        expect(enteringOpacity(tester, 3), lessThan(0.5));
        expect(_liveSemanticsLabel(tester, '3'), isTrue);
        await tester.pumpAndSettle();
        expect(_liveSemanticsLabel(tester, '3'), isTrue);
        handle.dispose();
      },
    );

    testWidgets('a removed item exits in a sliver '
        'child of its own, its render object under the same sliver child', (
      tester,
    ) async {
      // The sliver child that holds [box]: its ancestor whose parent is
      // the list's sliver.
      RenderObject sliverChildOf(RenderObject box) {
        var node = box;
        for (
          var parent = node.parent;
          parent != null && parent is! RenderSliverMultiBoxAdaptor;
          parent = node.parent
        ) {
          node = parent;
        }
        return node;
      }

      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: ReorderableItemsController())),
      );
      final box = tester.renderObject(find.byKey(const ValueKey(2)));
      final child = sliverChildOf(box);

      harnessOf(tester).remove(2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        tester.renderObject(find.byKey(const ValueKey(2), skipOffstage: false)),
        same(box),
      );
      expect(sliverChildOf(box), same(child));
    });

    testWidgets('the sliver that measures prototypeItem '
        'adds no Tab stop and no screen-reader node', (tester) async {
      final handle = tester.ensureSemantics();
      final prototype = FocusNode(debugLabel: 'prototype');
      addTearDown(prototype.dispose);
      await tester.pumpWidget(
        app(
          Harness(
            count: 3,
            prototypeItem: Focus(
              focusNode: prototype,
              child: const SizedBox(width: 40, height: 40, child: Text('P')),
            ),
          ),
        ),
      );

      expect(_liveSemanticsLabel(tester, 'P'), isFalse);
      for (var i = 0; i < 6; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(prototype.hasFocus, isFalse);
      }
      handle.dispose();
    });

    final lastExits = ValueVariant<String>({'itemExtent', 'reduced motion'});

    testWidgets('the only item removed <under itemExtent leaves '
        'at once, under reduced motion keeps its size while it fades>', (
      tester,
    ) async {
      final fixed = lastExits.currentValue == 'itemExtent';
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: !fixed),
              child: Harness(
                count: 1,
                itemExtent: fixed ? 40 : null,
                itemsController: ReorderableItemsController(),
              ),
            ),
          ),
        ),
      );

      harnessOf(tester).remove(0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final sliver = tester.renderObject<RenderSliverMultiBoxAdaptor>(
        find.byWidgetPredicate(
          (widget) => widget is SliverMultiBoxAdaptorWidget,
          skipOffstage: false,
        ),
      );
      if (fixed) {
        expect(
          find.byKey(const ValueKey(0), skipOffstage: false),
          findsNothing,
        );
      } else {
        expect(sliver.geometry!.scrollExtent, 40);
        expect(enteringOpacity(tester, 0), allOf(greaterThan(0), lessThan(1)));
        // The exit keeps its room and paints: its layer is in the tree.
        expect(_compositeOrder(tester, [0]), [0]);
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }, variant: lastExits);

    final extentKinds = ValueVariant<String>({
      'itemExtent',
      'itemExtentBuilder',
    });

    testWidgets('a new fixed extent lays the list out again in '
        'its own frame', (tester) async {
      final byBuilder = extentKinds.currentValue == 'itemExtentBuilder';
      Widget list(double extent) => app(
        Harness(
          count: 5,
          itemExtent: byBuilder ? null : extent,
          itemExtentBuilder: byBuilder ? (index, dimensions) => extent : null,
        ),
      );
      await tester.pumpWidget(list(40));
      expect(offsetBetween(tester, 0, 1), 40);

      await tester.pumpWidget(list(56));

      expect(offsetBetween(tester, 0, 1), 56);
    }, variant: extentKinds);

    testWidgets('text scale: a prototypeItem measured again at a '
        'text scale of 2 lays the list out again in its own frame', (
      tester,
    ) async {
      Widget list(double scale) => app(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: const Harness(
              count: 5,
              prototypeItem: Text(
                'P',
                style: TextStyle(fontSize: 20, height: 1),
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(list(1));
      expect(offsetBetween(tester, 0, 1), 20);

      await tester.pumpWidget(list(2));

      expect(tester.takeException(), isNull);
      expect(offsetBetween(tester, 0, 1), 40);
    });

    testWidgets('no item carries a global key, at rest, '
        'while one grows in, or while one leaves', (tester) async {
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: ReorderableItemsController())),
      );
      List<GlobalKey> globalKeys() {
        final keys = <GlobalKey>[];
        void visit(Element element) {
          final key = element.widget.key;
          if (key is GlobalKey) keys.add(key);
          element.visitChildren(visit);
        }

        tester.element(reorderSliver()).visitChildren(visit);
        return keys;
      }

      expect(globalKeys(), isEmpty);
      harnessOf(tester)
        ..move(3, 0)
        ..remove(2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      // Item 3 grows in at index 0, and item 1, now at index 2, leaves.
      expect(runningTransitions(tester), isNotEmpty);
      expect(find.text('1'), findsOneWidget);
      expect(globalKeys(), isEmpty);
    });

    // A no-room exit whose host the trailing edge cuts, and one that hangs
    // past the last item: the item count, the removed id, and the item it
    // paints over or past.
    final edgeExits = ValueVariant<(String, int, int, int)>({
      ('trailing edge', 20, 7, 8),
      ('last item', 5, 4, 3),
    });

    testWidgets('under reduced motion a removed item '
        'still paints at <the trailing edge, past the last item>', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final (_, count, id, host) = edgeExits.currentValue!;
      await tester.pumpWidget(
        app(
          Harness(count: count, itemsController: ReorderableItemsController()),
        ),
      );

      harnessOf(tester).remove(id);
      await tester.pump();

      // Each item composites in its own repaint boundary, so an exit the
      // sliver paints has its layer in the tree, after its host's
      // (`_compositeOrder`, as the pin reads it). A paint log
      // cannot tell: an exit that moves in place keeps its clean layer.
      expect(_compositeOrder(tester, [host, id]), [host, id]);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }, variant: edgeExits);

    final costItems = ValueVariant<String>({'a plain item', 'a handle item'});
    testWidgets('an item at rest costs one layer, '
        'and the element and render-object counts the chain lands at', (
      tester,
    ) async {
      final hasHandle = costItems.currentValue == 'a handle item';
      tester.view
        ..physicalSize = const Size(200, 2000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: themedHost(
              SizedBox(
                width: 200,
                height: 2000,
                child: ReorderableListViewLayout.builder(
                  itemCount: 50,
                  onReorderItem: (from, to) {},
                  itemBuilder: (context, index) => SizedBox(
                    key: ValueKey(index),
                    height: 40,
                    child: hasHandle
                        ? const Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: StratumReorderHandle(),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sliver = tester.element(
        find
            .byWidgetPredicate(
              (widget) => widget is SliverMultiBoxAdaptorWidget,
            )
            .first,
      );
      var children = 0;
      var elements = 0;
      var renders = 0;
      var layers = 0;
      void count(Element element) {
        elements += 1;
        if (element is RenderObjectElement) {
          renders += 1;
          if (element.renderObject.debugLayer != null) layers += 1;
        }
        element.visitChildren(count);
      }

      sliver.visitChildren((child) {
        children += 1;
        count(child);
      });
      debugPrint(
        'COST per item: elements ${elements / children}, render objects '
        '${renders / children}, layers ${layers / children}',
      );
      // The item root marker adds three elements and one render object,
      // the item scope one element, and the hit target under the long-press
      // listener one element and one render object, no layer. Each surface
      // that says which presses it takes adds two elements: one in the item,
      // three in the handle. A handle and
      // its Align add 186 elements, 74 render objects, and 6 layers: the
      // handle's narrow box, its Center, and the redirect that grows its
      // touch area past the glyph take 3 elements and 3 render objects
      // over 177 and 71; the move menu trigger's cursor region adds one
      // element and one render object more, and the scope of its focus ring
      // and the builder of its content color two elements.
      final (perItemElements, perItemRenders, perItemLayers) = hasHandle
          ? (224, 91, 7)
          : (35, 16, 1);
      expect(children, 50);
      expect(layers / children, perItemLayers);
      expect(elements / children, perItemElements);
      expect(renders / children, perItemRenders);
    }, variant: costItems);

    testWidgets('with an itemExtent list, a '
        'scroll that, with the cache extent, lands on an exact extent '
        "multiple keeps the same first laid-out index as master's own "
        'fixed-extent list', (tester) async {
      const itemExtent = 50.0;
      const count = 200;
      const offset = 2000.0;

      Future<int> firstIndexAt(Widget app) async {
        await tester.pumpWidget(app);
        tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position
            .jumpTo(offset);
        await tester.pump();
        return laidOut(tester).first;
      }

      final master = await firstIndexAt(
        MaterialApp(
          home: Material(
            child: SizedBox(
              width: 200,
              height: 300,
              child: ListView.builder(
                itemExtent: itemExtent,
                itemCount: count,
                itemBuilder: (context, index) =>
                    SizedBox(key: ValueKey('master $index')),
              ),
            ),
          ),
        ),
      );

      final reorder = await firstIndexAt(
        app(const Harness(count: count, itemExtent: itemExtent)),
      );

      expect(reorder, master);
    });

    testWidgets('under a size grow-in, a moved item sits in the live '
        'screen-reader tree from the first frame it has a size, the frame '
        'after it lands, while its fade still runs', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: ReorderableItemsController())),
      );

      harnessOf(tester).move(3, 1);
      await tester.pump();
      expect(sizeBox(tester, 3).size.height, 0);
      await tester.pump(const Duration(milliseconds: 16));

      expect(sizeBox(tester, 3).size.height, greaterThan(0));
      expect(enteringOpacity(tester, 3), lessThan(0.5));
      expect(_liveSemanticsLabel(tester, '3'), isTrue);
      await tester.pumpAndSettle();
      expect(_liveSemanticsLabel(tester, '3'), isTrue);
      handle.dispose();
    });
  });

  group('ReorderableListViewLayout accessibility gate', () {
    testWidgets('a lift of the item a '
        'leaving item is drawn beside ends that leaving item at once, and the '
        'drop finds none', (tester) async {
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            handles: true,
            itemsController: ReorderableItemsController(),
          ),
        ),
      );
      final harness = harnessOf(tester)..remove(2);
      await tester.pump();
      final leaving = find.byKey(const ValueKey(2), skipOffstage: false);
      expect(leaving, findsOne);

      final gesture = await grabHandle(tester, 3);
      expect(leaving, findsNothing);
      await gesture.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(leaving, findsNothing);
      expect(harness.ends, hasLength(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'a drag that starts on an item still '
      'growing in ends its grow-in at once, and the item lifts at full size',
      (tester) async {
        await tester.pumpWidget(
          app(
            Harness(
              count: 5,
              handles: true,
              itemsController: ReorderableItemsController(),
            ),
            theme: normalTheme(const Duration(seconds: 2)),
          ),
        );
        harnessOf(tester).insert(1, 9);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(offsetBetween(tester, 0, 1), lessThan(80));

        final gesture = await grabHandle(tester, 9);

        expect(runningTransitions(tester), isEmpty);
        expect(offsetBetween(tester, 0, 1), 80);
        // The proxy shows the item at its full 40 px, box and raster alike,
        // though the grab landed on a slot grown only partway: the lift
        // reads the boundary below the grow-in.
        final proxy = tester.widget<RawImage>(find.byType(RawImage));
        final pixelRatio = tester.view.devicePixelRatio;
        expect(tester.getSize(find.byType(RawImage)).height, 40);
        expect(proxy.image!.height / pixelRatio, 40);

        // The drag opens a gap of the item's full slot, as from rest: the
        // frame after the lift lays that slot out at full size.
        for (var i = 0; i < 6; i++) {
          await gesture.moveBy(const Offset(0, 10));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pump(const Duration(seconds: 3));
        expect(offsetBetween(tester, 0, 1), 40);
        await gesture.up();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(harnessOf(tester).moves, [(1, 3)]);
      },
    );

    testWidgets("a lift ends the item's own grow-in through the file's "
        'own ending path, so a later build reads it at rest, never a '
        'leftover entry', (tester) async {
      Animation<double>? incoming;
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            handles: true,
            itemsController: ReorderableItemsController(),
            itemTransitionBuilder: (context, animation, child) {
              // The builder wraps every item, at rest with a
              // completed animation; the entering or leaving one runs.
              if (animation != kAlwaysCompleteAnimation) incoming = animation;
              return FadeTransition(opacity: animation, child: child);
            },
          ),
          theme: normalTheme(const Duration(seconds: 2)),
        ),
      );
      harnessOf(tester).insert(1, 9);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(incoming, isNotNull);

      final gesture = await grabHandle(tester, 9);
      incoming = null;
      await gesture.up();
      await tester.pumpAndSettle();

      expect(
        incoming,
        isNull,
        reason:
            "a lift ends the item's own grow-in through _finishInsert, so "
            'a later build of it reads the default kAlwaysCompleteAnimation, '
            'never the incoming entry the lift only froze in place',
      );
      expect(tester.takeException(), isNull);
    });
  });
}
