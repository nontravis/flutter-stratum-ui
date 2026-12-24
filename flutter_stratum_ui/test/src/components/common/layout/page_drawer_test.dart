import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_drawer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scrim.dart'
    show Scrim;
import 'package:flutter_stratum_ui/src/components/common/layout/side_divider.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/split_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/split_step_buttons.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/responsive/responsive.dart';
import 'package:flutter_stratum_ui/src/components/common/model/side_divider/stratum_side_divider_handle.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_divider_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_pane.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_stratum_theme.dart';
import '../fakes/scroll_keys.dart';

// Target size: the drawer's own target is its scrim, which covers the whole
// page; the right overlay drawer adds a close button, and each inline pane
// a divider hit area (both tested in the side pane gate group below).

const _phone = Size(360, 780);
const _tablet = Size(1000, 800);
const _desktop = Size(1300, 900);
const _bigDesktop = Size(1700, 900);

/// The iPhone Duo width, whose 84 px inset leaves a 382 px box.
const _duo = Size(466, 1000);

/// What sits behind the PageLayout, in the strip beside its box.
const _behind = Color(0xFF00FF00);

final GlobalKey _shot = GlobalKey();

/// A test view [size] logical pixels large, reset after the test.
void _view(WidgetTester tester, [Size size = _phone]) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// [page] under [theme], else [fakeTheme], in [direction], with the app's
/// default Tab and activation keys in a focused scope, and the view's media
/// data edited by [media] below the theme: a sized view and an edit of the
/// context's own media data, never an outer `MediaQuery` the host shadows.
Widget _host(
  Widget page, {
  TextDirection direction = TextDirection.ltr,
  StratumThemeData? theme,
  MediaQueryData Function(MediaQueryData data)? media,
  bool highContrast = false,
}) => StratumThemeApplication(
  themes: highContrast
      ? defaultThemeSet
      : StratumThemeSet(light: theme ?? fakeTheme),
  themeMode: ThemeMode.light,
  highContrast: highContrast
      ? StratumHighContrastMode.on
      : StratumHighContrastMode.system,
  child: Directionality(
    textDirection: direction,
    child: Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: FocusScope(
          autofocus: true,
          child: media == null
              ? page
              : Builder(
                  builder: (context) => MediaQuery(
                    data: media(MediaQuery.of(context)),
                    child: page,
                  ),
                ),
        ),
      ),
    ),
  ),
);

/// [home] in a `MaterialApp` under [fakeTheme], so pages push and pop.
Widget _app(Widget home) => MaterialApp(
  builder: (context, child) => StratumThemeApplication(
    themes: StratumThemeSet(light: fakeTheme),
    themeMode: ThemeMode.light,
    child: child ?? const SizedBox.shrink(),
  ),
  home: home,
);

/// A drawer item that counts its taps in its own state.
class _Counter extends StatefulWidget {
  const new();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => setState(() => _count++),
    child: Text('count $_count'),
  );
}

/// A body button `Menu` that opens the start drawer, as an app's menu
/// button does.
class _Menu extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => PageLayout.of(context).openLeft(),
    child: const Text('Menu'),
  );
}

/// A phone page with a start drawer that shows `drawer item` and a body
/// [_Menu] button.
Widget _page({
  Key? key,
  ValueChanged<PageDrawerSide?>? changed,
  bool edgeSwipe = true,
  PageSide leftSide = const PageSide(),
  PageSide rightSide = const PageSide(),
  Widget left = const Text('drawer item'),
  Widget? right,
  PageLayoutController? controller,
  PageLayoutStyle? style,
  bool loading = false,
  Widget body = const _Menu(),
}) => PageLayout(
  key: key,
  loading: loading,
  controller: controller,
  onDrawerChanged: changed,
  edgeSwipe: edgeSwipe,
  leftSide: leftSide,
  rightSide: rightSide,
  customStyle: style,
  left: left,
  right: right,
  body: body,
);

/// Pumps [page] in a [size] view under [_host].
Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  Size size = _phone,
  TextDirection direction = TextDirection.ltr,
  StratumThemeData? theme,
  MediaQueryData Function(MediaQueryData data)? media,
  bool highContrast = false,
}) async {
  _view(tester, size);
  await tester.pumpWidget(
    _host(
      page,
      direction: direction,
      theme: theme,
      media: media,
      highContrast: highContrast,
    ),
  );
}

/// Taps `Menu` and lets the drawer settle open.
Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.text('Menu'));
  await tester.pumpAndSettle();
}

/// Pumps [page] in a [_duo] view whose OS reports [inset], under a host
/// SafeArea over a [_behind] fill, inside the boundary [_pixels] reads.
Future<void> _pumpInBox(
  WidgetTester tester,
  Widget page, {
  required EdgeInsets inset,
  TextDirection direction = TextDirection.ltr,
}) async {
  _view(tester, _duo);
  tester.view.padding = FakeViewPadding(left: inset.left, right: inset.right);
  await tester.pumpWidget(
    _host(
      RepaintBoundary(
        key: _shot,
        child: ColoredBox(
          color: _behind,
          child: SafeArea(child: page),
        ),
      ),
      direction: direction,
    ),
  );
}

/// The colors of [_shot]'s rendered pixels at each logical [points], at a
/// device pixel ratio of 1.
Future<List<Color>> _pixels(WidgetTester tester, List<Offset> points) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  final colors = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final width = image.width;
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    if (bytes == null) return null;
    Color colorAt(Offset point) {
      final index = (point.dy.toInt() * width + point.dx.toInt()) * 4;
      return Color.fromARGB(
        255,
        bytes.getUint8(index),
        bytes.getUint8(index + 1),
        bytes.getUint8(index + 2),
      );
    }

    return [for (final point in points) colorAt(point)];
  });
  return colors ?? fail('the boundary rendered no pixels');
}

/// The clip of the first `ClipRect` in the stage, which bounds the drawers.
Clip _stageClip(WidgetTester tester) => tester
    .widget<ClipRect>(
      find
          .descendant(
            of: find.byType(PageDrawerStage),
            matching: find.byType(ClipRect),
          )
          .first,
    )
    .clipBehavior;

/// A drawer text only as large as its glyphs: a full-panel text node's
/// rect, grown by the guideline's 4 px margin, would sample the scrim beside
/// the panel and hide the panel's own contrast.
const _glyphs = Align(
  alignment: Alignment.topCenter,
  child: Text('drawer item'),
);

Finder get _drawer => find.bySemanticsLabel('Navigation menu');

/// The drawer panel: the nearest `ContainerLayout` above `drawer item`.
Finder get _panel => find
    .ancestor(
      of: find.text('drawer item'),
      matching: find.byType(ContainerLayout),
    )
    .first;

WidgetStyle _panelStyle(WidgetTester tester) =>
    tester.widget<ContainerLayout>(_panel).style!;

/// The body slot's box, which holds `Menu`.
Finder get _body => find
    .ancestor(of: find.text('Menu'), matching: find.byType(ContainerLayout))
    .first;

/// The scrim's fill box.
Finder get _scrim => find.descendant(
  of: find.byType(Scrim),
  matching: find.byType(ContainerLayout),
);

/// The opacity the panel's fade reaches this frame.
double _panelOpacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find
          .ancestor(
            of: find.text('drawer item'),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

/// The opacity the scrim's fade reaches this frame.
double _scrimOpacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.byType(Scrim),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

/// Moves focus to `Menu` by Tab and presses Enter on it, as a keyboard
/// user opens the drawer, and returns `Menu`'s focus node.
Future<FocusNode> _openByKeyboard(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
  final menu = Focus.of(tester.element(find.text('Menu')));
  expect(FocusManager.instance.primaryFocus, menu);
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
  return menu;
}

/// A body button `Open right` that opens the end side, as an app's button
/// does.
class _OpenRight extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => PageLayout.of(context).openRight(),
    child: const Text('Open right'),
  );
}

/// A page with a start side `left pane` kept within 200 and 400 px and an
/// end side `right pane`, each left out when [left] or [right] is false,
/// an optional [mainTop] and [top], and [body], else an [_OpenRight] button.
Widget _sides({
  Responsive<bool> inlinePanes = const Responsive(false, tablet: true),
  bool overlay = false,
  bool left = true,
  bool right = true,
  Widget? mainTop,
  Widget? top,
  Widget? rightPane,
  Widget body = const _OpenRight(),
  PageLayoutController? controller,
  ValueChanged<PageDrawerSide?>? changed,
  SplitDividerBuilder? leftDivider,
  SplitDividerBuilder? rightDivider,
  PageLayoutStyle? style,
  PageSide leftSide = const PageSide(minWidth: 200, maxWidth: 400),
  PageSide rightSide = const PageSide(),
}) => PageLayout(
  inlinePanes: inlinePanes,
  rightAsOverlay: overlay,
  controller: controller,
  onDrawerChanged: changed,
  leftDividerBuilder: leftDivider,
  rightDividerBuilder: rightDivider,
  customStyle: style,
  leftSide: leftSide,
  rightSide: rightSide,
  left: left ? const Text('left pane') : null,
  mainTop: mainTop,
  top: top,
  right: right ? rightPane ?? const Text('right pane') : null,
  body: body,
);

/// The slot box that shows [text]: its nearest `ContainerLayout`.
Finder _box(String text) => find
    .ancestor(of: find.text(text), matching: find.byType(ContainerLayout))
    .first;

/// Every inline pane's divider: its slider node.
Finder get _dividers => find.bySemanticsLabel('Resize panes');

/// A controller holding [left] and [right] as the chosen pane widths that
/// counts its notifications in [notes], disposed after the test.
PageLayoutController _widths({double? left, double? right, List<int>? notes}) {
  final controller = PageLayoutController(leftWidth: left, rightWidth: right);
  if (notes != null) controller.addListener(() => notes[0]++);
  addTearDown(controller.dispose);
  return controller;
}

/// Kept widths that are no finite number of at least 0, as storage can hand
/// back: NaN, both infinities, a negative, and a JSON number past the
/// double range.
final _unusable = <double>[
  double.nan,
  double.infinity,
  double.negativeInfinity,
  -50,
  (jsonDecode('1e309') as num).toDouble(),
];

/// A controller whose getters hand the page [raw] unchecked, as a subclass
/// may, so a test reaches the page's own read of the widths.
class _Unchecked extends PageLayoutController {
  new(this.raw);

  final double raw;

  @override
  double? get leftWidth => raw;

  @override
  double? get rightWidth => raw;
}

/// Taps `Open right` and lets the end side's drawer settle open.
Future<void> _openRight(WidgetTester tester) async {
  await tester.tap(find.text('Open right'));
  await tester.pumpAndSettle();
}

/// The side divider of the start side (`start`) or the end side, when both
/// sit inline: the end split wraps the start split, so the tree lists the end
/// side's divider first.
Finder _sideDivider({required bool start}) =>
    find.byType(StratumSideDivider).at(start ? 1 : 0);

/// The opacity the pill of [divider] paints at; 1 when it builds no
/// `Opacity`.
double _pillOpacity(WidgetTester tester, Finder divider) {
  final opacity = find.descendant(of: divider, matching: find.byType(Opacity));
  return opacity.evaluate().isEmpty
      ? 1
      : tester.widget<Opacity>(opacity.first).opacity;
}

/// The node that holds focus, a divider's or a slot's.
String? get _focusLabel => FocusManager.instance.primaryFocus?.debugLabel;

/// The color the focus ring of [divider] paints, alpha 0 while hidden.
///
/// Reads the last paint call under the first `DecoratedBox` of the divider's
/// `StratumFocusBorder`, which assumes the ring paints last, in that box's
/// foreground.
Color _ring(WidgetTester tester, Finder divider) {
  Color? color;
  expect(
    tester.renderObject(
      find
          .descendant(
            of: find.descendant(
              of: divider,
              matching: find.byType(StratumFocusBorder),
            ),
            matching: find.byType(DecoratedBox),
          )
          .first,
    ),
    paints..everything((method, arguments) {
      color = arguments.whereType<Paint>().lastOrNull?.color ?? color;
      return true;
    }),
  );
  return color!;
}

/// Counts its own State's creations in [made], so a test sees a remount.
class _Kept extends StatefulWidget {
  const new(this.made);

  final List<int> made;

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  @override
  void initState() {
    super.initState();
    widget.made[0]++;
  }

  @override
  Widget build(BuildContext context) => const _OpenRight();
}

