import 'dart:async' show unawaited;
import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/gestures.dart';
// text scale: n/a, the area paints no text of its own; its content scrolls
// inside it.
// target size: n/a, the area takes no tap of its own; the tap surfaces inside
// it meet the platform minimum themselves.
import 'package:flutter/rendering.dart' show RenderProxyBox, ViewportOffset;
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/grid_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/nested_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_key_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stratum_scrollbar_behavior.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_group.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/behavior/scroll_behavior.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/assertion_matchers.dart';
import '../fakes/cursor_probe.dart';
import '../fakes/fake_stratum_theme.dart';
import '../fakes/scroll_keys.dart';
import '../fakes/windows_arrow_finder.dart';

class _BouncingBehavior extends ScrollBehavior {
  const new();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics();
}

List<Type> _physicsChain(WidgetTester tester) {
  final state = tester.state<ScrollableState>(find.byType(Scrollable).first);
  final chain = <Type>[];
  for (
    ScrollPhysics? physics = state.position.physics;
    physics != null;
    physics = physics.parent
  ) {
    chain.add(physics.runtimeType);
  }
  return chain;
}

Widget _framed({bool? showScrollbar}) {
  return SizedBox(
    width: 200,
    height: 300,
    child: ScrollFrame(
      showScrollbar: showScrollbar,
      child: ListView(children: const [SizedBox(height: 2000)]),
    ),
  );
}

/// [MaterialScrollBehavior] reads the platform from [Theme], and the
/// fallback theme keeps the platform of the first test, so desktop cases
/// set it here.
Widget _macOSTheme(Widget child) {
  return Theme(
    data: ThemeData(platform: TargetPlatform.macOS),
    child: child,
  );
}

Widget _bouncingOutside(Widget child) {
  return ScrollConfiguration(behavior: const _BouncingBehavior(), child: child);
}

class _CursorRows extends StatelessWidget {
  const new({required this.rowKey, required this.spacerKey});

  final Key rowKey;
  final Key spacerKey;

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: ScrollFocus.controllerOf(context),
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: SizedBox(key: rowKey, height: 50),
        ),
        SizedBox(key: spacerKey, height: 200),
        const SizedBox(height: 2000),
      ],
    );
  }
}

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

void _useTraditionalHighlight() {
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
}

/// [child], 200 by 300, after a focusable box, under the app's default
/// Tab, arrow, and activation keys.
Widget _keyboardHost(Widget child, {required FocusNode before}) {
  return Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Focus(
            focusNode: before,
            child: const SizedBox(width: 10, height: 10),
          ),
          SizedBox(width: 200, height: 300, child: child),
        ],
      ),
    ),
  );
}

Widget _item(BuildContext context, int index) {
  return SizedBox(key: ValueKey(index), height: 40);
}

/// Tabs from [before] to the next stop: the viewport of the scroll view.
Future<void> _tabIn(WidgetTester tester, FocusNode before) async {
  before.requestFocus();
  await tester.pump();
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
}

bool _viewportFocused() =>
    FocusManager.instance.primaryFocus?.debugLabel == 'ScrollFocus';

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Presses [arrow] as the platform scrolls by it: alone on web, elsewhere with
/// Cmd on macOS and Ctrl on the others.
Future<void> _scrollArrow(WidgetTester tester, LogicalKeyboardKey arrow) async {
  final modifier = defaultTargetPlatform == TargetPlatform.macOS
      ? LogicalKeyboardKey.metaLeft
      : LogicalKeyboardKey.controlLeft;
  if (!kIsWeb) await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(arrow);
  if (!kIsWeb) await tester.sendKeyUpEvent(modifier);
  await tester.pumpAndSettle();
}

double _pixels(WidgetTester tester) => tester
    .state<ScrollableState>(find.byType(Scrollable).first)
    .position
    .pixels;

/// Whether the ring of the box around a tap surface shows.
bool _boxRing(WidgetTester tester) =>
    tester
        .widget<StratumFocusBorder>(
          find.ancestor(
            of: find.byType(StratumInkWell).first,
            matching: find.byType(StratumFocusBorder),
          ),
        )
        .state ==
    FullWidgetState.focused;

/// The own node of the only [ScrollFocus] on screen.
FocusNode _scrollFocusNode(WidgetTester tester) => tester
    .widget<Focus>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Focus && widget.focusNode?.debugLabel == 'ScrollFocus',
      ),
    )
    .focusNode!;

/// The keys of `WidgetsApp.defaultShortcuts` on web that the Tab order
/// cases press: Tab and Shift+Tab move focus, and the arrows scroll
/// ([ScrollIntent]) instead of moving it.
const _webShortcuts = <ShortcutActivator, Intent>{
  SingleActivator(LogicalKeyboardKey.tab): NextFocusIntent(),
  SingleActivator(LogicalKeyboardKey.tab, shift: true): PreviousFocusIntent(),
  SingleActivator(LogicalKeyboardKey.arrowUp): ScrollIntent(
    direction: AxisDirection.up,
  ),
  SingleActivator(LogicalKeyboardKey.arrowDown): ScrollIntent(
    direction: AxisDirection.down,
  ),
};

/// [page], filling the 800 by 600 window, under [_webShortcuts].
Widget _webHost(Widget page) {
  return themedHost(
    Shortcuts(
      shortcuts: _webShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: SizedBox.expand(child: page),
      ),
    ),
  );
}

List<FocusNode> _nodes(int count) => [for (var i = 0; i < count; i++) _node()];

/// A row of tappable items, 48 px high, that is one focus group.
Widget _groupRow(List<FocusNode> items) {
  return RowLayout(
    mainAxisSize: MainAxisSize.min,
    gap: 8,
    focusGroup: const FocusGroup(),
    children: [
      for (final item in items)
        ContainerLayout(
          style: const WidgetStyle(width: 64, height: 48),
          interaction: Interaction(onTap: () {}, focusNode: item),
        ),
    ],
  );
}

/// Presses the arrows, under [_webShortcuts], until [item] lies wholly
/// above [viewport]'s top edge.
Future<void> _scrollAbove(
  WidgetTester tester,
  FocusNode item,
  FocusNode viewport,
) async {
  for (var i = 0; i < 10 && item.rect.bottom >= viewport.rect.top; i++) {
    await _key(tester, LogicalKeyboardKey.arrowDown);
  }
  expect(item.rect.bottom, lessThan(viewport.rect.top));
  expect(item.hasPrimaryFocus, isTrue);
}

Future<void> _shiftTab(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pumpAndSettle();
}

/// Whether [node] lies wholly inside [viewport] along the vertical axis.
bool _revealed(FocusNode node, FocusNode viewport) =>
    node.rect.top >= viewport.rect.top &&
    node.rect.bottom <= viewport.rect.bottom;

/// Focus nodes on both sides of a 200 by 200 desktop scroller and inside
/// it: [above], the scroller's items [first] and [second], and [below],
/// each 200 by 40, under `WidgetsApp.defaultShortcuts`.
class _Edge {
  final FocusNode above = _node();
  final FocusNode first = _node();
  final FocusNode second = _node();
  final FocusNode below = _node();
  final _names = <FocusNode, String>{};

  /// The name of the node that holds primary focus; the scroller's own
  /// stop is `box`.
  String get focused => _names[FocusManager.instance.primaryFocus] ?? '-';

  /// Pumps the nodes around the scroller that [scroller] builds from the
  /// items, and focuses [above].
  Future<void> pump(
    WidgetTester tester,
    Widget Function(List<Widget> items) scroller,
  ) async {
    Widget item(FocusNode node) =>
        Focus(focusNode: node, child: const SizedBox(width: 200, height: 40));
    await tester.pumpWidget(
      themedHost(
        Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                item(above),
                SizedBox(
                  width: 200,
                  height: 200,
                  child: scroller([item(first), item(second)]),
                ),
                item(below),
              ],
            ),
          ),
        ),
      ),
    );
    _names.addAll({
      above: 'above',
      first: 'first',
      second: 'second',
      below: 'below',
      _scrollFocusNode(tester): 'box',
    });
    above.requestFocus();
    await tester.pumpAndSettle();
  }

  /// Presses [keys] in turn and returns the focused node after each.
  Future<List<String>> press(
    WidgetTester tester,
    List<LogicalKeyboardKey> keys,
  ) async {
    final path = <String>[];
    for (final key in keys) {
      await _key(tester, key);
      path.add(focused);
    }
    return path;
  }
}

/// A reading-order policy that records each [changedScope] call.
class _ScopeSpy extends ReadingOrderTraversalPolicy {
  final calls = <(FocusNode?, FocusScopeNode?)>[];

  @override
  void changedScope({FocusNode? node, FocusScopeNode? oldScope}) {
    super.changedScope(node: node, oldScope: oldScope);
    calls.add((node, oldScope));
  }
}

/// A lazy cell, 300 px high, with [row] at its top.
Widget _cell(Widget row) {
  return SizedBox(
    height: 300,
    child: Align(alignment: Alignment.topLeft, child: row),
  );
}

/// Keeps a lazy item, and the focus and scroll offset inside it, once the
/// list around it scrolls it out of view.
class _Alive extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_Alive> createState() => _AliveState();
}

class _AliveState extends State<_Alive> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// A full-window page list on [outer] of 50 rows, 100 px high, whose row
/// [at] holds [inner].
Widget _around(Widget inner, {required ScrollController outer, int at = 0}) {
  return ListViewLayout.builder(
    controller: outer,
    itemCount: 50,
    itemBuilder: (_, index) => index == at
        ? _Alive(child: SizedBox(height: 100, child: inner))
        : const SizedBox(height: 100),
  );
}

/// A list of [count] rows, 20 px high, whose row [focusAt] takes [node].
Widget _rows(
  int count, {
  ScrollController? controller,
  FocusNode? node,
  int focusAt = 0,
}) {
  return ListViewLayout.builder(
    controller: controller,
    itemCount: count,
    itemBuilder: (_, index) => node != null && index == focusAt
        ? Focus(focusNode: node, child: const SizedBox(height: 20))
        : const SizedBox(height: 20),
  );
}

const ValueKey<String> _probe = ValueKey('probe');

/// A list of [count] rows, 20 px high, the first under [_probe].
Widget _probed(int count, {ScrollController? controller, bool? focusable}) {
  return ListViewLayout.builder(
    controller: controller,
    focusable: focusable,
    itemCount: count,
    itemBuilder: (_, index) =>
        SizedBox(key: index == 0 ? _probe : null, height: 20),
  );
}

/// Focuses [node], else the own node of the list that holds [_probe].
Future<void> _focus(WidgetTester tester, [FocusNode? node]) async {
  final target =
      (node ?? scrollFocusNodeOf(tester.element(find.byKey(_probe)))!)
        ..requestFocus();
  await tester.pump();
  expect(target.hasPrimaryFocus, isTrue);
}

/// Presses [key] and keeps it held.
Future<void> _down(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(key);
  await tester.pumpAndSettle();
}

/// Repeats the held [key] [times] times, settling each; whether each was
/// handled.
Future<List<bool>> _repeat(
  WidgetTester tester,
  LogicalKeyboardKey key, [
  int times = 1,
]) async {
  final handled = <bool>[];
  for (var i = 0; i < times; i++) {
    handled.add(await tester.sendKeyRepeatEvent(key));
    await tester.pumpAndSettle();
  }
  return handled;
}

const List<LogicalKeyboardKey> _layerKeys = [
  LogicalKeyboardKey.pageDown,
  LogicalKeyboardKey.pageUp,
  LogicalKeyboardKey.home,
  LogicalKeyboardKey.end,
];

/// A page list on [page] with [layer], 200 px high, as an open layer in
/// its fifth row, under the app's default shortcuts.
Widget _underPage(Widget layer, {required ScrollController page}) {
  return MaterialApp(
    home: ListViewLayout.builder(
      controller: page,
      itemCount: 30,
      itemBuilder: (_, index) => index == 4
          ? _Alive(
              child: SizedBox(height: 200, child: ScrollKeyLayer(child: layer)),
            )
          : const SizedBox(height: 100),
    ),
  );
}

/// Scrolls [page] to 400, where the layer's row shows.
Future<void> _scrollPage(WidgetTester tester, ScrollController page) async {
  page.jumpTo(400);
  await tester.pumpAndSettle();
}

/// The side the ring of the only [ScrollFocus] paints, from the
/// [DecoratedBox] right below its [StratumFocusBorder]; null when no ring
/// shows.
BorderSide? _visibleRing(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: find.byType(StratumFocusBorder),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  final shape = (box.decoration as ShapeDecoration).shape;
  final side = (shape as RoundedRectangleBorder).side;
  return side.color.a > 0 ? side : null;
}

/// Whether the shown ring of the only [ScrollFocus] lies on the box's
/// inner edge.
bool _ringInside(WidgetTester tester) =>
    _visibleRing(tester)!.strokeAlign == BorderSide.strokeAlignInside;

/// A 200 x 200 focusable scrolling area over 2000 px of content, styled at
/// level 3 by [customStyle], under [parts], in the middle of the window.
Widget _area({
  ScrollFocusStyle? customStyle,
  Map<Type, Object> parts = const {},
  StratumThemeData? theme,
}) => themedHost(
  StratumComponentDefaults(
    styles: const {},
    parts: parts,
    child: SizedBox(
      width: 200,
      height: 200,
      child: ScrollFocus(
        focusable: true,
        axis: Axis.vertical,
        semanticsLabel: 'Items',
        customStyle: customStyle,
        child: Builder(
          builder: (context) => ListView(
            controller: ScrollFocus.controllerOf(context),
            children: const [SizedBox(height: 2000)],
          ),
        ),
      ),
    ),
  ),
  theme: theme,
);

/// Lays [child] out once at each of [heights] in every layout, as a popover
/// is that tries the room on both sides of its trigger; the last one stays.
class _LaidOutAtHeights extends SingleChildRenderObjectWidget {
  const new({required this.heights, required Widget super.child});

  final List<double> heights;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLaidOutAtHeights(heights);
}

class _RenderLaidOutAtHeights extends RenderProxyBox {
  new(this.heights);

  final List<double> heights;

  @override
  void performLayout() {
    for (final height in heights) {
      child!.layout(
        // Tight constraints would end the relayout at the child.
        BoxConstraints(maxWidth: 200, maxHeight: height),
        parentUsesSize: true,
      );
    }
    size = child!.size;
  }
}

/// The platforms where a screen reader reads a scrolling area's label.
const _screenReaderPlatforms = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
  TargetPlatform.macOS,
});

/// [child], 200 by 300.
Widget _sized(Widget child) =>
    themedHost(SizedBox(width: 200, height: 300, child: child));

Widget _namedItem(BuildContext context, int index) => KeyedSubtree(
  key: ValueKey(index),
  child: _Alive(child: SizedBox(height: 40, child: Text('Item $index'))),
);

/// Each kind of scrolling view, set to take no focus and given a label.
final _viewsWithNoFocus = <String, Widget Function(String? label)>{
  'a list': (label) => ListViewLayout.builder(
    focusable: false,
    semanticsLabel: label,
    itemCount: 30,
    itemBuilder: _namedItem,
  ),
  'a reorderable list': (label) => Localizations(
    locale: const Locale('en'),
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: ReorderableListViewLayout.builder(
      focusable: false,
      semanticsLabel: label,
      itemCount: 30,
      itemBuilder: _namedItem,
      onReorderItem: (_, _) {},
    ),
  ),
  'a page view': (label) => PageViewLayout.builder(
    focusable: false,
    semanticsLabel: label,
    itemCount: 30,
    itemBuilder: _namedItem,
  ),
  'a list in a nested scroll view body': (label) => NestedScrollViewLayout(
    headerSliverBuilder: (_, _) => const [
      SliverToBoxAdapter(child: SizedBox(height: 100)),
    ],
    body: ListViewLayout.builder(
      focusable: false,
      semanticsLabel: label,
      itemCount: 30,
      itemBuilder: _namedItem,
    ),
  ),
};

/// The whole semantics tree as text, with no node ids.
String _semanticsTree(WidgetTester tester) => tester
    .binding
    .renderViews
    .first
    .owner!
    .semanticsOwner!
    .rootSemanticsNode!
    .toStringDeep()
    .replaceAll(RegExp(r'#\d+'), '');

