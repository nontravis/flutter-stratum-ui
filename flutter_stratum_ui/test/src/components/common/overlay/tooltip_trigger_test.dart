import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_fade.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_test/flutter_test.dart';

const _black = Color(0xFF000000);
const _bubbleKey = Key('bubble');
const _secondBubbleKey = Key('second bubble');
const _tick = Duration(milliseconds: 1);

Widget _bubble(
  BuildContext context,
  StratumOverlaySide side,
  double arrowOffset,
) => const SizedBox(key: _bubbleKey, width: 120, height: 40);

Widget _secondBubble(
  BuildContext context,
  StratumOverlaySide side,
  double arrowOffset,
) => const SizedBox(key: _secondBubbleKey, width: 120, height: 40);

/// A trigger target [name] the tests find by key; [node] makes it focusable.
Widget _target(String name, {FocusNode? node, bool ignoresPointer = false}) {
  Widget target = ColoredBox(
    key: Key(name),
    color: const Color(0x00000000),
    child: const SizedBox(width: 60, height: 40),
  );
  if (node != null) target = Focus(focusNode: node, child: target);
  return ignoresPointer ? IgnorePointer(child: target) : target;
}

TooltipTrigger _trigger({
  required StratumOverlayController controller,
  required Widget child,
  StratumTouchTrigger touchTrigger = StratumTouchTrigger.longPress,
  OverlayChildBuilder builder = _bubble,
  bool isEnabled = true,
  bool interactive = false,
  bool? hostHasKeyboardFocus,
  bool isHeldOpen = false,
}) => TooltipTrigger(
  isEnabled: isEnabled,
  hostHasKeyboardFocus: hostHasKeyboardFocus,
  isHeldOpen: isHeldOpen,
  controller: controller,
  side: StratumOverlaySide.bottom,
  gap: 6,
  triggerLabel: 'trigger',
  touchTrigger: touchTrigger,
  interactive: interactive,
  overlayBuilder: builder,
  child: child,
);

Widget _app(Widget home) => WidgetsApp(
  color: _black,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: Align(alignment: Alignment.topLeft, child: home),
);

Finder get _bubbleFinder => find.byKey(_bubbleKey);

/// Lets the fade-out end and the overlay entry leave the tree.
Future<void> _afterFade(WidgetTester tester) async {
  await tester.pump(overlayFadeOutDuration + _tick);
  await tester.pump();
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(700, 500));
  addTearDown(mouse.removePointer);
  return mouse;
}

Offset _center(WidgetTester tester, String name) =>
    tester.getCenter(find.byKey(Key(name)));

/// A 30 by 20 px control named [name].
Widget _stop(String name) =>
    Focus(debugLabel: name, child: const SizedBox(width: 30, height: 20));

/// A scroll view 100 by 60 px whose [children] stand 200 px apart.
Widget _scrollOf(List<Widget> children, {ScrollController? controller}) =>
    SizedBox(
      width: 100,
      height: 60,
      child: SingleChildScrollView(
        controller: controller,
        child: Column(
          children: [
            for (final child in children) ...[
              child,
              const SizedBox(height: 200),
            ],
          ],
        ),
      ),
    );

/// A lazy list of 60 rows, whose row 3 stays alive off screen with two controls
/// side by side.
Widget _keptList({required ScrollController controller}) => SizedBox(
  width: 100,
  height: 160,
  child: ListView.builder(
    controller: controller,
    itemExtent: 40,
    itemCount: 60,
    itemBuilder: (_, index) => index == 3
        ? _KeptAlive(
            child: Stack(
              children: [
                PositionedDirectional(start: 40, child: _stop('kept end')),
                PositionedDirectional(start: 0, child: _stop('kept start')),
              ],
            ),
          )
        : _stop('row $index'),
  ),
);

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

/// The names of the stops of [child] in the order Tab visits them.
Future<List<String?> Function()> _orderOf(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
}) async {
  final root = FocusNode(canRequestFocus: false, skipTraversal: true);
  addTearDown(root.dispose);
  await tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: Focus(focusNode: root, child: child),
      ),
    ),
  );
  return () => [
    for (final stop in focusStopsInReadingOrder(root, direction))
      stop.debugLabel,
  ];
}