void main() {
  group('PageDrawer helpers', () {
    test('the default type is slide on iOS and front '
        'elsewhere', () {
      expect(defaultDrawerType(TargetPlatform.iOS), PageDrawerType.slide);
      for (final platform in [
        TargetPlatform.android,
        TargetPlatform.fuchsia,
        TargetPlatform.linux,
        TargetPlatform.macOS,
        TargetPlatform.windows,
      ]) {
        expect(defaultDrawerType(platform), PageDrawerType.front);
      }
    });

    test('80% of the box within min and max', () {
      expect(drawerWidth(360), 288);
      expect(drawerWidth(500), 360);
      expect(drawerWidth(320, min: 300), 300);
      expect(drawerWidth(500, max: 320), 320);
      expect(drawerWidth(382), moreOrLessEquals(305.6));
      // The minimum stays capped at the default maximum.
      expect(drawerWidth(466, min: 400), 360);
    });
  });

  group('PageDrawer open and close', () {
    testWidgets('the menu button opens the start '
        'drawer at 80% width, focus moves in, and the change reports', (
      tester,
    ) async {
      final reports = <PageDrawerSide?>[];
      await _pump(tester, _page(changed: reports.add));
      final menu = Focus.of(tester.element(find.text('Menu')));
      await _openMenu(tester);
      expect(tester.getRect(_panel), const Rect.fromLTWH(0, 0, 288, 780));
      expect(reports, [PageDrawerSide.left]);
      final focused = FocusManager.instance.primaryFocus!;
      expect(focused, isNot(menu));
      expect(focused.rect, tester.getRect(_panel));
    });

    testWidgets('close with no drawer open reports nothing', (tester) async {
      var reports = 0;
      await _pump(tester, _page(changed: (_) => reports++));
      PageLayout.of(tester.element(find.text('Menu'))).close();
      await tester.pumpAndSettle();
      expect(reports, 0);
      expect(_drawer, findsNothing);
    });

    testWidgets("PageLayout.of returns the app's own "
        'controller, which opens the drawer', (tester) async {
      final controller = PageLayoutController();
      addTearDown(controller.dispose);
      await _pump(tester, _page(controller: controller));
      expect(
        PageLayout.of(tester.element(find.text('Menu'))),
        same(controller),
      );
      controller.openLeft();
      await tester.pumpAndSettle();
      expect(_drawer, findsOneWidget);
      controller.close();
      await tester.pumpAndSettle();
      expect(_drawer, findsNothing);
    });

    testWidgets('openLeft on a side shown inline does nothing and '
        'reports nothing', (tester) async {
      var reports = 0;
      await _pump(tester, _page(changed: (_) => reports++), size: _tablet);
      expect(tester.getRect(find.text('drawer item')).left, 0);
      await _openMenu(tester);
      expect(reports, 0);
      expect(_drawer, findsNothing);
      expect(find.text('drawer item'), findsOneWidget);
    });

    testWidgets('an empty side opens no drawer', (tester) async {
      var reports = 0;
      await _pump(tester, _page(changed: (_) => reports++));
      PageLayout.of(tester.element(find.text('Menu'))).openRight();
      await tester.pumpAndSettle();
      expect(reports, 0);
      expect(_drawer, findsNothing);
    });

    testWidgets('openRight opens the end drawer from the end '
        'edge', (tester) async {
      await _pump(tester, _page(right: const Text('end item')));
      PageLayout.of(tester.element(find.text('Menu'))).openRight();
      await tester.pumpAndSettle();
      expect(
        tester.getRect(
          find
              .ancestor(
                of: find.text('end item'),
                matching: find.byType(ContainerLayout),
              )
              .first,
        ),
        const Rect.fromLTRB(72, 0, 360, 780),
      );
    });

    testWidgets('an edge swipe opens the start drawer on Android', (
      tester,
    ) async {
      final reports = <PageDrawerSide?>[];
      await _pump(tester, _page(changed: reports.add));
      await tester.dragFrom(const Offset(2, 400), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(_drawer, findsOneWidget);
      expect(reports, [PageDrawerSide.left]);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('an edge swipe from the end edge opens the end '
        'drawer', (tester) async {
      await _pump(tester, _page(right: const Text('end item')));
      await tester.dragFrom(const Offset(358, 400), const Offset(-250, 0));
      await tester.pumpAndSettle();
      expect(find.text('end item'), findsOneWidget);
      expect(_drawer, findsOneWidget);
    });

    testWidgets('edge swipe off opens nothing, and the menu '
        'button still opens the drawer', (tester) async {
      await _pump(tester, _page(edgeSwipe: false));
      await tester.dragFrom(const Offset(2, 400), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(_drawer, findsNothing);
      await _openMenu(tester);
      expect(_drawer, findsOneWidget);
    });

    testWidgets('on iOS a page that can go back keeps the '
        'back swipe', (tester) async {
      _view(tester, const Size(390, 844));
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PageLayout(
                    left: Text('drawer item'),
                    body: Text('second'),
                  ),
                ),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.dragFrom(const Offset(2, 400), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(find.text('second'), findsNothing);
      expect(find.text('go'), findsOneWidget);
      expect(_drawer, findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('on iOS the start edge of a page that can go back opens '
        'no drawer, even in a route with no back swipe', (tester) async {
      _view(tester, const Size(390, 844));
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(
                context,
              ).push(PageRouteBuilder<void>(pageBuilder: (_, _, _) => _page())),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.dragFrom(const Offset(2, 400), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(find.text('Menu'), findsOneWidget);
      expect(_drawer, findsNothing);
      await _openMenu(tester);
      expect(_drawer, findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('on the first page of an iPhone app a swipe from the '
        'left edge opens the start drawer', (tester) async {
      _view(tester, const Size(390, 844));
      await tester.pumpWidget(
        _app(const PageLayout(left: Text('drawer item'), body: _Menu())),
      );
      await tester.dragFrom(const Offset(2, 400), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(_drawer, findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('back with a drawer open closes it '
        'and the page stays; a second back leaves the page', (tester) async {
      _view(tester, const Size(390, 844));
      final reports = <PageDrawerSide?>[];
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _page(changed: reports.add),
                ),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await _openMenu(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Menu'), findsOneWidget);
      expect(_drawer, findsNothing);
      expect(reports, [PageDrawerSide.left, null]);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Menu'), findsNothing);
      expect(find.text('go'), findsOneWidget);
    });

    testWidgets('a drawer opened while loading takes focus '
        'once loading ends, and Esc returns focus to the opener', (
      tester,
    ) async {
      await _pump(tester, _page());
      final menu = Focus.of(tester.element(find.text('Menu')))..requestFocus();
      await tester.pump();
      await _pump(tester, _page(loading: true));
      await tester.pump(const Duration(milliseconds: 200));
      PageLayout.of(tester.element(find.text('Menu'))).openLeft();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(menu.hasFocus, isFalse);

      await _pump(tester, _page());
      await tester.pumpAndSettle();
      final focused = FocusManager.instance.primaryFocus!;
      expect(focused, isNot(menu));
      expect(focused.rect, tester.getRect(_panel));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_drawer, findsNothing);
      expect(FocusManager.instance.primaryFocus, menu);
    });

    testWidgets('a drawer a keyboard opened hands focus back to '
        'its opener on Esc', (tester) async {
      await _pump(tester, _page());
      final menu = await _openByKeyboard(tester);
      expect(_drawer, findsOneWidget);
      expect(FocusManager.instance.primaryFocus, isNot(menu));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_drawer, findsNothing);
      expect(FocusManager.instance.primaryFocus, menu);
    });

    testWidgets('focus stays in the page when the opener is gone '
        'by the time the drawer closes', (tester) async {
      final show = ValueNotifier(true);
      addTearDown(show.dispose);
      await _pump(
        tester,
        PageLayout(
          left: const Text('drawer item'),
          body: ValueListenableBuilder<bool>(
            valueListenable: show,
            builder: (_, on, _) => on ? const _Menu() : const Text('gone'),
          ),
        ),
      );
      final menu = await _openByKeyboard(tester);
      show.value = false;
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_drawer, findsNothing);
      final focused = FocusManager.instance.primaryFocus;
      expect(focused, isNot(menu));
      expect(focused?.context?.mounted, isTrue);
    });

    testWidgets('a drawer opened from code behind a covering route '
        'leaves focus on that route', (tester) async {
      _view(tester, const Size(390, 844));
      final controller = PageLayoutController();
      addTearDown(controller.dispose);
      final cover = FocusNode(debugLabel: 'cover');
      addTearDown(cover.dispose);
      await tester.pumpWidget(_app(_page(controller: controller)));
      Navigator.of(tester.element(find.text('Menu'))).push(
        PageRouteBuilder<void>(
          opaque: false,
          pageBuilder: (_, _, _) => Focus(
            focusNode: cover,
            autofocus: true,
            child: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, cover);
      controller.openLeft();
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, cover);
    });

    testWidgets('Esc closes the open drawer', (tester) async {
      final reports = <PageDrawerSide?>[];
      await _pump(tester, _page(changed: reports.add));
      await _openMenu(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_drawer, findsNothing);
      expect(reports, [PageDrawerSide.left, null]);
    });

    testWidgets('a drag toward the closed side closes the open '
        'drawer', (tester) async {
      await _pump(tester, _page());
      await _openMenu(tester);
      await tester.dragFrom(const Offset(200, 400), const Offset(-200, 0));
      await tester.pumpAndSettle();
      expect(_drawer, findsNothing);
    });

    testWidgets('under right-to-left text the start '
        'drawer opens from the right edge', (tester) async {
      await _pump(tester, _page(), direction: TextDirection.rtl);
      await _openMenu(tester);
      expect(tester.getRect(_panel), const Rect.fromLTRB(72, 0, 360, 780));
    });
  });

  group('PageDrawer types and motion', () {
    testWidgets('with no type on Android the drawer moves in over the '
        'still page', (tester) async {
      await _pump(tester, _page());
      await tester.tap(find.text('Menu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getRect(_panel).left, inExclusiveRange(-288, 0));
      expect(tester.getRect(_body), Offset.zero & _phone);
      await tester.pumpAndSettle();
      expect(tester.getRect(_panel).left, 0);
      expect(tester.getRect(_body), Offset.zero & _phone);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('with no type on iOS the drawer and the page slide '
        'together', (tester) async {
      await _pump(tester, _page());
      await tester.tap(find.text('Menu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final panel = tester.getRect(_panel);
      final body = tester.getRect(_body);
      expect(body.left, inExclusiveRange(0, 288));
      expect(panel.right, moreOrLessEquals(body.left));
      await tester.pumpAndSettle();
      expect(tester.getRect(_body).left, 288);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('back with a page scale moves the page aside '
        'over the still drawer, scales it, and rounds it with the screen '
        'radius', (tester) async {
      await _pump(
        tester,
        _page(
          leftSide: const PageSide(type: PageDrawerType.back, pageScale: 0.9),
        ),
        media: (data) =>
            data.applyDisplayCornerRadii(BorderRadius.circular(40)),
      );
      await tester.tap(find.text('Menu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getRect(_panel), const Rect.fromLTWH(0, 0, 288, 780));
      await tester.pumpAndSettle();
      expect(tester.getRect(_panel), const Rect.fromLTWH(0, 0, 288, 780));
      // Scaled by 0.9 about its center, then moved aside by the drawer width.
      expect(tester.getRect(_body), const Rect.fromLTRB(306, 39, 630, 741));
      final clip = tester.widget<ClipRRect>(
        find
            .ancestor(of: find.text('Menu'), matching: find.byType(ClipRRect))
            .first,
      );
      expect(clip.borderRadius, BorderRadius.circular(40));
    });

    testWidgets('back with no page scale keeps the page '
        'unscaled', (tester) async {
      await _pump(
        tester,
        _page(leftSide: const PageSide(type: PageDrawerType.back)),
      );
      await _openMenu(tester);
      expect(tester.getRect(_body), const Rect.fromLTWH(288, 0, 360, 780));
    });

    testWidgets('a drag on a half-open slide drawer moves the '
        'drawer and the page in step', (tester) async {
      await _pump(
        tester,
        _page(leftSide: const PageSide(type: PageDrawerType.slide)),
      );
      await _openMenu(tester);
      final gesture = await tester.startGesture(const Offset(250, 400));
      await gesture.moveBy(const Offset(-40, 0));
      await gesture.moveBy(const Offset(-60, 0));
      await tester.pump();
      final panel = tester.getRect(_panel);
      final body = tester.getRect(_body);
      expect(body.left, inExclusiveRange(0, 288));
      expect(panel.right, moreOrLessEquals(body.left));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('permanent shows the drawer with no motion', (tester) async {
      await _pump(
        tester,
        _page(leftSide: const PageSide(type: PageDrawerType.permanent)),
      );
      await tester.tap(find.text('Menu'));
      await tester.pump();
      expect(tester.getRect(_panel), const Rect.fromLTWH(0, 0, 288, 780));
      expect(tester.getRect(_body), Offset.zero & _phone);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(_drawer, findsNothing);
    });

    testWidgets('page opens the drawer content as a new page, '
        'and back returns to the page it opened from', (tester) async {
      _view(tester, const Size(390, 844));
      final reports = <PageDrawerSide?>[];
      await tester.pumpWidget(
        _app(
          _page(
            changed: reports.add,
            leftSide: const PageSide(type: PageDrawerType.page),
          ),
        ),
      );
      await _openMenu(tester);
      expect(find.text('drawer item'), findsOneWidget);
      expect(find.text('Menu'), findsNothing);
      expect(find.byType(Scrim), findsNothing);
      expect(reports, [PageDrawerSide.left]);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Menu'), findsOneWidget);
      expect(find.text('drawer item'), findsNothing);
      expect(reports, [PageDrawerSide.left, null]);
    });

    testWidgets('an open page drawer shows the slot the app '
        'rebuilds the page with', (tester) async {
      _view(tester, const Size(390, 844));
      var on = false;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => _page(
              leftSide: const PageSide(type: PageDrawerType.page),
              style: PageLayoutStyle(
                left: WidgetStyle(
                  backgroundColor: on ? Colors.green : Colors.red,
                ),
              ),
              left: Switch(
                value: on,
                onChanged: (value) => setState(() => on = value),
              ),
            ),
          ),
        ),
      );
      await _openMenu(tester);
      Finder fill() => find
          .ancestor(
            of: find.byType(Switch),
            matching: find.byType(ContainerLayout),
          )
          .first;
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(on, isTrue);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      expect(
        tester.widget<ContainerLayout>(fill()).style!.backgroundColor,
        Colors.green,
      );
    });

    testWidgets(
      'keyboard and focus: Esc closes a page drawer on a desktop, and '
      'focus returns to the opener',
      (tester) async {
        // Under 600 on its shortest side, a desktop window is mobile, so its
        // sides are drawers.
        _view(tester, const Size(1000, 550));
        final reports = <PageDrawerSide?>[];
        await tester.pumpWidget(
          _app(
            _page(
              changed: reports.add,
              leftSide: const PageSide(type: PageDrawerType.page),
            ),
          ),
        );
        final menu = await _openByKeyboard(tester);
        expect(find.text('drawer item'), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('drawer item'), findsNothing);
        expect(find.text('Menu'), findsOneWidget);
        expect(reports, [PageDrawerSide.left, null]);
        expect(FocusManager.instance.primaryFocus, menu);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets('screen reader: a page drawer reads as a named screen, '
        'and the page it opened from stays silent', (tester) async {
      _view(tester, const Size(390, 844));
      await tester.pumpWidget(
        _app(_page(leftSide: const PageSide(type: PageDrawerType.page))),
      );
      await _openMenu(tester);
      expect(
        tester.getSemantics(_drawer),
        isSemantics(
          label: 'Navigation menu',
          scopesRoute: true,
          namesRoute: true,
        ),
      );
      expect(find.semantics.byLabel('drawer item'), findsOne);
      expect(find.semantics.byLabel('Menu'), findsNothing);
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced '
          'motion a slide drawer fades with no movement', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await _pump(
          tester,
          _page(leftSide: const PageSide(type: PageDrawerType.slide)),
          media: (data) => data.copyWith(disableAnimations: app),
        );
        await tester.tap(find.text('Menu'));
        await tester.pump();
        expect(tester.getRect(_panel), const Rect.fromLTWH(0, 0, 288, 780));
        expect(tester.getRect(_body), Offset.zero & _phone);
        await tester.pump(const Duration(milliseconds: 100));
        expect(_panelOpacity(tester), inExclusiveRange(0, 1));
        expect(tester.getRect(_panel), const Rect.fromLTWH(0, 0, 288, 780));
        expect(tester.getRect(_body), Offset.zero & _phone);
      });
    }
  });

  group('PageDrawer width and scrim', () {
    testWidgets('the corners on the screen corners take '
        'the screen radius, else 0', (tester) async {
      for (final (radius, expected) in [
        (BorderRadius.circular(40), const Radius.circular(40)),
        (null, Radius.zero),
      ]) {
        await _pump(
          tester,
          _page(key: ValueKey(radius)),
          media: (data) => data.applyDisplayCornerRadii(radius),
        );
        await _openMenu(tester);
        final corners = _panelStyle(tester).borderRadius! as BorderRadius;
        expect(corners.topLeft, expected);
        expect(corners.bottomLeft, expected);
        expect(corners.topRight, Radius.zero);
        expect(corners.bottomRight, Radius.zero);
      }
    });

    testWidgets('the panel fills the normal token '
        'under shadow/4', (tester) async {
      await _pump(tester, _page());
      await _openMenu(tester);
      final style = _panelStyle(tester);
      expect(style.backgroundColor, fakeTheme.color.background.defaults.normal);
      expect(style.dropShadow, fakeTheme.shadow.level4);
    });

    testWidgets('the scrim dims and blurs the page with '
        'the modal scrim tokens', (tester) async {
      await _pump(tester, _page());
      await _openMenu(tester);
      final style = tester.widget<ContainerLayout>(_scrim).style!;
      final color = fakeTheme.color.background.defaults.normalInverse;
      expect(
        style.backgroundColor,
        color.withValues(alpha: color.a * fakeTheme.opacity.scrim),
      );
      expect(style.backgroundBlur, fakeTheme.blur.level1);
    });

    testWidgets('the scrim fades once on the standard curve, as '
        'the modal scrim does', (tester) async {
      await _pump(tester, _page());
      await tester.tap(find.text('Menu'));
      await tester.pump();
      final normal = fakeTheme.animation.normal.duration!;
      await tester.pump(normal ~/ 4);
      expect(
        _scrimOpacity(tester),
        closeTo(Curves.easeInOutSine.transform(0.25), 0.01),
      );
    });

    testWidgets('theme look: the scrim follows the theme', (tester) async {
      Future<Color?> scrimOf(StratumThemeData theme) async {
        await _pump(tester, _page(key: ObjectKey(theme)), theme: theme);
        await _openMenu(tester);
        return tester.widget<ContainerLayout>(_scrim).style!.backgroundColor;
      }

      final light = await scrimOf(defaultThemeSet.light);
      final dark = await scrimOf(defaultThemeSet.dark!);
      expect(light, isNot(dark));
    });

    testWidgets('custom style: a customStyle left fill restyles the panel, and '
        'its shadow keeps the theme default', (tester) async {
      const fill = Color(0xFF123456);
      await _pump(
        tester,
        _page(
          style: const PageLayoutStyle(
            left: WidgetStyle(backgroundColor: fill),
          ),
        ),
      );
      await _openMenu(tester);
      expect(_panelStyle(tester).backgroundColor, fill);
      expect(_panelStyle(tester).dropShadow, fakeTheme.shadow.level4);
    });

    testWidgets('pointer and drag: a scrim tap closes the drawer', (
      tester,
    ) async {
      final reports = <PageDrawerSide?>[];
      await _pump(tester, _page(changed: reports.add));
      await _openMenu(tester);
      await tester.tapAt(const Offset(350, 400));
      await tester.pumpAndSettle();
      expect(_drawer, findsNothing);
      expect(reports, [PageDrawerSide.left, null]);
    });
  });

  group('PageDrawer accessibility gate', () {
    testWidgets('contrast and labels: drawer text passes contrast and the '
        'scrim target is labeled', (tester) async {
      await _pump(tester, _page(left: _glyphs), theme: defaultThemeSet.light);
      await _openMenu(tester);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('keyboard and focus: Tab and Shift+Tab stay inside the '
        'open drawer', (tester) async {
      await _pump(
        tester,
        _page(
          left: ColumnLayout(
            children: [
              TextButton(onPressed: () {}, child: const Text('one')),
              TextButton(onPressed: () {}, child: const Text('two')),
            ],
          ),
        ),
      );
      await _openMenu(tester);
      final one = Focus.of(tester.element(find.text('one')));
      final two = Focus.of(tester.element(find.text('two')));
      final seen = <FocusNode?>[];
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        seen.add(FocusManager.instance.primaryFocus);
      }
      expect(seen, [one, two, one, two]);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, one);
    });

    testWidgets('text scale: at twice the text size the drawer keeps its width '
        'and its content wraps with no overflow', (tester) async {
      await _pump(
        tester,
        _page(left: const Text('drawer item with a long label that wraps')),
        media: (data) => data.copyWith(textScaler: const TextScaler.linear(2)),
      );
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester
            .getRect(
              find
                  .ancestor(
                    of: find.textContaining('long label'),
                    matching: find.byType(ContainerLayout),
                  )
                  .first,
            )
            .width,
        288,
      );
    });

    testWidgets('target size: the scrim target covers the whole page', (
      tester,
    ) async {
      await _pump(tester, _page());
      await _openMenu(tester);
      expect(
        tester.getRect(find.bySemanticsLabel('Dismiss')),
        Offset.zero & _phone,
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    });

    testWidgets('screen reader: the drawer reads as a named '
        'screen, the page behind is hidden, and the scrim reads Dismiss', (
      tester,
    ) async {
      await _pump(tester, _page());
      await _openMenu(tester);
      expect(
        tester.getSemantics(_drawer),
        isSemantics(
          label: 'Navigation menu',
          scopesRoute: true,
          namesRoute: true,
        ),
      );
      expect(find.semantics.byLabel('Menu'), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Dismiss')),
        isSemantics(label: 'Dismiss', hasTapAction: true),
      );
    });

    testWidgets('screen reader: a back drawer painted under the page '
        'still reads, and the page behind is hidden', (tester) async {
      await _pump(
        tester,
        _page(leftSide: const PageSide(type: PageDrawerType.back)),
      );
      await _openMenu(tester);
      expect(find.semantics.byLabel('Navigation menu'), findsOne);
      expect(find.semantics.byLabel('drawer item'), findsOne);
      expect(find.semantics.byLabel('Menu'), findsNothing);
    });

    testWidgets('screen reader: in Thai the drawer and the scrim '
        'read the Thai built-in labels', (tester) async {
      tester.platformDispatcher.localeTestValue = const Locale('th');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      await _pump(tester, _page());
      await _openMenu(tester);
      expect(find.bySemanticsLabel('เมนูการนำทาง'), findsOneWidget);
      expect(find.bySemanticsLabel('ปิด'), findsOneWidget);
    });

    testWidgets("screen reader: the app's drawer label replaces "
        'the built-in one', (tester) async {
      await _pump(
        tester,
        _page(leftSide: const PageSide(semanticsLabel: 'Main menu')),
      );
      await _openMenu(tester);
      expect(find.bySemanticsLabel('Main menu'), findsOneWidget);
      expect(_drawer, findsNothing);
    });

    testWidgets('screen reader: a screen reader activating the '
        'scrim closes the drawer', (tester) async {
      await _pump(tester, _page());
      await _openMenu(tester);
      tester.semantics.tap(find.semantics.byLabel('Dismiss'));
      await tester.pumpAndSettle();
      expect(_drawer, findsNothing);
    });

    testWidgets(
      'contrast in every theme: drawer text passes contrast in every bundled '
      'theme',
      (tester) async {
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        for (final theme in themes) {
          await _pump(
            tester,
            _page(key: ObjectKey(theme), left: _glyphs),
            theme: theme,
          );
          await _openMenu(tester);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
      },
    );

    testWidgets(
      'color-only meaning: under high contrast the open drawer also shows its '
      'panel shape over the scrim',
      (tester) async {
        await _pump(tester, _page(), highContrast: true);
        await _openMenu(tester);
        expect(tester.getRect(_panel), const Rect.fromLTWH(0, 0, 288, 780));
        expect(_panelStyle(tester).dropShadow, isNotEmpty);
        expect(_scrim, findsOneWidget);
      },
    );

    testWidgets('keyboard and focus: Esc alone closes the drawer an edge swipe '
        'opened', (tester) async {
      await _pump(tester, _page());
      await tester.dragFrom(const Offset(2, 400), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(_drawer, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_drawer, findsNothing);
    });
  });

  group('PageDrawer rebuilds', () {
    testWidgets('opening and closing the drawer builds no slot and '
        'no PageLayout.of reader again', (tester) async {
      var builds = 0;
      late PageLayoutController controller;
      await _pump(
        tester,
        PageLayout(
          left: const Text('drawer item'),
          body: Builder(
            builder: (context) {
              builds++;
              controller = PageLayout.of(context);
              return const Text('body');
            },
          ),
        ),
      );
      expect(builds, 1);
      controller.openLeft();
      await tester.pumpAndSettle();
      expect(_drawer, findsOneWidget);
      controller.close();
      await tester.pumpAndSettle();
      expect(_drawer, findsNothing);
      expect(builds, 1);
    });
  });

  group('PageDrawer or inline pane by window size', () {
    testWidgets('on a phone both sides are drawers that take '
        'no space', (tester) async {
      await _pump(tester, _sides());
      expect(find.text('left pane'), findsNothing);
      expect(find.text('right pane'), findsNothing);
      expect(_dividers, findsNothing);
      expect(tester.getRect(_box('Open right')), Offset.zero & _phone);
    });

    testWidgets('a tablet shows both sides inline '
        'beside the center column, one divider each, with mainTop spanning the '
        'center column and right', (tester) async {
      await _pump(
        tester,
        _sides(
          controller: _widths(left: 240, right: 300),
          mainTop: const Text('main top bar'),
        ),
        size: _tablet,
      );
      expect(
        tester.getRect(_box('left pane')),
        const Rect.fromLTRB(0, 0, 240, 800),
      );
      final mainTop = tester.getRect(_box('main top bar'));
      expect(mainTop.left, 240);
      expect(mainTop.right, 1000);
      expect(
        tester.getRect(_box('right pane')),
        Rect.fromLTRB(700, mainTop.bottom, 1000, 800),
      );
      expect(
        tester.getRect(_box('Open right')),
        Rect.fromLTRB(240, mainTop.bottom, 700, 800),
      );
      expect(_dividers, findsNWidgets(2));
    });

    testWidgets('a tablet shows top spanning the center column only, with '
        'the right pane starting at the top of the row', (tester) async {
      await _pump(
        tester,
        _sides(
          controller: _widths(left: 240, right: 300),
          top: const Text('top bar'),
        ),
        size: _tablet,
      );
      final top = tester.getRect(_box('top bar'));
      expect(top.left, 240);
      expect(top.right, 700);
      expect(
        tester.getRect(_box('right pane')),
        const Rect.fromLTRB(700, 0, 1000, 800),
      );
      expect(
        tester.getRect(_box('Open right')),
        Rect.fromLTRB(240, top.bottom, 700, 800),
      );
    });

    testWidgets('inlinePanes Responsive(false, desktop: true) on a '
        'tablet keeps both sides as drawers', (tester) async {
      await _pump(
        tester,
        _sides(inlinePanes: const Responsive(false, desktop: true)),
        size: _tablet,
      );
      expect(find.text('left pane'), findsNothing);
      expect(_dividers, findsNothing);
      await _openRight(tester);
      expect(_drawer, findsOneWidget);
    });

    testWidgets('inlinePanes from mobile shows the sides '
        'inline on a landscape phone', (tester) async {
      await _pump(
        tester,
        _sides(
          inlinePanes: const Responsive(false, mobile: true),
          right: false,
          controller: _widths(left: 250),
        ),
        size: const Size(844, 390),
      );
      expect(tester.getRect(_box('left pane')).width, 250);
      expect(_dividers, findsOneWidget);
    });

    testWidgets('a drawer shown where inlinePanes resolves to no '
        'is 80% of the box and at most 360 px', (tester) async {
      await _pump(
        tester,
        _sides(inlinePanes: const Responsive(false, desktop: true)),
        size: _tablet,
      );
      await _openRight(tester);
      expect(tester.getRect(_box('right pane')).width, 360);
    });

    testWidgets('crossing into inline panes with a '
        'drawer open closes it once the frame ends, so a parent can set its '
        'state, and shows the pane', (tester) async {
      final reports = <PageDrawerSide?>[];
      Widget page() => StatefulBuilder(
        builder: (context, setState) => PageLayout(
          onDrawerChanged: (side) => setState(() => reports.add(side)),
          left: const Text('left pane'),
          body: const _Menu(),
        ),
      );
      _view(tester);
      await tester.pumpWidget(_host(page()));
      await _openMenu(tester);
      expect(reports, [PageDrawerSide.left]);
      _view(tester, _tablet);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(reports, [PageDrawerSide.left, null]);
      expect(_drawer, findsNothing);
      expect(find.text('left pane'), findsOneWidget);
      expect(tester.getRect(find.text('left pane')).left, 0);
    });

    testWidgets('inlinePanes flipping both ways remounts '
        'no center slot', (tester) async {
      final body = [0];
      final mainTop = [0];
      final top = [0];
      await _pump(
        tester,
        _sides(body: _Kept(body), mainTop: _Kept(mainTop), top: _Kept(top)),
      );
      _view(tester, _tablet);
      await tester.pumpAndSettle();
      expect(find.text('left pane'), findsOneWidget);
      _view(tester);
      await tester.pumpAndSettle();
      expect(find.text('left pane'), findsNothing);
      expect(body.single, 1);
      expect(mainTop.single, 1);
      expect(top.single, 1);
    });
  });

  group('PageDrawer right overlay drawer', () {
    test('the overlay drawer is 450 wide at bigDesktop and '
        '400 below it', () {
      final token = fakeTheme.layouts['overlay-drawer-width']!;
      expect(token.valueFor(WindowSize.bigDesktop).resolve(of: 1), 450);
      expect(token.valueFor(WindowSize.desktop).resolve(of: 1), 400);
      expect(token.valueFor(WindowSize.tablet).resolve(of: 1), 400);
    });

    testWidgets('at bigDesktop right takes no space '
        'closed and opens 450 wide from the end edge over a scrim, with a '
        'close button', (tester) async {
      final reports = <PageDrawerSide?>[];
      await _pump(
        tester,
        _sides(overlay: true, changed: reports.add),
        size: _bigDesktop,
      );
      expect(find.text('right pane'), findsNothing);
      expect(_dividers, findsOneWidget);
      expect(tester.getRect(_box('Open right')).right, 1700);
      await _openRight(tester);
      expect(reports, [PageDrawerSide.right]);
      expect(
        tester.getRect(_box('right pane')),
        const Rect.fromLTRB(1250, 0, 1700, 900),
      );
      expect(_scrim, findsOneWidget);
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
    });

    for (final (name, size) in [('desktop', _desktop), ('tablet', _tablet)]) {
      testWidgets('at $name the overlay drawer opens 400 '
          'wide', (tester) async {
        await _pump(tester, _sides(overlay: true), size: size);
        await _openRight(tester);
        expect(
          tester.getRect(_box('right pane')),
          Rect.fromLTRB(size.width - 400, 0, size.width, size.height),
        );
      });
    }

    testWidgets('a theme setting layouts.overlay-drawer-width '
        'to 420 opens it 420 px on desktop', (tester) async {
      final layouts = Map.of(fakeTheme.layouts);
      layouts['overlay-drawer-width'] = const StratumByWindowSize.all(
        StratumDimension.fixed(420),
      );
      await _pump(
        tester,
        _sides(overlay: true),
        size: _desktop,
        theme: fakeTheme.copyWith(layouts: layouts),
      );
      await _openRight(tester);
      expect(
        tester.getRect(_box('right pane')),
        const Rect.fromLTRB(880, 0, 1300, 900),
      );
    });

    testWidgets('the overlay drawer moves in front of the '
        'still page on iOS too', (tester) async {
      await _pump(tester, _sides(overlay: true), size: _desktop);
      final page = tester.getRect(_box('Open right'));
      await _openRight(tester);
      expect(tester.getRect(_box('Open right')), page);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('the close button closes the overlay drawer '
        'and reports it closed', (tester) async {
      final reports = <PageDrawerSide?>[];
      await _pump(
        tester,
        _sides(overlay: true, changed: reports.add),
        size: _desktop,
      );
      await _openRight(tester);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text('right pane'), findsNothing);
      expect(reports, [PageDrawerSide.right, null]);
    });

    testWidgets('under right-to-left text the overlay drawer '
        'opens from the left edge', (tester) async {
      await _pump(
        tester,
        _sides(overlay: true),
        size: _desktop,
        direction: TextDirection.rtl,
      );
      await _openRight(tester);
      expect(
        tester.getRect(_box('right pane')),
        const Rect.fromLTRB(0, 0, 400, 900),
      );
    });

    testWidgets('on a screen narrower than the overlay drawer '
        'it fits the screen', (tester) async {
      await _pump(
        tester,
        _sides(
          inlinePanes: const Responsive(false, mobile: true),
          overlay: true,
          left: false,
        ),
      );
      await _openRight(tester);
      expect(
        tester.getRect(_box('right pane')),
        const Rect.fromLTRB(0, 0, 360, 780),
      );
    });

    testWidgets('a resize within one window size reruns no '
        'page build for the overlay drawer', (tester) async {
      await _pump(tester, _sides(overlay: true), size: _desktop);
      final outer = find
          .descendant(
            of: find.byType(PageLayout),
            matching: find.byType(ContainerLayout),
          )
          .first;
      final built = tester.widget(outer);
      _view(tester, const Size(1350, 900));
      await tester.pump();
      expect(tester.widget(outer), same(built));
    });

    testWidgets('where inlinePanes resolves no an overlay '
        'right is a plain drawer with no close button', (tester) async {
      await _pump(tester, _sides(overlay: true));
      await _openRight(tester);
      expect(tester.getRect(_box('right pane')).width, 288);
      expect(find.bySemanticsLabel('Close'), findsNothing);
    });

    testWidgets('turning the overlay off while it is open '
        'closes it and shows right inline', (tester) async {
      final reports = <PageDrawerSide?>[];
      await _pump(
        tester,
        _sides(overlay: true, changed: reports.add),
        size: _desktop,
      );
      await _openRight(tester);
      await tester.pumpWidget(
        _host(_sides(overlay: false, changed: reports.add)),
      );
      await tester.pumpAndSettle();
      expect(reports, [PageDrawerSide.right, null]);
      expect(_scrim, findsNothing);
      expect(tester.getRect(_box('right pane')).right, 1300);
      expect(_dividers, findsNWidgets(2));
    });
  });

  group('PageDrawer resizable inline side panes', () {
    testWidgets('a controller built with a kept width opens '
        'the pane at it', (tester) async {
      await _pump(
        tester,
        _sides(right: false, controller: _widths(left: 240)),
        size: _desktop,
      );
      expect(tester.getRect(_box('left pane')).width, 240);
      expect(tester.getRect(_box('Open right')).left, 240);
    });

    for (final direction in TextDirection.values) {
      testWidgets('the seam of an inline pane takes no layout width: the pane '
          'sits flush on the main column, $direction', (tester) async {
        await _pump(
          tester,
          _sides(controller: _widths(left: 240, right: 300)),
          size: _desktop,
          direction: direction,
        );
        final start = tester.getRect(_box('left pane'));
        final end = tester.getRect(_box('right pane'));
        final main = tester.getRect(_box('Open right'));
        final rtl = direction == TextDirection.rtl;
        expect(rtl ? start.left - main.right : main.left - start.right, 0);
        expect(rtl ? main.left - end.right : end.left - main.right, 0);
        expect(start.width, 240);
        expect(end.width, 300);
        expect(main.width, 1300 - 240 - 300);
      });
    }

    testWidgets('the default divider paints its line centered on the edge of '
        'the pane and the Tab ring hugs the 5 px painted strip', (
      tester,
    ) async {
      await _pump(
        tester,
        _sides(right: false, controller: _widths(left: 240)),
        size: _desktop,
      );
      final line = find.descendant(
        of: find.byType(StratumSideDivider),
        matching: find.byType(ContainerLayout),
      );
      expect(line, findsOneWidget);
      expect(tester.getCenter(line).dx, 240);
      expect(tester.getSize(line).width, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final ring = find.descendant(
        of: _dividers,
        matching: find.byType(StratumFocusBorder),
      );
      expect(tester.getSize(ring).width, StratumSideDivider.thickness);
      expect(tester.getSize(ring).width, 5);
      expect(tester.getCenter(ring).dx, 240);
    });

    testWidgets('a drag starting half the platform hit area less 0.5 px from '
        'the edge of the pane resizes it, one starting half the hit area plus '
        '1 px away does not', (tester) async {
      final half = TapTargetSize.minimumFor(defaultTargetPlatform).width / 2;
      final controller = _widths(left: 240);
      await _pump(
        tester,
        _sides(right: false, controller: controller),
        size: _desktop,
      );
      await tester.dragFrom(Offset(240 + half - 0.5, 400), const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(tester.getRect(_box('left pane')).width, closeTo(280, 1));

      final edge = tester.getRect(_box('left pane')).right;
      await tester.dragFrom(Offset(edge + half + 1, 400), const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(tester.getRect(_box('left pane')).right, closeTo(edge, 0.01));
    }, variant: TargetPlatformVariant.all());

    testWidgets('a SplitLayout the app builds keeps its panes flush', (
      tester,
    ) async {
      await _pump(
        tester,
        const SizedBox(
          width: 600,
          child: SplitLayout(
            panes: [
              SplitPane(size: 200, child: Text('first')),
              SplitPane(child: Text('second')),
            ],
          ),
        ),
        size: _desktop,
      );
      final first = tester.getRect(find.text('first'));
      expect(tester.getRect(find.text('second')).left, first.left + 200);
    });

    test('the Figma side widths: left 280 and right 380 at '
        'bigDesktop, 260 and 320 below', () {
      StratumByWindowSize<StratumDimension> tokenOf(String name) =>
          fakeTheme.layouts[name]!;
      for (final window in WindowSize.values) {
        final wide = window == WindowSize.bigDesktop;
        expect(
          tokenOf('left-pane-width').valueFor(window).resolve(of: 1),
          wide ? 280 : 260,
          reason: 'left at $window',
        );
        expect(
          tokenOf('right-pane-width').valueFor(window).resolve(of: 1),
          wide ? 380 : 320,
          reason: 'right at $window',
        );
      }
    });

    for (final (name, size, left, right) in [
      ('tablet', _tablet, 260.0, 320.0),
      ('desktop', _desktop, 260.0, 320.0),
      ('bigDesktop', _bigDesktop, 280.0, 380.0),
    ]) {
      testWidgets('at $name a side with no chosen width opens at '
          'its Figma width', (tester) async {
        await _pump(
          tester,
          const PageLayout(
            left: Text('left pane'),
            right: Text('right pane'),
            body: _OpenRight(),
          ),
          size: size,
        );
        expect(tester.getRect(_box('left pane')).width, left);
        expect(tester.getRect(_box('right pane')).width, right);
      });
    }

    testWidgets('a theme setting layouts.left-pane-width to 300 '
        'opens left at 300 px on desktop', (tester) async {
      final layouts = Map.of(fakeTheme.layouts);
      layouts['left-pane-width'] = const StratumByWindowSize.all(
        StratumDimension.fixed(300),
      );
      await _pump(
        tester,
        const PageLayout(left: Text('left pane'), body: _OpenRight()),
        size: _desktop,
        theme: fakeTheme.copyWith(layouts: layouts),
      );
      expect(tester.getRect(_box('left pane')).width, 300);
    });

    test('a kept width that is NaN, infinite, or negative '
        'reads as none, from the constructor and from a set', () {
      for (final bad in _unusable) {
        final notes = [0];
        final controller = _widths(left: bad, right: bad, notes: notes);
        expect(controller.leftWidth, isNull, reason: '$bad');
        expect(controller.rightWidth, isNull, reason: '$bad');
        controller
          ..leftWidth = 300
          ..leftWidth = bad;
        expect(controller.leftWidth, isNull, reason: '$bad');
        expect(notes.single, 2, reason: '$bad');
        controller.rightWidth = bad;
        expect(notes.single, 2, reason: '$bad');
      }
    });

    testWidgets('a pane whose kept width is not finite opens '
        'at its Figma width', (tester) async {
      for (final bad in _unusable) {
        final controller = _widths(left: bad, right: bad);
        await _pump(
          tester,
          KeyedSubtree(
            key: ValueKey(controller),
            child: PageLayout(
              controller: controller,
              left: const Text('left pane'),
              right: const Text('right pane'),
              body: const _OpenRight(),
            ),
          ),
          size: _desktop,
        );
        expect(tester.takeException(), isNull, reason: '$bad');
        expect(tester.getRect(_box('left pane')).width, 260, reason: '$bad');
        expect(tester.getRect(_box('right pane')).width, 320, reason: '$bad');
      }
    });

    testWidgets('the page reads an unusable width a controller '
        'hands it as none', (tester) async {
      for (final bad in _unusable) {
        final controller = _Unchecked(bad);
        addTearDown(controller.dispose);
        await _pump(
          tester,
          KeyedSubtree(
            key: ValueKey(controller),
            child: PageLayout(
              controller: controller,
              left: const Text('left pane'),
              right: const Text('right pane'),
              body: const _OpenRight(),
            ),
          ),
          size: _desktop,
        );
        expect(tester.takeException(), isNull, reason: '$bad');
        expect(tester.getRect(_box('left pane')).width, 260, reason: '$bad');
        expect(tester.getRect(_box('right pane')).width, 320, reason: '$bad');
      }
    });

    testWidgets('a chosen width wins over the Figma width of '
        'its side only', (tester) async {
      await _pump(
        tester,
        PageLayout(
          controller: _widths(left: 300),
          left: const Text('left pane'),
          right: const Text('right pane'),
          body: const _OpenRight(),
        ),
        size: _desktop,
      );
      expect(tester.getRect(_box('left pane')).width, 300);
      expect(tester.getRect(_box('right pane')).width, 320);
    });

    /// A page at [_desktop] with unbounded sides, `left` 240 and `right` 300
    /// wide, and a center column kept at least [minCenter] wide.
    Widget unbounded(PageLayoutController controller, {double? minCenter}) =>
        PageLayout(
          controller: controller,
          minCenterWidth: minCenter ?? 320,
          left: const Text('left pane'),
          right: const Text('right pane'),
          body: const Text('center'),
        );

    testWidgets('a drag of either divider stops where the '
        'center column keeps 320', (tester) async {
      final controller = _widths(left: 240, right: 300);
      await _pump(tester, unbounded(controller), size: _desktop);
      await tester.dragFrom(
        tester.getCenter(_dividers.at(1)),
        const Offset(2000, 0),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(_box('center')).width, closeTo(320, 1e-6));
      expect(controller.leftWidth, closeTo(680, 1e-6));
      expect(controller.rightWidth, 300);
      controller.leftWidth = 240;
      await tester.pump();
      await tester.dragFrom(
        tester.getCenter(_dividers.at(0)),
        const Offset(-2000, 0),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(_box('center')).width, closeTo(320, 1e-6));
      expect(controller.rightWidth, closeTo(740, 1e-6));
    });

    testWidgets('End on the left divider stops where the '
        'center column keeps 320', (tester) async {
      final controller = _widths(left: 240, right: 300);
      await _pump(tester, unbounded(controller), size: _desktop);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(controller.leftWidth, closeTo(680, 1e-6));
      expect(tester.getRect(_box('center')).width, closeTo(320, 1e-6));
    });

    testWidgets('minCenterWidth moves the center minimum', (tester) async {
      final controller = _widths(left: 240, right: 300);
      await _pump(
        tester,
        unbounded(controller, minCenter: 500),
        size: _desktop,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(controller.leftWidth, closeTo(500, 1e-6));
      expect(tester.getRect(_box('center')).width, closeTo(500, 1e-6));
    });

    /// The shown step button drawn with [icon].
    Finder shownStep(IconData icon) => find.descendant(
      of: find.byWidgetPredicate(
        (widget) => widget is SplitStepButtons && widget.shown,
      ),
      matching: find.byIcon(icon),
    );

    testWidgets('pointer and drag: a step button tap widens the left side '
        'pane one step and notifies the page controller once', (tester) async {
      final notes = [0];
      final controller = _widths(left: 240, notes: notes);
      await _pump(
        tester,
        _sides(right: false, controller: controller),
        size: _desktop,
      );
      await tester.tapAt(tester.getCenter(_dividers.at(0)));
      await tester.pump();
      await tester.pump(kDoubleTapTimeout);
      await tester.tap(shownStep(PhosphorIconsRegular.caretRight));
      await tester.pump();
      expect(controller.leftWidth, closeTo(256, 1e-6));
      expect(notes.single, 1);
    });

    testWidgets('pointer and drag: a step button tap widens the right side '
        'pane one step and notifies the page controller once', (tester) async {
      final notes = [0];
      final controller = _widths(right: 300, notes: notes);
      await _pump(
        tester,
        _sides(left: false, controller: controller),
        size: _desktop,
      );
      await tester.tapAt(tester.getCenter(_dividers.at(0)));
      await tester.pump();
      await tester.pump(kDoubleTapTimeout);
      await tester.tap(shownStep(PhosphorIconsRegular.caretLeft));
      await tester.pump();
      expect(controller.rightWidth, closeTo(316, 1e-6));
      expect(tester.getRect(_box('right pane')).width, closeTo(316, 1e-6));
      expect(notes.single, 1);
    });

    testWidgets('pointer and drag: a double tap on the left divider returns '
        'the pane to the left pane width token and notifies the page '
        'controller once', (tester) async {
      final notes = [0];
      final controller = _widths(left: 240, notes: notes);
      await _pump(
        tester,
        _sides(
          right: false,
          body: const Text('page body'),
          controller: controller,
        ),
        size: _desktop,
      );
      final seam = tester.getCenter(_dividers.at(0));
      await tester.tapAt(seam);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(seam);
      await tester.pump();
      expect(controller.leftWidth, isNull);
      expect(notes.single, 1);
      expect(
        tester.getRect(_box('left pane')).width,
        closeTo(
          fakeTheme.layouts['left-pane-width']!
              .valueFor(WindowSize.desktop)
              .resolve(of: 1),
          1e-6,
        ),
      );
    });

    testWidgets('pointer and drag: under right-to-left text a double tap on '
        'the start divider returns the start pane to the left pane width '
        'token', (tester) async {
      final notes = [0];
      final controller = _widths(left: 240, right: 400, notes: notes);
      await _pump(
        tester,
        _sides(body: const Text('page body'), controller: controller),
        size: _desktop,
        direction: TextDirection.rtl,
      );
      // The start side sits on the right of the screen, its divider on the
      // right of the other.
      final seam = [
        tester.getCenter(_dividers.at(0)),
        tester.getCenter(_dividers.at(1)),
      ].reduce((a, b) => a.dx > b.dx ? a : b);
      expect(seam.dx, closeTo(_desktop.width - 240, 1));
      await tester.tapAt(seam);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(seam);
      await tester.pump();
      expect(controller.leftWidth, isNull);
      expect(controller.rightWidth, 400);
      expect(notes.single, 1);
    });

    testWidgets('pointer and drag: a double tap on the right divider returns '
        'the pane to the right pane width token and notifies the page '
        'controller once', (tester) async {
      final notes = [0];
      final controller = _widths(left: 240, right: 400, notes: notes);
      await _pump(
        tester,
        _sides(body: const Text('page body'), controller: controller),
        size: _desktop,
      );
      final seam = tester.getCenter(_dividers.at(0));
      await tester.tapAt(seam);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(seam);
      await tester.pump();
      expect(controller.rightWidth, isNull);
      expect(controller.leftWidth, 240);
      expect(notes.single, 1);
      expect(tester.getRect(_box('right pane')).width, closeTo(320, 1e-6));
    });

    testWidgets('a step button tap stops the left pane where the body keeps '
        'its least width', (tester) async {
      final controller = _widths(left: 670, right: 300);
      await _pump(tester, unbounded(controller), size: _desktop);
      await tester.tapAt(tester.getCenter(_dividers.at(1)));
      await tester.pump();
      await tester.pump(kDoubleTapTimeout);
      await tester.tap(shownStep(PhosphorIconsRegular.caretRight));
      await tester.pump();
      expect(tester.getRect(_box('center')).width, closeTo(320, 1e-6));
      expect(controller.leftWidth, closeTo(680, 1e-6));
    });

    testWidgets('a window too narrow for both panes and '
        'the center minimum narrows the panes first, and notifies nothing', (
      tester,
    ) async {
      final notes = [0];
      final controller = _widths(left: 260, right: 320, notes: notes);
      await _pump(tester, unbounded(controller), size: const Size(800, 700));
      final left = tester.getRect(_box('left pane')).width;
      final right = tester.getRect(_box('right pane')).width;
      expect(tester.getRect(_box('center')).width, closeTo(320, 1e-6));
      expect(left + right, closeTo(480, 1e-6));
      expect(left, lessThan(260));
      expect(notes.single, 0);
      expect(controller.leftWidth, 260);
    });

    testWidgets('a narrow window keeps left at its own '
        'minimum and narrows right before the center', (tester) async {
      await _pump(
        tester,
        const PageLayout(
          leftSide: PageSide(minWidth: 240),
          left: Text('left pane'),
          right: Text('right pane'),
          body: Text('center'),
        ),
        size: const Size(800, 700),
      );
      expect(tester.getRect(_box('left pane')).width, closeTo(240, 1e-6));
      expect(tester.getRect(_box('center')).width, closeTo(320, 1e-6));
      expect(tester.getRect(_box('right pane')).width, closeTo(240, 1e-6));
    });

    testWidgets('a large right width set from code never '
        'squeezes left under its minimum', (tester) async {
      final controller = _widths(right: 300);
      await _pump(
        tester,
        PageLayout(
          controller: controller,
          leftSide: const PageSide(minWidth: 200),
          left: const Text('left pane'),
          right: const Text('right pane'),
          body: const Text('center'),
        ),
        size: _desktop,
      );
      controller.rightWidth = 900;
      await tester.pump();
      expect(tester.getRect(_box('left pane')).width, closeTo(200, 1e-6));
      expect(tester.getRect(_box('center')).width, closeTo(320, 1e-6));
      expect(tester.getRect(_box('right pane')).width, closeTo(780, 1e-6));
      expect(controller.rightWidth, 900);
    });

    testWidgets("the side's width bounds clamp its Figma width", (
      tester,
    ) async {
      await _pump(
        tester,
        const PageLayout(
          leftSide: PageSide(maxWidth: 250),
          rightSide: PageSide(minWidth: 400),
          left: Text('left pane'),
          right: Text('right pane'),
          body: _OpenRight(),
        ),
        size: _desktop,
      );
      expect(tester.getRect(_box('left pane')).width, 250);
      expect(tester.getRect(_box('right pane')).width, 400);
    });

    testWidgets('a drag past the maximum stops there, and the '
        'controller notifies once, when the drag ends', (tester) async {
      final notes = [0];
      final controller = _widths(left: 240, notes: notes);
      await _pump(
        tester,
        _sides(right: false, controller: controller),
        size: _desktop,
      );
      final drag = await tester.startGesture(tester.getCenter(_dividers));
      for (var i = 0; i < 4; i++) {
        await drag.moveBy(const Offset(100, 0));
        await tester.pump();
      }
      expect(tester.getRect(_box('left pane')).width, closeTo(400, 1e-6));
      expect(notes.single, 0);
      await drag.up();
      await tester.pumpAndSettle();
      expect(notes.single, 1);
      expect(controller.leftWidth, closeTo(400, 1e-6));
      expect(tester.getRect(_box('left pane')).width, closeTo(400, 1e-6));
    });

    testWidgets('End takes the focused divider to the pane '
        'maximum and Home to its minimum, one notification per step', (
      tester,
    ) async {
      final notes = [0];
      final controller = _widths(left: 240, notes: notes);
      await _pump(
        tester,
        _sides(right: false, controller: controller),
        size: _desktop,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusLabel, startsWith('SplitLayout divider'));
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(tester.getRect(_box('left pane')).width, closeTo(400, 1e-6));
      expect(controller.leftWidth, closeTo(400, 1e-6));
      expect(notes.single, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(controller.leftWidth, closeTo(200, 1e-6));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(controller.leftWidth, closeTo(216, 1e-6));
      expect(tester.getRect(_box('left pane')).width, closeTo(216, 1e-6));
      expect(notes.single, 3);
    });

    for (final direction in TextDirection.values) {
      testWidgets('under ${direction.name} End takes either '
          "divider's side pane to its maximum and Home to its minimum, while "
          'the arrows move by screen direction', (tester) async {
        final controller = _widths(left: 240, right: 300);
        await _pump(
          tester,
          PageLayout(
            controller: controller,
            leftSide: const PageSide(minWidth: 200, maxWidth: 400),
            rightSide: const PageSide(minWidth: 200, maxWidth: 500),
            left: const Text('left pane'),
            right: const Text('right pane'),
            body: const Text('center'),
          ),
          size: _desktop,
          direction: direction,
        );
        final ltr = direction == TextDirection.ltr;
        // The arrow toward the center column on screen widens each pane.
        final towardCenterOfLeft = ltr
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
        final towardCenterOfRight = ltr
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight;
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pump();
        expect(controller.leftWidth, closeTo(400, 1e-6));
        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pump();
        expect(controller.leftWidth, closeTo(200, 1e-6));
        await tester.sendKeyEvent(towardCenterOfLeft);
        await tester.pump();
        expect(controller.leftWidth, closeTo(216, 1e-6));
        expect(tester.getRect(_box('left pane')).width, closeTo(216, 1e-6));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focusLabel, startsWith('SplitLayout divider'));
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pump();
        expect(controller.rightWidth, closeTo(500, 1e-6));
        expect(tester.getRect(_box('right pane')).width, closeTo(500, 1e-6));
        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pump();
        expect(controller.rightWidth, closeTo(200, 1e-6));
        await tester.sendKeyEvent(towardCenterOfRight);
        await tester.pump();
        expect(controller.rightWidth, closeTo(216, 1e-6));
        expect(tester.getRect(_box('right pane')).width, closeTo(216, 1e-6));
      });
    }

    testWidgets('a width set from code moves the pane and notifies '
        'once', (tester) async {
      final notes = [0];
      final controller = _widths(left: 240, notes: notes);
      await _pump(
        tester,
        _sides(right: false, controller: controller),
        size: _desktop,
      );
      controller.leftWidth = 320;
      await tester.pump();
      expect(tester.getRect(_box('left pane')).width, 320);
      expect(notes.single, 1);
    });

    testWidgets('a window narrower than the chosen width '
        'clamps only the drawn width and notifies nothing', (tester) async {
      final notes = [0];
      final controller = _widths(left: 380, notes: notes);
      await _pump(
        tester,
        _sides(right: false, controller: controller),
        size: _desktop,
      );
      expect(tester.getRect(_box('left pane')).width, 380);
      // A 640 px tablet leaves the pane 640 less the center's 320.
      _view(tester, const Size(640, 800));
      await tester.pumpAndSettle();
      expect(tester.getRect(_box('left pane')).width, closeTo(320, 1e-6));
      expect(controller.leftWidth, 380);
      expect(notes.single, 0);
      _view(tester, _desktop);
      await tester.pumpAndSettle();
      expect(tester.getRect(_box('left pane')).width, 380);
    });

    testWidgets('a settled width stays in pixels as the window resizes, '
        'never a share of it', (tester) async {
      final controller = _widths(left: 240);
      await _pump(
        tester,
        _sides(right: false, controller: controller),
        size: _desktop,
      );
      await tester.dragFrom(tester.getCenter(_dividers), const Offset(60, 0));
      await tester.pumpAndSettle();
      expect(controller.leftWidth, closeTo(300, 1e-6));
      _view(tester, _bigDesktop);
      await tester.pumpAndSettle();
      expect(tester.getRect(_box('left pane')).width, closeTo(300, 1e-6));
      controller.leftWidth = 260;
      await tester.pump();
      expect(tester.getRect(_box('left pane')).width, 260);
    });

    testWidgets('a drag of the right divider reports the right '
        'width', (tester) async {
      final notes = [0];
      final controller = _widths(right: 300, notes: notes);
      await _pump(
        tester,
        _sides(left: false, controller: controller),
        size: _desktop,
      );
      await tester.dragFrom(tester.getCenter(_dividers), const Offset(-100, 0));
      await tester.pumpAndSettle();
      expect(tester.getRect(_box('right pane')).width, closeTo(400, 1e-6));
      expect(controller.rightWidth, closeTo(400, 1e-6));
      expect(controller.leftWidth, isNull);
      expect(notes.single, 1);
    });

    testWidgets('under right-to-left text left sits at the '
        'right edge, and its divider moves by screen direction', (
      tester,
    ) async {
      final controller = _widths(left: 240);
      await _pump(
        tester,
        _sides(right: false, controller: controller),
        size: _desktop,
        direction: TextDirection.rtl,
      );
      expect(
        tester.getRect(_box('left pane')),
        const Rect.fromLTRB(1060, 0, 1300, 900),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(controller.leftWidth, closeTo(256, 1e-6));
      expect(tester.getRect(_box('left pane')).left, closeTo(1044, 1e-6));
    });

    testWidgets('a divider drag builds no slot again', (tester) async {
      var builds = 0;
      await _pump(
        tester,
        _sides(
          right: false,
          controller: _widths(left: 240),
          body: Builder(
            builder: (context) {
              builds++;
              return const Text('body');
            },
          ),
        ),
        size: _desktop,
      );
      final drag = await tester.startGesture(tester.getCenter(_dividers));
      for (var i = 0; i < 5; i++) {
        await drag.moveBy(const Offset(20, 0));
        await tester.pump();
      }
      await drag.up();
      await tester.pumpAndSettle();
      expect(tester.getRect(_box('left pane')).width, closeTo(340, 1e-6));
      expect(builds, 1);
    });

    testWidgets('with no divider builders each seam paints the side divider '
        "with its side's handle, and still reads as a slider", (tester) async {
      await _pump(
        tester,
        _sides(
          controller: _widths(left: 240, right: 300),
          leftSide: const PageSide(
            minWidth: 200,
            maxWidth: 400,
            dividerHandle: StratumSideDividerHandle.topBottom,
          ),
        ),
        size: _desktop,
      );
      expect(_dividers, findsNWidgets(2));
      expect(find.byType(StratumSideDivider), findsNWidgets(2));
      expect(
        tester.widget<StratumSideDivider>(_sideDivider(start: true)).handle,
        StratumSideDividerHandle.topBottom,
      );
      expect(
        tester.widget<StratumSideDivider>(_sideDivider(start: false)).handle,
        StratumSideDividerHandle.divider,
      );
      expect(
        tester.getSemantics(_dividers.first),
        isSemantics(label: 'Resize panes', isSlider: true),
      );
    });

    testWidgets('with no header, mainTop, or footer the default divider keeps '
        'its end pills out of the status bar and the home indicator', (
      tester,
    ) async {
      await _pump(
        tester,
        _sides(
          controller: _widths(left: 240, right: 300),
          leftSide: const PageSide(
            minWidth: 200,
            maxWidth: 400,
            dividerHandle: StratumSideDividerHandle.topBottom,
          ),
          rightSide: const PageSide(
            dividerHandle: StratumSideDividerHandle.topBottom,
          ),
        ),
        size: _desktop,
        media: (data) =>
            data.copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
      );
      for (final start in [true, false]) {
        final pills = find.descendant(
          of: _sideDivider(start: start),
          matching: find.byType(ContainerLayout),
        );
        expect(pills, findsNWidgets(2));
        expect(tester.getRect(pills.at(0)).top, 44);
        expect(tester.getRect(pills.at(1)).bottom, _desktop.height - 34);
      }
    });

    testWidgets('a divider builder replaces the side divider '
        'on its own side only', (tester) async {
      await _pump(
        tester,
        _sides(
          controller: _widths(left: 240, right: 300),
          leftDivider: (context, state) =>
              const ColoredBox(key: ValueKey('left'), color: Color(0xFF000000)),
        ),
        size: _desktop,
      );
      expect(find.byKey(const ValueKey('left')), findsOneWidget);
      expect(find.byType(StratumSideDivider), findsOneWidget);
      expect(
        tester.getCenter(find.byType(StratumSideDivider)).dx,
        closeTo(1000, 1e-6),
      );
    });

    testWidgets('a custom divider builder with a dividerLabel paints its box '
        'and the slider reads the label with a percent value', (tester) async {
      await _pump(
        tester,
        _sides(
          controller: _widths(left: 240, right: 300),
          leftDivider: (context, state) =>
              const ColoredBox(key: ValueKey('left'), color: Color(0xFF000000)),
          leftSide: const PageSide(
            minWidth: 200,
            maxWidth: 400,
            dividerLabel: 'Menu width',
          ),
        ),
        size: _desktop,
      );
      expect(find.byKey(const ValueKey('left')), findsOneWidget);
      final slider = tester.getSemantics(find.bySemanticsLabel('Menu width'));
      expect(slider, isSemantics(label: 'Menu width', isSlider: true));
      expect(slider.value, endsWith('%'));
    });

    testWidgets('a window shrinking to a phone and growing back mid-drag '
        'drops the drag with no exception, no notification, and the divider '
        'at rest', (tester) async {
      final notes = [0];
      final controller = _widths(left: 240, right: 300, notes: notes);
      await _pump(tester, _sides(controller: controller), size: _desktop);
      final drag = await tester.startGesture(
        tester.getCenter(_sideDivider(start: true)),
      );
      await drag.moveBy(const Offset(30, 0));
      await tester.pump();
      expect(
        tester.widget<StratumSideDivider>(_sideDivider(start: true)).state,
        const SplitDividerState(dragging: true),
      );
      _view(tester, _phone);
      await tester.pumpAndSettle();
      expect(find.byType(StratumSideDivider), findsNothing);
      await drag.up();
      _view(tester, _desktop);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(controller.leftWidth, 240);
      expect(notes.single, 0);
      expect(
        tester.widget<StratumSideDivider>(_sideDivider(start: true)).state,
        const SplitDividerState(),
      );
    });

    testWidgets('a hovered hide handle shows its pills again once the window '
        'grows back under the pointer', (tester) async {
      await _pump(
        tester,
        _sides(
          controller: _widths(left: 240, right: 300),
          leftSide: const PageSide(
            minWidth: 200,
            maxWidth: 400,
            dividerHandle: StratumSideDividerHandle.centerHide,
          ),
        ),
        size: _desktop,
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(240, 450));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(_pillOpacity(tester, _sideDivider(start: true)), 1);
      _view(tester, _phone);
      await tester.pumpAndSettle();
      _view(tester, _desktop);
      await tester.pumpAndSettle();
      await mouse.moveBy(const Offset(1, 0));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(_pillOpacity(tester, _sideDivider(start: true)), 1);
    });

    testWidgets("screen reader: a side's dividerLabel labels its divider "
        'slider, and null keeps the built-in label', (tester) async {
      await _pump(
        tester,
        _sides(
          controller: _widths(left: 240, right: 300),
          leftSide: const PageSide(
            minWidth: 200,
            maxWidth: 400,
            dividerLabel: 'Menu width',
          ),
        ),
        size: _desktop,
      );
      expect(find.bySemanticsLabel('Menu width'), findsOneWidget);
      expect(_dividers, findsOneWidget);
      final slider = tester.getSemantics(find.bySemanticsLabel('Menu width'));
      expect(slider, isSemantics(label: 'Menu width', isSlider: true));
      expect(slider.value, endsWith('%'));
    });

    testWidgets('the overlay right drawer paints no side divider, '
        'while the left seam paints one', (tester) async {
      await _pump(
        tester,
        _sides(overlay: true, controller: _widths(left: 240)),
        size: _desktop,
      );
      expect(find.byType(StratumSideDivider), findsOneWidget);
      await _openRight(tester);
      expect(find.byType(StratumSideDivider), findsOneWidget);
    });

    testWidgets('a horizontal SplitLayout passed as body paints the side '
        'divider by default', (tester) async {
      await _pump(
        tester,
        _sides(
          left: false,
          right: false,
          body: const SplitLayout(
            panes: [
              SplitPane(size: 200, child: Text('first')),
              SplitPane(flex: 1, child: Text('second')),
            ],
          ),
        ),
        size: _desktop,
      );
      expect(find.text('first'), findsOneWidget);
      expect(find.byType(StratumSideDivider), findsOneWidget);
    });

    testWidgets('target size: the default divider fills the platform minimum '
        'centered on the seam', (tester) async {
      await _pump(
        tester,
        _sides(controller: _widths(left: 240, right: 300)),
        size: _desktop,
      );
      final hit = TapTargetSize.minimumFor(defaultTargetPlatform).width;
      final left = _sideDivider(start: true);
      final right = _sideDivider(start: false);
      expect(tester.getCenter(left).dx, 240);
      expect(tester.getSize(left).width, hit);
      expect(tester.getCenter(right).dx, 1000);
      expect(tester.getSize(right).width, hit);
    });

    testWidgets('a hide-handle divider shows its pills while the pointer '
        'hovers it and paints none once the pointer leaves', (tester) async {
      await _pump(
        tester,
        _sides(
          controller: _widths(left: 240, right: 300),
          leftSide: const PageSide(
            minWidth: 200,
            maxWidth: 400,
            dividerHandle: StratumSideDividerHandle.centerHide,
          ),
        ),
        size: _desktop,
      );
      double pill() => _pillOpacity(tester, _sideDivider(start: true));
      expect(pill(), 0);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(240, 450));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(pill(), 1);
      await mouse.moveTo(const Offset(700, 450));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(pill(), 0);
    });

    testWidgets('keyboard and focus: Tab focus on a hide-handle divider shows '
        'its pills inside the focus ring', (tester) async {
      await _pump(
        tester,
        _sides(
          controller: _widths(left: 240, right: 300),
          leftSide: const PageSide(
            minWidth: 200,
            maxWidth: 400,
            dividerHandle: StratumSideDividerHandle.centerHide,
          ),
        ),
        size: _desktop,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final seam = _sideDivider(start: true);
      expect(tester.widget<StratumSideDivider>(seam).state.focused, isTrue);
      expect(_pillOpacity(tester, seam), 1);
    });

    testWidgets('the divider builders paint centered on the edge of the pane '
        'and the main column and hear the focused state', (tester) async {
      final states = <String, List<SplitDividerState>>{'left': [], 'right': []};
      SplitDividerBuilder line(String side) => (context, state) {
        states[side]!.add(state);
        return ColoredBox(key: ValueKey(side), color: const Color(0xFF000000));
      };
      await _pump(
        tester,
        _sides(
          controller: _widths(left: 240, right: 300),
          leftDivider: line('left'),
          rightDivider: line('right'),
        ),
        size: _desktop,
      );
      final hit = TapTargetSize.minimumFor(defaultTargetPlatform).width;
      expect(tester.getRect(_box('left pane')).right, 240);
      expect(tester.getRect(_box('Open right')).left, 240);
      expect(tester.getCenter(find.byKey(const ValueKey('left'))).dx, 240);
      expect(tester.getSize(find.byKey(const ValueKey('left'))).width, hit);
      expect(tester.getCenter(find.byKey(const ValueKey('right'))).dx, 1000);
      expect(states['left']!.last.focused, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(states['left']!.last.focused, isTrue);
      expect(states['right']!.last.focused, isFalse);
    });
  });

  group('PageDrawer side pane and overlay accessibility gate', () {
    const glyphs = Align(
      alignment: Alignment.topCenter,
      child: Text('right pane'),
    );

    testWidgets(
      'contrast and labels: the overlay drawer text passes contrast and its '
      'close button is labeled',
      (tester) async {
        await _pump(
          tester,
          _sides(overlay: true, rightPane: glyphs),
          size: _desktop,
          theme: defaultThemeSet.light,
        );
        await _openRight(tester);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      },
    );

    testWidgets(
      'keyboard and focus: Tab reaches the left divider after the left pane '
      'and shows its focus ring',
      (tester) async {
        await _pump(
          tester,
          _sides(right: false, controller: _widths(left: 240)),
          size: _desktop,
        );
        final idle = _ring(tester, _dividers);
        expect(idle.a, 0);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_focusLabel, startsWith('SplitLayout divider'));
        expect(_ring(tester, _dividers), isNot(isSameColorAs(idle)));
      },
    );

    testWidgets('keyboard and focus: Tab reaches the overlay drawer close '
        'button after the pane and shows its focus ring', (tester) async {
      await _pump(tester, _sides(overlay: true), size: _desktop);
      await _openRight(tester);
      final close = find.bySemanticsLabel('Close');
      final idle = _ring(tester, close);
      expect(idle.a, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(close),
        isSemantics(label: 'Close', isButton: true, isFocused: true),
      );
      expect(_ring(tester, close), isNot(isSameColorAs(idle)));
    });

    // The inline panes move only under the EndUser's drag or key, with no
    // animation; the overlay drawer slides in, so it carries the row.
    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets(
        'reduced motion: with $source reduced motion one frame after it '
        'opens the overlay drawer ${reduced ? 'shows' : 'still moves to'} '
        'its settled place',
        (tester) async {
          if (platform) {
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(reduceMotion: true);
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
          }
          Future<void> open() async {
            await _pump(
              tester,
              _sides(overlay: true),
              size: _desktop,
              media: app
                  ? (data) => data.copyWith(disableAnimations: true)
                  : null,
            );
            await tester.tap(find.text('Open right'));
          }

          await open();
          await tester.pumpAndSettle();
          final target = tester.getRect(_box('right pane'));
          await tester.pumpWidget(const SizedBox.shrink());
          await open();
          await tester.pump();
          final settled = rectMoreOrLessEquals(target);
          expect(
            tester.getRect(_box('right pane')),
            reduced ? settled : isNot(settled),
          );
        },
      );
    }

    testWidgets('text scale: at twice the text size the inline pane and the '
        'overlay drawer keep their widths and wrap with no overflow', (
      tester,
    ) async {
      await _pump(
        tester,
        _sides(
          overlay: true,
          controller: _widths(left: 240),
          rightPane: const Text('right pane with a long label that wraps'),
        ),
        size: _desktop,
        media: (data) => data.copyWith(textScaler: const TextScaler.linear(2)),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getRect(_box('left pane')).width, 240);
      await _openRight(tester);
      expect(tester.takeException(), isNull);
      expect(
        tester
            .getRect(
              find
                  .ancestor(
                    of: find.textContaining('long label'),
                    matching: find.byType(ContainerLayout),
                  )
                  .first,
            )
            .width,
        400,
      );
    });

    testWidgets('target size: each divider hit area spans the platform '
        'minimum centered on its seam', (tester) async {
      await _pump(
        tester,
        _sides(controller: _widths(left: 240, right: 300)),
        size: _desktop,
      );
      final centers = [
        for (var i = 0; i < 2; i++) tester.getCenter(_dividers.at(i)).dx,
      ]..sort();
      expect(centers, [240, 1000]);
      for (var i = 0; i < 2; i++) {
        expect(
          tester.getSize(_dividers.at(i)).width,
          TapTargetSize.minimumFor(defaultTargetPlatform).width,
        );
      }
    }, variant: TargetPlatformVariant.all());

    testWidgets('target size: the overlay drawer close button meets the '
        "platform's size", (tester) async {
      // Insets keep the button off the screen edge, which the guideline
      // skips.
      await _pump(
        tester,
        _sides(overlay: true),
        size: _desktop,
        media: (data) =>
            data.copyWith(padding: const EdgeInsets.only(top: 20, right: 20)),
      );
      await _openRight(tester);
      final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
      final close = tester.getSize(find.bySemanticsLabel('Close'));
      expect(close.width, greaterThanOrEqualTo(minimum.width));
      expect(close.height, greaterThanOrEqualTo(minimum.height));
      await expectLater(
        tester,
        meetsGuideline(MinimumTapTargetGuideline(size: minimum, link: '')),
      );
    }, variant: TargetPlatformVariant.all());

    testWidgets('screen reader: a divider reads as a slider valued by '
        "the left pane's share, with step actions, and turns focused", (
      tester,
    ) async {
      await _pump(
        tester,
        _sides(right: false, controller: _widths(left: 240)),
        size: _desktop,
      );
      expect(
        tester.getSemantics(_dividers),
        matchesSemantics(
          label: 'Resize panes',
          value: '18%',
          increasedValue: '20%',
          decreasedValue: '17%',
          isSlider: true,
          isFocusable: true,
          hasFocusAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        tester.getSemantics(_dividers),
        isSemantics(label: 'Resize panes', isSlider: true, isFocused: true),
      );
    });

    testWidgets('screen reader: the right divider reads as a slider '
        "valued by the right pane's share, and increase widens it", (
      tester,
    ) async {
      final controller = _widths(right: 300);
      await _pump(
        tester,
        _sides(left: false, controller: controller),
        size: _desktop,
      );
      expect(
        tester.getSemantics(_dividers),
        matchesSemantics(
          label: 'Resize panes',
          value: '23%',
          increasedValue: '24%',
          decreasedValue: '22%',
          isSlider: true,
          isFocusable: true,
          hasFocusAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      tester.semantics.increase(find.semantics.byLabel('Resize panes'));
      await tester.pump();
      expect(controller.rightWidth, closeTo(316, 1e-6));
      expect(tester.getRect(_box('right pane')).width, closeTo(316, 1e-6));
    });

    testWidgets('screen reader: the overlay drawer reads as a named '
        'screen with a labeled close button', (tester) async {
      await _pump(tester, _sides(overlay: true), size: _desktop);
      await _openRight(tester);
      expect(
        tester.getSemantics(_drawer),
        isSemantics(
          label: 'Navigation menu',
          scopesRoute: true,
          namesRoute: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Close')),
        matchesSemantics(
          label: 'Close',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
    });

    testWidgets('screen reader: in Thai the close button reads the '
        'Thai built-in label', (tester) async {
      tester.platformDispatcher.localeTestValue = const Locale('th');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      await _pump(tester, _sides(overlay: true), size: _desktop);
      await _openRight(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel('ปิด').last),
        isSemantics(label: 'ปิด', isButton: true),
      );
    });

    testWidgets('contrast in every theme: the overlay drawer text passes '
        'contrast in every bundled theme', (tester) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        await _pump(
          tester,
          KeyedSubtree(
            key: ObjectKey(theme),
            child: _sides(overlay: true, rightPane: glyphs),
          ),
          size: _desktop,
          theme: theme,
        );
        await _openRight(tester);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
    });

    testWidgets(
      'color-only meaning: under high contrast a focused divider shows the '
      'ring shape, and the overlay drawer its close icon and shadow',
      (tester) async {
        await _pump(
          tester,
          _sides(overlay: true, controller: _widths(left: 240)),
          size: _desktop,
          highContrast: true,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_ring(tester, _dividers).a, greaterThan(0));
        await _openRight(tester);
        expect(find.byIcon(PhosphorIconsRegular.x), findsOneWidget);
        expect(
          tester.widget<ContainerLayout>(_box('right pane')).style!.dropShadow,
          isNotEmpty,
        );
      },
    );

    testWidgets(
      'keyboard and focus: a key or a screen reader step resizes a pane with '
      'no drag',
      (tester) async {
        final notes = [0];
        final controller = _widths(left: 240, notes: notes);
        await _pump(
          tester,
          _sides(overlay: true, controller: controller),
          size: _desktop,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pump();
        expect(controller.leftWidth, closeTo(400, 1e-6));
        tester.semantics.decrease(find.semantics.byLabel('Resize panes'));
        await tester.pump();
        expect(controller.leftWidth, closeTo(384, 1e-6));
        expect(tester.getRect(_box('left pane')).width, closeTo(384, 1e-6));
        expect(notes.single, 2);
      },
    );

    testWidgets(
      'pointer and drag: a tap on the close button closes the overlay drawer',
      (tester) async {
        await _pump(tester, _sides(overlay: true), size: _desktop);
        await _openRight(tester);
        await tester.tap(find.bySemanticsLabel('Close'));
        await tester.pumpAndSettle();
        expect(find.text('right pane'), findsNothing);
      },
    );

    testWidgets('theme look: the overlay drawer fill follows the theme', (
      tester,
    ) async {
      Future<Color?> fill(StratumThemeData theme) async {
        await _pump(
          tester,
          KeyedSubtree(key: ObjectKey(theme), child: _sides(overlay: true)),
          size: _desktop,
          theme: theme,
        );
        await _openRight(tester);
        return tester
            .widget<ContainerLayout>(_box('right pane'))
            .style!
            .backgroundColor;
      }

      final light = await fill(defaultThemeSet.light);
      final dark = await fill(defaultThemeSet.dark!);
      expect(light, defaultThemeSet.light.color.background.defaults.normal);
      expect(dark, isNot(light));
    });

    testWidgets('custom style: a customStyle right fill restyles the overlay '
        'drawer, and its shadow keeps the theme default', (tester) async {
      const fill = Color(0xFF123456);
      await _pump(
        tester,
        _sides(
          overlay: true,
          style: const PageLayoutStyle(
            right: WidgetStyle(backgroundColor: fill),
          ),
        ),
        size: _desktop,
      );
      await _openRight(tester);
      final style = tester.widget<ContainerLayout>(_box('right pane')).style!;
      expect(style.backgroundColor, fill);
      expect(style.dropShadow, fakeTheme.shadow.level4);
    });
  });

  group('PageDrawer in a box smaller than the screen', () {
    testWidgets('the drawer is 80% of a box '
        'the insets narrow', (tester) async {
      await _pumpInBox(
        tester,
        _page(),
        inset: const EdgeInsets.only(right: 84),
      );
      await _openMenu(tester);
      expect(tester.getRect(_panel).width, moreOrLessEquals(305.6));
      expect(tester.getRect(_panel).left, 0);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('a page layout that fills the screen '
        'sizes its drawer by the screen', (tester) async {
      _view(tester, _duo);
      await tester.pumpWidget(
        _host(
          RepaintBoundary(
            key: _shot,
            child: ColoredBox(color: _behind, child: _page()),
          ),
        ),
      );
      await _openMenu(tester);

      final colors = await _pixels(tester, const [Offset(460, 500)]);

      expect(tester.getRect(_panel).width, 360);
      expect(colors.single, isNot(_behind));
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    final sides = <(String, PageSide)>[
      ('slide', const PageSide()),
      ('back', const PageSide(type: PageDrawerType.back)),
    ];
    final cases = [
      (
        name: 'right inset, start drawer',
        inset: const EdgeInsets.only(right: 84),
        direction: TextDirection.ltr,
        endDrawer: false,
        strip: 424.0,
        inner: 376.0,
      ),
      (
        name: 'left inset, end drawer',
        inset: const EdgeInsets.only(left: 84),
        direction: TextDirection.ltr,
        endDrawer: true,
        strip: 42.0,
        inner: 90.0,
      ),
      (
        name: 'left inset, RTL start drawer',
        inset: const EdgeInsets.only(left: 84),
        direction: TextDirection.rtl,
        endDrawer: false,
        strip: 42.0,
        inner: 90.0,
      ),
    ];
    for (final (type, side) in sides) {
      for (final c in cases) {
        testWidgets('nothing paints past the box: $type, '
            '${c.name}', (tester) async {
          final page = c.endDrawer
              ? _page(
                  right: const Text('end item'),
                  rightSide: side,
                  body: const _OpenRight(),
                )
              : _page(leftSide: side);
          await _pumpInBox(
            tester,
            page,
            inset: c.inset,
            direction: c.direction,
          );
          if (c.endDrawer) {
            await _openRight(tester);
          } else {
            await _openMenu(tester);
          }
          final strip = [
            for (final y in [100.0, 300.0, 500.0, 700.0, 900.0])
              Offset(c.strip, y),
          ];
          expect(await _pixels(tester, strip), everyElement(_behind));
          final inner = await _pixels(tester, [Offset(c.inner, 500)]);
          expect(inner.single, isNot(_behind));
        }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
      }
    }

    for (final type in [
      PageDrawerType.slide,
      PageDrawerType.back,
      PageDrawerType.front,
    ]) {
      testWidgets('a drawer as wide as '
          'the box keeps one Dismiss node, and it closes the drawer: $type', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _pumpInBox(
          tester,
          _page(leftSide: PageSide(type: type, minWidth: 400, maxWidth: 400)),
          inset: const EdgeInsets.only(right: 84),
        );
        await _openMenu(tester);
        expect(tester.getRect(_panel).width, 382);
        final dismiss = find.bySemanticsLabel('Dismiss');
        expect(dismiss, findsOneWidget);
        expect(
          tester.getSemantics(dismiss),
          isSemantics(label: 'Dismiss', hasTapAction: true, isHidden: false),
        );
        expect(tester.getRect(dismiss), const Rect.fromLTWH(0, 0, 382, 1000));
        tester.semantics.tap(find.semantics.byLabel('Dismiss'));
        await tester.pumpAndSettle();
        expect(_drawer, findsNothing);
        await _openMenu(tester);
        await tester.dragFrom(const Offset(200, 500), const Offset(-200, 0));
        await tester.pumpAndSettle();
        expect(_drawer, findsNothing);
        handle.dispose();
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    }

    testWidgets(
      'a drawer as wide as the box reads no '
      'Dismiss node on this platform, and Esc closes it',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpInBox(
          tester,
          _page(leftSide: const PageSide(minWidth: 400, maxWidth: 400)),
          inset: const EdgeInsets.only(right: 84),
        );
        await _openMenu(tester);
        expect(find.bySemanticsLabel('Dismiss'), findsNothing);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(_drawer, findsNothing);
        handle.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      }),
    );

    testWidgets('an overlay right drawer '
        'in a box narrower than 400 takes the box width and keeps its close '
        'button', (tester) async {
      _view(tester, _tablet);
      await tester.pumpWidget(
        _host(
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SizedBox(
              width: 360,
              child: _sides(overlay: true, left: false),
            ),
          ),
        ),
      );
      await _openRight(tester);
      expect(tester.getSize(_box('right pane')).width, 360);
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text('right pane'), findsNothing);
    });

    for (final type in [
      PageDrawerType.front,
      PageDrawerType.back,
      PageDrawerType.slide,
      PageDrawerType.permanent,
    ]) {
      testWidgets('the stage clips to the box only while a '
          'drawer shows: $type', (tester) async {
        await _pumpInBox(
          tester,
          _page(leftSide: PageSide(type: type)),
          inset: const EdgeInsets.only(right: 84),
        );
        expect(_stageClip(tester), Clip.none);
        await _openMenu(tester);
        expect(_stageClip(tester), Clip.hardEdge);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(_stageClip(tester), Clip.none);
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    }

    final edgeCases = <(String, TargetPlatform, PageSide)>[
      ('iOS slide', TargetPlatform.iOS, const PageSide()),
      (
        'iOS back',
        TargetPlatform.iOS,
        const PageSide(type: PageDrawerType.back),
      ),
      (
        'Android front',
        TargetPlatform.android,
        const PageSide(type: PageDrawerType.front),
      ),
    ];
    for (final (type, platform, side) in edgeCases) {
      Future<void> openInBox(WidgetTester tester) async {
        await _pumpInBox(
          tester,
          _page(leftSide: side),
          inset: const EdgeInsets.only(right: 84),
        );
        await _openMenu(tester);
      }

      testWidgets('pointer and drag: a tap on the scrim at '
          'the box edge closes the drawer: $type', (tester) async {
        await openInBox(tester);
        await tester.tapAt(const Offset(380, 500));
        await tester.pumpAndSettle();
        expect(_drawer, findsNothing);
      }, variant: TargetPlatformVariant.only(platform));

      testWidgets('a drag that starts on the scrim '
          'at the box edge closes the drawer: $type', (tester) async {
        await openInBox(tester);
        await tester.dragFrom(const Offset(380, 500), const Offset(-260, 0));
        await tester.pumpAndSettle();
        expect(_drawer, findsNothing);
      }, variant: TargetPlatformVariant.only(platform));

      testWidgets('a tap inside the open panel keeps the drawer open: '
          '$type', (tester) async {
        await openInBox(tester);
        await tester.tapAt(const Offset(150, 500));
        await tester.pumpAndSettle();
        expect(_drawer, findsOneWidget);
      }, variant: TargetPlatformVariant.only(platform));
    }

    const full = PageSide(minWidth: 400, maxWidth: 400);

    group('a drawer as wide as the box', () {
      Future<void> pumpFull(
        WidgetTester tester, {
        TextDirection direction = TextDirection.ltr,
        bool end = false,
        EdgeInsets padding = EdgeInsets.zero,
        Widget left = const Text('drawer item'),
      }) async {
        await _pump(
          tester,
          end
              ? _page(
                  right: const Text('end item'),
                  rightSide: full,
                  body: const _OpenRight(),
                )
              : _page(leftSide: full, left: left),
          direction: direction,
          media: (data) => data.copyWith(padding: padding),
        );
        if (end) {
          await _openRight(tester);
        } else {
          await _openMenu(tester);
        }
      }

      testWidgets('pointer and drag: a tap on the close button closes it, '
          'reports once, and returns focus', (tester) async {
        final changes = <PageDrawerSide?>[];
        await _pumpInBox(
          tester,
          _page(leftSide: full, changed: changes.add),
          inset: const EdgeInsets.only(right: 84),
        );
        final menu = Focus.of(tester.element(find.text('Menu')))
          ..requestFocus();
        await tester.pump();
        await _openMenu(tester);
        expect(find.bySemanticsLabel('Close'), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Close'));
        await tester.pumpAndSettle();
        expect(_drawer, findsNothing);
        expect(changes, [PageDrawerSide.left, null]);
        expect(FocusManager.instance.primaryFocus, menu);
      });

      testWidgets('the full-width close button sits away from the opening '
          'edge inside the far inset', (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpInBox(
          tester,
          _page(leftSide: full),
          inset: const EdgeInsets.only(right: 84),
        );
        await _openMenu(tester);
        final box = tester.getRect(find.bySemanticsLabel('Close'));
        expect(box.right, 382);
        expect(box.top, 0);
        handle.dispose();
      });

      final corners = [
        (
          name: 'left side in left-to-right text',
          direction: TextDirection.ltr,
          end: false,
          padding: const EdgeInsets.fromLTRB(0, 24, 40, 0),
        ),
        (
          name: 'left side in right-to-left text',
          direction: TextDirection.rtl,
          end: false,
          padding: const EdgeInsets.fromLTRB(30, 24, 0, 0),
        ),
        (
          name: 'right side in left-to-right text',
          direction: TextDirection.ltr,
          end: true,
          padding: const EdgeInsets.fromLTRB(30, 24, 0, 0),
        ),
        (
          name: 'right side in right-to-left text',
          direction: TextDirection.rtl,
          end: true,
          padding: const EdgeInsets.fromLTRB(0, 24, 40, 0),
        ),
      ];
      for (final c in corners) {
        testWidgets('the full-width close button sits away from the opening '
            'edge inside the far inset: ${c.name}', (tester) async {
          final handle = tester.ensureSemantics();
          await pumpFull(
            tester,
            direction: c.direction,
            end: c.end,
            padding: c.padding,
          );
          final box = tester.getRect(find.bySemanticsLabel('Close'));
          final toRight = c.padding.right > 0;
          if (toRight) {
            expect(box.right, 360 - c.padding.right);
          } else {
            expect(box.left, c.padding.left);
          }
          expect(box.top, 24);
          handle.dispose();
        });
      }

      testWidgets('keyboard and focus: Tab reaches the full-width close '
          'button after the drawer content', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpFull(
          tester,
          left: TextButton(onPressed: () {}, child: const Text('drawer item')),
        );
        final item = Focus.of(tester.element(find.text('drawer item')));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(FocusManager.instance.primaryFocus, item);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(
          tester.getSemantics(find.bySemanticsLabel('Close')),
          isSemantics(label: 'Close', isButton: true, isFocused: true),
        );
        handle.dispose();
      });

      testWidgets('screen reader: the full-width close button reads the '
          'built-in close label', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpFull(tester);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Close')),
          isSemantics(label: 'Close', isButton: true, hasTapAction: true),
        );
        handle.dispose();
      });

      testWidgets('screen reader: in Thai the full-width close button reads '
          'the Thai built-in label', (tester) async {
        tester.platformDispatcher.localeTestValue = const Locale('th');
        addTearDown(tester.platformDispatcher.clearLocaleTestValue);
        final handle = tester.ensureSemantics();
        await pumpFull(tester);
        expect(find.bySemanticsLabel('Close'), findsNothing);
        expect(
          tester.getSemantics(find.bySemanticsLabel('ปิด').last),
          isSemantics(label: 'ปิด', isButton: true),
        );
        handle.dispose();
      });

      testWidgets('target size: the full-width close button meets the '
          'platform size', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpFull(
          tester,
          padding: const EdgeInsets.only(top: 20, right: 20),
        );
        final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
        final close = tester.getSize(find.bySemanticsLabel('Close'));
        expect(close.width, greaterThanOrEqualTo(minimum.width));
        expect(close.height, greaterThanOrEqualTo(minimum.height));
        await expectLater(
          tester,
          meetsGuideline(MinimumTapTargetGuideline(size: minimum, link: '')),
        );
        handle.dispose();
      }, variant: TargetPlatformVariant.all());

      testWidgets('a drawer item keeps its state as the box crosses the '
          'full-width threshold, both ways', (tester) async {
        const item = _Counter();
        Widget page() => _page(
          leftSide: const PageSide(minWidth: 400, maxWidth: 400),
          left: item,
        );
        await _pump(tester, page());
        await _openMenu(tester);
        await tester.tap(find.byType(_Counter));
        await tester.pump();
        expect(find.text('count 1'), findsOneWidget);
        expect(find.bySemanticsLabel('Close'), findsOneWidget);

        tester.view.physicalSize = const Size(500, 780);
        await tester.pumpAndSettle();
        expect(find.text('count 1'), findsOneWidget);
        expect(find.bySemanticsLabel('Close'), findsNothing);

        tester.view.physicalSize = _phone;
        await tester.pumpAndSettle();
        expect(find.text('count 1'), findsOneWidget);
        expect(find.bySemanticsLabel('Close'), findsOneWidget);
      });

      testWidgets('text scale: at twice the text size the full-width close '
          'button keeps its size, its corner, and its tap', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(
          tester,
          _page(
            leftSide: full,
            left: const Text('drawer item with a long label that wraps'),
          ),
          media: (data) =>
              data.copyWith(textScaler: const TextScaler.linear(2)),
        );
        await _openMenu(tester);
        expect(tester.takeException(), isNull);
        final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
        final box = tester.getRect(find.bySemanticsLabel('Close'));
        expect(box.size.width, greaterThanOrEqualTo(minimum.width));
        expect(box.size.height, greaterThanOrEqualTo(minimum.height));
        expect(box.right, 360);
        expect(box.top, 0);
        await tester.tap(find.bySemanticsLabel('Close'));
        await tester.pumpAndSettle();
        expect(_drawer, findsNothing);
        handle.dispose();
      });

      testWidgets('a window that grows past the inline threshold closes an '
          'open full-width drawer and drops its close button', (tester) async {
        final handle = tester.ensureSemantics();
        final reports = <PageDrawerSide?>[];
        await _pump(tester, _page(leftSide: full, changed: reports.add));
        await _openMenu(tester);
        expect(find.bySemanticsLabel('Close'), findsOneWidget);
        _view(tester, _tablet);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(reports, [PageDrawerSide.left, null]);
        expect(_drawer, findsNothing);
        expect(find.bySemanticsLabel('Close'), findsNothing);
        handle.dispose();
      });

      testWidgets('the painted effect of a drawer item past the content box '
          'shows in the inset around it', (tester) async {
        const red = Color(0xFFFF0000);
        await _pump(
          tester,
          RepaintBoundary(
            key: _shot,
            child: _page(
              leftSide: full,
              left: Align(
                alignment: AlignmentDirectional.topStart,
                child: Transform.translate(
                  offset: const Offset(-12, 100),
                  child: const SizedBox(
                    width: 20,
                    height: 20,
                    child: ColoredBox(color: red),
                  ),
                ),
              ),
            ),
          ),
          media: (data) =>
              data.copyWith(padding: const EdgeInsets.only(left: 30)),
        );
        await _openMenu(tester);
        expect(await _pixels(tester, const [Offset(24, 110)]), [red]);
      });

      testWidgets('a drawer one pixel narrower than the box keeps its scrim '
          'and shows no close button', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(
          tester,
          _page(leftSide: const PageSide(minWidth: 359, maxWidth: 359)),
        );
        await _openMenu(tester);
        expect(find.bySemanticsLabel('Close'), findsNothing);
        await tester.tapAt(const Offset(359.5, 500));
        await tester.pumpAndSettle();
        expect(_drawer, findsNothing);
        handle.dispose();
      });

      testWidgets('a right overlay drawer as wide as the box puts its close '
          'button at the corner away from the end edge', (tester) async {
        final handle = tester.ensureSemantics();
        _view(tester, _tablet);
        await tester.pumpWidget(
          _host(
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SizedBox(
                width: 360,
                child: _sides(overlay: true, left: false),
              ),
            ),
          ),
        );
        await _openRight(tester);
        final box = tester.getRect(find.bySemanticsLabel('Close'));
        expect(tester.getSize(_box('right pane')).width, 360);
        expect(box.left, 640);
        expect(box.top, 0);
        handle.dispose();
      });
    });

    testWidgets('a drawer narrower than the box shows no built-in close '
        'button', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _page());
      await _openMenu(tester);
      expect(find.bySemanticsLabel('Close'), findsNothing);
      await tester.tapAt(const Offset(350, 500));
      await tester.pumpAndSettle();
      expect(_drawer, findsNothing);
      handle.dispose();
    });

    testWidgets('opening and closing a drawer in a box '
        'remounts no page slot', (tester) async {
      final made = [0];
      await _pumpInBox(
        tester,
        _sides(body: _Kept(made)),
        inset: const EdgeInsets.only(right: 84),
      );
      expect(find.text('right pane'), findsNothing);
      await _openRight(tester);
      expect(find.text('right pane'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('right pane'), findsNothing);
      expect(made.single, 1);
    });
  });

  group('PageDrawer and a scrolling page', () {
    testWidgets('keyboard and focus: scroll keys in an open drawer leave the '
        'page still', (tester) async {
      final page = pageController();
      await _pump(
        tester,
        PrimaryScrollController(
          controller: page,
          automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
          child: _page(
            left: TextButton(onPressed: () {}, child: const Text('in drawer')),
            body: const SingleChildScrollView(
              primary: true,
              child: Column(children: [_Menu(), SizedBox(height: 3000)]),
            ),
          ),
        ),
      );
      await _openMenu(tester);
      Focus.of(tester.element(find.text('in drawer'))).requestFocus();
      await tester.pump();

      await expectPageStill(tester, page);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets(
      'keyboard and focus: scroll keys in a page drawer opened inside '
      'a scrolling page leave it still',
      (tester) async {
        final page = pageController();
        _view(tester);
        await tester.pumpWidget(
          _app(
            scrollingPage(
              page,
              Navigator(
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) => _page(
                    leftSide: const PageSide(type: PageDrawerType.page),
                    left: TextButton(
                      onPressed: () {},
                      child: const Text('in drawer'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await _openMenu(tester);
        Focus.of(tester.element(find.text('in drawer'))).requestFocus();
        await tester.pump();

        await expectPageStill(tester, page);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  });
}
