import 'package:flutter/rendering.dart' show RenderClipRRect;
import 'package:flutter_stratum_ui/src/animations/shared_element/container_transform_route.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/drag_to_close.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scrim.dart';
import 'package:flutter_stratum_ui/src/extensions/reduce_motion_scope.dart'
    show ReduceMotionScope;
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../components/common/fakes/fake_stratum_theme.dart';

const _tag = 'item';
const _corners = BorderRadius.all(Radius.circular(16));
const _view = Rect.fromLTWH(0, 0, 800, 600);
const _sourceKey = ValueKey<String>('source');
const _pageKey = ValueKey<String>('page');
const _closeKey = ValueKey<String>('close');

final Finder _growing = find.byWidgetPredicate(
  (widget) => widget is SharedElementScreenView && widget.isGrowing,
);

Widget _app(
  GlobalKey<NavigatorState> navigator,
  Widget home, {
  bool reducesMotion = false,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  navigatorKey: navigator,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        child,
  ),
  builder: (context, child) {
    final app = StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: ThemeMode.light,
      child: Directionality(textDirection: TextDirection.ltr, child: child!),
    );
    return reducesMotion
        ? ReduceMotionScope(reduceMotion: true, child: app)
        : app;
  },
  home: home,
);

/// A page holding one tagged source box.
Widget _home({Object tag = _tag}) => Stack(
  children: [
    const ColoredBox(color: Color(0xFF0000FF)),
    Align(
      alignment: const Alignment(-0.6, -0.5),
      child: SizedBox(
        width: 120,
        height: 80,
        child: SharedElement(
          tag: tag,
          borderRadius: _corners,
          fit: BoxFit.cover,
          child: const ColoredBox(key: _sourceKey, color: Color(0xFFFF0000)),
        ),
      ),
    ),
  ],
);

Widget _page() => const ColoredBox(key: _pageKey, color: Color(0xFF00FF00));

ContainerTransformRoute<void> _route({
  DragToCloseDirection? direction = DragToCloseDirection.down,
  Widget? page,
}) => ContainerTransformRoute<void>(
  builder: (_) => page ?? _page(),
  sourceTag: _tag,
  dragToClose: direction,
);

AnimationStyle _slowOf(WidgetTester tester) =>
    StratumThemeApplication.maybeOf(tester.element(find.byKey(_sourceKey)))!
        .animation
        .slow;

