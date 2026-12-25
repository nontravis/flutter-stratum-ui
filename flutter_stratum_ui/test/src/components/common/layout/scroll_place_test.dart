import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/nested_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

const _platforms = TargetPlatformVariant({
  TargetPlatform.macOS,
  TargetPlatform.android,
});
const _offset = 300.0;
const _hostKey = ValueKey<String>('host');

/// A numbered row whose State a test can compare before and after a change.
class _Row extends StatefulWidget {
  const new(this.index, {super.key, this.height = 20, this.takesFocus = false});

  final int index;
  final double height;

  /// Whether the row owns a focus node, as a button in a list does.
  final bool takesFocus;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  @override
  Widget build(BuildContext context) {
    final row = SizedBox(
      height: widget.height,
      child: Text('Row ${widget.index}', style: const TextStyle(fontSize: 8)),
    );
    return widget.takesFocus ? Focus(child: row) : row;
  }
}

/// What a reader sees at the start of a viewport.
class _Place {
  const new({
    required this.row,
    required this.shift,
    required this.state,
    required this.pixels,
  });

  /// The first row that shows, and its px from the viewport's start.
  final int? row;
  final double shift;
  final State? state;
  final double pixels;
}

Finder _scrollsIn(Finder host) =>
    find.descendant(of: host, matching: find.byType(Scrollable));

/// The position of the scroll view in [host] that can move.
ScrollPosition _moving(WidgetTester tester, Finder host) => tester
    .stateList<ScrollableState>(_scrollsIn(host))
    .map((state) => state.position)
    .firstWhere((position) => position.maxScrollExtent > 0);

_Place _read(WidgetTester tester, Finder host, {Axis axis = Axis.vertical}) {
  final view = tester.getRect(_scrollsIn(host).first);
  _RowState? top;
  var shift = 0.0;
  for (final element
      in find.descendant(of: host, matching: find.byType(_Row)).evaluate()) {
    final state = (element as StatefulElement).state as _RowState;
    final box = element.renderObject! as RenderBox;
    if (!box.hasSize) continue;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    final (start, end) = axis == Axis.vertical
        ? (rect.top - view.top, rect.bottom - view.top)
        : (rect.left - view.left, rect.right - view.left);
    if (end <= 0.5) continue;
    if (top != null && start >= shift) continue;
    top = state;
    shift = start;
  }
  return _Place(
    row: top?.widget.index,
    shift: shift,
    state: top,
    pixels: _moving(tester, host).pixels,
  );
}

void _expectKept(_Place before, _Place after) {
  expect(after.pixels, _offset);
  expect(after.row, before.row, reason: 'the first row in view');
  expect(after.shift, moreOrLessEquals(before.shift, epsilon: 1));
  expect(after.state, same(before.state), reason: "the row's State");
}

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Align(alignment: Alignment.topCenter, child: child),
  ),
);

Widget _sized(Widget child) =>
    SizedBox(key: _hostKey, width: 100, height: 200, child: child);

/// Scrolls [first] to [_offset], pumps each of [changes] in turn, and expects
/// the same content in the first frame after each and once it settles.
Future<void> _expectKeptThrough(
  WidgetTester tester,
  Widget first,
  List<Widget> changes, {
  Axis axis = Axis.vertical,
}) async {
  final host = find.byKey(_hostKey);
  await tester.pumpWidget(_app(_sized(first)));
  _moving(tester, host).jumpTo(_offset);
  await tester.pumpAndSettle();
  final before = _read(tester, host, axis: axis);
  expect(before.pixels, _offset);
  expect(before.row, isNot(0));

  for (final change in changes) {
    await tester.pumpWidget(_app(_sized(change)));
    _expectKept(before, _read(tester, host, axis: axis));
    await tester.pumpAndSettle();
    _expectKept(before, _read(tester, host, axis: axis));
  }
}

Widget _list(
  bool? focusable, {
  ScrollController? controller,
  String? label,
  bool itemsTakeFocus = false,
}) => ListViewLayout.builder(
  focusable: focusable,
  controller: controller,
  semanticsLabel: label,
  itemCount: 100,
  itemBuilder: (_, index) => _Row(index, takesFocus: itemsTakeFocus),
);

/// A list that is the body of a nested scroll view: the nested view itself
/// takes no `focusable`, so its body's list changes instead.
Widget _nested(bool focusable) => NestedScrollViewLayout(
  headerSliverBuilder: (_, _) => const [
    SliverToBoxAdapter(child: SizedBox(height: 60)),
  ],
  body: _list(focusable),
);

FocusNode _node() {
  final node = FocusNode();
  addTearDown(node.dispose);
  return node;
}