void main() {
  late StratumOverlayController controller;

  setUp(() {
    controller = StratumOverlayController();
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
      controller.dispose();
    });
  });

  group('reading order of the Tab stops', () {
    testWidgets('a control keeps its place before the row below its scroll '
        'view wherever that view stands', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      final order = await _orderOf(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _stop('above'),
            _scrollOf([
              _stop('first'),
              _stop('second'),
              _stop('third'),
            ], controller: scroll),
            _stop('below'),
          ],
        ),
      );

      for (final offset in [0.0, 200.0, scroll.position.maxScrollExtent]) {
        scroll.jumpTo(offset);
        await tester.pump();
        expect(order(), [
          'above',
          'first',
          'second',
          'third',
          'below',
        ], reason: 'at $offset');
      }
    });

    testWidgets('a scroll view inside another one keeps its controls together '
        'wherever either stands', (tester) async {
      final outer = ScrollController();
      final inner = ScrollController();
      addTearDown(outer.dispose);
      addTearDown(inner.dispose);
      final order = await _orderOf(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _scrollOf([
              _stop('before'),
              _scrollOf([
                _stop('inner first'),
                _stop('inner second'),
              ], controller: inner),
              _stop('after'),
            ], controller: outer),
            _stop('below'),
          ],
        ),
      );

      for (final (outerOffset, innerOffset) in [
        (0.0, 0.0),
        (0.0, inner.position.maxScrollExtent),
        (outer.position.maxScrollExtent, 0.0),
      ]) {
        outer.jumpTo(outerOffset);
        inner.jumpTo(innerOffset);
        await tester.pump();
        expect(order(), [
          'before',
          'inner first',
          'inner second',
          'after',
          'below',
        ], reason: 'at $outerOffset and $innerOffset');
      }
    });

    for (final direction in TextDirection.values) {
      testWidgets('of two scroll views side by side, the one at the reading '
          'start comes first, whole, in ${direction.name}', (tester) async {
        final start = ScrollController();
        addTearDown(start.dispose);
        final order = await _orderOf(
          tester,
          direction: direction,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _scrollOf([
                _stop('start first'),
                _stop('start second'),
              ], controller: start),
              _scrollOf([_stop('end first'), _stop('end second')]),
            ],
          ),
        );

        for (final offset in [0.0, start.position.maxScrollExtent]) {
          start.jumpTo(offset);
          await tester.pump();
          expect(order(), [
            'start first',
            'start second',
            'end first',
            'end second',
          ], reason: 'at $offset');
        }
      });
    }

    testWidgets('a control in a header that pins or floats keeps its place '
        'wherever the scroll view stands', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      Widget rows(String name) => SliverToBoxAdapter(
        child: Column(
          children: [
            for (var i = 0; i < 3; i++)
              SizedBox(height: 100, child: _stop('$name $i')),
          ],
        ),
      );
      final order = await _orderOf(
        tester,
        SizedBox(
          width: 100,
          height: 150,
          child: CustomScrollView(
            controller: scroll,
            slivers: [
              PinnedHeaderSliver(child: _stop('pinned')),
              rows('a'),
              SliverPadding(
                padding: const EdgeInsets.only(top: 10),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    PinnedHeaderSliver(child: _stop('group')),
                    rows('b'),
                  ],
                ),
              ),
              SliverFloatingHeader(child: _stop('floating')),
              rows('c'),
            ],
          ),
        ),
      );

      // Back up last, which floats the header in.
      final end = scroll.position.maxScrollExtent;
      for (final offset in [0.0, 150.0, 450.0, end, end - 60]) {
        scroll.jumpTo(offset);
        await tester.pump();
        expect(order(), [
          'pinned',
          for (var i = 0; i < 3; i++) 'a $i',
          'group',
          for (var i = 0; i < 3; i++) 'b $i',
          'floating',
          for (var i = 0; i < 3; i++) 'c $i',
        ], reason: 'at $offset');
      }
    });

    for (final direction in TextDirection.values) {
      testWidgets('a control a lazy list keeps alive off screen comes before '
          'the rows below it in ${direction.name}', (tester) async {
        final scroll = ScrollController();
        addTearDown(scroll.dispose);
        final order = await _orderOf(
          tester,
          direction: direction,
          _keptList(controller: scroll),
        );
        scroll.jumpTo(1200);
        await tester.pump();

        final rows = order();
        expect(rows.first, 'kept start');
        expect(rows[1], 'kept end');
        final indexes = [
          for (final name in rows.skip(2)) int.parse(name!.split(' ').last),
        ];
        expect(indexes, isNotEmpty);
        expect(indexes, orderedEquals([...indexes]..sort()));
      });
    }

    for (final (direction, expected) in [
      (TextDirection.ltr, ['left 0', 'left 1', 'right 0', 'right 1']),
      (TextDirection.rtl, ['right 0', 'right 1', 'left 0', 'left 1']),
    ]) {
      testWidgets('of two slivers side by side, the one at the reading start '
          'comes first in ${direction.name}', (tester) async {
        Widget sliver(String name) => SliverToBoxAdapter(
          child: Column(children: [_stop('$name 0'), _stop('$name 1')]),
        );
        final order = await _orderOf(
          tester,
          direction: direction,
          SizedBox(
            width: 100,
            height: 100,
            child: CustomScrollView(
              slivers: [
                // Flutter puts the first one at the left in both directions.
                SliverCrossAxisGroup(
                  slivers: [sliver('left'), sliver('right')],
                ),
              ],
            ),
          ),
        );

        expect(order(), expected);
      });
    }

    testWidgets('the rows of a reversed list go from the top of the screen, '
        'and each row of a reversed grid from its start', (tester) async {
      final list = await _orderOf(
        tester,
        SizedBox(
          width: 100,
          height: 100,
          child: ListView(
            reverse: true,
            children: [_stop('0'), _stop('1'), _stop('2')],
          ),
        ),
      );
      expect(list(), ['2', '1', '0']);

      final grid = await _orderOf(
        tester,
        SizedBox(
          width: 100,
          height: 100,
          child: GridView.count(
            reverse: true,
            crossAxisCount: 2,
            children: [for (var i = 0; i < 4; i++) _stop('$i')],
          ),
        ),
      );
      expect(grid(), ['2', '3', '0', '1']);
    });

    testWidgets('controls whose tops lie within a px of the next one have one '
        'order, whatever order they are built in', (tester) async {
      Widget at(double left, double top) =>
          Positioned(left: left, top: top, child: _stop('$left'));
      final right = at(80, 0);
      final middle = at(40, 0.8);
      final left = at(0, 1.6);

      for (final children in [
        [right, middle, left],
        [right, left, middle],
        [middle, right, left],
        [middle, left, right],
        [left, right, middle],
        [left, middle, right],
      ]) {
        final order = await _orderOf(
          tester,
          SizedBox(
            key: UniqueKey(),
            width: 120,
            height: 40,
            child: Stack(children: children),
          ),
        );
        expect(order(), ['40.0', '80.0', '0.0']);
      }
    });
  });

  group('pointer', () {
    testWidgets('opens after the hover delay and not before', (tester) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );
      final mouse = await _mouse(tester);

      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipHoverDelay - _tick);
      expect(controller.isOpen, isFalse);
      await tester.pump(_tick * 2);

      expect(controller.isOpen, isTrue);
      expect(_bubbleFinder, findsOneWidget);
    });

    testWidgets('does not open when the pointer leaves before the delay', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );
      final mouse = await _mouse(tester);

      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipHoverDelay - _tick);
      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(tooltipHoverDelay);

      expect(controller.isOpen, isFalse);
    });

    testWidgets('a primary mouse press before the delay keeps it from '
        'opening', (tester) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipHoverDelay ~/ 2);

      await mouse.down(_center(tester, 'trigger'));
      await mouse.up();
      await tester.pump(tooltipHoverDelay);

      expect(controller.isOpen, isFalse);
      expect(_bubbleFinder, findsNothing);
    });

    testWidgets('a pointer that comes back within the leave delay keeps the '
        'one tooltip open', (tester) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipHoverDelay + _tick);
      expect(controller.isOpen, isTrue);

      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(tooltipLeaveDelay ~/ 2);
      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipLeaveDelay + tooltipHoverDelay);

      expect(controller.isOpen, isTrue);
      expect(_bubbleFinder, findsOneWidget);
    });

    testWidgets('closes just after the leave delay once the pointer has left '
        'the trigger and the bubble', (tester) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipHoverDelay + _tick);

      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(tooltipLeaveDelay - _tick);
      expect(controller.isOpen, isTrue);
      await tester.pump(_tick * 2);
      await _afterFade(tester);

      expect(controller.isOpen, isFalse);
      expect(_bubbleFinder, findsNothing);
    });

    testWidgets('stays open while the pointer moves onto the bubble', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipHoverDelay + _tick);

      await mouse.moveTo(tester.getCenter(_bubbleFinder));
      await tester.pump(tooltipLeaveDelay * 3);
      expect(controller.isOpen, isTrue);

      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(tooltipLeaveDelay + _tick);
      expect(controller.isOpen, isFalse);
    });

    for (final (gap, opensAtOnce) in [
      (tooltipSkipWindow - _tick, true),
      (tooltipSkipWindow + _tick, false),
    ]) {
      testWidgets(
        'a rest ${gap.inMilliseconds} ms after another tooltip closed '
        '${opensAtOnce ? 'opens at once' : 'waits the hover delay'}',
        (tester) async {
          final second = StratumOverlayController();
          addTearDown(second.dispose);
          await tester.pumpWidget(
            _app(
              Row(
                textDirection: TextDirection.ltr,
                children: [
                  _trigger(controller: controller, child: _target('first')),
                  _trigger(
                    controller: second,
                    builder: _secondBubble,
                    child: _target('second'),
                  ),
                ],
              ),
            ),
          );
          final mouse = await _mouse(tester);
          await mouse.moveTo(_center(tester, 'first'));
          await tester.pump(tooltipHoverDelay + _tick);
          await mouse.moveTo(const Offset(700, 500));
          await tester.pump(tooltipLeaveDelay);
          expect(controller.isOpen, isFalse);

          await tester.pump(gap);
          await mouse.moveTo(_center(tester, 'second'));
          await tester.pump(_tick);

          expect(second.isOpen, opensAtOnce);
        },
      );
    }

    testWidgets('a rest on the next trigger opens at once while the first '
        'tooltip is still open, and the first closes', (tester) async {
      final second = StratumOverlayController();
      addTearDown(second.dispose);
      await tester.pumpWidget(
        _app(
          Row(
            textDirection: TextDirection.ltr,
            children: [
              _trigger(controller: controller, child: _target('first')),
              _trigger(
                controller: second,
                builder: _secondBubble,
                child: _target('second'),
              ),
            ],
          ),
        ),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'first'));
      await tester.pump(tooltipHoverDelay + _tick);
      expect(controller.isOpen, isTrue);

      await mouse.moveTo(_center(tester, 'second'));
      await tester.pump(_tick);

      expect(second.isOpen, isTrue);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('a trigger that ignores pointers still opens on hover', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            child: _target('trigger', ignoresPointer: true),
          ),
        ),
      );
      final mouse = await _mouse(tester);

      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipHoverDelay + _tick);

      expect(controller.isOpen, isTrue);
    });
  });

  group('focus', () {
    testWidgets('opens at once when the trigger gets keyboard focus', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            child: _target('trigger', node: node),
          ),
        ),
      );

      node.requestFocus();
      await tester.pump();

      expect(controller.isOpen, isTrue);
      expect(_bubbleFinder, findsOneWidget);
    });

    testWidgets('does not open while the interaction mode is touch', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            child: _target('trigger', node: node),
          ),
        ),
      );

      node.requestFocus();
      await tester.pump();

      expect(controller.isOpen, isFalse);
    });

    testWidgets('closes when focus leaves the trigger', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            child: _target('trigger', node: node),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      node.unfocus();
      await tester.pump();

      expect(controller.isOpen, isFalse);
    });

    testWidgets('opens on focus for a trigger that ignores pointers but keeps '
        'focus', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            child: _target('trigger', node: node, ignoresPointer: true),
          ),
        ),
      );

      node.requestFocus();
      await tester.pump();

      expect(controller.isOpen, isTrue);
    });
  });

  group('focus-opened tooltip', () {
    Future<FocusNode> focusOpened(
      WidgetTester tester,
      StratumOverlayController controller,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            child: _target('trigger', node: node),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      return node;
    }

    testWidgets('stays open after a pointer passes over the trigger and '
        'leaves while focus stays', (tester) async {
      await focusOpened(tester, controller);
      final mouse = await _mouse(tester);

      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipLeaveDelay);
      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(tooltipLeaveDelay * 3);

      expect(controller.isOpen, isTrue);
    });

    testWidgets('stays open when focus leaves under a resting pointer, and '
        'closes once the pointer leaves', (tester) async {
      final node = await focusOpened(tester, controller);
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));
      node.unfocus();
      await tester.pump(tooltipLeaveDelay * 3);

      expect(controller.isOpen, isTrue);

      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(tooltipLeaveDelay + _tick);

      expect(controller.isOpen, isFalse);
    });

    testWidgets('a hover-opened tooltip that gains focus stays while focus '
        'stays', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            child: _target('trigger', node: node),
          ),
        ),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipHoverDelay + _tick);
      node.requestFocus();
      await tester.pump();

      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(tooltipLeaveDelay * 3);

      expect(controller.isOpen, isTrue);
    });

    testWidgets('closes when focus leaves after a pointer has passed over', (
      tester,
    ) async {
      final node = await focusOpened(tester, controller);
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));
      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(tooltipLeaveDelay * 3);

      node.unfocus();
      await tester.pump();

      expect(controller.isOpen, isFalse);
    });

    testWidgets('closes on Escape while the pointer is away', (tester) async {
      await focusOpened(tester, controller);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(controller.isOpen, isFalse);
    });

    testWidgets('a tooltip opened by hover still closes after the leave '
        'delay', (tester) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipHoverDelay + _tick);

      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(tooltipLeaveDelay + _tick);

      expect(controller.isOpen, isFalse);
    });
  });

  group('focus source', () {
    testWidgets('a mouse click that focuses the trigger does not open it', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: node.requestFocus,
              child: _target('trigger', node: node),
            ),
          ),
        ),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));

      await mouse.down(_center(tester, 'trigger'));
      await mouse.up();
      await tester.pump();

      expect(node.hasFocus, isTrue);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('tabbing to the trigger opens it at once', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            child: _target('trigger', node: node),
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(node.hasFocus, isTrue);
      expect(controller.isOpen, isTrue);
    });
  });

  group('host focus', () {
    Future<void> pumpHost(WidgetTester tester, {bool? hasFocus}) async {
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            hostHasKeyboardFocus: hasFocus,
            child: _target('trigger'),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('opens at once when the host gains keyboard focus and closes '
        'when it loses it', (tester) async {
      await pumpHost(tester, hasFocus: false);

      await pumpHost(tester, hasFocus: true);
      expect(controller.isOpen, isTrue);

      await pumpHost(tester, hasFocus: false);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('opens when it mounts with a host that holds focus', (
      tester,
    ) async {
      await pumpHost(tester, hasFocus: true);
      await tester.pump();

      expect(controller.isOpen, isTrue);
    });

    testWidgets('stays open when the host loses focus under a resting '
        'pointer', (tester) async {
      await pumpHost(tester, hasFocus: true);
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump();

      await pumpHost(tester, hasFocus: false);

      expect(controller.isOpen, isTrue);
    });

    testWidgets('a pointer press keeps the host focus from opening it', (
      tester,
    ) async {
      await pumpHost(tester, hasFocus: false);
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));
      await mouse.down(_center(tester, 'trigger'));

      await pumpHost(tester, hasFocus: true);
      await tester.pump();

      expect(controller.isOpen, isFalse);
      await mouse.up();
      await tester.pump();
    });
  });

  group('touch', () {
    testWidgets('opens on a long-press and closes after the hold', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );

      final finger = await tester.startGesture(_center(tester, 'trigger'));
      await tester.pump(tooltipLongPressTimeout - _tick);
      expect(controller.isOpen, isFalse);
      await tester.pump(_tick * 2);
      expect(controller.isOpen, isTrue);

      await finger.up();
      await tester.pump(tooltipTouchHold - _tick);
      expect(controller.isOpen, isTrue);
      await tester.pump(_tick * 2);
      await _afterFade(tester);

      expect(controller.isOpen, isFalse);
      expect(_bubbleFinder, findsNothing);
    });

    testWidgets('a stylus long-press opens it as a finger does', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );

      final stylus = await tester.startGesture(
        _center(tester, 'trigger'),
        kind: PointerDeviceKind.stylus,
      );
      await tester.pump(tooltipLongPressTimeout + _tick);
      await stylus.up();

      expect(controller.isOpen, isTrue);
    });

    testWidgets('a long-press that slides away does not open', (tester) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );

      final finger = await tester.startGesture(_center(tester, 'trigger'));
      await finger.moveBy(const Offset(0, 80));
      await tester.pump(tooltipLongPressTimeout + _tick);
      await finger.up();

      expect(controller.isOpen, isFalse);
    });

    testWidgets('a trigger that ignores pointers still opens on a long-press', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            child: _target('trigger', ignoresPointer: true),
          ),
        ),
      );

      final finger = await tester.startGesture(_center(tester, 'trigger'));
      await tester.pump(tooltipLongPressTimeout + _tick);
      await finger.up();

      expect(controller.isOpen, isTrue);
    });

    testWidgets('a tap opens it when the tap trigger is set, beside the '
        "child's own tap", (tester) async {
      var childTaps = 0;
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            touchTrigger: StratumTouchTrigger.tap,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => childTaps++,
              child: _target('trigger'),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('trigger')));
      await tester.pump();

      expect(controller.isOpen, isTrue);
      expect(childTaps, 1);
    });

    testWidgets('a tap opens nothing while the long-press is the trigger', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );

      await tester.tap(find.byKey(const Key('trigger')));
      await tester.pump(tooltipHoverDelay);

      expect(controller.isOpen, isFalse);
    });

    Widget pressableTrigger(VoidCallback onTap, {bool isEnabled = true}) =>
        _app(
          _trigger(
            controller: controller,
            isEnabled: isEnabled,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: _target('trigger'),
            ),
          ),
        );

    testWidgets('under a no-long-press scope a touch long press opens '
        'nothing', (tester) async {
      await tester.pumpWidget(
        _app(
          NoLongPressTooltip(
            child: _trigger(controller: controller, child: _target('trigger')),
          ),
        ),
      );

      await tester.longPress(find.byKey(const Key('trigger')));
      await tester.pump(tooltipTouchHold + _tick);

      expect(controller.isOpen, isFalse);
      expect(_bubbleFinder, findsNothing);
    });

    testWidgets('under a no-long-press scope a pointer rest still opens '
        'it', (tester) async {
      await tester.pumpWidget(
        _app(
          NoLongPressTooltip(
            child: _trigger(controller: controller, child: _target('trigger')),
          ),
        ),
      );
      final mouse = await _mouse(tester);

      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipHoverDelay + _tick);

      expect(controller.isOpen, isTrue);
    });

    testWidgets("a long-press opens it and never runs the child's tap, while "
        'a tap still does', (tester) async {
      var childTaps = 0;
      await tester.pumpWidget(pressableTrigger(() => childTaps++));

      await tester.longPress(find.byKey(const Key('trigger')));
      await tester.pump();
      expect(controller.isOpen, isTrue);
      expect(childTaps, 0);
      await tester.pump(tooltipTouchHold + _tick);
      await _afterFade(tester);

      await tester.tap(find.byKey(const Key('trigger')));
      await tester.pump();
      expect(childTaps, 1);
    });

    testWidgets('a long-press on a child with a long press of its own runs '
        'that long press only: it opens nothing and runs no tap', (
      tester,
    ) async {
      var childTaps = 0;
      var childLongPresses = 0;
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => childTaps++,
              onLongPress: () => childLongPresses++,
              child: _target('trigger'),
            ),
          ),
        ),
      );

      await tester.longPress(find.byKey(const Key('trigger')));
      await tester.pump();

      expect(controller.isOpen, isFalse);
      expect(childLongPresses, 1);
      expect(childTaps, 0);
      await tester.pump(tooltipTouchHold + _tick);
      await _afterFade(tester);
    });

    testWidgets("an inactive trigger leaves a long-press to the child's tap", (
      tester,
    ) async {
      var childTaps = 0;
      await tester.pumpWidget(
        pressableTrigger(() => childTaps++, isEnabled: false),
      );

      await tester.longPress(find.byKey(const Key('trigger')));
      await tester.pump();

      expect(controller.isOpen, isFalse);
      expect(childTaps, 1);
    });

    testWidgets('a trigger that turns inactive during a hold leaves the '
        "press to the child's tap", (tester) async {
      var childTaps = 0;
      await tester.pumpWidget(pressableTrigger(() => childTaps++));
      final press = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('trigger'))),
      );
      await tester.pump(const Duration(milliseconds: 100));

      await tester.pumpWidget(
        pressableTrigger(() => childTaps++, isEnabled: false),
      );
      await tester.pump(kLongPressTimeout);
      await press.up();
      await tester.pump();

      expect(controller.isOpen, isFalse);
      expect(childTaps, 1);
    });

    testWidgets('a mouse click does not open it when the tap trigger is set', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            touchTrigger: StratumTouchTrigger.tap,
            child: _target('trigger'),
          ),
        ),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));

      await mouse.down(_center(tester, 'trigger'));
      await mouse.up();
      await tester.pump(tooltipHoverDelay - _tick);

      expect(controller.isOpen, isFalse);
    });

    testWidgets('a stylus tap on a hovered trigger opens nothing once the '
        'hover wait ends', (tester) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );
      final stylus = await tester.createGesture(kind: PointerDeviceKind.stylus);
      await stylus.addPointer(location: const Offset(700, 500));
      addTearDown(stylus.removePointer);
      await stylus.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipHoverDelay - const Duration(milliseconds: 400));

      await stylus.down(_center(tester, 'trigger'));
      await stylus.up();
      await tester.pump(tooltipHoverDelay);

      expect(controller.isOpen, isFalse);
    });
  });

  group('held open', () {
    late FocusNode node;

    setUp(() => node = FocusNode());
    tearDown(() => node.dispose());

    Future<void> pumpHeld(WidgetTester tester, {required bool isHeld}) async {
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            isHeldOpen: isHeld,
            child: _target('trigger', node: node),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('a held bubble stays through pointer leave, focus loss, and '
        'the touch hold', (tester) async {
      await pumpHeld(tester, isHeld: true);
      controller.open();
      await tester.pump();

      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));
      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(tooltipLeaveDelay + _tick);
      expect(controller.isOpen, isTrue, reason: 'pointer leave');

      node.requestFocus();
      await tester.pump();
      node.unfocus();
      await tester.pump();
      expect(controller.isOpen, isTrue, reason: 'focus loss');

      await tester.longPressAt(_center(tester, 'trigger'));
      await tester.pump(tooltipTouchHold + _tick);
      expect(controller.isOpen, isTrue, reason: 'touch hold');
    });

    testWidgets('a bubble let go closes, unless the pointer or the focus still '
        'holds it', (tester) async {
      await pumpHeld(tester, isHeld: true);
      controller.open();
      await pumpHeld(tester, isHeld: false);
      expect(controller.isOpen, isFalse);

      await pumpHeld(tester, isHeld: true);
      controller.open();
      node.requestFocus();
      await tester.pump();
      await pumpHeld(tester, isHeld: false);
      expect(controller.isOpen, isTrue, reason: 'focus');
      node.unfocus();
      await tester.pump();
      expect(controller.isOpen, isFalse);

      await pumpHeld(tester, isHeld: true);
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));
      controller.open();
      await tester.pump();
      await pumpHeld(tester, isHeld: false);
      expect(controller.isOpen, isTrue, reason: 'pointer');
      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(tooltipLeaveDelay + _tick);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('Escape, another tooltip, and a trigger scrolled off the '
        'screen each close a held bubble at once', (tester) async {
      final other = StratumOverlayController();
      final scroll = ScrollController();
      addTearDown(other.dispose);
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            controller: scroll,
            child: Column(
              children: [
                _trigger(
                  controller: controller,
                  isHeldOpen: true,
                  child: _target('held'),
                ),
                _trigger(
                  controller: other,
                  builder: _secondBubble,
                  child: _target('other'),
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      );

      controller.open();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(controller.isOpen, isFalse, reason: 'Escape');

      controller.open();
      await tester.pump();
      other.open();
      await tester.pump();
      expect(controller.isOpen, isFalse, reason: 'another tooltip');

      controller.open();
      await tester.pump();
      scroll.jumpTo(600);
      await tester.pump();
      expect(controller.isOpen, isFalse, reason: 'off the screen');
    });
  });

  group('interactive', () {
    testWidgets('a long-press opens it with no timeout, and an outside tap '
        'closes it', (tester) async {
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            interactive: true,
            child: _target('trigger'),
          ),
        ),
      );

      await tester.longPress(find.byKey(const Key('trigger')));
      await tester.pump(tooltipTouchHold * 10);
      expect(controller.isOpen, isTrue);

      await tester.tapAt(const Offset(700, 500));
      await tester.pump();
      await _afterFade(tester);

      expect(controller.isOpen, isFalse);
      expect(_bubbleFinder, findsNothing);
    });

    testWidgets('a tap on the bubble leaves it open', (tester) async {
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            interactive: true,
            child: _target('trigger'),
          ),
        ),
      );
      controller.open();
      await tester.pump();

      await tester.tap(_bubbleFinder, warnIfMissed: false);
      await tester.pump(tooltipLeaveDelay * 3);

      expect(controller.isOpen, isTrue);
    });

    testWidgets('stays open while focus moves from the trigger into the '
        'bubble, and closes when focus leaves both', (tester) async {
      final triggerNode = FocusNode();
      final bubbleNode = FocusNode();
      final otherNode = FocusNode();
      addTearDown(triggerNode.dispose);
      addTearDown(bubbleNode.dispose);
      addTearDown(otherNode.dispose);
      await tester.pumpWidget(
        _app(
          Row(
            children: [
              _trigger(
                controller: controller,
                interactive: true,
                builder: (context, side, arrowOffset) => Focus(
                  focusNode: bubbleNode,
                  child: _bubble(context, side, arrowOffset),
                ),
                child: _target('trigger', node: triggerNode),
              ),
              _target('other', node: otherNode),
            ],
          ),
        ),
      );
      triggerNode.requestFocus();
      await tester.pump();
      expect(controller.isOpen, isTrue);

      bubbleNode.requestFocus();
      await tester.pump(tooltipLeaveDelay * 3);
      expect(controller.isOpen, isTrue);

      otherNode.requestFocus();
      await tester.pump(tooltipLeaveDelay * 3);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('Tab visits the controls of the bubble row by row, even when '
        'a later row starts further left', (tester) async {
      final triggerNode = FocusNode();
      final first = FocusNode();
      final second = FocusNode();
      addTearDown(triggerNode.dispose);
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      Widget control(FocusNode node) =>
          Focus(focusNode: node, child: const SizedBox(width: 30, height: 20));
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            interactive: true,
            builder: (context, side, arrowOffset) => SizedBox(
              width: 100,
              height: 60,
              child: Stack(
                children: [
                  Positioned(left: 50, top: 0, child: control(first)),
                  Positioned(left: 0, top: 30, child: control(second)),
                ],
              ),
            ),
            child: _target('trigger', node: triggerNode),
          ),
        ),
      );
      triggerNode.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(first.hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(second.hasPrimaryFocus, isTrue);
    });

    for (final isBackward in [false, true]) {
      testWidgets(
        '${isBackward ? 'Shift+Tab' : 'Tab'} from a control a lazy list keeps '
        'alive off screen brings it back and goes on from there',
        (tester) async {
          final scroll = ScrollController();
          final triggerNode = FocusNode();
          addTearDown(scroll.dispose);
          addTearDown(triggerNode.dispose);
          await tester.pumpWidget(
            _app(
              _trigger(
                controller: controller,
                interactive: true,
                builder: (context, side, arrowOffset) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _keptList(controller: scroll),
                    _stop('below'),
                  ],
                ),
                child: _target('trigger', node: triggerNode),
              ),
            ),
          );
          triggerNode.requestFocus();
          await tester.pumpAndSettle();
          final edge = isBackward ? 'kept start' : 'kept end';
          final kept = FocusManager.instance.rootScope.descendants.firstWhere(
            (node) => node.debugLabel == edge,
          )..requestFocus();
          await tester.pumpAndSettle();
          scroll.jumpTo(1200);
          await tester.pumpAndSettle();
          expect(kept.rect.isFinite, isFalse);

          if (isBackward) {
            await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          }
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          if (isBackward) {
            await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          }
          await tester.pumpAndSettle();

          expect(
            FocusManager.instance.primaryFocus?.debugLabel,
            isBackward ? 'row 2' : 'row 4',
          );
          expect(scroll.offset, lessThan(200));
        },
      );
    }

    testWidgets('the scope a bubble reads closes it', (tester) async {
      late BuildContext inside;
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            interactive: true,
            builder: (context, side, arrowOffset) => Builder(
              builder: (context) {
                inside = context;
                return _bubble(context, side, arrowOffset);
              },
            ),
            child: _target('trigger'),
          ),
        ),
      );
      controller.open();
      await tester.pump();

      expect(TooltipActionScope.of(inside).triggerLabel, 'trigger');
      TooltipActionScope.of(inside).close();
      await tester.pump();
      await _afterFade(tester);

      expect(controller.isOpen, isFalse);
      expect(_bubbleFinder, findsNothing);
    });

    testWidgets('a hint that is not interactive holds no scope and still '
        'closes after the touch hold', (tester) async {
      late BuildContext inside;
      await tester.pumpWidget(
        _app(
          _trigger(
            controller: controller,
            builder: (context, side, arrowOffset) => Builder(
              builder: (context) {
                inside = context;
                return _bubble(context, side, arrowOffset);
              },
            ),
            child: _target('trigger'),
          ),
        ),
      );

      final finger = await tester.startGesture(_center(tester, 'trigger'));
      await tester.pump(tooltipLongPressTimeout + _tick);
      await finger.up();
      expect(TooltipActionScope.maybeOf(inside), isNull);
      await tester.pump(tooltipTouchHold + _tick);
      await _afterFade(tester);

      expect(controller.isOpen, isFalse);
    });
  });

  group('one at a time', () {
    testWidgets('opening a second tooltip closes the first', (tester) async {
      final second = StratumOverlayController();
      addTearDown(second.dispose);
      await tester.pumpWidget(
        _app(
          Row(
            textDirection: TextDirection.ltr,
            children: [
              _trigger(controller: controller, child: _target('first')),
              _trigger(
                controller: second,
                builder: _secondBubble,
                child: _target('second'),
              ),
            ],
          ),
        ),
      );

      controller.open();
      await tester.pump();
      second.open();
      await tester.pump();

      expect(controller.isOpen, isFalse);
      expect(second.isOpen, isTrue);
    });

    testWidgets('opening a popover closes the open tooltip, not the reverse', (
      tester,
    ) async {
      final popover = StratumOverlayController();
      addTearDown(popover.dispose);
      await tester.pumpWidget(
        _app(
          Row(
            textDirection: TextDirection.ltr,
            children: [
              _trigger(controller: controller, child: _target('tooltip')),
              AnchoredOverlay(
                controller: popover,
                side: StratumOverlaySide.bottom,
                kind: OverlayKind.popover,
                overlayBuilder: _secondBubble,
                child: _target('popover'),
              ),
            ],
          ),
        ),
      );
      controller.open();
      await tester.pump();

      popover.open();
      await tester.pump();
      expect(controller.isOpen, isFalse);
      expect(popover.isOpen, isTrue);

      controller.open();
      await tester.pump();
      expect(controller.isOpen, isTrue);
      expect(popover.isOpen, isTrue);
    });
  });

  group('Escape', () {
    Widget probed(int Function() onDismiss, Widget child) => Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: {
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) => onDismiss(),
          ),
        },
        child: child,
      ),
    );

    testWidgets('closes only the topmost overlay, then reaches the surface', (
      tester,
    ) async {
      var dismissed = 0;
      final popover = StratumOverlayController();
      final node = FocusNode();
      addTearDown(popover.dispose);
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _app(
          probed(
            () => dismissed++,
            Row(
              textDirection: TextDirection.ltr,
              children: [
                _trigger(
                  controller: controller,
                  child: _target('tooltip', node: node),
                ),
                AnchoredOverlay(
                  controller: popover,
                  side: StratumOverlaySide.bottom,
                  kind: OverlayKind.popover,
                  overlayBuilder: _secondBubble,
                  child: _target('popover'),
                ),
              ],
            ),
          ),
        ),
      );
      popover.open();
      await tester.pump();
      node.requestFocus();
      await tester.pump();
      expect(controller.isOpen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(controller.isOpen, isFalse);
      expect(popover.isOpen, isTrue);
      expect(dismissed, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(popover.isOpen, isFalse);
      expect(dismissed, 0);
      expect(node.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(dismissed, 1);
    });

    testWidgets('an overlay under a pushed route stays open while Escape '
        "reaches the route's own handler", (tester) async {
      var dismissed = 0;
      final popover = StratumOverlayController();
      addTearDown(popover.dispose);
      await tester.pumpWidget(
        _app(
          AnchoredOverlay(
            controller: popover,
            side: StratumOverlaySide.bottom,
            kind: OverlayKind.popover,
            overlayBuilder: _secondBubble,
            child: _target('popover'),
          ),
        ),
      );
      popover.open();
      await tester.pump();
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push<void>(
            PageRouteBuilder<void>(
              pageBuilder: (context, _, _) => probed(
                () => dismissed++,
                const Focus(autofocus: true, child: SizedBox.expand()),
              ),
            ),
          );
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(dismissed, 1);
      expect(popover.isOpen, isTrue);
    });

    testWidgets('an overlay inside a nested navigator stays open while a '
        'route pushed on the root takes Escape', (tester) async {
      var dismissed = 0;
      final popover = StratumOverlayController();
      addTearDown(popover.dispose);
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 300,
            height: 300,
            child: Navigator(
              onGenerateRoute: (settings) => PageRouteBuilder<void>(
                settings: settings,
                pageBuilder: (context, _, _) => Align(
                  alignment: Alignment.topLeft,
                  child: AnchoredOverlay(
                    controller: popover,
                    side: StratumOverlaySide.bottom,
                    kind: OverlayKind.popover,
                    overlayBuilder: _secondBubble,
                    child: _target('popover'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      popover.open();
      await tester.pump();
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push<void>(
            PageRouteBuilder<void>(
              pageBuilder: (context, _, _) => probed(
                () => dismissed++,
                const Focus(autofocus: true, child: SizedBox.expand()),
              ),
            ),
          );
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(dismissed, 1);
      expect(popover.isOpen, isTrue);
    });

    testWidgets('an overlay whose host moved to a new parent still closes on '
        'Escape', (tester) async {
      final popover = StratumOverlayController();
      final hostKey = GlobalKey();
      addTearDown(popover.dispose);
      Widget host() => AnchoredOverlay(
        key: hostKey,
        controller: popover,
        side: StratumOverlaySide.bottom,
        kind: OverlayKind.popover,
        overlayBuilder: _secondBubble,
        child: _target('popover'),
      );
      await tester.pumpWidget(_app(Column(children: [host()])));
      popover.open();
      await tester.pump();

      await tester.pumpWidget(_app(Row(children: [host()])));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(popover.isOpen, isFalse);
    });

    testWidgets('a held Escape closes one overlay, not the one below or the '
        'surface', (tester) async {
      var dismissed = 0;
      final popover = StratumOverlayController();
      final node = FocusNode();
      addTearDown(popover.dispose);
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _app(
          probed(
            () => dismissed++,
            Row(
              textDirection: TextDirection.ltr,
              children: [
                _trigger(
                  controller: controller,
                  child: _target('tooltip', node: node),
                ),
                AnchoredOverlay(
                  controller: popover,
                  side: StratumOverlaySide.bottom,
                  kind: OverlayKind.popover,
                  overlayBuilder: _secondBubble,
                  child: _target('popover'),
                ),
              ],
            ),
          ),
        ),
      );
      popover.open();
      await tester.pump();
      node.requestFocus();
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(controller.isOpen, isFalse);
      expect(popover.isOpen, isTrue);
      expect(dismissed, 0);
    });

    testWidgets('closes a tooltip opened by hover while focus is elsewhere', (
      tester,
    ) async {
      var dismissed = 0;
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _app(
          probed(
            () => dismissed++,
            Row(
              textDirection: TextDirection.ltr,
              children: [
                _trigger(controller: controller, child: _target('trigger')),
                _target('other', node: other),
              ],
            ),
          ),
        ),
      );
      other.requestFocus();
      final mouse = await _mouse(tester);
      await mouse.moveTo(_center(tester, 'trigger'));
      await tester.pump(tooltipHoverDelay + _tick);
      expect(controller.isOpen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(controller.isOpen, isFalse);
      expect(dismissed, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(dismissed, 1);
    });
  });

  group('controller', () {
    testWidgets('open and close drive the tooltip', (tester) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );

      controller.open();
      await tester.pump();
      expect(_bubbleFinder, findsOneWidget);

      controller.close();
      await _afterFade(tester);
      expect(_bubbleFinder, findsNothing);
    });

    testWidgets('a disabled trigger opens nothing, and closes what was open', (
      tester,
    ) async {
      Widget app({required bool isEnabled}) => _app(
        _trigger(
          controller: controller,
          isEnabled: isEnabled,
          child: _target('trigger'),
        ),
      );
      await tester.pumpWidget(app(isEnabled: true));
      controller.open();
      await tester.pump();
      expect(_bubbleFinder, findsOneWidget);

      await tester.pumpWidget(app(isEnabled: false));
      await _afterFade(tester);
      expect(controller.isOpen, isFalse);
      expect(_bubbleFinder, findsNothing);

      controller.open();
      await _afterFade(tester);
      expect(controller.isOpen, isFalse);
      expect(_bubbleFinder, findsNothing);
    });

    testWidgets('a tooltip closed by disabling leaves no touch hold to close '
        'the next one', (tester) async {
      Widget app({required bool isEnabled}) => _app(
        _trigger(
          controller: controller,
          isEnabled: isEnabled,
          child: _target('trigger'),
        ),
      );
      await tester.pumpWidget(app(isEnabled: true));
      final finger = await tester.startGesture(_center(tester, 'trigger'));
      await tester.pump(tooltipLongPressTimeout + _tick);
      await finger.up();
      await tester.pump(_tick);

      await tester.pumpWidget(app(isEnabled: false));
      await _afterFade(tester);
      await tester.pumpWidget(app(isEnabled: true));
      controller.open();
      await tester.pump(tooltipTouchHold);

      expect(controller.isOpen, isTrue);
    });
  });

  group('lifecycle', () {
    testWidgets(
      'removing the trigger mid-delay leaves no bubble and no timer',
      (tester) async {
        await tester.pumpWidget(
          _app(_trigger(controller: controller, child: _target('trigger'))),
        );
        final mouse = await _mouse(tester);
        await mouse.moveTo(_center(tester, 'trigger'));
        await tester.pump(tooltipHoverDelay - _tick);

        await tester.pumpWidget(_app(const SizedBox()));
        await tester.pump(tooltipHoverDelay);

        expect(tester.takeException(), isNull);
        expect(_bubbleFinder, findsNothing);
      },
    );

    testWidgets('removing the trigger while open leaves no bubble', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );
      controller.open();
      await tester.pump();
      expect(_bubbleFinder, findsOneWidget);

      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pump(tooltipTouchHold);

      expect(tester.takeException(), isNull);
      expect(_bubbleFinder, findsNothing);
    });

    testWidgets('removing the trigger just after a close leaves no timer', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_trigger(controller: controller, child: _target('trigger'))),
      );
      controller.open();
      await tester.pump();
      controller.close();
      await tester.pump();

      await tester.pumpWidget(_app(const SizedBox()));

      expect(tester.takeException(), isNull);
    });

    for (final isOpen in [false, true]) {
      testWidgets(
        'a route popped ${isOpen ? 'while open' : 'mid-delay'} leaves no '
        'bubble and no timer',
        (tester) async {
          await tester.pumpWidget(_app(const SizedBox()));
          final navigator = tester.state<NavigatorState>(find.byType(Navigator))
            ..push<void>(
              PageRouteBuilder<void>(
                pageBuilder: (context, _, _) => Align(
                  alignment: Alignment.topLeft,
                  child: _trigger(
                    controller: controller,
                    child: _target('trigger'),
                  ),
                ),
              ),
            );
          await tester.pumpAndSettle();
          if (isOpen) {
            controller.open();
            await tester.pump();
          } else {
            final mouse = await _mouse(tester);
            await mouse.moveTo(_center(tester, 'trigger'));
            await tester.pump(tooltipHoverDelay - _tick);
          }

          navigator.pop();
          await tester.pumpAndSettle();
          await tester.pump(tooltipHoverDelay);

          expect(tester.takeException(), isNull);
          expect(_bubbleFinder, findsNothing);
        },
      );
    }
  });
}