/// Pumps the two frames after a pop: the first starts the flight, the second
/// makes the route tick for the first time past its start.
Future<void> _startFlight(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

/// The rect the page paints now.
Rect _pageRect(WidgetTester tester) => tester.getRect(find.byKey(_pageKey));

/// How far the page's center sits below the window's.
double _shift(WidgetTester tester) =>
    _pageRect(tester).center.dy - _view.center.dy;

/// Holds a finger on the page after a drag of [dy] in two moves.
Future<TestGesture> _hold(
  WidgetTester tester,
  double dy, {
  Offset? from,
  Finder? on,
}) async {
  final finger = await tester.startGesture(
    from ?? tester.getCenter(on ?? find.byKey(_pageKey)),
  );
  await finger.moveBy(Offset(0, dy / 2));
  await tester.pump();
  await finger.moveBy(Offset(0, dy / 2));
  await tester.pump();
  return finger;
}

RRect _clip(WidgetTester tester) {
  final render = tester.renderObject<RenderClipRRect>(
    find.descendant(of: _growing, matching: find.byType(ClipRRect)),
  );
  return render.clipper!.getClip(render.size);
}

void _expectClip(
  WidgetTester tester, {
  required Rect source,
  required Rect page,
  required double progress,
}) {
  final clip = _clip(tester);
  final expected = Rect.lerp(source, page, progress)!;
  expect(clip.left, closeTo(expected.left, 0.5));
  expect(clip.top, closeTo(expected.top, 0.5));
  expect(clip.right, closeTo(expected.right, 0.5));
  expect(clip.bottom, closeTo(expected.bottom, 0.5));
}

/// The page, where it is now, still holds the whole clip: no band of the
/// clip is left bare.
void _expectCovered(WidgetTester tester) {
  final clip = _clip(tester);
  final page = _pageRect(tester);
  expect(clip.left, greaterThanOrEqualTo(page.left - 0.5));
  expect(clip.top, greaterThanOrEqualTo(page.top - 0.5));
  expect(clip.right, lessThanOrEqualTo(page.right + 0.5));
  expect(clip.bottom, lessThanOrEqualTo(page.bottom + 0.5));
}

double _scrimValue(WidgetTester tester) =>
    tester.widget<Scrim>(find.byType(Scrim)).animation.value;

double _pageOpacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.ancestor(
        of: find.byKey(_pageKey),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

void main() {
  late GlobalKey<NavigatorState> navigator;

  setUp(() {
    SharedElementRegistry.instance.reset();
    navigator = GlobalKey<NavigatorState>();
  });

  Future<ContainerTransformRoute<void>> open(
    WidgetTester tester, {
    DragToCloseDirection? direction = DragToCloseDirection.down,
    Widget? page,
  }) async {
    final route = _route(direction: direction, page: page);
    navigator.currentState!.push(route);
    await tester.pumpAndSettle();
    return route;
  }

  testWidgets('pops with the close flight starting at the drag offset past '
      'the limit or on a fling', (tester) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final source = tester.getRect(find.byKey(_sourceKey));
    final level = _slowOf(tester);
    final releases = <Future<void> Function()>[
      () => tester.drag(find.byKey(_pageKey), const Offset(0, 220)),
      () => tester.fling(find.byKey(_pageKey), const Offset(0, 80), 1500),
    ];

    for (final release in releases) {
      final route = await open(tester);
      await release();
      await tester.pump();
      final dragged = _pageRect(tester);
      expect(dragged.top, greaterThan(0));

      await _startFlight(tester);

      expect(route.animation!.status, AnimationStatus.reverse);
      expect(_growing, findsOneWidget);
      _expectClip(
        tester,
        source: source,
        page: dragged,
        progress: level.curve!.transform(route.animation!.value),
      );
      _expectCovered(tester);

      await tester.pump(level.duration! * 0.3);
      _expectClip(
        tester,
        source: source,
        page: dragged,
        progress: level.curve!.transform(route.animation!.value),
      );
      _expectCovered(tester);
      expect(_pageRect(tester).top, lessThan(dragged.top));

      await tester.pumpAndSettle();
      expect(find.byKey(_pageKey), findsNothing);
    }
  });

  testWidgets('moves the content with the finger and fades the ground with '
      'the distance', (tester) async {
    await tester.pumpWidget(_app(navigator, _home()));
    await open(tester);
    expect(_scrimValue(tester), 1);

    final finger = await _hold(tester, 120);

    final shift = _shift(tester);
    expect(shift, allOf(greaterThan(50), lessThanOrEqualTo(120)));
    expect(_scrimValue(tester), closeTo(1 - shift / _view.height, 0.001));

    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('springs home and restores ground opacity on a short release', (
    tester,
  ) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final route = await open(tester);
    final finger = await _hold(tester, 100);
    expect(_shift(tester), greaterThan(30));

    await finger.up();
    await tester.pumpAndSettle();

    expect(route.isCurrent, isTrue);
    expect(_pageRect(tester), _view);
    expect(_scrimValue(tester), 1);
  });

  testWidgets('drags a scrollable page only while scrolled to the top', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(navigator, _home()));
    await open(
      tester,
      page: ListView(
        key: _pageKey,
        controller: controller,
        physics: const ClampingScrollPhysics(),
        children: [
          for (var i = 0; i < 30; i++) SizedBox(height: 100, child: Text('$i')),
        ],
      ),
    );

    var finger = await _hold(tester, 120);
    expect(_shift(tester), greaterThan(50));
    await finger.up();
    await tester.pumpAndSettle();
    expect(_shift(tester), 0);

    controller.jumpTo(500);
    await tester.pump();
    finger = await _hold(tester, 120);
    expect(_shift(tester), 0);
    expect(controller.offset, lessThan(500));
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('drags a bouncing scrollable page only while scrolled to the '
      'top', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(navigator, _home()));
    final route = await open(
      tester,
      page: ListView(
        key: _pageKey,
        controller: controller,
        children: [
          for (var i = 0; i < 30; i++) SizedBox(height: 100, child: Text('$i')),
        ],
      ),
    );

    var finger = await _hold(tester, 120);
    expect(_shift(tester), greaterThan(20));
    await finger.up();
    await tester.pumpAndSettle();
    expect(route.isCurrent, isTrue);
    expect(_shift(tester), 0);

    controller.jumpTo(500);
    await tester.pump();
    finger = await _hold(tester, 120);
    expect(_shift(tester), 0);
    await finger.up();
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('shrinks a container page with the distance', (tester) async {
    await tester.pumpWidget(_app(navigator, _home()));
    await open(tester);
    expect(_pageRect(tester).width, _view.width);

    final finger = await _hold(tester, 120);

    final rect = _pageRect(tester);
    expect(rect.width, lessThan(_view.width));
    expect(
      rect.width / _view.width,
      closeTo(rect.height / _view.height, 0.001),
    );

    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('moves a plain page that places the widget itself, at its size, '
      'and pops it past the limit', (tester) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final route = PageRouteBuilder<void>(
      pageBuilder: (context, _, _) => DragToClose(child: _page()),
    );
    navigator.currentState!.push(route);
    await tester.pumpAndSettle();

    final finger = await _hold(tester, 60);

    expect(_shift(tester), greaterThan(30));
    expect(_pageRect(tester).size, _view.size);

    await finger.up();
    await tester.pumpAndSettle();
    expect(route.isCurrent, isTrue);

    await tester.drag(find.byKey(_pageKey), const Offset(0, 220));
    await tester.pumpAndSettle();
    expect(find.byKey(_pageKey), findsNothing);
  });

  testWidgets('starts an element flight at the rect its destination was '
      'dragged to', (tester) async {
    const destinationKey = ValueKey<String>('destination');
    await tester.pumpWidget(_app(navigator, _home()));
    final source = tester.getRect(find.byKey(_sourceKey));
    navigator.currentState!.push(
      PageRouteBuilder<void>(
        pageBuilder: (context, _, _) => const DragToClose(
          child: ColoredBox(
            key: _pageKey,
            color: Color(0xFF00FF00),
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 400,
                height: 300,
                child: SharedElement(
                  tag: _tag,
                  borderRadius: _corners,
                  fit: BoxFit.cover,
                  child: ColoredBox(
                    key: destinationKey,
                    color: Color(0xFFFF0000),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byKey(_pageKey), const Offset(0, 220));
    await tester.pump();
    final dragged = tester.getRect(find.byKey(destinationKey));
    await tester.pump(const Duration(milliseconds: 20));

    final view = find.byType(SharedElementFlightView);
    expect(view, findsOneWidget);
    final progress = tester.widget<SharedElementFlightView>(view).progress;
    final clip = tester.getRect(
      find.descendant(of: view, matching: find.byType(ClipRRect)),
    );
    final expected = Rect.lerp(source, dragged, progress.value)!;
    expect(dragged.top, greaterThan(100));
    expect(progress.value, greaterThan(0.8));
    expect(clip.left, closeTo(expected.left, 1));
    expect(clip.top, closeTo(expected.top, 1));
    expect(clip.right, closeTo(expected.right, 1));
    expect(clip.bottom, closeTo(expected.bottom, 1));

    await tester.pumpAndSettle();
  });

  testWidgets('does not drag a page that leaves drag-to-close off', (
    tester,
  ) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final route = await open(tester, direction: null);

    await tester.drag(find.byKey(_pageKey), const Offset(0, 220));
    await tester.pump();

    expect(_pageRect(tester), _view);
    expect(route.isCurrent, isTrue);
    expect(route.animation!.status, AnimationStatus.completed);
  });

  testWidgets('closes by a drag in each direction the page allows', (
    tester,
  ) async {
    await tester.pumpWidget(_app(navigator, _home()));
    const cases = [
      (DragToCloseDirection.down, 220.0, true),
      (DragToCloseDirection.down, -220.0, false),
      (DragToCloseDirection.up, -220.0, true),
      (DragToCloseDirection.up, 220.0, false),
      (DragToCloseDirection.both, 220.0, true),
      (DragToCloseDirection.both, -220.0, true),
    ];

    for (final (direction, dy, closes) in cases) {
      final route = await open(tester, direction: direction);

      await tester.drag(find.byKey(_pageKey), Offset(0, dy));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        route.animation!.status == AnimationStatus.reverse,
        closes,
        reason: '$direction by $dy',
      );
      await tester.pumpAndSettle();
      if (!closes) {
        expect(_pageRect(tester), _view);
        navigator.currentState!.pop();
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('fades the dragged content out with its offset kept when '
      'nothing pairs', (tester) async {
    await tester.pumpWidget(_app(navigator, _home(tag: 'other')));
    await open(tester);

    await tester.drag(find.byKey(_pageKey), const Offset(0, 220));
    await tester.pump();
    final dragged = _pageRect(tester);
    await _startFlight(tester);

    expect(_growing, findsNothing);
    expect(_pageRect(tester), dragged);
    expect(_pageOpacity(tester), inExclusiveRange(0, 1));
    expect(_scrimValue(tester), lessThan(1 - dragged.top / _view.height));

    await tester.pumpAndSettle();
    expect(find.byKey(_pageKey), findsNothing);
  });

  testWidgets("pointer and drag: closes along the flight from the page's own "
      'close button, and draws no button of its own', (tester) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final source = tester.getRect(find.byKey(_sourceKey));
    final level = _slowOf(tester);
    final route = await open(
      tester,
      page: ColoredBox(
        key: _pageKey,
        color: const Color(0xFF00FF00),
        child: Align(
          alignment: Alignment.topRight,
          child: GestureDetector(
            key: _closeKey,
            behavior: HitTestBehavior.opaque,
            onTap: () => navigator.currentState!.pop(),
            child: const SizedBox(width: 48, height: 48),
          ),
        ),
      ),
    );
    final inside = find.descendant(
      of: find.byType(DragToClose),
      matching: find.byType(GestureDetector),
    );
    expect(inside, findsOneWidget);
    expect(
      find.descendant(of: inside, matching: find.byType(Icon)),
      findsNothing,
    );

    await tester.tap(find.byKey(_closeKey));
    await _startFlight(tester);

    expect(_growing, findsOneWidget);
    _expectClip(
      tester,
      source: source,
      page: _view,
      progress: level.curve!.transform(route.animation!.value),
    );
    await tester.pumpAndSettle();
  });

  Widget scrolling({bool clamps = true}) => ListView(
    key: _pageKey,
    physics: clamps ? const ClampingScrollPhysics() : null,
    children: [
      for (var i = 0; i < 30; i++) SizedBox(height: 100, child: Text('$i')),
    ],
  );

  testWidgets('does not pull a scrollable page whose isEnabled says no', (
    tester,
  ) async {
    await tester.pumpWidget(_app(navigator, _home()));
    navigator.currentState!.push(
      PageRouteBuilder<void>(
        pageBuilder: (context, _, _) =>
            DragToClose(isEnabled: () => false, child: scrolling()),
      ),
    );
    await tester.pumpAndSettle();

    final finger = await _hold(tester, 120);

    expect(_shift(tester), 0);
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.byKey(_pageKey), findsOneWidget);
  });

  testWidgets('does not pull a scrollable page while its route is opening', (
    tester,
  ) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final level = _slowOf(tester);
    final route = _route(page: scrolling());
    navigator.currentState!.push(route);
    await tester.pump();
    await tester.pump(level.duration! * 0.9);
    expect(route.animation!.status, AnimationStatus.forward);

    final finger = await _hold(tester, 120);

    expect(_shift(tester), 0);
    await finger.up();
    await tester.pumpAndSettle();
    expect(route.isCurrent, isTrue);
  });

  testWidgets('moves a page once when the route and the page both place '
      'drag-to-close', (tester) async {
    await tester.pumpWidget(_app(navigator, _home()));
    await open(tester, page: scrolling());
    var finger = await _hold(tester, 120);
    final single = _shift(tester);
    await finger.up();
    await tester.pumpAndSettle();
    expect(single, greaterThan(50));
    navigator.currentState!.pop();
    await tester.pumpAndSettle();

    await open(tester, page: DragToClose(child: _page()));
    finger = await _hold(tester, 120);
    expect(_shift(tester), closeTo(120, 0.5));
    await finger.up();
    await tester.pumpAndSettle();
    navigator.currentState!.pop();
    await tester.pumpAndSettle();

    await open(tester, page: DragToClose(child: scrolling()));
    finger = await _hold(tester, 120);
    expect(_shift(tester), closeTo(single, 0.5));
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('settles a pull back when its finger is cancelled past the '
      'limit', (tester) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final route = await open(tester, page: scrolling());
    final finger = await _hold(tester, 260);
    expect(_shift(tester), greaterThan(100));

    await finger.cancel();
    await tester.pumpAndSettle();

    expect(route.isCurrent, isTrue);
    expect(_shift(tester), 0);
  });

  testWidgets("keeps a pull when a second finger's lift is not the pulling "
      "finger's", (tester) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final route = await open(tester, page: scrolling());
    final finger = await _hold(tester, 60);
    final pulled = _shift(tester);
    expect(pulled, greaterThan(20));

    final other = await tester.startGesture(const Offset(700, 100), pointer: 7);
    await other.up();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(_shift(tester), closeTo(pulled, 0.5));
    await finger.up();
    await tester.pumpAndSettle();
    expect(route.isCurrent, isTrue);
    expect(_shift(tester), 0);
  });

  testWidgets('settles the page back when a PopScope keeps its route', (
    tester,
  ) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final route = await open(
      tester,
      page: PopScope(canPop: false, child: _page()),
    );

    await tester.drag(find.byKey(_pageKey), const Offset(0, 220));
    await tester.pumpAndSettle();

    expect(route.isCurrent, isTrue);
    expect(_pageRect(tester), _view);
    expect(_scrimValue(tester), 1);
  });

  testWidgets('reduced motion: settles at once', (tester) async {
    await tester.pumpWidget(_app(navigator, _home(), reducesMotion: true));
    await open(tester);
    final finger = await _hold(tester, 60);
    expect(_shift(tester), greaterThan(30));

    await finger.up();
    await tester.pump();

    expect(_shift(tester), 0);
    expect(_scrimValue(tester), 1);
  });

  testWidgets('ends a settle cleanly when its route goes away', (tester) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final route = await open(tester);
    final finger = await _hold(tester, 60);
    await finger.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(_shift(tester), greaterThan(0));

    navigator.currentState!.removeRoute(route);
    await tester.pumpAndSettle();

    expect(find.byKey(_pageKey), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settles instead of closing when a pull ends after isEnabled '
      'turned off', (tester) async {
    var isEnabled = true;
    await tester.pumpWidget(_app(navigator, _home()));
    final route = PageRouteBuilder<void>(
      pageBuilder: (context, _, _) =>
          DragToClose(isEnabled: () => isEnabled, child: scrolling()),
    );
    navigator.currentState!.push(route);
    await tester.pumpAndSettle();
    final finger = await _hold(tester, 260);
    expect(_shift(tester), greaterThan(100));

    isEnabled = false;
    await finger.up();
    await tester.pumpAndSettle();

    expect(route.isCurrent, isTrue);
    expect(_shift(tester), 0);
  });

  testWidgets('settles back when the dragging pointer is cancelled past the '
      'limit', (tester) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final route = await open(tester);
    final finger = await _hold(tester, 260);
    expect(_shift(tester), greaterThan(100));

    await finger.cancel();
    await tester.pumpAndSettle();

    expect(route.isCurrent, isTrue);
    expect(_shift(tester), 0);
  });

  testWidgets('returns the page home when a scroll starts during its settle', (
    tester,
  ) async {
    await tester.pumpWidget(_app(navigator, _home()));
    await open(tester, page: scrolling());
    final pull = await _hold(tester, 60);
    await pull.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(_shift(tester), greaterThan(0));

    final scroll = await tester.startGesture(const Offset(400, 300));
    await scroll.moveBy(const Offset(0, -80));
    await tester.pump();
    await scroll.up();
    await tester.pumpAndSettle();

    expect(_shift(tester), 0);
  });

  testWidgets('settles instead of closing when a drag ends after isEnabled '
      'turned off', (tester) async {
    var isEnabled = true;
    await tester.pumpWidget(_app(navigator, _home()));
    final route = PageRouteBuilder<void>(
      pageBuilder: (context, _, _) =>
          DragToClose(isEnabled: () => isEnabled, child: _page()),
    );
    navigator.currentState!.push(route);
    await tester.pumpAndSettle();
    final finger = await _hold(tester, 260);
    expect(_shift(tester), greaterThan(100));

    isEnabled = false;
    await finger.up();
    await tester.pumpAndSettle();

    expect(route.isCurrent, isTrue);
    expect(_shift(tester), 0);
  });

  testWidgets('pops nothing when a drag ends under a route pushed above its '
      'page', (tester) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final route = PageRouteBuilder<void>(
      pageBuilder: (context, _, _) => DragToClose(child: _page()),
    );
    navigator.currentState!.push(route);
    await tester.pumpAndSettle();
    final finger = await _hold(tester, 260);
    final above = PageRouteBuilder<void>(
      opaque: false,
      pageBuilder: (context, _, _) => const SizedBox(),
    );
    navigator.currentState!.push(above);
    await tester.pumpAndSettle();

    await finger.up();
    await tester.pumpAndSettle();

    expect(above.isCurrent, isTrue);
    expect(route.isActive, isTrue);
  });

  testWidgets('leaves the route below alone when a drag ends after a page '
      'list removed its page', (tester) async {
    const middleKey = ValueKey<String>('middle');
    Widget app(List<Page<Object?>> pages) => MaterialApp(
      builder: (context, _) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: Navigator(pages: pages, onDidRemovePage: (_) {}),
      ),
    );
    final below = <Page<Object?>>[
      MaterialPage<void>(key: const ValueKey('home'), child: _home()),
      const MaterialPage<void>(
        key: ValueKey('middle'),
        child: ColoredBox(key: middleKey, color: Color(0xFF123456)),
      ),
    ];
    await tester.pumpWidget(
      app([
        ...below,
        MaterialPage<void>(
          key: const ValueKey('top'),
          child: DragToClose(child: _page()),
        ),
      ]),
    );
    await tester.pumpAndSettle();
    final finger = await _hold(tester, 260);
    expect(_shift(tester), greaterThan(100));

    await tester.pumpWidget(app(below));
    await tester.pump();
    await finger.up();
    await tester.pumpAndSettle();

    expect(find.byKey(middleKey), findsOneWidget);
  });

  testWidgets('moves the page under a drag without painting the page again', (
    tester,
  ) async {
    final painter = _CountingPainter();
    await tester.pumpWidget(_app(navigator, _home()));
    navigator.currentState!.push(
      PageRouteBuilder<void>(
        pageBuilder: (context, _, _) => DragToClose(
          child: CustomPaint(
            key: _pageKey,
            painter: painter,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final finger = await _hold(tester, 40);
    final paints = painter.paints;
    await finger.moveBy(const Offset(0, 20));
    await tester.pump();
    await finger.moveBy(const Offset(0, 20));
    await tester.pump();

    expect(_shift(tester), greaterThan(50));
    expect(painter.paints, paints);
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('settles home at full size and full ground when the window '
      'shrinks to no height during a settle', (tester) async {
    final pose = DragToClosePose();
    addTearDown(pose.dispose);
    final height = ValueNotifier<double>(600);
    addTearDown(height.dispose);
    await tester.pumpWidget(
      _app(
        navigator,
        DragToCloseScope(
          pose: pose,
          child: ValueListenableBuilder<double>(
            valueListenable: height,
            builder: (_, value, _) => Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: double.infinity,
                height: value,
                child: DragToClose(child: _page()),
              ),
            ),
          ),
        ),
      ),
    );

    final finger = await _hold(tester, 60);
    expect(pose.offset, greaterThan(0));
    await finger.up();
    await tester.pump();
    height.value = 0;
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(pose.offset, 0);
    expect(pose.ground, 1);
    expect(pose.scale, 1);
  });

  group('the back swipe on iOS', () {
    testWidgets('takes a horizontal drag from the leading edge and leaves the '
        'page where it is', (tester) async {
      await tester.pumpWidget(_app(navigator, _home()));
      final route = await open(tester);

      final finger = await tester.startGesture(const Offset(5, 300));
      await finger.moveBy(const Offset(200, 0));
      await tester.pump();
      await tester.pump();
      await finger.moveBy(const Offset(100, 0));
      await tester.pump();

      expect(navigator.currentState!.userGestureInProgress, isTrue);
      expect(route.animation!.value, lessThan(1));
      expect(_shift(tester), 0);
      expect(_pageRect(tester).size, _view.size);

      await finger.up();
      await tester.pumpAndSettle();
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('leaves a vertical drag from the leading edge to the pull', (
      tester,
    ) async {
      await tester.pumpWidget(_app(navigator, _home()));
      final route = await open(tester);

      final finger = await _hold(tester, 120, from: const Offset(5, 300));

      expect(navigator.currentState!.userGestureInProgress, isFalse);
      expect(route.animation!.value, 1);
      expect(_shift(tester), greaterThan(50));

      await finger.up();
      await tester.pumpAndSettle();
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });
}

/// Counts how many times the page it paints was painted.
class _CountingPainter extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) {
    paints++;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF00FF00),
    );
  }

  @override
  bool shouldRepaint(_CountingPainter oldDelegate) => false;
}