ScrollController _controller() {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  return controller;
}

/// The color of the ring the area paints, the last `drawDRRect` under its
/// focus border.
Color _ringColor(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(find.byType(StratumFocusBorder)),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

void _useTraditionalHighlight() {
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
}

/// [area] between the focus stops [previous] and [next].
Widget _between(
  Widget area, {
  required FocusNode previous,
  required FocusNode next,
}) => _app(
  Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Focus(focusNode: previous, child: const SizedBox.square(dimension: 10)),
      _sized(area),
      Focus(focusNode: next, child: const SizedBox.square(dimension: 10)),
    ],
  ),
);

/// Tabs from [previous] into the area and returns the node that holds focus.
Future<FocusNode?> _tabIn(WidgetTester tester, FocusNode previous) async {
  previous.requestFocus();
  await tester.pump();
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
  final held = FocusManager.instance.primaryFocus;
  expect(held?.debugLabel, 'ScrollFocus');
  return held;
}

/// Something that takes primary focus from the page and gives it back, with
/// no move by the person.
class _Interruption {
  const new(
    this.name, {
    required this.start,
    required this.end,
    required this.hidesPage,
  });

  final String name;
  final Future<void> Function(WidgetTester tester) start;
  final Future<void> Function(WidgetTester tester) end;

  /// Whether the page below leaves the semantics tree meanwhile.
  final bool hidesPage;
}

const _interruptions = [
  _Interruption(
    'an inactive window',
    start: _deactivateWindow,
    end: _activateWindow,
    hidesPage: false,
  ),
  _Interruption(
    'a dialog',
    start: _openDialog,
    end: _closeDialog,
    hidesPage: true,
  ),
];

Future<void> _deactivateWindow(WidgetTester tester) async {
  addTearDown(
    () => tester.binding.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    ),
  );
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
}

Future<void> _activateWindow(WidgetTester tester) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

Future<void> _openDialog(WidgetTester tester) async {
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .push(
        PageRouteBuilder<void>(
          opaque: false,
          pageBuilder: (_, _, _) => const Focus(
            autofocus: true,
            child: SizedBox.square(dimension: 10),
          ),
        ),
      );
}

Future<void> _closeDialog(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator)).pop();
}