void main() {
  group('ScrollFrame', () {
    testWidgets('lets theme physics win over an outer ScrollConfiguration', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_bouncingOutside(_framed())));

      final chain = _physicsChain(tester);
      expect(chain, contains(ClampingScrollPhysics));
      expect(chain, isNot(contains(BouncingScrollPhysics)));
    });

    testWidgets('uses the outer ScrollConfiguration without a theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: _bouncingOutside(_framed())),
        ),
      );

      expect(_physicsChain(tester), contains(BouncingScrollPhysics));
    });

    testWidgets('removes the scrollbar when showScrollbar is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_macOSTheme(_framed(showScrollbar: false))),
      );

      expect(find.byType(StratumScrollbar), findsNothing);
      expect(find.byType(Scrollbar), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('draws the Stratum scrollbar when showScrollbar is null', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_macOSTheme(_framed())));

      expect(find.byType(StratumScrollbar), findsOneWidget);
      expect(find.byType(Scrollbar), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets(
      'mouse cursor: the scrolling area adds no cursor, so a mouse over it '
      'shows the arrow and a child keeps its own',
      (tester) async {
        const rowKey = ValueKey('cursor row');
        const spacerKey = ValueKey('cursor spacer');
        await tester.pumpWidget(
          themedHost(
            _macOSTheme(
              withCursorSentinel(
                const Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: 200,
                    height: 300,
                    child: ScrollFocus(
                      focusable: true,
                      axis: Axis.vertical,
                      child: ScrollFrame(
                        child: _CursorRows(
                          rowKey: rowKey,
                          spacerKey: spacerKey,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        expect(
          await cursorAt(tester, tester.getCenter(find.byKey(spacerKey))),
          sentinelCursor,
        );
        expect(
          await cursorAt(tester, tester.getCenter(find.byKey(rowKey))),
          SystemMouseCursors.click,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  });

  group('layout scroll views draw the Stratum scrollbar', () {
    Widget host(
      Widget child, {
      TargetPlatform? platform,
      StratumThemeData? theme,
    }) {
      return themedHost(
        Theme(
          data: ThemeData(platform: platform ?? TargetPlatform.macOS),
          child: SizedBox(width: 200, height: 300, child: child),
        ),
        theme: theme,
      );
    }

    Widget list({bool? showScrollbar, Axis axis = Axis.vertical}) {
      return ListViewLayout.builder(
        scrollDirection: axis,
        showScrollbar: showScrollbar,
        itemCount: 50,
        itemBuilder: (context, index) => const SizedBox(width: 80, height: 80),
      );
    }

    void expectStratumBarOnly() {
      expect(find.byType(StratumScrollbar), findsOneWidget);
      expect(find.byType(Scrollbar), findsNothing);
      expect(
        find.byWidgetPredicate((widget) => widget is RawScrollbar),
        findsOneWidget,
      );
    }

    testWidgets('a list with a null showScrollbar draws one on macOS', (
      tester,
    ) async {
      await tester.pumpWidget(host(list()));

      expectStratumBarOnly();
    });

    testWidgets('every layout scroll view follows the app-wide mode', (
      tester,
    ) async {
      final controllers = [ScrollController(), ScrollController()];
      addTearDown(() {
        for (final controller in controllers) {
          controller.dispose();
        }
      });
      await tester.pumpWidget(
        host(
          StratumComponentDefaults(
            styles: const {},
            parts: const {
              StratumScrollbar: StratumScrollbarStyle(
                visibility: StratumScrollbarVisibility.always,
              ),
            },
            child: Row(
              children: [
                Expanded(
                  child: ListViewLayout.builder(
                    controller: controllers[0],
                    itemCount: 50,
                    itemBuilder: (context, index) => const SizedBox(height: 80),
                  ),
                ),
                Expanded(
                  child: CustomScrollViewLayout(
                    controller: controllers[1],
                    children: const [SizedBox(height: 4000)],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      final bars = find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            widget.foregroundPainter is ScrollbarPainter,
      );
      expect(bars, findsNWidgets(2));
      bool shown(int index) {
        double? alpha;
        final pattern = paints
          ..something((method, arguments) {
            if (method != #drawRRect) return false;
            alpha = (arguments[1] as Paint).color.a;
            return true;
          });
        return (pattern as Matcher).matches(
              tester.renderObject(bars.at(index)),
              {},
            ) &&
            alpha! > 0;
      }

      expect(shown(0), isTrue);
      expect(shown(1), isTrue);
    });

    testWidgets("a layout scroll view's bar takes the app-wide look", (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          StratumComponentDefaults(
            styles: const {},
            parts: const {
              StratumScrollbar: StratumScrollbarStyle(
                look: StratumScrollbarLook.windows,
                visibility: StratumScrollbarVisibility.always,
              ),
            },
            child: list(),
          ),
        ),
      );
      await tester.pump();

      expect(windowsArrowPainters, findsNWidgets(2));
    });

    testWidgets('a list with showScrollbar false draws none', (tester) async {
      await tester.pumpWidget(host(list(showScrollbar: false)));

      expect(find.byType(StratumScrollbar), findsNothing);
    });

    testWidgets(
      'showScrollbar false draws no bar under the always app-wide mode',
      (tester) async {
        await tester.pumpWidget(
          host(
            StratumComponentDefaults(
              styles: const {},
              parts: const {
                StratumScrollbar: StratumScrollbarStyle(
                  visibility: StratumScrollbarVisibility.always,
                ),
              },
              child: list(showScrollbar: false),
            ),
          ),
        );

        expect(find.byType(StratumScrollbar), findsNothing);
      },
    );

    testWidgets('a list with a null showScrollbar draws none on android', (
      tester,
    ) async {
      await tester.pumpWidget(host(list(), platform: TargetPlatform.android));

      expect(find.byType(StratumScrollbar), findsNothing);
    });

    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.fuchsia,
    ]) {
      testWidgets('a layout scroll view draws no bar on $platform, even with '
          'showScrollbar true', (tester) async {
        await tester.pumpWidget(
          host(list(showScrollbar: true), platform: platform),
        );

        expect(find.byType(StratumScrollbar), findsNothing);
        expect(find.byType(RawScrollbar), findsNothing);
      });
    }

    testWidgets('a horizontal list draws none on macOS', (tester) async {
      await tester.pumpWidget(host(list(axis: Axis.horizontal)));

      expect(find.byType(StratumScrollbar), findsNothing);
    });

    testWidgets('a grid draws one on macOS', (tester) async {
      await tester.pumpWidget(
        host(
          GridViewLayout.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
            ),
            itemCount: 50,
            itemBuilder: (context, index) => const SizedBox(height: 80),
          ),
        ),
      );

      expectStratumBarOnly();
    });

    testWidgets('a custom scroll view draws one on macOS', (tester) async {
      await tester.pumpWidget(
        host(const CustomScrollViewLayout(children: [SizedBox(height: 2000)])),
      );

      expectStratumBarOnly();
    });

    testWidgets('a page view with showScrollbar true draws one on macOS', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const PageViewLayout(
            scrollDirection: Axis.vertical,
            showScrollbar: true,
            children: [Text('zero'), Text('one')],
          ),
        ),
      );

      expectStratumBarOnly();
    });

    testWidgets('a reorderable list draws one on macOS', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: host(
              ReorderableListViewLayout.builder(
                itemCount: 50,
                onReorderItem: (from, to) {},
                itemBuilder: (context, index) =>
                    SizedBox(key: ValueKey(index), height: 80),
              ),
            ),
          ),
        ),
      );

      expectStratumBarOnly();
    });

    testWidgets('a nested scroll view draws one on macOS', (tester) async {
      await tester.pumpWidget(
        host(
          NestedScrollViewLayout(
            showScrollbar: true,
            headerSliverBuilder: (context, innerBoxIsScrolled) => const [
              SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
            body: list(showScrollbar: false),
          ),
        ),
      );

      expect(find.byType(StratumScrollbar), findsOneWidget);
      expect(find.byType(Scrollbar), findsNothing);
    });

    testWidgets('a theme behavior with scrollbars off draws none when null', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          list(),
          theme: fakeStratumTheme(
            scrollBehavior: const StratumScrollBehavior().copyWith(
              scrollbars: false,
            ),
          ),
        ),
      );

      expect(find.byType(StratumScrollbar), findsNothing);
    });

    testWidgets('a theme change under a mounted list rebuilds without error', (
      tester,
    ) async {
      await tester.pumpWidget(host(list()));
      await tester.pumpWidget(
        host(
          list(),
          theme: fakeStratumTheme(physics: const BouncingScrollPhysics()),
        ),
      );

      expect(tester.takeException(), isNull);
      expectStratumBarOnly();
    });

    testWidgets('swiping between tabs of lists without scrollbars throws '
        'nothing', (tester) async {
      await tester.pumpWidget(
        host(
          DefaultTabController(
            length: 2,
            child: NestedScrollViewLayout(
              headerSliverBuilder: (context, innerBoxIsScrolled) => const [
                SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
              body: TabBarView(
                children: [
                  list(showScrollbar: false),
                  list(showScrollbar: false),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.fling(find.byType(TabBarView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final tabs = DefaultTabController.of(
        tester.element(find.byType(TabBarView)),
      );
      expect(tabs.index, 1);
    });

    test(
      'a base of another type notifies, a base of the same type does not',
      () {
        const bouncing = StratumScrollbarBehavior(base: _BouncingBehavior());
        const stratum = StratumScrollbarBehavior(base: StratumScrollBehavior());

        expect(bouncing.shouldNotify(stratum), isTrue);
        expect(stratum.shouldNotify(bouncing), isTrue);
        expect(stratum.shouldNotify(stratum), isFalse);
        expect(stratum.shouldNotify(const _BouncingBehavior()), isTrue);
      },
    );
  });

  group('ScrollFrame.boxStyle', () {
    test('moves the padding out of the box', () {
      final box = ScrollFrame.boxStyle(
        const WidgetStyle(
          padding: EdgeInsets.all(8),
          backgroundColor: Color(0xFF000000),
        ),
      );

      expect(box.padding, isNull);
      expect(box.backgroundColor, const Color(0xFF000000));
      expect(box.clipBehavior, isNull);
    });

    test('clips a rounded box with antiAlias', () {
      final box = ScrollFrame.boxStyle(
        const WidgetStyle(borderRadius: BorderRadius.all(Radius.circular(8))),
      );

      expect(box.clipBehavior, Clip.antiAlias);
    });

    test('keeps an explicit clipBehavior on a rounded box', () {
      final box = ScrollFrame.boxStyle(
        const WidgetStyle(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          clipBehavior: Clip.none,
        ),
      );

      expect(box.clipBehavior, Clip.none);
    });

    test('keeps the padding on the box with scrollsPadding: false', () {
      final box = ScrollFrame.boxStyle(
        const WidgetStyle(
          padding: EdgeInsets.all(8),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        scrollsPadding: false,
      );

      expect(box.padding, const EdgeInsets.all(8));
      expect(box.clipBehavior, Clip.antiAlias);
    });
  });

  group('ScrollViewBox', () {
    const style = WidgetStyle(
      padding: EdgeInsets.all(8),
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );

    /// A [ScrollViewBox] around a [ListView] that records what the builder
    /// receives in [received].
    Widget box({
      WidgetStyle? style,
      bool? focusable = true,
      ScrollController? controller,
      bool scrollsPadding = true,
      List<Object?>? received,
    }) {
      return SizedBox(
        width: 200,
        height: 300,
        child: ScrollViewBox(
          style: style,
          focusable: focusable,
          axis: Axis.vertical,
          controller: controller,
          scrollsPadding: scrollsPadding,
          builder: (context, controller, padding) {
            received
              ?..clear()
              ..addAll([controller, padding]);
            return ListView(
              controller: controller,
              padding: padding,
              children: const [SizedBox(height: 2000)],
            );
          },
        ),
      );
    }

    testWidgets('builds the phase 4 tree: focus, box, content group, frame, '
        'and the view with the padding', (tester) async {
      final received = <Object?>[];
      await tester.pumpWidget(
        themedHost(box(style: style, received: received)),
      );

      final scrollFocus = find.byType(ScrollFocus);
      final container = find.descendant(
        of: scrollFocus,
        matching: find.byType(ContainerLayout),
      );
      final group = find.descendant(
        of: container,
        matching: find.byType(FocusTraversalGroup),
      );
      final frame = find.descendant(
        of: group.first,
        matching: find.byType(ScrollFrame),
      );
      expect(scrollFocus, findsOneWidget);
      expect(tester.widget<ScrollFocus>(scrollFocus).focusable, isTrue);
      expect(
        tester.widget<ScrollFocus>(scrollFocus).borderRadius,
        style.borderRadius,
      );
      expect(container, findsOneWidget);
      expect(tester.widget<ContainerLayout>(container).style!.padding, isNull);
      expect(frame, findsOneWidget);
      expect(
        find.descendant(of: frame, matching: find.byType(ListView)),
        findsOneWidget,
      );
      expect(received, [isA<ScrollController>(), style.padding]);
    });

    testWidgets('builds no box without a style, and the content group also '
        'when not focusable', (tester) async {
      await tester.pumpWidget(themedHost(box(focusable: false)));

      expect(find.byType(ContainerLayout), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ScrollFocus),
          matching: find.byType(FocusTraversalGroup),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<ScrollFocus>(find.byType(ScrollFocus)).focusable,
        isFalse,
      );
    });

    testWidgets("hands the builder the caller's controller", (tester) async {
      final controller = _controller();
      final received = <Object?>[];
      await tester.pumpWidget(
        themedHost(box(controller: controller, received: received)),
      );

      expect(received.first, same(controller));
    });

    testWidgets('resolves .at() overrides before it splits '
        'the style between the view and the box', (tester) async {
      tester.view
        ..physicalSize = const Size(1300, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const radius = BorderRadius.all(Radius.circular(16));
      final received = <Object?>[];
      await tester.pumpWidget(
        WindowSizeScope(
          child: themedHost(
            box(
              style: const WidgetStyle(padding: EdgeInsets.all(8)).at(
                desktop: const WidgetStyle(
                  padding: EdgeInsets.all(24),
                  borderRadius: radius,
                ),
              ),
              received: received,
            ),
          ),
        ),
      );

      // The desktop padding scrolls with the list and never insets the box.
      expect(received.last, const EdgeInsets.all(24));
      final boxStyle = tester
          .widget<ContainerLayout>(find.byType(ContainerLayout))
          .style!;
      expect(boxStyle.padding, isNull);
      expect(boxStyle.hasWindowOverrides, isFalse);
      // A radius set only in the override clips and shapes the focus ring.
      expect(boxStyle.clipBehavior, Clip.antiAlias);
      expect(
        tester.widget<ScrollFocus>(find.byType(ScrollFocus)).borderRadius,
        radius,
      );
    });

    testWidgets('scrollsPadding: false keeps the padding on the box', (
      tester,
    ) async {
      final received = <Object?>[];
      await tester.pumpWidget(
        themedHost(
          box(style: style, scrollsPadding: false, received: received),
        ),
      );

      expect(
        tester
            .widget<ContainerLayout>(find.byType(ContainerLayout))
            .style!
            .padding,
        style.padding,
      );
      expect(received.last, isNull);
    });

    testWidgets('resolves a null focusable to true on macOS', (tester) async {
      expect(await _tabInto(tester, box(focusable: null)), 'ScrollFocus');
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets(
      'resolves a null focusable to false on Android',
      (tester) async {
        expect(await _tabInto(tester, box(focusable: null)), 'after');
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      // Web counts as a desktop on every platform it reports.
      skip: kIsWeb,
    );
  });

  group('layout scroll views pad by the media padding along their axis', () {
    const media = EdgeInsets.fromLTRB(5, 10, 7, 30);
    const style = WidgetStyle(padding: EdgeInsets.all(8));
    const count = 20;

    /// Item [index], 50 along the axis; the first records the media padding
    /// it reads into [read].
    Widget item(int index, List<EdgeInsets> read) => Builder(
      builder: (context) {
        if (index == 0) read.add(MediaQuery.paddingOf(context));
        return SizedBox(key: Key('item-$index'), width: 50, height: 50);
      },
    );

    final views = <String, Widget Function(Axis axis, List<EdgeInsets> read)>{
      'ListViewLayout': (axis, read) => ListViewLayout.builder(
        scrollDirection: axis,
        itemCount: count,
        itemBuilder: (context, index) => item(index, read),
        style: style,
      ),
      'GridViewLayout': (axis, read) => GridViewLayout.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 1,
          mainAxisExtent: 50,
        ),
        scrollDirection: axis,
        itemCount: count,
        itemBuilder: (context, index) => item(index, read),
        style: style,
      ),
      'CustomScrollViewLayout': (axis, read) => CustomScrollViewLayout(
        scrollDirection: axis,
        style: style,
        children: [for (var i = 0; i < count; i++) item(i, read)],
      ),
      // The list drags its items in an overlay and reads the widget labels.
      'ReorderableListViewLayout': (axis, read) => Localizations(
        locale: const Locale('en'),
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: Overlay(
          initialEntries: [
            OverlayEntry(
              builder: (_) => ReorderableListViewLayout.builder(
                scrollDirection: axis,
                itemCount: count,
                onReorderItem: (from, to) {},
                itemBuilder: (context, index) => KeyedSubtree(
                  key: ValueKey(index),
                  child: item(index, read),
                ),
                style: style,
              ),
            ),
          ],
        ),
      ),
      'a scrolling box layout': (axis, read) => axis == Axis.vertical
          ? ColumnLayout(
              scroll: const Scroll(),
              style: style,
              children: [for (var i = 0; i < count; i++) item(i, read)],
            )
          : RowLayout(
              scroll: const Scroll(),
              style: style,
              children: [for (var i = 0; i < count; i++) item(i, read)],
            ),
    };

    for (final MapEntry(key: name, value: view) in views.entries) {
      for (final axis in Axis.values) {
        testWidgets('$name scrolling ${axis.name}ly pads both ends of its '
            'axis by the media padding added to its style padding, and its '
            'children read only the cross-axis padding', (tester) async {
          final read = <EdgeInsets>[];
          await tester.pumpWidget(
            themedHost(
              MediaQuery(
                data: const MediaQueryData(padding: media),
                child: SizedBox(
                  key: const Key('view'),
                  width: 200,
                  height: 300,
                  child: view(axis, read),
                ),
              ),
            ),
          );
          final frame = tester.getRect(find.byKey(const Key('view')));
          final vertical = axis == Axis.vertical;
          final first = tester.getRect(find.byKey(const Key('item-0')));
          expect(
            vertical ? first.top : first.left,
            vertical ? frame.top + 10 + 8 : frame.left + 5 + 8,
          );
          expect(
            read.last,
            vertical
                ? const EdgeInsets.only(left: 5, right: 7)
                : const EdgeInsets.only(top: 10, bottom: 30),
          );

          final position = tester
              .state<ScrollableState>(find.byType(Scrollable))
              .position;
          position.jumpTo(position.maxScrollExtent);
          await tester.pump();
          final last = tester.getRect(
            find.byKey(const Key('item-${count - 1}')),
          );
          expect(
            vertical ? last.bottom : last.right,
            vertical ? frame.bottom - 30 - 8 : frame.right - 7 - 8,
          );
        });
      }
    }
  });

  group('defaultScrollFocusable', () {
    test('is true on web and desktop and false on mobile', () {
      expect(
        defaultScrollFocusable(isWeb: true, platform: TargetPlatform.android),
        isTrue,
      );
      for (final platform in [
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
      ]) {
        expect(
          defaultScrollFocusable(isWeb: false, platform: platform),
          isTrue,
        );
      }
      for (final platform in [
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.fuchsia,
      ]) {
        expect(
          defaultScrollFocusable(isWeb: false, platform: platform),
          isFalse,
        );
      }
    });
  });

  group('ScrollFocus', () {
    test('an empty semanticsLabel asserts in debug builds', () {
      expect(
        () => ScrollFocus(
          focusable: true,
          axis: Axis.vertical,
          semanticsLabel: '',
          child: const SizedBox(),
        ),
        throwsAssertionNaming('ScrollFocus.semanticsLabel'),
      );
    });

    testWidgets('the viewport takes focus, carries its label, and shows '
        'an unclipped ring', (tester) async {
      _useTraditionalHighlight();
      final handle = tester.ensureSemantics();
      final before = _node();
      await tester.pumpWidget(
        themedHost(
          _keyboardHost(
            const ListViewLayout.builder(
              style: WidgetStyle(
                backgroundColor: Color(0xFFFFFFFF),
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              semanticsLabel: 'Results',
              itemCount: 50,
              itemBuilder: _item,
            ),
            before: before,
          ),
        ),
      );

      await _tabIn(tester, before);

      expect(_viewportFocused(), isTrue);
      expect(
        tester
            .widget<StratumFocusBorder>(find.byType(StratumFocusBorder))
            .state,
        FullWidgetState.focused,
      );
      expect(
        find.ancestor(
          of: find.byType(StratumFocusBorder),
          matching: find.byType(ClipRRect),
        ),
        findsNothing,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Results')),
        isSemantics(label: 'Results', isFocusable: true, isFocused: true),
      );
      handle.dispose();
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('arrows, '
        'Page Down, Home, and End scroll the focused viewport', (tester) async {
      final before = _node();
      await tester.pumpWidget(
        themedHost(
          _keyboardHost(
            const ListViewLayout.builder(itemCount: 50, itemBuilder: _item),
            before: before,
          ),
        ),
      );
      await _tabIn(tester, before);

      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_pixels(tester), 50);
      await _key(tester, LogicalKeyboardKey.pageDown);
      expect(_pixels(tester), 50 + 0.8 * 300);
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_pixels(tester), 0.8 * 300);
      await _key(tester, LogicalKeyboardKey.end);
      expect(_pixels(tester), 50 * 40 - 300);
      await _key(tester, LogicalKeyboardKey.home);
      expect(_pixels(tester), 0);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('Down scrolls a focused list by 50 px', (tester) async {
      final before = _node();
      await tester.pumpWidget(
        themedHost(
          _keyboardHost(
            const ListViewLayout.builder(itemCount: 50, itemBuilder: _item),
            before: before,
          ),
        ),
      );
      await _tabIn(tester, before);

      await _key(tester, LogicalKeyboardKey.arrowDown);

      expect(_pixels(tester), 50);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('Home goes to the first item of a reversed list', (
      tester,
    ) async {
      final before = _node();
      await tester.pumpWidget(
        themedHost(
          _keyboardHost(
            const ListViewLayout.builder(
              reverse: true,
              itemCount: 50,
              itemBuilder: _item,
            ),
            before: before,
          ),
        ),
      );
      await _tabIn(tester, before);

      await _key(tester, LogicalKeyboardKey.end);
      expect(_pixels(tester), 50 * 40 - 300);
      await _key(tester, LogicalKeyboardKey.home);
      expect(_pixels(tester), 0);
      expect(find.byKey(const ValueKey(0)), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('End reaches the true end of a lazy list', (tester) async {
      final before = _node();
      await tester.pumpWidget(
        themedHost(
          _keyboardHost(
            ListViewLayout.builder(
              itemCount: 200,
              itemBuilder: (context, index) =>
                  SizedBox(key: ValueKey(index), height: index < 20 ? 20 : 200),
            ),
            before: before,
          ),
        ),
      );
      await _tabIn(tester, before);

      await _key(tester, LogicalKeyboardKey.end);

      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      expect(position.pixels, position.maxScrollExtent);
      expect(find.byKey(const ValueKey(199)), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('Page Down scrolls while a button item holds focus', (
      tester,
    ) async {
      final before = _node();
      final button = _node();
      await tester.pumpWidget(
        themedHost(
          _keyboardHost(
            ListViewLayout.builder(
              itemCount: 50,
              itemBuilder: (context, index) => index == 0
                  ? StratumInkWell(
                      onTap: () {},
                      focusNode: button,
                      child: const SizedBox(height: 40),
                    )
                  : _item(context, index),
            ),
            before: before,
          ),
        ),
      );
      button.requestFocus();
      await tester.pump();

      await _key(tester, LogicalKeyboardKey.pageDown);

      expect(_pixels(tester), 0.8 * 300);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('Home and End inside a TextField item leave the list where it '
        'is', (tester) async {
      final field = _node();
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: themedHost(
              SizedBox(
                width: 200,
                height: 300,
                child: ListViewLayout.builder(
                  itemCount: 50,
                  itemBuilder: (context, index) => index == 0
                      ? TextField(focusNode: field)
                      : _item(context, index),
                ),
              ),
            ),
          ),
        ),
      );
      field.requestFocus();
      await tester.pump();

      await _key(tester, LogicalKeyboardKey.end);
      await _key(tester, LogicalKeyboardKey.pageDown);

      expect(_pixels(tester), 0);
      expect(field.hasPrimaryFocus, isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets(
      'a list with primary: null on iOS scrolls the PrimaryScrollController',
      (tester) async {
        final before = _node();
        final primary = _controller();
        await tester.pumpWidget(
          themedHost(
            PrimaryScrollController(
              controller: primary,
              child: _keyboardHost(
                const ListViewLayout.builder(
                  focusable: true,
                  itemCount: 50,
                  itemBuilder: _item,
                ),
                before: before,
              ),
            ),
          ),
        );
        await _tabIn(tester, before);

        await _key(tester, LogicalKeyboardKey.end);

        expect(primary.hasClients, isTrue);
        expect(primary.position.pixels, 50 * 40 - 300);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets("a box layout's keys scroll through Scroll.controller", (
      tester,
    ) async {
      final before = _node();
      final controller = _controller();
      await tester.pumpWidget(
        themedHost(
          _keyboardHost(
            ColumnLayout(
              style: const WidgetStyle(backgroundColor: Color(0xFFFFFFFF)),
              scroll: Scroll(controller: controller),
              children: const [SizedBox(height: 2000)],
            ),
            before: before,
          ),
        ),
      );
      await _tabIn(tester, before);

      await _key(tester, LogicalKeyboardKey.arrowDown);

      expect(_viewportFocused(), isTrue);
      expect(controller.offset, 50);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets(
      'Left and Right scroll a horizontal box layout; Down does not',
      (tester) async {
        final before = _node();
        await tester.pumpWidget(
          themedHost(
            _keyboardHost(
              const RowLayout(
                scroll: Scroll(),
                children: [SizedBox(width: 2000, height: 20)],
              ),
              before: before,
            ),
          ),
        );
        await _tabIn(tester, before);

        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(_pixels(tester), 50);
        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(_pixels(tester), 50);
        await _key(tester, LogicalKeyboardKey.arrowLeft);
        expect(_pixels(tester), 0);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets('a tappable scrolling box scrolls by keys on its tap surface', (
      tester,
    ) async {
      final before = _node();
      final surface = _node();
      await tester.pumpWidget(
        themedHost(
          _keyboardHost(
            ColumnLayout(
              style: const WidgetStyle(),
              interaction: Interaction(onTap: () {}, focusNode: surface),
              scroll: const Scroll(),
              children: const [SizedBox(height: 2000)],
            ),
            before: before,
          ),
        ),
      );
      await _tabIn(tester, before);

      await _key(tester, LogicalKeyboardKey.arrowDown);

      expect(surface.hasPrimaryFocus, isTrue);
      expect(_pixels(tester), 50);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Focus && widget.focusNode?.debugLabel == 'ScrollFocus',
        ),
        findsNothing,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('an onHover-only scrolling box is a Tab stop that scrolls', (
      tester,
    ) async {
      final before = _node();
      await tester.pumpWidget(
        themedHost(
          _keyboardHost(
            ColumnLayout(
              style: const WidgetStyle(),
              interaction: Interaction(onHover: (_) {}),
              scroll: const Scroll(),
              children: const [SizedBox(height: 2000)],
            ),
            before: before,
          ),
        ),
      );
      await _tabIn(tester, before);

      expect(_viewportFocused(), isTrue);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_pixels(tester), 50);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('a disabled tappable scrolling box is a Tab stop and scrolls', (
      tester,
    ) async {
      final before = _node();
      await tester.pumpWidget(
        themedHost(
          _keyboardHost(
            ColumnLayout(
              style: const WidgetStyle(),
              interaction: Interaction(onTap: () {}, disabled: true),
              scroll: const Scroll(),
              children: const [SizedBox(height: 2000)],
            ),
            before: before,
          ),
        ),
      );
      await _tabIn(tester, before);

      expect(_viewportFocused(), isTrue);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_pixels(tester), 50);
      await _key(tester, LogicalKeyboardKey.pageDown);
      expect(_pixels(tester), 50 + 0.8 * 300);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets(
      'toggling disabled on a scrolling box keeps the surface, the content '
      'State, and the scroll offset',
      (tester) async {
        final controller = _controller();
        Widget box({required bool disabled}) {
          return themedHost(
            SizedBox(
              width: 200,
              height: 300,
              child: ColumnLayout(
                style: const WidgetStyle(),
                interaction: Interaction(onTap: () {}, disabled: disabled),
                scroll: Scroll(controller: controller),
                children: const [_Probe()],
              ),
            ),
          );
        }

        await tester.pumpWidget(box(disabled: false));
        controller.jumpTo(120);
        await tester.pump();
        final surface = tester.state(find.byType(StratumInkWell));
        final content = tester.state(find.byType(_Probe));

        await tester.pumpWidget(box(disabled: true));
        expect(tester.state(find.byType(StratumInkWell)), same(surface));
        expect(tester.state(find.byType(_Probe)), same(content));
        expect(controller.offset, 120);

        await tester.pumpWidget(box(disabled: false));
        expect(tester.state(find.byType(StratumInkWell)), same(surface));
        expect(tester.state(find.byType(_Probe)), same(content));
        expect(controller.offset, 120);
      },
      variant: TargetPlatformVariant.desktop(),
    );

    testWidgets(
      'disabling a focused tappable scrolling box hands focus to the box, '
      'and enabling it hands focus back to the surface',
      (tester) async {
        _useTraditionalHighlight();
        final before = _node();
        final surface = _node();
        var taps = 0;
        Widget box({required bool disabled}) {
          return themedHost(
            _keyboardHost(
              ColumnLayout(
                style: const WidgetStyle(),
                interaction: Interaction(
                  onTap: () => taps++,
                  focusNode: surface,
                  disabled: disabled,
                ),
                scroll: const Scroll(),
                children: const [SizedBox(height: 2000)],
              ),
              before: before,
            ),
          );
        }

        await tester.pumpWidget(box(disabled: false));
        await _tabIn(tester, before);
        expect(surface.hasPrimaryFocus, isTrue);

        await tester.pumpWidget(box(disabled: true));
        await tester.pump();
        expect(_viewportFocused(), isTrue);
        expect(_boxRing(tester), isTrue);
        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(_pixels(tester), 50);

        await tester.pumpWidget(box(disabled: false));
        await tester.pump();
        expect(surface.hasPrimaryFocus, isTrue);
        expect(_boxRing(tester), isFalse);
        await _key(tester, LogicalKeyboardKey.enter);
        expect(taps, 1);
      },
      variant: TargetPlatformVariant.desktop(),
    );

    testWidgets(
      'a scrolling box that does not hold focus leaves it in place when '
      'disabled flips',
      (tester) async {
        final before = _node();
        final surface = _node();
        final item = _node();
        Widget box({required bool disabled}) {
          return themedHost(
            _keyboardHost(
              ColumnLayout(
                style: const WidgetStyle(),
                interaction: Interaction(
                  onTap: () {},
                  focusNode: surface,
                  disabled: disabled,
                ),
                scroll: const Scroll(),
                children: [
                  StratumInkWell(
                    onTap: () {},
                    focusNode: item,
                    child: const SizedBox(height: 40),
                  ),
                  const SizedBox(height: 2000),
                ],
              ),
              before: before,
            ),
          );
        }

        await tester.pumpWidget(box(disabled: false));
        before.requestFocus();
        await tester.pump();
        await tester.pumpWidget(box(disabled: true));
        await tester.pump();
        expect(before.hasPrimaryFocus, isTrue);
        await tester.pumpWidget(box(disabled: false));
        await tester.pump();
        expect(before.hasPrimaryFocus, isTrue);

        // An item inside the box holds focus of its own.
        item.requestFocus();
        await tester.pump();
        await tester.pumpWidget(box(disabled: true));
        await tester.pump();
        expect(item.hasPrimaryFocus, isTrue);
        await tester.pumpWidget(box(disabled: false));
        await tester.pump();
        expect(item.hasPrimaryFocus, isTrue);
      },
      variant: TargetPlatformVariant.desktop(),
    );

    testWidgets('Page Down scrolls a horizontal box layout right by 0.8 of the '
        'viewport; Page Up scrolls back', (tester) async {
      final before = _node();
      await tester.pumpWidget(
        themedHost(
          _keyboardHost(
            const RowLayout(
              scroll: Scroll(),
              children: [SizedBox(width: 2000, height: 20)],
            ),
            before: before,
          ),
        ),
      );
      await _tabIn(tester, before);

      await _key(tester, LogicalKeyboardKey.pageDown);
      expect(_pixels(tester), 0.8 * 200);
      await _key(tester, LogicalKeyboardKey.pageUp);
      expect(_pixels(tester), 0);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('a desktop list without a theme takes focus and builds '
        'no ring', (tester) async {
      final before = _node();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: _keyboardHost(
              const ListViewLayout.builder(itemCount: 50, itemBuilder: _item),
              before: before,
            ),
          ),
        ),
      );
      await _tabIn(tester, before);

      await _key(tester, LogicalKeyboardKey.arrowDown);

      expect(tester.takeException(), isNull);
      expect(_viewportFocused(), isTrue);
      expect(find.byType(StratumFocusBorder), findsNothing);
      expect(_pixels(tester), 50);
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

    testWidgets('(pin) a mobile list is no Tab stop and keeps its own '
        'controller', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: 200,
            height: 300,
            child: ListViewLayout.builder(itemCount: 50, itemBuilder: _item),
          ),
        ),
      );

      expect(find.byType(StratumFocusBorder), findsNothing);
      expect(tester.widget<ListView>(find.byType(ListView)).controller, isNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    group('ring under automatic strategy', () {
      /// The color of the ring the area paints, the last `drawDRRect` under
      /// its focus border.
      Color ringColor(WidgetTester tester) {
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

      /// Tabs onto the area and returns the ring's color before the Tab.
      Future<Color> pumpFocusedArea(WidgetTester tester) async {
        final before = _node();
        await tester.pumpWidget(
          themedHost(
            _keyboardHost(
              const ListViewLayout.builder(itemCount: 50, itemBuilder: _item),
              before: before,
            ),
          ),
        );
        final idle = ringColor(tester);
        await _tabIn(tester, before);
        await tester.pumpAndSettle();
        return idle;
      }

      testWidgets('keyboard and focus: a mouse press after Tab hides the '
          "scrolling area's ring, and a key brings it back", (tester) async {
        final idle = await pumpFocusedArea(tester);
        expect(_viewportFocused(), isTrue);
        expect(ringColor(tester), isNot(isSameColorAs(idle)));

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.down(tester.getCenter(find.byKey(const ValueKey(0))));
        await mouse.up();
        await tester.pumpAndSettle();

        expect(_viewportFocused(), isTrue);
        expect(ringColor(tester), isSameColorAs(idle));

        await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
        await tester.pumpAndSettle();

        expect(_viewportFocused(), isTrue);
        expect(ringColor(tester), isNot(isSameColorAs(idle)));
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

      testWidgets(
        'keyboard and focus: a wheel scroll over the focused area keeps its '
        'ring',
        (tester) async {
          final idle = await pumpFocusedArea(tester);
          final pointer = TestPointer(1, PointerDeviceKind.mouse);
          await tester.sendEventToBinding(
            pointer.hover(tester.getCenter(find.byKey(const ValueKey(0)))),
          );

          await tester.sendEventToBinding(pointer.scroll(const Offset(0, 40)));
          await tester.pumpAndSettle();

          expect(_pixels(tester), greaterThan(0));
          expect(_viewportFocused(), isTrue);
          expect(ringColor(tester), isNot(isSameColorAs(idle)));
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    });
  });

  group('ScrollFocus label on an area that takes no focus', () {
    for (final focusable in [null, false]) {
      testWidgets(
        'screen reader: a list with focusable $focusable names its node and '
        'still scrolls',
        (tester) async {
          final handle = tester.ensureSemantics();
          // Left null, a list that overflows is a Tab stop on desktop.
          final isStop =
              focusable == null &&
              defaultTargetPlatform == TargetPlatform.macOS;

          await tester.pumpWidget(
            _sized(
              ListViewLayout.builder(
                focusable: focusable,
                semanticsLabel: 'Results',
                itemCount: 30,
                itemBuilder: _namedItem,
              ),
            ),
          );

          final list = tester.getSemantics(find.bySemanticsLabel('Results'));
          expect(
            list.flagsCollection.isFocused,
            isStop ? Tristate.isFalse : Tristate.none,
          );
          expect(
            list.getSemanticsData().hasAction(SemanticsAction.focus),
            isStop,
          );
          for (final item in ['Item 0', 'Item 1']) {
            expect(
              find.semantics.descendant(
                of: find.semantics.byLabel('Results'),
                matching: find.semantics.byLabel(item),
              ),
              findsOne,
            );
          }
          tester.semantics.scrollUp(
            scrollable: find.semantics.byAction(SemanticsAction.scrollUp),
          );
          await tester.pumpAndSettle();
          expect(_pixels(tester), greaterThan(0));
          handle.dispose();
        },
        variant: _screenReaderPlatforms,
      );

      // Left null, a desktop list is a Tab stop, which has a node of its own.
      testWidgets(
        'screen reader: a list with no label and focusable $focusable adds no '
        'node',
        (tester) async {
          final handle = tester.ensureSemantics();
          Widget list([ScrollController? controller]) => ListView(
            controller: controller,
            children: const [Text('Row'), SizedBox(height: 2000)],
          );
          await tester.pumpWidget(_sized(list()));
          final bare = _semanticsTree(tester);

          await tester.pumpWidget(
            _sized(
              ScrollFocus(
                focusable: focusable,
                axis: Axis.vertical,
                child: Builder(
                  builder: (context) => list(ScrollFocus.controllerOf(context)),
                ),
              ),
            ),
          );

          expect(_semanticsTree(tester), bare);
          handle.dispose();
        },
        variant: focusable == null
            ? const TargetPlatformVariant({
                TargetPlatform.android,
                TargetPlatform.iOS,
              })
            : _screenReaderPlatforms,
      );
    }

    for (final MapEntry(key: name, value: view) in _viewsWithNoFocus.entries) {
      testWidgets(
        'screen reader: a label set or cleared on $name keeps its items and '
        'offset',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_sized(view(null)));
          // Looked up on each call: a remounted view has a new position.
          ScrollPosition position() => tester
              .state<ScrollableState>(find.byType(Scrollable).last)
              .position;
          position().jumpTo(400);
          await tester.pumpAndSettle();
          final shown = find.byType(_Alive).hitTestable().first;
          final item = tester.state(shown);
          final itemText = tester
              .widget<Text>(
                find.descendant(of: shown, matching: find.byType(Text)),
              )
              .data!;

          for (final label in ['Results', null]) {
            await tester.pumpWidget(_sized(view(label)));
            await tester.pumpAndSettle();

            expect(tester.state(shown), same(item));
            expect(position().pixels, 400);
            expect(
              find.semantics.descendant(
                of: find.semantics.byLabel('Results'),
                matching: find.semantics.byLabel(itemText),
              ),
              label == null ? findsNothing : findsOne,
            );
            if (label != null) {
              final area = tester.getSemantics(find.bySemanticsLabel(label));
              expect(area.flagsCollection.isFocused, Tristate.none);
              expect(
                area.getSemanticsData().hasAction(SemanticsAction.focus),
                isFalse,
              );
            }
          }
          handle.dispose();
        },
        variant: _screenReaderPlatforms,
      );
    }
  });

  group('ScrollFocus lines mode motion', () {
    /// Pumps a focusable list of 50 rows of 40 px in a 200 by 300 view,
    /// under [theme] or [data] when set, and Tabs onto its viewport.
    Future<void> focusList(
      WidgetTester tester, {
      MediaQueryData? data,
      StratumThemeData? theme,
    }) async {
      final before = _node();
      var host = themedHost(
        _keyboardHost(
          const ListViewLayout.builder(itemCount: 50, itemBuilder: _item),
          before: before,
        ),
        theme: theme,
      );
      if (data != null) host = MediaQuery(data: data, child: host);
      await tester.pumpWidget(host);
      await _tabIn(tester, before);
      expect(_viewportFocused(), isTrue);
    }

    testWidgets("an arrow jumps 50 px under the app's reduced motion", (
      tester,
    ) async {
      await focusList(
        tester,
        data: const MediaQueryData(disableAnimations: true),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      expect(_pixels(tester), 50);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets("Page Down jumps under the platform's reduceMotion", (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await focusList(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_pixels(tester), 50);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pump();
      expect(_pixels(tester), 50 + 0.8 * 300);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets("an arrow moves over the theme's fast level on its curve", (
      tester,
    ) async {
      final theme = motionTheme(
        standard: const StratumNamedCurve('easeInOutQuad'),
      );
      final fast = theme.animation.fast;
      final duration = fast.duration!;
      const step = Duration(milliseconds: 25);
      await focusList(tester, theme: theme);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.pump(step);
      final progress = step.inMicroseconds / duration.inMicroseconds;
      expect(
        _pixels(tester),
        closeTo(50 * fast.curve!.transform(progress), 0.01),
      );
      await tester.pump(duration - step);
      expect(_pixels(tester), 50);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    /// A focusable list after [before], under [theme], or under no theme
    /// at all when [themed] is false.
    Widget list(
      FocusNode before, {
      StratumThemeData? theme,
      bool themed = true,
    }) {
      final host = _keyboardHost(
        const ListViewLayout.builder(itemCount: 50, itemBuilder: _item),
        before: before,
      );
      return themed
          ? themedHost(host, theme: theme)
          : Directionality(
              textDirection: TextDirection.ltr,
              child: Center(child: host),
            );
    }

    /// Pumps [build]'s host, tabs into the list, and presses Arrow Down.
    Future<void> arrowDown(
      WidgetTester tester,
      Widget Function(FocusNode before) build,
    ) async {
      final before = _node();
      await tester.pumpWidget(build(before));
      await _tabIn(tester, before);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
    }

    testWidgets("an arrow moves over the theme's fast level", (tester) async {
      await arrowDown(tester, (before) => list(before, theme: motionTheme()));

      await tester.pump(const Duration(milliseconds: 38));
      expect(_pixels(tester), greaterThan(0));
      expect(_pixels(tester), lessThan(50));
      await tester.pump(const Duration(milliseconds: 40));
      expect(_pixels(tester), 50);
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

    testWidgets("with no theme an arrow takes the package default's "
        'fast level', (tester) async {
      await arrowDown(tester, (before) => list(before, themed: false));

      await tester.pump(const Duration(milliseconds: 80));
      expect(_pixels(tester), lessThan(50));
      await tester.pump(const Duration(milliseconds: 21));
      expect(_pixels(tester), 50);
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
  });

  group('ScrollFocus pages mode', () {
    /// A focusable page view of [count] pages, 200 by 300 each, through
    /// [ScrollViewBox] in pages mode; [count] null builds pages without
    /// end. The builder's controller lands in [received].
    Widget pages({
      Axis axis = Axis.horizontal,
      bool reverse = false,
      int? count = 5,
      PageController? controller,
      List<ScrollController?>? received,
    }) {
      return SizedBox(
        width: 200,
        height: 300,
        child: ScrollViewBox(
          mode: ScrollFocusMode.pages,
          pageCount: count,
          focusable: true,
          axis: axis,
          controller: controller,
          builder: (context, controller, padding) {
            received?.add(controller);
            return PageView.builder(
              controller: controller as PageController?,
              scrollDirection: axis,
              reverse: reverse,
              itemCount: count,
              itemBuilder: (context, index) => Text('page $index'),
            );
          },
        ),
      );
    }

    /// The page the view shows, from its offset.
    double page(WidgetTester tester) {
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      return position.pixels / position.viewportDimension;
    }

    /// Pumps [view] and focuses its own node.
    Future<void> focusView(WidgetTester tester, Widget view) async {
      await tester.pumpWidget(view);
      _scrollFocusNode(tester).requestFocus();
      await tester.pump();
    }

    for (final (axis, next, previous, across) in const [
      (
        Axis.horizontal,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowDown,
      ),
      (
        Axis.vertical,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.arrowRight,
      ),
    ]) {
      testWidgets('$axis: arrows, Page Up, Page Down, Home, and End move '
          'whole pages', (tester) async {
        await focusView(tester, themedHost(pages(axis: axis)));

        await _key(tester, next);
        expect(page(tester), 1);
        await _key(tester, previous);
        expect(page(tester), 0);
        await _key(tester, LogicalKeyboardKey.pageDown);
        await _key(tester, LogicalKeyboardKey.pageDown);
        expect(page(tester), 2);
        await _key(tester, LogicalKeyboardKey.pageUp);
        expect(page(tester), 1);
        await _key(tester, LogicalKeyboardKey.end);
        expect(page(tester), 4);
        await _key(tester, LogicalKeyboardKey.home);
        expect(page(tester), 0);
        expect(await tester.sendKeyEvent(across), isFalse);
        await tester.pumpAndSettle();
        expect(page(tester), 0);
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }

    testWidgets('Left goes to the next page under right-to-left text', (
      tester,
    ) async {
      await focusView(
        tester,
        themedHost(pages(), textDirection: TextDirection.rtl),
      );

      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(page(tester), 1);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(page(tester), 0);
      await _key(tester, LogicalKeyboardKey.pageDown);
      expect(page(tester), 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('Left goes to the next page with reverse', (tester) async {
      await focusView(tester, themedHost(pages(reverse: true)));

      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(page(tester), 1);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(page(tester), 0);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a page change slides over 300 ms with easeInOutSine', (
      tester,
    ) async {
      await focusView(tester, themedHost(pages()));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(page(tester), closeTo(Curves.easeInOutSine.transform(0.5), 0.01));
      await tester.pump(const Duration(milliseconds: 150));
      expect(page(tester), 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets("a page change slides over the theme's slow "
        'level', (tester) async {
      await focusView(tester, themedHost(pages(), theme: motionTheme()));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));
      expect(page(tester), greaterThan(0));
      expect(page(tester), lessThan(1));
      // Past the package default's 300 ms: still short of the theme's
      // 333 ms, so the package default would already read 1 here.
      await tester.pump(const Duration(milliseconds: 150));
      expect(page(tester), lessThan(1));
      await tester.pump(const Duration(milliseconds: 23));
      expect(page(tester), 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets("a page change jumps when the theme's slow "
        'level has no duration', (tester) async {
      await focusView(
        tester,
        themedHost(pages(), theme: motionTheme(slow: Duration.zero)),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();

      expect(page(tester), 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a page change jumps when the slow level has no '
        'fields at all', (tester) async {
      final theme = fakeTheme.copyWith(
        animation: StratumAnimation(
          micro: StratumAnimation.packageDefault.micro,
          veryFast: StratumAnimation.packageDefault.veryFast,
          fast: StratumAnimation.packageDefault.fast,
          normal: StratumAnimation.packageDefault.normal,
          slow: const AnimationStyle(),
          verySlow: StratumAnimation.packageDefault.verySlow,
          macro: StratumAnimation.packageDefault.macro,
          appear: StratumAnimation.packageDefault.appear,
          defaultLevel: StratumMotionLevel.fast,
        ),
      );
      await focusView(tester, themedHost(pages(), theme: theme));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();

      expect(page(tester), 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    for (final source in ['app', 'platform']) {
      testWidgets('reduced motion: with $source reduced motion a page key '
          'jumps to the page', (tester) async {
        if (source == 'platform') {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await focusView(
          tester,
          MediaQuery(
            data: MediaQueryData(disableAnimations: source == 'app'),
            child: themedHost(pages()),
          ),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pump();

        expect(page(tester), 1);
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }

    testWidgets('a key during a slide counts from its target page', (
      tester,
    ) async {
      await focusView(tester, themedHost(pages()));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(page(tester), 2);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a key past the first or last page is not handled', (
      tester,
    ) async {
      await focusView(tester, themedHost(pages()));

      expect(await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft), isFalse);
      expect(await tester.sendKeyEvent(LogicalKeyboardKey.pageUp), isFalse);
      await _key(tester, LogicalKeyboardKey.end);
      expect(page(tester), 4);
      expect(await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight), isFalse);
      expect(await tester.sendKeyEvent(LogicalKeyboardKey.pageDown), isFalse);
      await tester.pumpAndSettle();
      expect(page(tester), 4);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('End is handled and moves nothing, and Home goes to the first '
        'page, when the page count is unknown', (tester) async {
      await focusView(tester, themedHost(pages(count: null)));
      await _key(tester, LogicalKeyboardKey.pageDown);

      expect(await tester.sendKeyEvent(LogicalKeyboardKey.end), isTrue);
      await tester.pumpAndSettle();
      expect(page(tester), 1);

      await _key(tester, LogicalKeyboardKey.home);
      expect(page(tester), 0);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets("the caller's PageController drives the keys", (tester) async {
      final controller = PageController();
      addTearDown(controller.dispose);
      final received = <ScrollController?>[];
      await focusView(
        tester,
        themedHost(pages(controller: controller, received: received)),
      );

      await _key(tester, LogicalKeyboardKey.arrowRight);

      expect(received.last, same(controller));
      expect(controller.page, 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('pages mode creates a PageController and never inherits the '
        'primary controller', (tester) async {
      final primary = _controller();
      final received = <ScrollController?>[];
      await focusView(
        tester,
        themedHost(
          PrimaryScrollController(
            controller: primary,
            automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
            child: pages(axis: Axis.vertical, received: received),
          ),
        ),
      );

      expect(received.last, isA<PageController>());
      expect(received.last, isNot(same(primary)));
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(page(tester), 1);
      expect(primary.hasClients, isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });

  group('Tab order inside a focusable scroller', () {
    testWidgets(
      'Tab from a row scrolled wholly above a scrolling page reaches the '
      'next row and reveals it; Shift+Tab walks back to the page stop',
      (tester) async {
        final row1 = _nodes(3);
        final row2 = _nodes(3);
        await tester.pumpWidget(
          _webHost(
            ColumnLayout(
              style: const WidgetStyle(padding: EdgeInsets.all(24)),
              scroll: const Scroll(),
              crossAxisAlignment: CrossAxisAlignment.start,
              gap: 16,
              children: [
                _groupRow(row1),
                const SizedBox(height: 1600),
                _groupRow(row2),
                const SizedBox(height: 600),
              ],
            ),
          ),
        );
        final page = _scrollFocusNode(tester);
        row1.first.requestFocus();
        await tester.pump();
        await _scrollAbove(tester, row1.first, page);

        await _key(tester, LogicalKeyboardKey.tab);

        expect(row2.first.hasPrimaryFocus, isTrue);
        expect(_revealed(row2.first, page), isTrue);

        await _shiftTab(tester);
        expect(row1.first.hasPrimaryFocus, isTrue);
        expect(_revealed(row1.first, page), isTrue);
        await _shiftTab(tester);
        expect(page.hasPrimaryFocus, isTrue);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    final lazyLayouts = <String, Widget Function(List<Widget> cells)>{
      'ListViewLayout': (cells) => ListViewLayout.builder(
        itemCount: cells.length,
        itemBuilder: (context, index) => cells[index],
      ),
      'GridViewLayout': (cells) => GridViewLayout.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 1,
          mainAxisExtent: 300,
        ),
        itemCount: cells.length,
        itemBuilder: (context, index) => cells[index],
      ),
      'CustomScrollViewLayout': (cells) =>
          CustomScrollViewLayout(children: cells),
    };
    for (final MapEntry(key: name, value: layout) in lazyLayouts.entries) {
      testWidgets(
        'Tab from a row scrolled wholly above a focusable $name reaches the '
        'next row; Shift+Tab walks back to the list stop',
        (tester) async {
          final row1 = _nodes(3);
          final row2 = _nodes(3);
          await tester.pumpWidget(
            _webHost(
              layout([
                _cell(_groupRow(row1)),
                _cell(_groupRow(row2)),
                _cell(const SizedBox.shrink()),
              ]),
            ),
          );
          final list = _scrollFocusNode(tester);
          row1.first.requestFocus();
          await tester.pump();
          await _scrollAbove(tester, row1.first, list);

          await _key(tester, LogicalKeyboardKey.tab);

          expect(row2.first.hasPrimaryFocus, isTrue);
          expect(_revealed(row2.first, list), isTrue);

          await _shiftTab(tester);
          expect(row1.first.hasPrimaryFocus, isTrue);
          expect(_revealed(row1.first, list), isTrue);
          await _shiftTab(tester);
          expect(list.hasPrimaryFocus, isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }

    final scrollers = <String, Widget Function(List<Widget> items)>{
      'ColumnLayout': (items) => ColumnLayout(
        scroll: const Scroll(),
        children: [...items, const SizedBox(height: 400)],
      ),
      'ListViewLayout': (items) => ListViewLayout.builder(
        itemCount: items.length + 1,
        itemBuilder: (context, index) =>
            index < items.length ? items[index] : const SizedBox(height: 400),
      ),
    };
    for (final MapEntry(key: name, value: scroller) in scrollers.entries) {
      testWidgets(
        '(pin) desktop arrows walk from above a $name through its items '
        'onto its stop',
        (tester) async {
          final edge = _Edge();
          await edge.pump(tester, scroller);

          final path = await edge.press(tester, [
            LogicalKeyboardKey.arrowDown,
            LogicalKeyboardKey.arrowDown,
            LogicalKeyboardKey.arrowDown,
          ]);

          expect(path, ['first', 'second', 'box']);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'desktop arrows keep their history across the content of a $name: '
        'Down, Up, Down, Down from above ends on the second item',
        (tester) async {
          final edge = _Edge();
          await edge.pump(tester, scroller);

          final path = await edge.press(tester, [
            LogicalKeyboardKey.arrowDown,
            LogicalKeyboardKey.arrowUp,
            LogicalKeyboardKey.arrowDown,
            LogicalKeyboardKey.arrowDown,
          ]);

          expect(path, ['first', 'above', 'first', 'second']);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'Tab inside a $name clears the arrow history around it: Down, '
        'Tab, Tab, Up from above ends on the stop',
        (tester) async {
          final edge = _Edge();
          await edge.pump(tester, scroller);

          final path = await edge.press(tester, [
            LogicalKeyboardKey.arrowDown,
            LogicalKeyboardKey.tab,
            LogicalKeyboardKey.tab,
            LogicalKeyboardKey.arrowUp,
          ]);

          expect(path, ['first', 'second', 'below', 'box']);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets('Tab walks above, the stop of a $name, its items, and below; '
          'Shift+Tab walks back', (tester) async {
        final edge = _Edge();
        await edge.pump(tester, scroller);

        final forward = await edge.press(tester, [
          for (var i = 0; i < 4; i++) LogicalKeyboardKey.tab,
        ]);
        final back = <String>[];
        for (var i = 0; i < 4; i++) {
          await _shiftTab(tester);
          back.add(edge.focused);
        }

        expect(forward, ['box', 'first', 'second', 'below']);
        expect(back, ['second', 'first', 'box', 'above']);
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  });

  group('Reveal by the edge of each viewport', () {
    /// Ten 100 px cards, each a Tab stop, in a 200 px wide scrolling row
    /// without a focus group, at 300 to 350 between two 300 px fillers in a
    /// 200 by 200 vertical page on [page], under the app's default keys.
    Future<List<FocusNode>> pumpRow(
      WidgetTester tester,
      ScrollController page,
    ) async {
      final cards = _nodes(10);
      await tester.pumpWidget(
        themedHost(
          Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: SizedBox(
                width: 200,
                height: 200,
                child: SingleChildScrollView(
                  controller: page,
                  child: Column(
                    children: [
                      const SizedBox(height: 300),
                      SizedBox(
                        width: 200,
                        height: 50,
                        child: RowLayout(
                          style: const WidgetStyle(),
                          scroll: const Scroll(),
                          children: [
                            for (final card in cards)
                              Focus(
                                focusNode: card,
                                child: const SizedBox(width: 100, height: 50),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 300),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      return cards;
    }

    Finder rowScrollable() => find.descendant(
      of: find.byType(RowLayout),
      matching: find.byType(Scrollable),
    );

    ScrollPosition row(WidgetTester tester) =>
        tester.state<ScrollableState>(rowScrollable()).position;

    /// Focuses [card], then scrolls the row to [rowAt] and the page to
    /// [pageAt].
    Future<void> place(
      WidgetTester tester,
      FocusNode card,
      ScrollController page, {
      required double rowAt,
      required double pageAt,
    }) async {
      card.requestFocus();
      await tester.pump();
      row(tester).jumpTo(rowAt);
      page.jumpTo(pageAt);
      await tester.pump();
    }

    /// Expects focus on [card], wholly inside the row and the page.
    void expectShown(WidgetTester tester, FocusNode card) {
      expect(card.hasPrimaryFocus, isTrue);
      final rect = card.rect;
      final inRow = tester.getRect(rowScrollable());
      final inPage = tester.getRect(find.byType(SingleChildScrollView).first);
      expect(
        rect.left >= inRow.left - 0.5 &&
            rect.right <= inRow.right + 0.5 &&
            rect.top >= inPage.top - 0.5 &&
            rect.bottom <= inPage.bottom + 0.5,
        isTrue,
        reason: 'card at $rect, row $inRow, page $inPage',
      );
    }

    testWidgets(
      'Tab reveals the next card at the end of the row and at the start of '
      'the page, then Shift+Tab at the start of the row and the end of the '
      'page',
      (tester) async {
        final page = _controller();
        final cards = await pumpRow(tester, page);
        // Card 4 lies past the row's end; the row extends past the page's
        // top.
        await place(tester, cards[3], page, rowAt: 200, pageAt: 320);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        expectShown(tester, cards[4]);
        expect(row(tester).pixels, 300);
        expect(page.offset, 300);

        // Card 3 lies before the row's start; the row extends past the
        // page's bottom.
        await place(tester, cards[4], page, rowAt: 400, pageAt: 130);

        await _shiftTab(tester);

        expectShown(tester, cards[3]);
        expect(row(tester).pixels, 300);
        expect(page.offset, 350 - 200);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      "Flutter's Right arrow reveals the next card by the edge of each "
      'viewport',
      (tester) async {
        final page = _controller();
        final cards = await pumpRow(tester, page);
        await place(tester, cards[3], page, rowAt: 200, pageAt: 320);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();

        expectShown(tester, cards[4]);
        expect(row(tester).pixels, 300);
        expect(page.offset, 300);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'Tab reveals the next cell of a two-dimensional view in its own '
      'viewport, below its visible rows',
      (tester) async {
        final page = _controller();
        final rows = _controller();
        final cells = _nodes(12);
        await tester.pumpWidget(
          themedHost(
            Shortcuts(
              shortcuts: WidgetsApp.defaultShortcuts,
              child: Actions(
                actions: WidgetsApp.defaultActions,
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: ColumnLayout(
                    scroll: Scroll(controller: page),
                    children: [
                      const SizedBox(height: 50),
                      SizedBox(
                        width: 200,
                        height: 100,
                        child: _Grid(
                          delegate: _cellsOf(cells),
                          verticalDetails: ScrollableDetails.vertical(
                            controller: rows,
                          ),
                        ),
                      ),
                      const SizedBox(height: 300),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        // The grid shows rows 0 and 1; cell 3 ends row 1, and cell 4
        // starts row 2, below them.
        cells[3].requestFocus();
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        expect(cells[4].hasPrimaryFocus, isTrue);
        expect(rows.offset, 50);
        expect(page.offset, 0);
        final rect = cells[4].rect;
        final grid = tester.getRect(find.byType(_Grid));
        expect(
          rect.top >= grid.top - 0.5 && rect.bottom <= grid.bottom + 0.5,
          isTrue,
          reason: 'cell at $rect, grid $grid',
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'Tab to a chip of a scroller in a cell below the visible rows of a '
      'two-dimensional view reveals that cell',
      (tester) async {
        final page = _controller();
        final rows = _controller();
        final cells = _nodes(12);
        final chips = _nodes(3);
        // Cell 4, which starts row 2 below the visible rows, holds a
        // scroller of three 60 px chips.
        final scroller = RowLayout(
          style: const WidgetStyle(),
          scroll: const Scroll(),
          children: [
            for (final chip in chips)
              Focus(
                focusNode: chip,
                child: const SizedBox(width: 60, height: 50),
              ),
          ],
        );
        await tester.pumpWidget(
          themedHost(
            Shortcuts(
              shortcuts: WidgetsApp.defaultShortcuts,
              child: Actions(
                actions: WidgetsApp.defaultActions,
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: ColumnLayout(
                    scroll: Scroll(controller: page),
                    children: [
                      const SizedBox(height: 50),
                      SizedBox(
                        width: 200,
                        height: 100,
                        child: _Grid(
                          delegate: _cellsOf(cells, replaced: {4: scroller}),
                          verticalDetails: ScrollableDetails.vertical(
                            controller: rows,
                          ),
                        ),
                      ),
                      const SizedBox(height: 300),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        tester
            .widget<Focus>(
              find.descendant(
                of: find.byType(RowLayout),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Focus &&
                      widget.focusNode?.debugLabel == 'ScrollFocus',
                ),
              ),
            )
            .focusNode!
            .requestFocus();
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        expect(chips[0].hasPrimaryFocus, isTrue);
        expect(rows.offset, 50);
        expect(page.offset, 0);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      "Flutter's Down arrow into a nested FocusScope reveals the focused "
      "leaf, not the scope's start",
      (tester) async {
        final view = _controller();
        final first = _node();
        final leaf = _node();
        await tester.pumpWidget(
          themedHost(
            Shortcuts(
              shortcuts: WidgetsApp.defaultShortcuts,
              child: Actions(
                actions: WidgetsApp.defaultActions,
                child: FocusTraversalGroup(
                  child: SizedBox(
                    width: 200,
                    height: 200,
                    child: ColumnLayout(
                      scroll: Scroll(controller: view),
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                const SizedBox(height: 300),
                                Focus(
                                  focusNode: first,
                                  child: const SizedBox(width: 100, height: 40),
                                ),
                              ],
                            ),
                            FocusScope(
                              child: Column(
                                children: [
                                  const SizedBox(height: 360),
                                  Focus(
                                    focusNode: leaf,
                                    child: const SizedBox(
                                      width: 100,
                                      height: 40,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 200),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        first.requestFocus();
        await tester.pump();
        // The view shows 200 to 400: first at 300 to 340, and the leaf at
        // 360 to 400 at the bottom of its scope, which starts at 0.
        view.jumpTo(200);
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();

        expect(leaf.hasPrimaryFocus, isTrue);
        expect(view.offset, 200);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      "Flutter's Down arrow keeps the animated, centered reveal of an "
      "enclosing policy's own requestFocusCallback",
      (tester) async {
        final view = _controller();
        final items = _nodes(10);
        void centered(
          FocusNode node, {
          ScrollPositionAlignmentPolicy? alignmentPolicy,
          double? alignment,
          Duration? duration,
          Curve? curve,
        }) {
          node.requestFocus();
          Scrollable.ensureVisible(
            node.context!,
            alignment: 0.5,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOutSine,
          );
        }

        await tester.pumpWidget(
          themedHost(
            Shortcuts(
              shortcuts: WidgetsApp.defaultShortcuts,
              child: Actions(
                actions: WidgetsApp.defaultActions,
                child: FocusTraversalGroup(
                  policy: ReadingOrderTraversalPolicy(
                    requestFocusCallback: centered,
                  ),
                  child: SizedBox(
                    width: 200,
                    height: 200,
                    child: ColumnLayout(
                      scroll: Scroll(controller: view),
                      children: [
                        for (final item in items)
                          Focus(
                            focusNode: item,
                            child: const SizedBox(width: 200, height: 40),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        // Item 4 ends the view at 200; item 5, at 200 to 240, lies past it.
        items[4].requestFocus();
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        expect(items[5].hasPrimaryFocus, isTrue);
        expect(view.offset, 220 - 100);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  });

  group('ScrollFocus content group policy', () {
    testWidgets(
      'forwards changedScope to the enclosing policy when a focused node '
      'moves to another scope',
      (tester) async {
        final spy = _ScopeSpy();
        final first = FocusScopeNode(debugLabel: 'first');
        final second = FocusScopeNode(debugLabel: 'second');
        addTearDown(first.dispose);
        addTearDown(second.dispose);
        final item = _node();
        final key = GlobalKey();
        // A focusable list in each scope; the item sits in the first list,
        // or, with [moved], in the second.
        Widget scopes({required bool moved}) {
          Widget list({required bool holds}) => SizedBox(
            width: 200,
            height: 100,
            child: ListViewLayout.builder(
              focusable: true,
              itemCount: holds ? 1 : 0,
              itemBuilder: (context, index) => Focus(
                key: key,
                focusNode: item,
                child: const SizedBox(height: 40),
              ),
            ),
          );
          return themedHost(
            FocusTraversalGroup(
              policy: spy,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FocusScope(
                    node: first,
                    child: list(holds: !moved),
                  ),
                  FocusScope(
                    node: second,
                    child: list(holds: moved),
                  ),
                ],
              ),
            ),
          );
        }

        await tester.pumpWidget(scopes(moved: false));
        item.requestFocus();
        await tester.pump();
        expect(item.hasPrimaryFocus, isTrue);
        spy.calls.clear();

        await tester.pumpWidget(scopes(moved: true));

        expect(item.nearestScope, second);
        expect(spy.calls, [(item, first)]);
      },
    );
  });

  group('ScrollFocus ring placement', () {
    const fullWindow = SizedBox.expand(
      child: ColumnLayout(scroll: Scroll(), children: [SizedBox(height: 2000)]),
    );
    const smallBox = SizedBox(
      width: 200,
      height: 300,
      child: ColumnLayout(scroll: Scroll(), children: [SizedBox(height: 2000)]),
    );

    testWidgets('a scrolling box that fills the window draws its ring inside '
        'its edge, over the content and unclipped', (tester) async {
      _useTraditionalHighlight();
      await tester.pumpWidget(themedHost(fullWindow));

      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();

      final side = _visibleRing(tester)!;
      expect(side.strokeAlign, BorderSide.strokeAlignInside);
      expect(side.width, 3);
      expect(side.color, isSameColorAs(fakeTheme.color.border.subtle.blue));
      expect(
        find.ancestor(
          of: find.byType(StratumFocusBorder),
          matching: find.byWidgetPredicate(
            (widget) => widget is ClipRect || widget is ClipRRect,
          ),
        ),
        findsNothing,
      );
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('a small box in the middle of the window keeps its ring '
        'around it', (tester) async {
      _useTraditionalHighlight();
      await tester.pumpWidget(themedHost(smallBox));

      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();

      final side = _visibleRing(tester)!;
      expect(side.strokeInset, moreOrLessEquals(-2));
      expect(side.width, 3);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('the ring moves inside when the window shrinks to the '
        'box and back around it when the window grows', (tester) async {
      _useTraditionalHighlight();
      addTearDown(tester.view.reset);
      await tester.pumpWidget(themedHost(smallBox));
      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();
      expect(_ringInside(tester), isFalse);

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(200, 300);
      await tester.pumpAndSettle();
      expect(_ringInside(tester), isTrue);

      tester.view.reset();
      await tester.pumpAndSettle();
      expect(_ringInside(tester), isFalse);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets(
      'flipping the ring inside keeps the content State and the scroll '
      'offset',
      (tester) async {
        _useTraditionalHighlight();
        addTearDown(tester.view.reset);
        final controller = _controller();
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 200,
              height: 300,
              child: ColumnLayout(
                scroll: Scroll(controller: controller),
                children: const [_Probe()],
              ),
            ),
          ),
        );
        _scrollFocusNode(tester).requestFocus();
        await tester.pumpAndSettle();
        controller.jumpTo(120);
        await tester.pump();
        final content = tester.state(find.byType(_Probe));

        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(200, 300);
        await tester.pumpAndSettle();

        expect(_ringInside(tester), isTrue);
        expect(tester.state(find.byType(_Probe)), same(content));
        expect(controller.offset, 120);
        expect(_scrollFocusNode(tester).hasPrimaryFocus, isTrue);
      },
      variant: TargetPlatformVariant.desktop(),
    );

    testWidgets("the window check grows the box by the ring's 2 px gap "
        'and 3 px width', (tester) async {
      _useTraditionalHighlight();
      // The 800 by 600 test window around a centered box: a 5 px margin
      // holds the gap and the ring, a 4 px margin does not.
      for (final (margin, inside) in [(5.0, false), (4.0, true)]) {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              key: ValueKey(margin),
              width: 800 - 2 * margin,
              height: 600 - 2 * margin,
              child: const ColumnLayout(
                scroll: Scroll(),
                children: [SizedBox(height: 2000)],
              ),
            ),
          ),
        );
        _scrollFocusNode(tester).requestFocus();
        await tester.pumpAndSettle();

        expect(_ringInside(tester), inside, reason: 'margin $margin');
      }
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('a restyled width moves the window check', (tester) async {
      _useTraditionalHighlight();
      // Default 2 px gap + a 5 px restyled width = reach 7: a 7 px margin
      // holds it, a 6 px margin does not.
      const layerColor = Color(0xFF00FF00);
      for (final (margin, inside) in [(7.0, false), (6.0, true)]) {
        await tester.pumpWidget(
          themedHost(
            StratumComponentDefaults(
              styles: const {},
              parts: const {
                StratumFocusBorder: StratumFocusBorderStyle(
                  color: WidgetStatePropertyAll(layerColor),
                  width: WidgetStatePropertyAll(5),
                ),
              },
              child: SizedBox(
                key: ValueKey(margin),
                width: 800 - 2 * margin,
                height: 600 - 2 * margin,
                child: const ColumnLayout(
                  scroll: Scroll(),
                  children: [SizedBox(height: 2000)],
                ),
              ),
            ),
          ),
        );
        _scrollFocusNode(tester).requestFocus();
        await tester.pumpAndSettle();

        expect(_ringInside(tester), inside, reason: 'margin $margin');
        expect(
          _visibleRing(tester)!.color,
          isSameColorAs(layerColor),
          reason: 'margin $margin',
        );
      }
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('the window check re-runs when the same '
        "instance's scrollFocusStyle changes while focused", (tester) async {
      _useTraditionalHighlight();
      Widget host(double? width) => themedHost(
        SizedBox(
          width: 800 - 12,
          height: 600 - 12,
          child: ColumnLayout(
            scroll: Scroll(
              scrollFocusStyle: width == null
                  ? null
                  : ScrollFocusStyle(
                      focus: StratumFocusBorderStyle(
                        width: WidgetStatePropertyAll(width),
                      ),
                    ),
            ),
            children: const [SizedBox(height: 2000)],
          ),
        ),
      );

      // Margin 6: the default reach (gap 2 + width 3 = 5) fits outside.
      await tester.pumpWidget(host(null));
      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();
      expect(_ringInside(tester), isFalse);

      // A width-8 restyle on the same ColumnLayout/ScrollFocus instance
      // (didUpdateWidget, not StratumComponentDefaults) grows the reach
      // to 10, past the 6 px margin, while the box still holds focus.
      await tester.pumpWidget(host(8));
      await tester.pumpAndSettle();

      expect(_ringInside(tester), isTrue);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('the window check re-runs when an app-wide restyle '
        'changes while focused', (tester) async {
      _useTraditionalHighlight();
      Widget host(double? width) => themedHost(
        StratumComponentDefaults(
          styles: const {},
          parts: width == null
              ? const {}
              : {
                  StratumFocusBorder: StratumFocusBorderStyle(
                    width: WidgetStatePropertyAll(width),
                  ),
                },
          child: const SizedBox(
            width: 800 - 12,
            height: 600 - 12,
            child: ColumnLayout(
              scroll: Scroll(),
              children: [SizedBox(height: 2000)],
            ),
          ),
        ),
      );

      // Margin 6: the default reach (gap 2 + width 3 = 5) fits outside.
      await tester.pumpWidget(host(null));
      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();
      expect(_ringInside(tester), isFalse);

      // A width-8 restyle grows the reach to 10, past the 6 px margin,
      // while the box still holds focus: no resize, no refocus.
      await tester.pumpWidget(host(8));
      await tester.pumpAndSettle();

      expect(_ringInside(tester), isTrue);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('an insideEdge flip slides the ring, not a snap, over the '
        "theme's fast level", (tester) async {
      _useTraditionalHighlight();
      addTearDown(tester.view.reset);
      await tester.pumpWidget(themedHost(smallBox));
      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();
      expect(_ringInside(tester), isFalse);
      final outsideAlign = _visibleRing(tester)!.strokeAlign;

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(200, 300);
      // One frame runs the resized layout and schedules the ring check;
      // a second applies it and starts the fade over the fast level.
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      final mid = _visibleRing(tester)!.strokeAlign;
      expect(mid, lessThan(outsideAlign));
      expect(mid, greaterThan(BorderSide.strokeAlignInside));

      await tester.pumpAndSettle();
      expect(_ringInside(tester), isTrue);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets("a focused scrolling area's ring paints the theme's "
        'border.subtle.blue, 3 px after a 2 px gap', (tester) async {
      _useTraditionalHighlight();
      await tester.pumpWidget(themedHost(smallBox));

      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();

      final side = _visibleRing(tester)!;
      expect(side.color, isSameColorAs(fakeTheme.color.border.subtle.blue));
      expect(side.width, 3);
      expect(side.strokeInset, moreOrLessEquals(-2));
    }, variant: TargetPlatformVariant.desktop());
  });

  group('ScrollFocus focus style levels', () {
    const red = Color(0xFFFF0000);
    const green = Color(0xFF00FF00);

    testWidgets("one area's style wins field by field "
        'over the app-wide area style and the every-ring style', (
      tester,
    ) async {
      _useTraditionalHighlight();
      await tester.pumpWidget(
        _area(
          parts: const {
            StratumFocusBorder: StratumFocusBorderStyle(
              width: WidgetStatePropertyAll(4),
            ),
            ScrollFocus: ScrollFocusStyle(
              focus: StratumFocusBorderStyle(
                color: WidgetStatePropertyAll(green),
              ),
            ),
          },
          customStyle: const ScrollFocusStyle(
            focus: StratumFocusBorderStyle(color: WidgetStatePropertyAll(red)),
          ),
        ),
      );
      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();

      final ring = _visibleRing(tester)!;
      expect(ring.color, isSameColorAs(red));
      expect(ring.width, 4);
    });

    testWidgets('a second ring grows the '
        'window check by its width', (tester) async {
      _useTraditionalHighlight();
      // Gap 2 + width 3 + second ring 3 = reach 8: a box 8 px from the
      // window edge keeps the ring outside, one 7 px from it moves inside.
      for (final (margin, inside) in [(8.0, false), (7.0, true)]) {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              key: ValueKey(margin),
              width: 800 - 2 * margin,
              height: 600 - 2 * margin,
              child: ScrollFocus(
                focusable: true,
                axis: Axis.vertical,
                customStyle: const ScrollFocusStyle(
                  focus: StratumFocusBorderStyle(
                    secondRing: WidgetStatePropertyAll((
                      color: green,
                      width: null,
                    )),
                  ),
                ),
                child: Builder(
                  builder: (context) => ListView(
                    controller: ScrollFocus.controllerOf(context),
                    children: const [SizedBox(height: 2000)],
                  ),
                ),
              ),
            ),
          ),
        );
        _scrollFocusNode(tester).requestFocus();
        await tester.pumpAndSettle();

        expect(_ringInside(tester), inside, reason: 'margin $margin');
      }
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('the window check re-runs when the '
        "area's own style changes while focused", (tester) async {
      _useTraditionalHighlight();
      Widget host(double? width) => themedHost(
        SizedBox(
          width: 800 - 12,
          height: 600 - 12,
          child: ScrollFocus(
            focusable: true,
            axis: Axis.vertical,
            customStyle: width == null
                ? null
                : ScrollFocusStyle(
                    focus: StratumFocusBorderStyle(
                      width: WidgetStatePropertyAll(width),
                    ),
                  ),
            child: Builder(
              builder: (context) => ListView(
                controller: ScrollFocus.controllerOf(context),
                children: const [SizedBox(height: 2000)],
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(host(null));
      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();
      expect(_ringInside(tester), isFalse);

      await tester.pumpWidget(host(8));
      await tester.pumpAndSettle();
      expect(_ringInside(tester), isTrue);
    }, variant: TargetPlatformVariant.desktop());
  });

  group('ScrollFocus accessibility gate', () {
    testWidgets('screen reader: the area is its own focusable node with its '
        'label, focused while it is the Tab stop', (tester) async {
      _useTraditionalHighlight();
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_area());
      final node = find.bySemanticsLabel('Items');
      expect(tester.getSemantics(node), isSemantics(isFocusable: true));

      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(node),
        isSemantics(isFocusable: true, isFocused: true),
      );
      semantics.dispose();
    });

    testWidgets(
      'keyboard and focus: focus reaches the area and its focused look '
      'differs from idle',
      (tester) async {
        _useTraditionalHighlight();
        await tester.pumpWidget(_area());
        expect(_visibleRing(tester), isNull);

        _scrollFocusNode(tester).requestFocus();
        await tester.pumpAndSettle();
        expect(_visibleRing(tester), isNotNull);
      },
    );

    testWidgets(
      'pointer and drag: End scrolls the area to its end with no drag',
      (tester) async {
        _useTraditionalHighlight();
        await tester.pumpWidget(_area());
        _scrollFocusNode(tester).requestFocus();
        await tester.pumpAndSettle();

        await _key(tester, LogicalKeyboardKey.end);
        await tester.pumpAndSettle();
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position;
        expect(position.pixels, position.maxScrollExtent);
      },
    );

    testWidgets(
      'reduced motion: under disableAnimations the ring takes its look at '
      'once',
      (tester) async {
        _useTraditionalHighlight();
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: _area(),
          ),
        );
        _scrollFocusNode(tester).requestFocus();
        await tester.pump();
        expect(_visibleRing(tester)!.color.a, 1);
      },
    );

    testWidgets('contrast and labels: the app-wide area style '
        'replaces the ring token that fails 3:1', (tester) async {
      _useTraditionalHighlight();
      const strong = Color(0xFF1D4ED8);
      await tester.pumpWidget(
        _area(
          theme: defaultThemeSet.light,
          parts: const {
            ScrollFocus: ScrollFocusStyle(
              focus: StratumFocusBorderStyle(
                color: WidgetStatePropertyAll(strong),
              ),
            ),
          },
        ),
      );
      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();
      expect(_visibleRing(tester)!.color, isSameColorAs(strong));
    });

    testWidgets('color-only meaning: under high contrast the '
        'focused area shows the ring shape in the high-contrast token', (
      tester,
    ) async {
      _useTraditionalHighlight();
      await tester.pumpWidget(_area(theme: defaultThemeSet.highContrastLight));
      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();
      final ring = _visibleRing(tester)!;
      expect(ring.width, 3);
      expect(
        ring.color,
        isSameColorAs(defaultThemeSet.highContrastLight!.focus.outsideColor),
      );
    });

    testWidgets("theme look: the area's ring follows the theme's focus group", (
      tester,
    ) async {
      _useTraditionalHighlight();
      const teal = Color(0xFF0D9488);
      await tester.pumpWidget(
        _area(
          theme: fakeTheme.copyWith(
            focus: fakeTheme.focus.copyWith(outsideColor: teal),
          ),
        ),
      );
      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();
      expect(_visibleRing(tester)!.color, isSameColorAs(teal));
    });

    testWidgets("custom style: focus, the area style's one field, shows on its "
        'ring, and the ring width keeps the theme default', (tester) async {
      _useTraditionalHighlight();
      const red = Color(0xFFFF0000);
      await tester.pumpWidget(
        _area(
          customStyle: const ScrollFocusStyle(
            focus: StratumFocusBorderStyle(color: WidgetStatePropertyAll(red)),
          ),
        ),
      );
      _scrollFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();

      final ring = _visibleRing(tester)!;
      expect(ring.color, isSameColorAs(red));
      expect(ring.width, fakeTheme.focus.outsideWidth);
    });
  });

  group('scrollFocusStyle on every scroll view', () {
    const style = ScrollFocusStyle(
      focus: StratumFocusBorderStyle(width: WidgetStatePropertyAll(4)),
    );
    Widget item(BuildContext context, int index) => const SizedBox(height: 40);

    for (final (tag, view) in <(String, Widget)>[
      (
        'ListViewLayout.builder',
        ListViewLayout.builder(
          itemCount: 3,
          itemBuilder: item,
          focusable: true,
          scrollFocusStyle: style,
        ),
      ),
      (
        'GridViewLayout.builder',
        GridViewLayout.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          itemCount: 3,
          itemBuilder: item,
          focusable: true,
          scrollFocusStyle: style,
        ),
      ),
      (
        'CustomScrollViewLayout',
        const CustomScrollViewLayout(
          focusable: true,
          scrollFocusStyle: style,
          slivers: [SliverToBoxAdapter(child: SizedBox(height: 40))],
        ),
      ),
      (
        'PageViewLayout',
        const PageViewLayout(
          focusable: true,
          scrollFocusStyle: style,
          children: [SizedBox(height: 40)],
        ),
      ),
      (
        'PageViewLayout.builder',
        PageViewLayout.builder(
          itemBuilder: item,
          itemCount: 1,
          focusable: true,
          scrollFocusStyle: style,
        ),
      ),
      (
        'ReorderableListViewLayout.builder',
        ReorderableListViewLayout.builder(
          itemCount: 2,
          itemBuilder: (context, index) =>
              SizedBox(key: ValueKey(index), height: 40),
          onReorderItem: (from, to) {},
          focusable: true,
          scrollFocusStyle: style,
        ),
      ),
      (
        'ColumnLayout with scroll',
        const ColumnLayout(
          scroll: Scroll(scrollFocusStyle: style),
          children: [SizedBox(height: 2000)],
        ),
      ),
    ]) {
      testWidgets('$tag hands '
          'scrollFocusStyle to its ScrollFocus', (tester) async {
        await tester.pumpWidget(
          // MaterialApp supplies the Overlay and WidgetsLocalizations that
          // ReorderableListViewLayout needs; harmless for the other six
          // views.
          MaterialApp(
            home: Material(
              child: themedHost(SizedBox(width: 300, height: 300, child: view)),
            ),
          ),
        );

        expect(
          tester.widget<ScrollFocus>(find.byType(ScrollFocus)).customStyle,
          style,
        );
      }, variant: TargetPlatformVariant.desktop());
    }

    testWidgets("one view's scrollFocusStyle restyles its "
        'ring and no other view', (tester) async {
      _useTraditionalHighlight();
      const red = Color(0xFFFF0000);
      Widget list(Key key, ScrollFocusStyle? style) => SizedBox(
        key: key,
        width: 200,
        height: 100,
        child: ListViewLayout.builder(
          itemCount: 20,
          itemBuilder: item,
          focusable: true,
          scrollFocusStyle: style,
        ),
      );
      await tester.pumpWidget(
        themedHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              list(
                const ValueKey('mine'),
                const ScrollFocusStyle(
                  focus: StratumFocusBorderStyle(
                    color: WidgetStatePropertyAll(red),
                  ),
                ),
              ),
              list(const ValueKey('other'), null),
            ],
          ),
        ),
      );
      final areas = tester.widgetList<ScrollFocus>(find.byType(ScrollFocus));
      expect(areas.first.customStyle?.focus?.color, isNotNull);
      expect(areas.last.customStyle, isNull);
    }, variant: TargetPlatformVariant.desktop());
  });

  group('ScrollFocus Tab stop follows the scroll range', () {
    final desktop = TargetPlatformVariant.desktop();
    final macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

    for (final MapEntry(key: name, value: area) in _areas.entries) {
      testWidgets('keyboard and focus: Tab lands on a $name that overflows', (
        tester,
      ) async {
        expect(await _tabInto(tester, area(overflows: true)), 'ScrollFocus');
      }, variant: desktop);

      testWidgets('keyboard and focus: Tab skips a $name whose content fits', (
        tester,
      ) async {
        expect(await _tabInto(tester, area(overflows: false)), 'after');
      }, variant: desktop);
    }

    testWidgets('Tab lands on a list set focusable whose content fits', (
      tester,
    ) async {
      expect(await _tabInto(tester, _list(2, focusable: true)), 'ScrollFocus');
    }, variant: desktop);

    testWidgets('Tab skips a list set not focusable that overflows', (
      tester,
    ) async {
      expect(await _tabInto(tester, _list(50, focusable: false)), 'after');
    }, variant: desktop);

    testWidgets(
      'Tab passes an overflowing list on Android',
      (tester) async {
        expect(await _tabInto(tester, _list(50)), 'after');
      },
      // Mobile web counts as web.
      skip: kIsWeb,
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );

    testWidgets('lists that share a controller each follow their own range', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final before = _node();
      Widget list(int count) => Expanded(
        child: ListViewLayout.builder(
          controller: controller,
          showScrollbar: false,
          itemCount: count,
          itemBuilder: (_, _) => const SizedBox(height: 40),
        ),
      );
      await tester.pumpWidget(
        themedHost(
          _keyboardHost(Row(children: [list(2), list(50)]), before: before),
        ),
      );

      await _tabIn(tester, before);
      expect(_viewportFocused(), isTrue);
      await _key(tester, LogicalKeyboardKey.pageDown);

      final positions = [
        for (final state in tester.stateList<ScrollableState>(
          find.byType(Scrollable),
        ))
          state.position,
      ];
      expect(positions.first.pixels, 0);
      expect(positions.last.pixels, greaterThan(0));
    }, variant: desktop);

    for (final (name, first, second) in <(String, bool, bool)>[
      ('the first is removed', false, true),
      ('the second is removed', true, false),
    ]) {
      testWidgets('lists that share a controller keep working when $name', (
        tester,
      ) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        Widget list() => SizedBox(
          height: 100,
          child: ListViewLayout.builder(
            controller: controller,
            showScrollbar: false,
            itemCount: 20,
            itemBuilder: (_, _) => const SizedBox(height: 20),
          ),
        );
        Widget build(bool isFirst, bool isSecond) => themedHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isFirst) list() else const SizedBox(),
              if (isSecond) list() else const SizedBox(),
            ],
          ),
        );
        await tester.pumpWidget(build(true, true));
        await tester.pumpAndSettle();

        await tester.pumpWidget(build(first, second));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(_scrollFocusNode(tester).skipTraversal, isFalse);
      }, variant: macOS);
    }

    testWidgets('lists that share a controller keep working when one moves by '
        'a GlobalKey', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final key = GlobalKey();
      Widget list({Key? key}) => SizedBox(
        key: key,
        height: 100,
        child: ListViewLayout.builder(
          controller: controller,
          showScrollbar: false,
          itemCount: 20,
          itemBuilder: (_, _) => const SizedBox(height: 20),
        ),
      );
      Widget build({required bool isMoved}) => themedHost(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isMoved) const SizedBox() else list(key: key),
            list(),
            if (isMoved)
              Padding(
                padding: EdgeInsets.zero,
                child: list(key: key),
              ),
          ],
        ),
      );
      await tester.pumpWidget(build(isMoved: false));
      await tester.pumpAndSettle();

      await tester.pumpWidget(build(isMoved: true));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        FocusManager.instance.rootScope.traversalDescendants.where(
          (node) => node.debugLabel == 'ScrollFocus',
        ),
        hasLength(2),
      );
    }, variant: macOS);

    testWidgets('the Tab stop comes and goes with the window height and keeps '
        'the content', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 300)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        themedHost(
          ListViewLayout.builder(
            itemCount: 10,
            itemBuilder: (_, index) => _Item(key: ValueKey(index)),
          ),
        ),
      );
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(40);
      await tester.pumpAndSettle();
      final node = _scrollFocusNode(tester);
      final item = tester.state(find.byKey(const ValueKey(2)));
      expect(node.skipTraversal, isFalse);

      tester.view.physicalSize = const Size(800, 600);
      await tester.pumpAndSettle();
      expect(node.skipTraversal, isTrue);
      expect(tester.state(find.byKey(const ValueKey(2))), same(item));

      tester.view.physicalSize = const Size(800, 300);
      await tester.pumpAndSettle();
      expect(node.skipTraversal, isFalse);
      expect(tester.state(find.byKey(const ValueKey(2))), same(item));
    }, variant: macOS);

    testWidgets('a list keeps its offset when its Tab stop comes back', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      Widget build(int count, {double height = 300}) => themedHost(
        SizedBox(
          height: height,
          child: ListViewLayout.builder(
            controller: controller,
            itemCount: count,
            itemBuilder: (_, _) => const SizedBox(height: 40),
          ),
        ),
      );
      await tester.pumpWidget(build(2));
      final scrollable = tester.state(find.byType(Scrollable));
      final node = _scrollFocusNode(tester);
      expect(node.skipTraversal, isTrue);

      await tester.pumpWidget(build(50));
      await tester.pumpAndSettle();
      expect(node.skipTraversal, isFalse);
      expect(controller.offset, 0);
      expect(tester.state(find.byType(Scrollable)), same(scrollable));

      controller.jumpTo(40);
      await tester.pumpWidget(build(50, height: 290));
      await tester.pumpAndSettle();
      expect(controller.offset, 40);
    }, variant: macOS);

    testWidgets('keyboard and focus: focus stays on a list that stops '
        'overflowing until the next Tab', (tester) async {
      final before = _node();
      final after = _node();
      Widget build(int count) => themedHost(
        Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Focus(
                  focusNode: before,
                  child: const SizedBox(width: 10, height: 10),
                ),
                SizedBox(width: 200, height: 100, child: _list(count)),
                Focus(
                  focusNode: after,
                  child: const SizedBox(width: 10, height: 10),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpWidget(build(50));
      final node = _scrollFocusNode(tester)..requestFocus();
      await tester.pump();

      await tester.pumpWidget(build(2));
      await tester.pumpAndSettle();
      expect(node.hasPrimaryFocus, isTrue);

      await _key(tester, LogicalKeyboardKey.tab);
      expect(after.hasPrimaryFocus, isTrue);
      await _shiftTab(tester);
      await tester.pump();
      expect(before.hasPrimaryFocus, isTrue);
    }, variant: desktop);

    testWidgets('Tab lands on a list that fills after it was empty', (
      tester,
    ) async {
      final count = ValueNotifier(0);
      addTearDown(count.dispose);
      final area = ValueListenableBuilder(
        valueListenable: count,
        builder: (_, value, _) => _list(value),
      );
      expect(await _tabInto(tester, area), 'after');

      count.value = 50;
      await tester.pumpAndSettle();
      await _shiftTab(tester);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'ScrollFocus');
    }, variant: desktop);

    testWidgets('screen reader: a list that fits keeps its label and is '
        'focusable only while it holds focus', (tester) async {
      final semantics = tester.ensureSemantics();
      Widget build(int count) => themedHost(
        SizedBox(
          width: 200,
          height: 100,
          child: ListViewLayout.builder(
            semanticsLabel: 'Files',
            itemCount: count,
            itemBuilder: (_, _) => const SizedBox(height: 20),
          ),
        ),
      );
      await tester.pumpWidget(build(2));
      await tester.pumpAndSettle();
      final files = find.bySemanticsLabel('Files');
      final idle = isSemantics(
        label: 'Files',
        isFocusable: false,
        isFocused: false,
        hasFocusAction: false,
      );
      expect(tester.getSemantics(files), idle);

      final node = _scrollFocusNode(tester)..requestFocus();
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(files),
        isSemantics(isFocusable: true, isFocused: true),
      );

      node.unfocus();
      await tester.pumpAndSettle();
      expect(tester.getSemantics(files), idle);

      await tester.pumpWidget(build(50));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(files),
        isSemantics(isFocusable: true, isFocused: false),
      );
      semantics.dispose();
    }, variant: macOS);

    for (final (name, heights, canScroll) in [
      ('overflows in the last', [400.0, 100.0], true),
      ('fits in the last', [100.0, 400.0], false),
    ]) {
      testWidgets('screen reader: a list laid out twice in a frame, whose '
          'content $name layout, reads by that one and asks for no more '
          'frames', (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            _LaidOutAtHeights(
              heights: heights,
              child: LayoutBuilder(
                builder: (_, _) => ListViewLayout.builder(
                  semanticsLabel: 'Files',
                  itemCount: 10,
                  itemBuilder: (_, _) => const SizedBox(height: 20),
                ),
              ),
            ),
          ),
        );
        for (var second = 0; second < 5; second++) {
          await tester.pump(const Duration(seconds: 1));
        }

        expect(tester.binding.hasScheduledFrame, isFalse);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Files')),
          isSemantics(isFocusable: canScroll, hasFocusAction: canScroll),
        );
        semantics.dispose();
      }, variant: macOS);
    }

    testWidgets('screen reader: a list is focusable only while the window is '
        'too short for its content', (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view
        ..physicalSize = const Size(800, 100)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        themedHost(
          ListViewLayout.builder(
            semanticsLabel: 'Files',
            itemCount: 10,
            itemBuilder: (_, _) => const SizedBox(height: 20),
          ),
        ),
      );
      for (final (height, isFocusable) in [
        (100.0, true),
        (400.0, false),
        (100.0, true),
      ]) {
        tester.view.physicalSize = Size(800, height);
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.bySemanticsLabel('Files')),
          isSemantics(isFocusable: isFocusable, hasFocusAction: isFocusable),
        );
      }
      semantics.dispose();
    }, variant: macOS);

    testWidgets('screen reader: a list whose content came to fit while it was '
        'set to take no focus is not focusable once it may take focus again', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final controller = _controller();
      Widget build(int count, {bool? focusable}) => themedHost(
        SizedBox(
          width: 200,
          height: 100,
          child: ListViewLayout.builder(
            semanticsLabel: 'Files',
            controller: controller,
            focusable: focusable,
            itemCount: count,
            itemBuilder: (_, _) => const SizedBox(height: 20),
          ),
        ),
      );
      await tester.pumpWidget(build(50));
      final node = _scrollFocusNode(tester)..requestFocus();
      await tester.pumpAndSettle();
      // The list keeps the focus it holds here.
      await tester.pumpWidget(build(50, focusable: false));
      await tester.pumpWidget(build(2, focusable: false));
      await tester.pumpAndSettle();

      await tester.pumpWidget(build(2));
      node.unfocus();
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Files')),
        isSemantics(isFocusable: false, hasFocusAction: false),
      );
      semantics.dispose();
    }, variant: macOS);
  });

  group('keys an area cannot use', () {
    final desktop = TargetPlatformVariant.desktop();

    for (final (key, moved) in [
      (LogicalKeyboardKey.pageDown, greaterThan(100.0)),
      (LogicalKeyboardKey.end, greaterThan(100.0)),
      (LogicalKeyboardKey.home, equals(0.0)),
      (LogicalKeyboardKey.pageUp, equals(0.0)),
    ]) {
      testWidgets(
        '${key.keyLabel} from a list that fits scrolls the list around it',
        (tester) async {
          final outer = _controller();
          final inner = _controller();
          final item = _node();
          await tester.pumpWidget(
            MaterialApp(
              home: _around(
                _rows(1, controller: inner, node: item),
                outer: outer,
                at: 2,
              ),
            ),
          );
          outer.jumpTo(100);
          await tester.pumpAndSettle();
          await _focus(tester, item);

          await _key(tester, key);

          expect(outer.offset, moved);
          expect(inner.offset, 0);
        },
        variant: desktop,
      );
    }

    testWidgets('Page Down on an item in a list that fits scrolls the list '
        'around it', (tester) async {
      final outer = _controller();
      final item = _node();
      await tester.pumpWidget(
        MaterialApp(
          home: _around(_rows(1, node: item), outer: outer),
        ),
      );
      await _focus(tester, item);

      await _key(tester, LogicalKeyboardKey.pageDown);

      expect(outer.offset, greaterThan(0));
    }, variant: desktop);

    testWidgets('a list set focusable that fits leaves its keys to the list '
        'around it', (tester) async {
      final outer = _controller();
      await tester.pumpWidget(
        MaterialApp(home: _around(_probed(1, focusable: true), outer: outer)),
      );
      await _focus(tester);

      await _key(tester, LogicalKeyboardKey.pageDown);

      expect(outer.offset, greaterThan(0));
    }, variant: desktop);

    testWidgets('a list that fits with nothing around it handles no key', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(width: 200, height: 200, child: _probed(1, focusable: true)),
        ),
      );
      await _focus(tester);

      for (final key in [..._layerKeys, LogicalKeyboardKey.arrowDown]) {
        expect(await tester.sendKeyEvent(key), isFalse, reason: key.keyLabel);
      }
    }, variant: desktop);
  });

  group('arrows on a list that fits', () {
    testWidgets('Arrow Down moves focus out of it, and the list around it '
        'stays', (tester) async {
      final outer = _controller();
      await tester.pumpWidget(
        MaterialApp(home: _around(_probed(1, focusable: true), outer: outer)),
      );
      await _focus(tester);
      final inner = FocusManager.instance.primaryFocus;

      await _key(tester, LogicalKeyboardKey.arrowDown);

      expect(FocusManager.instance.primaryFocus, isNot(inner));
      expect(outer.offset, 0);
    }, variant: TargetPlatformVariant.desktop());
  });

  group('a page key at the end of an inner area', () {
    final desktop = TargetPlatformVariant.desktop();

    testWidgets('Page Down at the end of an inner list scrolls the list '
        'around it', (tester) async {
      final outer = _controller();
      final inner = _controller();
      final item = _node();
      await tester.pumpWidget(
        MaterialApp(
          home: _around(
            _rows(10, controller: inner, node: item, focusAt: 9),
            outer: outer,
          ),
        ),
      );
      inner.jumpTo(inner.position.maxScrollExtent);
      await tester.pumpAndSettle();
      await _focus(tester, item);

      await _key(tester, LogicalKeyboardKey.pageDown);

      expect(outer.offset, greaterThan(0));
      expect(inner.offset, inner.position.maxScrollExtent);
    }, variant: desktop);

    testWidgets('Page Up at the start of an inner list scrolls the list '
        'around it', (tester) async {
      final outer = _controller();
      await tester.pumpWidget(
        MaterialApp(home: _around(_probed(10), outer: outer, at: 5)),
      );
      outer.jumpTo(400);
      await tester.pumpAndSettle();
      await _focus(tester);

      await _key(tester, LogicalKeyboardKey.pageUp);

      expect(outer.offset, lessThan(400));
    }, variant: desktop);

    for (final (end, kind, horizontal) in [
      ('start', 'reversed list', false),
      ('end', 'horizontal row', true),
    ]) {
      testWidgets(
        'Page Down at the $end of a $kind inner area scrolls the list '
        'around it',
        (tester) async {
          final outer = _controller();
          final inner = _controller();
          await tester.pumpWidget(
            MaterialApp(
              home: _around(
                ListViewLayout.builder(
                  controller: inner,
                  scrollDirection: horizontal ? Axis.horizontal : Axis.vertical,
                  reverse: !horizontal,
                  itemCount: 50,
                  itemBuilder: (_, index) => SizedBox(
                    key: index == (horizontal ? 49 : 0) ? _probe : null,
                    width: 40,
                    height: 20,
                  ),
                ),
                outer: outer,
              ),
            ),
          );
          if (horizontal) inner.jumpTo(inner.position.maxScrollExtent);
          await tester.pumpAndSettle();
          await _focus(tester);
          final resting = inner.offset;

          await _key(tester, LogicalKeyboardKey.pageDown);

          expect(outer.offset, greaterThan(0));
          expect(inner.offset, resting);
        },
        variant: desktop,
      );
    }

    for (final (key, atEnd) in [
      (LogicalKeyboardKey.end, true),
      (LogicalKeyboardKey.home, false),
      (LogicalKeyboardKey.arrowDown, true),
      (LogicalKeyboardKey.arrowUp, false),
    ]) {
      testWidgets(
        '${key.keyLabel} at the end of an inner list stays inside it',
        (tester) async {
          final outer = _controller();
          final inner = _controller();
          await tester.pumpWidget(
            MaterialApp(
              home: _around(
                _probed(10, controller: inner),
                outer: outer,
                at: 2,
              ),
            ),
          );
          outer.jumpTo(100);
          await tester.pumpAndSettle();
          await _focus(tester);
          if (atEnd) inner.jumpTo(inner.position.maxScrollExtent);
          await tester.pumpAndSettle();

          await _key(tester, key);

          expect(outer.offset, 100);
        },
        variant: desktop,
      );
    }

    testWidgets('Page Down keeps to an inner list that still moves toward its '
        'end', (tester) async {
      final outer = _controller();
      final inner = _controller();
      await tester.pumpWidget(
        MaterialApp(
          home: _around(_probed(9, controller: inner), outer: outer),
        ),
      );
      await _focus(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      await _key(tester, LogicalKeyboardKey.pageDown);

      expect(outer.offset, 0);
      expect(inner.offset, inner.position.maxScrollExtent);
      await _key(tester, LogicalKeyboardKey.pageDown);
      expect(outer.offset, greaterThan(0));
    }, variant: desktop);

    testWidgets(
      'reduced motion: Page Down passed on to the list around it jumps',
      (tester) async {
        final outer = _controller();
        final inner = _controller();
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: _around(_probed(10, controller: inner), outer: outer),
          ),
        );
        await _focus(tester);
        inner.jumpTo(inner.position.maxScrollExtent);
        await tester.pumpAndSettle();

        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pump();

        expect(outer.offset, 480);
      },
      variant: desktop,
    );
  });

  group('a held page key', () {
    final desktop = TargetPlatformVariant.desktop();

    // The hold's keyboard handler lives exactly as long as the hold.
    tearDown(() => expect(debugIsPageKeyHeld, isFalse));

    testWidgets('a held Page Down stops at the end of the inner list', (
      tester,
    ) async {
      final outer = _controller();
      final inner = _controller();
      await tester.pumpWidget(
        MaterialApp(
          home: _around(_probed(30, controller: inner), outer: outer),
        ),
      );
      await _focus(tester);

      await _down(tester, LogicalKeyboardKey.pageDown);
      expect(debugIsPageKeyHeld, isTrue);
      final handled = await _repeat(tester, LogicalKeyboardKey.pageDown, 10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.pageDown);

      expect(handled, everyElement(isTrue));
      expect(inner.offset, inner.position.maxScrollExtent);
      expect(outer.offset, 0);
    }, variant: desktop);

    testWidgets('a new Page Down after a held one scrolls the list around it', (
      tester,
    ) async {
      final outer = _controller();
      await tester.pumpWidget(
        MaterialApp(home: _around(_probed(10), outer: outer)),
      );
      await _focus(tester);
      await _down(tester, LogicalKeyboardKey.pageDown);
      await _repeat(tester, LogicalKeyboardKey.pageDown, 3);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.pageDown);
      expect(outer.offset, 0);

      await _key(tester, LogicalKeyboardKey.pageDown);

      expect(outer.offset, greaterThan(0));
    }, variant: desktop);

    testWidgets('a Page Down whose release never reached the app holds back '
        'no later press', (tester) async {
      final outer = _controller();
      final inner = _controller();
      final away = _node();
      await tester.pumpWidget(
        MaterialApp(
          home: Column(
            children: [
              Expanded(
                child: _around(_probed(9, controller: inner), outer: outer),
              ),
              Focus(focusNode: away, child: const SizedBox(height: 20)),
            ],
          ),
        ),
      );
      await _focus(tester);
      final list = FocusManager.instance.primaryFocus;
      await _down(tester, LogicalKeyboardKey.pageDown);
      await _focus(tester, away);
      inner.jumpTo(inner.position.maxScrollExtent);
      await tester.pumpAndSettle();
      await _focus(tester, list);

      // Another physical key: the first one still counts as down.
      await tester.sendKeyDownEvent(
        LogicalKeyboardKey.pageDown,
        physicalKey: PhysicalKeyboardKey.numpad3,
      );
      await tester.pumpAndSettle();

      expect(outer.offset, greaterThan(0));
      await tester.sendKeyUpEvent(
        LogicalKeyboardKey.pageDown,
        physicalKey: PhysicalKeyboardKey.numpad3,
      );
      await tester.sendKeyUpEvent(LogicalKeyboardKey.pageDown);
    }, variant: desktop);

    testWidgets('holding a Page Down that reached the outer list moves only '
        'that list', (tester) async {
      final outer = _controller();
      final inner = _controller();
      await tester.pumpWidget(
        MaterialApp(
          home: _around(_probed(10, controller: inner), outer: outer, at: 5),
        ),
      );
      await _focus(tester);
      inner.jumpTo(inner.position.maxScrollExtent);
      await tester.pumpAndSettle();
      await _down(tester, LogicalKeyboardKey.pageDown);
      inner.jumpTo(0);
      await tester.pumpAndSettle();

      var last = outer.offset;
      expect(last, greaterThan(0));
      for (var i = 0; i < 3; i++) {
        await _repeat(tester, LogicalKeyboardKey.pageDown);
        expect(outer.offset, greaterThan(last));
        expect(inner.offset, 0);
        last = outer.offset;
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.pageDown);
    }, variant: desktop);

    testWidgets('a held Page Down stays with a list that stops overflowing', (
      tester,
    ) async {
      final outer = _controller();
      final count = ValueNotifier(50);
      addTearDown(count.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: _around(
            ValueListenableBuilder(
              valueListenable: count,
              builder: (_, value, _) => _probed(value),
            ),
            outer: outer,
          ),
        ),
      );
      await _focus(tester);
      await _down(tester, LogicalKeyboardKey.pageDown);

      count.value = 2;
      await tester.pumpAndSettle();
      final handled = await _repeat(tester, LogicalKeyboardKey.pageDown, 3);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.pageDown);

      expect(handled, everyElement(isTrue));
      expect(outer.offset, 0);
    }, variant: desktop);

    for (final (removed, suffix) in [
      (false, ''),
      (true, ', also once the list that took it is removed'),
    ]) {
      testWidgets(
        'a held Page Down never starts on the list focus moved to$suffix',
        (tester) async {
          final outer = _controller();
          final item = _node();
          final shows = ValueNotifier(true);
          addTearDown(shows.dispose);
          await tester.pumpWidget(
            MaterialApp(
              home: listOf(
                controller: outer,
                children: [
                  _Alive(
                    child: ValueListenableBuilder(
                      valueListenable: shows,
                      builder: (_, value, _) => SizedBox(
                        height: 100,
                        child: value ? _probed(30) : null,
                      ),
                    ),
                  ),
                  _Alive(
                    child: Focus(
                      focusNode: item,
                      child: const SizedBox(height: 100),
                    ),
                  ),
                  const SizedBox(height: 3000),
                ],
              ),
            ),
          );
          await _focus(tester, item);
          await _key(tester, LogicalKeyboardKey.pageDown);
          expect(outer.offset, greaterThan(0));
          outer.jumpTo(0);
          await tester.pumpAndSettle();
          await _focus(tester);
          await _down(tester, LogicalKeyboardKey.pageDown);

          await _focus(tester, item);
          if (removed) {
            shows.value = false;
            await tester.pumpAndSettle();
          }
          await _repeat(tester, LogicalKeyboardKey.pageDown, 3);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.pageDown);

          expect(outer.offset, 0);
          await _key(tester, LogicalKeyboardKey.pageDown);
          expect(outer.offset, greaterThan(0));
        },
        variant: desktop,
      );
    }

    testWidgets('a held Page Down that no list took goes on with the platform '
        'default', (tester) async {
      final plain = _controller();
      await tester.pumpWidget(
        MaterialApp(
          home: ListView(
            controller: plain,
            children: [
              _Alive(child: SizedBox(height: 100, child: _probed(1))),
              const SizedBox(height: 5000),
            ],
          ),
        ),
      );
      scrollFocusNodeOf(tester.element(find.byKey(_probe)))!.requestFocus();
      await tester.pump();

      await _down(tester, LogicalKeyboardKey.pageDown);
      var last = plain.offset;
      expect(last, greaterThan(0));
      for (var i = 0; i < 3; i++) {
        await _repeat(tester, LogicalKeyboardKey.pageDown);
        expect(plain.offset, greaterThan(last));
        last = plain.offset;
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.pageDown);
    }, variant: desktop);
  });

  group('scroll keys in an open layer', () {
    final macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

    tearDown(() => expect(debugIsPageKeyHeld, isFalse));

    for (final key in _layerKeys) {
      final backward =
          key == LogicalKeyboardKey.pageUp || key == LogicalKeyboardKey.home;
      for (final (content, rows, ownNode) in [
        ('a list at its end and an item focused', 30, false),
        ('a list at its end and its own node focused', 30, true),
        ('a list that fits and an item focused', 1, false),
        ('a list that fits and its own node focused', 1, true),
        ('no list', 0, false),
      ]) {
        testWidgets(
          '${key.keyLabel} in an open layer with $content leaves the page '
          'still',
          (tester) async {
            final page = _controller();
            final inner = _controller();
            final item = _node();
            final focusAt = backward || rows < 2 ? 0 : rows - 1;
            await tester.pumpWidget(
              _underPage(
                page: page,
                rows == 0
                    ? Focus(focusNode: item, child: const SizedBox(height: 20))
                    : ListViewLayout.builder(
                        controller: inner,
                        focusable: true,
                        itemCount: rows,
                        itemBuilder: (_, index) => index != focusAt
                            ? const SizedBox(height: 20)
                            : Focus(
                                focusNode: item,
                                child: const SizedBox(key: _probe, height: 20),
                              ),
                      ),
              ),
            );
            await _scrollPage(tester, page);
            if (rows > 1 && !backward) {
              inner.jumpTo(inner.position.maxScrollExtent);
              await tester.pumpAndSettle();
            }
            await _focus(tester, ownNode ? null : item);

            await _key(tester, key);

            expect(page.offset, 400);
          },
          variant: macOS,
        );
      }
    }

    testWidgets(
      'Page Down in an open layer never scrolls a plain Flutter list '
      'behind it',
      (tester) async {
        final page = _controller();
        final item = _node();
        final layer = ScrollKeyLayer(
          child: Focus(focusNode: item, child: const SizedBox(height: 20)),
        );
        await tester.pumpWidget(
          MaterialApp(
            home: ListView(
              controller: page,
              children: [
                const SizedBox(height: 400),
                layer,
                const SizedBox(height: 3000),
              ],
            ),
          ),
        );
        await _scrollPage(tester, page);
        await _focus(tester, item);
        for (final key in _layerKeys) {
          await _key(tester, key);
          expect(page.offset, 400, reason: key.keyLabel);
        }

        await tester.pumpWidget(
          MaterialApp(
            home: PrimaryScrollController(
              controller: page,
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      primary: true,
                      children: const [SizedBox(height: 3000)],
                    ),
                  ),
                  layer,
                ],
              ),
            ),
          ),
        );
        await _scrollPage(tester, page);
        await _focus(tester, item);
        for (final key in _layerKeys) {
          await _key(tester, key);
          expect(page.offset, 400, reason: key.keyLabel);
        }
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.android,
      }),
    );

    testWidgets("Page Down in an open layer scrolls the layer's own list", (
      tester,
    ) async {
      final page = _controller();
      final inner = _controller();
      await tester.pumpWidget(
        _underPage(page: page, _probed(30, controller: inner)),
      );
      await _scrollPage(tester, page);
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.pageDown);
      expect(inner.offset, greaterThan(0));
      expect(page.offset, 400);

      final plain = _controller();
      final item = _node();
      await tester.pumpWidget(
        _underPage(
          page: page,
          ListView(
            controller: plain,
            children: [
              Focus(focusNode: item, child: const SizedBox(height: 20)),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );
      await _focus(tester, item);
      await _key(tester, LogicalKeyboardKey.pageDown);
      expect(plain.offset, greaterThan(0));
      expect(page.offset, 400);
    }, variant: macOS);

    testWidgets('Page Down in a layer opened from another layer scrolls its '
        'own list', (tester) async {
      final page = _controller();
      final plain = _controller();
      final item = _node();
      await tester.pumpWidget(
        _underPage(
          page: page,
          ScrollKeyLayer(
            child: ListView(
              controller: plain,
              children: [
                Focus(focusNode: item, child: const SizedBox(height: 20)),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      );
      await _scrollPage(tester, page);
      await _focus(tester, item);

      await _key(tester, LogicalKeyboardKey.pageDown);

      expect(plain.offset, greaterThan(0));
      expect(page.offset, 400);
    }, variant: macOS);

    // The layer's own list needs a primary controller in reach that holds it
    // and no other list of the layer.
    for (final (name, isInLayer, lists) in [
      ('one list outside the layer', false, 1),
      ('two lists of the layer', true, 2),
    ]) {
      testWidgets(
        'a scroll key in an open layer inside the page list moves nothing when '
        'the primary controller holds $name',
        (tester) async {
          final page = _controller();
          final primary = _controller();
          final item = _node();
          final held = [
            for (var i = 0; i < lists; i++)
              Expanded(
                child: ListView(
                  primary: true,
                  children: const [SizedBox(height: 3000)],
                ),
              ),
          ];
          await tester.pumpWidget(
            MaterialApp(
              // A scrollbar takes no controller that two lists share.
              scrollBehavior: const MaterialScrollBehavior().copyWith(
                scrollbars: false,
              ),
              home: PrimaryScrollController(
                controller: primary,
                child: Column(
                  children: [
                    if (!isInLayer) ...held,
                    Expanded(
                      flex: 2,
                      child: ListView(
                        controller: page,
                        primary: false,
                        children: [
                          SizedBox(
                            height: 200,
                            child: ScrollKeyLayer(
                              child: Column(
                                children: [
                                  Focus(
                                    focusNode: item,
                                    child: const SizedBox(height: 20),
                                  ),
                                  if (isInLayer) ...held,
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 3000),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
          final positions = [page.position, ...primary.positions];
          expect(positions, hasLength(lists + 1));
          for (final position in positions) {
            position.jumpTo(10);
          }
          await tester.pumpAndSettle();
          await _focus(tester, item);

          for (final (key, press) in [
            for (final key in _layerKeys) (key, _key),
            (LogicalKeyboardKey.arrowDown, _scrollArrow),
            (LogicalKeyboardKey.arrowUp, _scrollArrow),
          ]) {
            await press(tester, key);
            expect(
              [for (final position in positions) position.pixels],
              everyElement(10),
              reason: key.keyLabel,
            );
          }
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.macOS,
          TargetPlatform.android,
        }),
      );
    }

    for (final (name, open) in <(String, Future<void> Function(WidgetTester))>[
      ('a menu', (tester) => tester.tap(find.text('Menu'))),
      ('a modal', (tester) => tester.tap(find.text('Modal'))),
    ]) {
      testWidgets(
        'Page Down in $name opened from inside the page list scrolls its own '
        'content alone',
        (tester) async {
          final page = _controller();
          final top = _node();
          await tester.pumpWidget(
            MaterialApp(
              builder: (_, child) => StratumThemeApplication(
                themes: defaultThemeSet,
                themeMode: ThemeMode.light,
                child: child!,
              ),
              home: listOf(
                controller: page,
                children: [
                  const SizedBox(height: 100),
                  Align(
                    alignment: Alignment.topLeft,
                    child: StratumPopupMenu(
                      triggerLabel: 'Menu',
                      items: [
                        for (var i = 0; i < 40; i++)
                          StratumMenuItem.action(
                            label: 'Row $i',
                            onPressed: () {},
                          ),
                      ],
                      child: const Focus(child: Text('Menu')),
                    ),
                  ),
                  Builder(
                    builder: (context) => GestureDetector(
                      onTap: () => unawaited(
                        showAutoModal<void>(
                          context,
                          builder: (_) => ModalLayout(
                            top: Focus(
                              focusNode: top,
                              child: const SizedBox.square(dimension: 20),
                            ),
                            body: const Column(
                              children: [Text('Row 0'), SizedBox(height: 3000)],
                            ),
                          ),
                        ),
                      ),
                      child: const Text('Modal'),
                    ),
                  ),
                  const SizedBox(height: 3000),
                ],
              ),
            ),
          );
          page.jumpTo(10);
          await tester.pumpAndSettle();
          await open(tester);
          await tester.pumpAndSettle();
          // The menu opens with focus on a row; the modal gets it above its
          // scroll.
          if (name == 'a modal') await _focus(tester, top);
          final content = Scrollable.of(tester.element(find.text('Row 0')))
              .position;
          expect(content.pixels, 0);

          await _key(tester, LogicalKeyboardKey.pageDown);

          expect(content.pixels, greaterThan(0));
          expect(page.offset, 10);
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.macOS,
          TargetPlatform.android,
        }),
      );
    }

    for (final (key, press) in [
      (LogicalKeyboardKey.pageDown, _key),
      (LogicalKeyboardKey.arrowDown, _scrollArrow),
    ]) {
      testWidgets(
        '${key.keyLabel} in a modal opened in a navigator inside the page list '
        'scrolls the body of the modal alone',
        (tester) async {
          final page = _controller();
          final top = _node();
          final navigator = GlobalKey<NavigatorState>();
          await tester.pumpWidget(
            MaterialApp(
              builder: (_, child) => StratumThemeApplication(
                themes: defaultThemeSet,
                themeMode: ThemeMode.light,
                child: child!,
              ),
              home: scrollingPage(
                page,
                Navigator(
                  key: navigator,
                  onGenerateRoute: (_) => PageRouteBuilder<void>(
                    pageBuilder: (_, _, _) => const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          );
          unawaited(
            showAutoModal<void>(
              navigator.currentContext!,
              useRootNavigator: false,
              builder: (_) => ModalLayout(
                top: Focus(
                  focusNode: top,
                  child: const SizedBox.square(dimension: 20),
                ),
                body: const Column(
                  children: [Text('Body'), SizedBox(height: 3000)],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          page.jumpTo(10);
          await _focus(tester, top);
          final body = Scrollable.of(tester.element(find.text('Body')))
              .position;
          expect(body.pixels, 0);

          await press(tester, key);

          expect(body.pixels, greaterThan(0));
          expect(page.offset, 10);
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.macOS,
          TargetPlatform.android,
        }),
      );
    }

    testWidgets(
      "reduced motion: Page Down above a modal's scroll jumps it",
      (tester) async {
        final top = _node();
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: StratumThemeApplication(
                themes: defaultThemeSet,
                themeMode: ThemeMode.light,
                child: child!,
              ),
            ),
            home: const SizedBox.expand(),
          ),
        );
        unawaited(
          showAutoModal<void>(
            tester.element(find.byType(SizedBox)),
            builder: (_) => ModalLayout(
              top: Focus(
                focusNode: top,
                child: const SizedBox.square(dimension: 20),
              ),
              body: const Column(
                children: [Text('Body'), SizedBox(height: 3000)],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _focus(tester, top);
        final body = Scrollable.of(tester.element(find.text('Body'))).position;

        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pump();

        final jumped = body.pixels;
        expect(jumped, greaterThan(0));
        await tester.pumpAndSettle();
        expect(body.pixels, jumped);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.android,
      }),
    );

    for (final isOverridable in [false, true]) {
      for (final place in _ActionPlace.values) {
        final kind = isOverridable ? 'own overridable' : 'own';
        // Flutter's action above overrides it, with no layer too.
        final yields = isOverridable && place == _ActionPlace.aroundThePage;
        testWidgets("an app's $kind scroll action, ${place.words}, "
            "${yields ? "yields to Flutter's" : 'runs'} for a layer's own "
            'list', (tester) async {
          final list = _controller();
          final item = _node();
          final own = _AskedScroll();
          Map<Type, Action<Intent>> actions(BuildContext context) => {
            ScrollIntent: isOverridable
                ? Action<ScrollIntent>.overridable(
                    defaultAction: own,
                    context: context,
                  )
                : own,
          };
          Widget bound(Widget child) => Builder(
            builder: (context) =>
                Actions(actions: actions(context), child: child),
          );
          final layer = ScrollKeyLayer(
            child: ListView(
              controller: list,
              children: [
                Focus(focusNode: item, child: const SizedBox(height: 20)),
                const SizedBox(height: 3000),
              ],
            ),
          );
          await tester.pumpWidget(switch (place) {
            _ActionPlace.aboveTheApp => bound(MaterialApp(home: layer)),
            _ActionPlace.givenToTheApp => Builder(
              builder: (context) => MaterialApp(
                actions: {...WidgetsApp.defaultActions, ...actions(context)},
                home: layer,
              ),
            ),
            _ActionPlace.aroundThePage => MaterialApp(home: bound(layer)),
          });
          await _focus(tester, item);

          await _key(tester, LogicalKeyboardKey.pageDown);

          expect(own.asked, yields ? 0 : 1);
          expect(list.offset, yields ? greaterThan(0) : 0);
        }, variant: macOS);
      }
    }

    testWidgets('Page Down held while focus moves into a layer leaves the page '
        'still', (tester) async {
      final page = _controller();
      final outside = _node();
      final inside = _node();
      await tester.pumpWidget(
        MaterialApp(
          home: listOf(
            controller: page,
            children: [
              _Alive(
                child: Focus(
                  focusNode: outside,
                  child: const SizedBox(height: 100),
                ),
              ),
              _Alive(
                child: ScrollKeyLayer(
                  child: Focus(
                    focusNode: inside,
                    child: const SizedBox(height: 20),
                  ),
                ),
              ),
              const SizedBox(height: 3000),
            ],
          ),
        ),
      );
      await _focus(tester, outside);
      await _down(tester, LogicalKeyboardKey.pageDown);
      final pressed = page.offset;
      expect(pressed, greaterThan(0));

      await _focus(tester, inside);
      await _repeat(tester, LogicalKeyboardKey.pageDown, 3);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.pageDown);

      expect(page.offset, pressed);
    }, variant: macOS);

    testWidgets('Page Down from a plain focus scope in the page scrolls the '
        'page', (tester) async {
      final page = _controller();
      final item = _node();
      await tester.pumpWidget(
        MaterialApp(
          home: listOf(
            controller: page,
            children: [
              FocusScope(
                child: Focus(
                  focusNode: item,
                  child: const SizedBox(height: 20),
                ),
              ),
              const SizedBox(height: 3000),
            ],
          ),
        ),
      );
      await _focus(tester, item);

      await _key(tester, LogicalKeyboardKey.pageDown);

      expect(page.offset, greaterThan(0));
    }, variant: macOS);
  });
}

/// Where an app binds an action.
enum _ActionPlace {
  aboveTheApp('bound above the app'),
  givenToTheApp('given to the app'),
  aroundThePage('bound around the page');

  new(this.words);

  final String words;
}

/// An app's own scroll action, which counts its runs and moves nothing.
class _AskedScroll extends ContextAction<ScrollIntent> {
  int asked = 0;

  @override
  void invoke(ScrollIntent intent, [BuildContext? context]) => asked++;
}

/// Tabs once from a node before [area], 200 by 100, and returns the label
/// of the node that holds focus then.
Future<String?> _tabInto(WidgetTester tester, Widget area) async {
  final before = _node();
  final after = FocusNode(debugLabel: 'after');
  addTearDown(after.dispose);
  // A reorderable list reads the widgets localizations.
  await tester.pumpWidget(
    Localizations(
      locale: const Locale('en'),
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: themedHost(
        Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Focus(
                  focusNode: before,
                  child: const SizedBox(width: 10, height: 10),
                ),
                SizedBox(width: 200, height: 100, child: area),
                Focus(
                  focusNode: after,
                  child: const SizedBox(width: 10, height: 10),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _tabIn(tester, before);
  return FocusManager.instance.primaryFocus?.debugLabel;
}

Widget _list(int count, {bool? focusable}) => ListViewLayout.builder(
  focusable: focusable,
  itemCount: count,
  itemBuilder: (_, _) => const SizedBox(height: 20),
);

/// Each scrolling area, with content that fits its 200 by 100 box, or
/// that overflows it.
final _areas = <String, Widget Function({required bool overflows})>{
  'row': ({required overflows}) => RowLayout(
    scroll: const Scroll(),
    children: [SizedBox(width: overflows ? 500 : 50, height: 20)],
  ),
  'column': ({required overflows}) => ColumnLayout(
    scroll: const Scroll(),
    children: [SizedBox(width: 20, height: overflows ? 500 : 50)],
  ),
  'list': ({required overflows}) => _list(overflows ? 50 : 2),
  'grid': ({required overflows}) => GridViewLayout.builder(
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisExtent: 20,
    ),
    itemCount: overflows ? 50 : 2,
    itemBuilder: (_, _) => const SizedBox(),
  ),
  'custom scroll view': ({required overflows}) => CustomScrollViewLayout(
    slivers: [
      SliverToBoxAdapter(child: SizedBox(height: overflows ? 500 : 50)),
    ],
  ),
  'page view': ({required overflows}) => PageViewLayout(
    children: [const SizedBox(), if (overflows) const SizedBox()],
  ),
  'reorderable list': ({required overflows}) =>
      ReorderableListViewLayout.builder(
        itemCount: overflows ? 50 : 2,
        onReorderItem: (_, _) {},
        itemBuilder: (_, index) => SizedBox(key: ValueKey(index), height: 20),
      ),
};

/// A 40 px stateful item.
class _Item extends StatefulWidget {
  const new({super.key});

  @override
  State<_Item> createState() => _ItemState();
}

class _ItemState extends State<_Item> {
  @override
  Widget build(BuildContext context) => const SizedBox(height: 40);
}

/// A stateful leaf, so a test can tell a kept State from a new one.
class _Probe extends StatefulWidget {
  const new();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  Widget build(BuildContext context) => const SizedBox(height: 2000);
}

/// The size of each cell of a [_Grid].
const _gridCell = Size(100, 50);

/// Cells of a [_Grid], two to a row, each a Tab stop on one of [cells],
/// or the widget [replaced] holds for its index; disposed after the test.
TwoDimensionalChildBuilderDelegate _cellsOf(
  List<FocusNode> cells, {
  Map<int, Widget> replaced = const {},
}) {
  final delegate = TwoDimensionalChildBuilderDelegate(
    maxXIndex: 1,
    maxYIndex: cells.length ~/ 2 - 1,
    builder: (context, vicinity) {
      final index = vicinity.yIndex * 2 + vicinity.xIndex;
      return replaced[index] ??
          Focus(
            focusNode: cells[index],
            child: SizedBox.fromSize(size: _gridCell),
          );
    },
  );
  addTearDown(delegate.dispose);
  return delegate;
}

/// The least [TwoDimensionalScrollView] a reveal needs: a grid of
/// [_gridCell] cells that lays out every cell of its delegate.
class _Grid extends TwoDimensionalScrollView {
  const new({required super.delegate, super.verticalDetails});

  @override
  Widget buildViewport(
    BuildContext context,
    ViewportOffset verticalOffset,
    ViewportOffset horizontalOffset,
  ) {
    return _GridViewport(
      verticalOffset: verticalOffset,
      verticalAxisDirection: verticalDetails.direction,
      horizontalOffset: horizontalOffset,
      horizontalAxisDirection: horizontalDetails.direction,
      delegate: delegate,
      mainAxis: mainAxis,
    );
  }
}

class _GridViewport extends TwoDimensionalViewport {
  const new({
    required super.verticalOffset,
    required super.verticalAxisDirection,
    required super.horizontalOffset,
    required super.horizontalAxisDirection,
    required super.delegate,
    required super.mainAxis,
  });

  @override
  RenderTwoDimensionalViewport createRenderObject(BuildContext context) {
    return _RenderGrid(
      horizontalOffset: horizontalOffset,
      horizontalAxisDirection: horizontalAxisDirection,
      verticalOffset: verticalOffset,
      verticalAxisDirection: verticalAxisDirection,
      delegate: delegate,
      mainAxis: mainAxis,
      childManager: context as TwoDimensionalChildManager,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTwoDimensionalViewport renderObject,
  ) {
    renderObject
      ..horizontalOffset = horizontalOffset
      ..horizontalAxisDirection = horizontalAxisDirection
      ..verticalOffset = verticalOffset
      ..verticalAxisDirection = verticalAxisDirection
      ..delegate = delegate
      ..mainAxis = mainAxis;
  }
}

class _RenderGrid extends RenderTwoDimensionalViewport {
  new({
    required super.horizontalOffset,
    required super.horizontalAxisDirection,
    required super.verticalOffset,
    required super.verticalAxisDirection,
    required super.delegate,
    required super.mainAxis,
    required super.childManager,
  });

  @override
  void layoutChildSequence() {
    final cells = delegate as TwoDimensionalChildBuilderDelegate;
    final columns = cells.maxXIndex! + 1;
    final rows = cells.maxYIndex! + 1;
    for (var x = 0; x < columns; x++) {
      for (var y = 0; y < rows; y++) {
        final vicinity = ChildVicinity(xIndex: x, yIndex: y);
        final child = buildOrObtainChildFor(vicinity)!
          ..layout(BoxConstraints.tight(_gridCell));
        parentDataOf(child).layoutOffset = Offset(
          x * _gridCell.width - horizontalOffset.pixels,
          y * _gridCell.height - verticalOffset.pixels,
        );
      }
    }
    double overflow(double content, double viewport) =>
        content > viewport ? content - viewport : 0;
    verticalOffset.applyContentDimensions(
      0,
      overflow(rows * _gridCell.height, viewportDimension.height),
    );
    horizontalOffset.applyContentDimensions(
      0,
      overflow(columns * _gridCell.width, viewportDimension.width),
    );
  }
}