void main() {
  testWidgets(
    "a list keeps its place and its rows' state when it stops and starts "
    'taking focus',
    (tester) async {
      await _expectKeptThrough(tester, _list(true), [
        _list(false),
        _list(true),
      ]);
    },
    variant: _platforms,
  );

  testWidgets(
    "a list with the app's controller keeps its place when it stops and "
    'starts taking focus',
    (tester) async {
      final controller = _controller();

      await _expectKeptThrough(tester, _list(true, controller: controller), [
        _list(false, controller: controller),
        _list(true, controller: controller),
      ]);

      expect(controller.positions, hasLength(1));
    },
    variant: _platforms,
  );

  testWidgets(
    'a list left to the platform default keeps its place when it is set the '
    'other way',
    (tester) async {
      // The default is true on macOS and false on Android.
      final otherWay = defaultTargetPlatform == TargetPlatform.android;

      await _expectKeptThrough(tester, _list(null), [_list(otherWay)]);
    },
    variant: _platforms,
  );

  testWidgets(
    'a page view keeps its page when it stops and starts taking focus',
    (tester) async {
      Widget pages(bool focusable) => PageViewLayout.builder(
        focusable: focusable,
        itemCount: 20,
        itemBuilder: (_, index) => _Row(index, height: 200),
      );

      await _expectKeptThrough(tester, pages(true), [
        pages(false),
        pages(true),
      ], axis: Axis.horizontal);

      expect(_read(tester, find.byKey(_hostKey), axis: Axis.horizontal).row, 3);
    },
    variant: _platforms,
  );

  testWidgets(
    'a reorderable list keeps its place when it stops and starts taking focus',
    (tester) async {
      Widget list(bool focusable) => ReorderableListViewLayout.builder(
        focusable: focusable,
        itemCount: 100,
        itemBuilder: (_, index) => _Row(index, key: ValueKey(index)),
        onReorderItem: (_, _) {},
      );

      await _expectKeptThrough(tester, list(true), [list(false), list(true)]);
    },
    variant: _platforms,
  );

  testWidgets(
    'a list in a nested scroll view keeps its place when it stops and starts '
    'taking focus',
    (tester) async {
      final nested = find.byType(NestedScrollView);
      final list = find.byType(ListViewLayout);
      await tester.pumpWidget(_app(_sized(_nested(true))));
      tester
          .state<NestedScrollViewState>(nested)
          .innerController
          .jumpTo(_offset);
      await tester.pumpAndSettle();
      final before = _read(tester, list);
      expect(before.pixels, _offset);
      expect(before.row, isNot(0));
      final outer = tester.state<NestedScrollViewState>(nested).outerController;
      final headerOffset = outer.offset;

      for (final focusable in [false, true]) {
        await tester.pumpWidget(_app(_sized(_nested(focusable))));
        _expectKept(before, _read(tester, list));
        expect(outer.offset, headerOffset);
        await tester.pumpAndSettle();

        _expectKept(before, _read(tester, list));
        expect(outer.offset, headerOffset);
      }
    },
    variant: _platforms,
  );

  testWidgets(
    'keyboard and focus: an item keeps focus when its list stops and starts '
    'taking focus',
    (tester) async {
      Widget list(bool focusable) =>
          _app(_sized(_list(focusable, itemsTakeFocus: true)));
      await tester.pumpWidget(list(true));
      _moving(tester, find.byKey(_hostKey)).jumpTo(_offset);
      await tester.pumpAndSettle();
      Focus.of(tester.element(find.text('Row 16'))).requestFocus();
      await tester.pumpAndSettle();
      final item = FocusManager.instance.primaryFocus;
      expect(item?.context?.findAncestorWidgetOfExactType<_Row>()?.index, 16);

      for (final focusable in [false, true]) {
        await tester.pumpWidget(list(focusable));
        await tester.pumpAndSettle();

        expect(
          FocusManager.instance.primaryFocus,
          same(item),
          reason: 'focusable $focusable',
        );
      }
    },
    variant: _platforms,
  );

  testWidgets(
    'keyboard and focus: a list that stops taking focus keeps the focus it '
    'holds until Tab moves on',
    (tester) async {
      _useTraditionalHighlight();
      final semantics = tester.ensureSemantics();
      final controller = _controller();
      final previous = _node();
      final next = _node();
      Widget page(bool focusable) => _between(
        _list(focusable, controller: controller, label: 'Files'),
        previous: previous,
        next: next,
      );
      final area = find.bySemanticsLabel('Files');
      await tester.pumpWidget(page(true));
      controller.jumpTo(_offset);
      await tester.pumpAndSettle();
      final before = _read(tester, find.byKey(_hostKey));
      final held = await _tabIn(tester, previous);

      await tester.pumpWidget(page(false));
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus, same(held));
      expect(held?.skipTraversal, isTrue, reason: 'the area is no Tab stop');
      expect(_ringColor(tester).a, greaterThan(0));
      expect(
        tester.getSemantics(area),
        isSemantics(label: 'Files', isFocusable: true, isFocused: true),
      );

      for (final key in [
        LogicalKeyboardKey.pageDown,
        LogicalKeyboardKey.home,
        LogicalKeyboardKey.end,
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(controller.offset, _offset, reason: key.keyLabel);
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      // The one frame that swaps the area's tree.
      await tester.pump();

      expect(find.byType(StratumFocusBorder), findsNothing);
      _expectKept(before, _read(tester, find.byKey(_hostKey)));
      await tester.pumpAndSettle();

      expect(next.hasPrimaryFocus, isTrue);
      expect(
        tester.getSemantics(area),
        isSemantics(label: 'Files', isFocusable: false, isFocused: false),
      );
      _expectKept(before, _read(tester, find.byKey(_hostKey)));

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();

      expect(previous.hasPrimaryFocus, isTrue);
      semantics.dispose();
    },
    variant: _platforms,
  );

  for (final interruption in _interruptions) {
    for (final changesMeanwhile in [false, true]) {
      final when = changesMeanwhile ? 'during' : 'before';
      testWidgets('keyboard and focus: a list that stops taking focus $when '
          '${interruption.name} keeps the focus it holds', (tester) async {
        _useTraditionalHighlight();
        final semantics = tester.ensureSemantics();
        final controller = _controller();
        final previous = _node();
        final next = _node();
        Widget page(bool focusable) => _between(
          _list(focusable, controller: controller, label: 'Files'),
          previous: previous,
          next: next,
        );
        await tester.pumpWidget(page(true));
        controller.jumpTo(_offset);
        await tester.pumpAndSettle();
        final held = await _tabIn(tester, previous);
        if (!changesMeanwhile) await tester.pumpWidget(page(false));

        await interruption.start(tester);
        await tester.pumpAndSettle();
        if (changesMeanwhile) await tester.pumpWidget(page(false));
        await tester.pumpAndSettle();

        expect(FocusManager.instance.primaryFocus, isNot(same(held)));
        expect(_ringColor(tester).a, 0);
        if (!interruption.hidesPage) {
          expect(
            tester.getSemantics(find.bySemanticsLabel('Files')),
            isSemantics(isFocusable: false, isFocused: false),
          );
        }

        await interruption.end(tester);
        await tester.pumpAndSettle();

        expect(FocusManager.instance.primaryFocus, same(held));
        expect(_ringColor(tester).a, greaterThan(0));
        expect(controller.offset, _offset);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(next.hasPrimaryFocus, isTrue);
        expect(find.byType(StratumFocusBorder), findsNothing);
        semantics.dispose();
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }

  testWidgets(
    'keyboard and focus: an area keeps the focus it holds when it stops '
    'taking focus and owning its stop at once',
    (tester) async {
      _useTraditionalHighlight();
      final controller = _controller();
      final previous = _node();
      final next = _node();
      Widget page({required bool takesFocus}) => _between(
        ScrollFocus(
          focusable: takesFocus,
          ownsFocus: takesFocus,
          axis: Axis.vertical,
          controller: controller,
          child: Builder(
            builder: (context) => ListView.builder(
              controller: ScrollFocus.controllerOf(context),
              itemCount: 100,
              itemBuilder: (_, index) => _Row(index),
            ),
          ),
        ),
        previous: previous,
        next: next,
      );
      await tester.pumpWidget(page(takesFocus: true));
      controller.jumpTo(_offset);
      await tester.pumpAndSettle();
      final held = await _tabIn(tester, previous);

      await tester.pumpWidget(page(takesFocus: false));
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus, same(held));
      expect(_ringColor(tester).a, greaterThan(0));
      expect(controller.offset, _offset);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(next.hasPrimaryFocus, isTrue);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  for (final (name, ownsBefore) in [
    ('stops owning its stop', true),
    ('does not own its stop', false),
  ]) {
    testWidgets(
      'keyboard and focus: an area that starts taking focus again and $name '
      'hands the focus it kept to the surface inside',
      (tester) async {
        final controller = _controller();
        final surface = _node();
        final previous = _node();
        Widget page({required bool takesFocus, required bool owns}) => _between(
          ScrollFocus(
            focusable: takesFocus,
            ownsFocus: owns,
            axis: Axis.vertical,
            controller: controller,
            child: Focus(
              focusNode: surface,
              child: Builder(
                builder: (context) => ListView.builder(
                  controller: ScrollFocus.controllerOf(context),
                  itemCount: 100,
                  itemBuilder: (_, index) => _Row(index),
                ),
              ),
            ),
          ),
          previous: previous,
          next: _node(),
        );
        await tester.pumpWidget(page(takesFocus: true, owns: true));
        await tester.pumpAndSettle();
        final held = await _tabIn(tester, previous);
        await tester.pumpWidget(page(takesFocus: false, owns: ownsBefore));
        await tester.pumpAndSettle();
        expect(FocusManager.instance.primaryFocus, same(held));

        await tester.pumpWidget(page(takesFocus: true, owns: false));
        await tester.pumpAndSettle();

        expect(FocusManager.instance.primaryFocus, same(surface));
      },
      variant: _platforms,
    );
  }

  for (final interruption in _interruptions) {
    for (final changesMeanwhile in [false, true]) {
      final when = changesMeanwhile ? 'during' : 'before';
      testWidgets(
        'keyboard and focus: a list that stops taking focus $when '
        '${interruption.name} takes it back no more once the app moved it',
        (tester) async {
          final previous = _node();
          final next = _node();
          Widget page(bool focusable) =>
              _between(_list(focusable), previous: previous, next: next);
          await tester.pumpWidget(page(true));
          await tester.pumpAndSettle();
          final held = await _tabIn(tester, previous);
          if (!changesMeanwhile) await tester.pumpWidget(page(false));
          await interruption.start(tester);
          await tester.pumpAndSettle();
          if (changesMeanwhile) await tester.pumpWidget(page(false));
          await tester.pumpAndSettle();

          next.requestFocus();
          await tester.pumpAndSettle();
          expect(find.byType(StratumFocusBorder), findsNothing);
          await interruption.end(tester);
          await tester.pumpAndSettle();
          expect(next.hasPrimaryFocus, isTrue);
          next.unfocus(disposition: UnfocusDisposition.previouslyFocusedChild);
          await tester.pumpAndSettle();

          expect(FocusManager.instance.primaryFocus, isNot(same(held)));
        },
        // A window that turns inactive takes focus on desktop only.
        variant: interruption.hidesPage
            ? _platforms
            : TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }
  }
}
