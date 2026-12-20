import 'package:flutter/rendering.dart' show RenderClipRRect;
import 'package:flutter_stratum_ui/src/animations/shared_element/container_transform_route.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scrim.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/extensions/reduce_motion_scope.dart'
    show ReduceMotionScope;
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../components/common/fakes/fake_stratum_theme.dart';

const _tag = 'item';
const _corners = BorderRadius.all(Radius.circular(16));
const _view = Rect.fromLTWH(0, 0, 800, 600);
const _sourceKey = ValueKey<String>('source');
const _pageKey = ValueKey<String>('page');

/// The views of the container pages, growing or not.
final Finder _screen = find.byType(SharedElementScreenView);

/// The one view whose clip a flight drives now.
final Finder _growing = find.byWidgetPredicate(
  (widget) => widget is SharedElementScreenView && widget.isGrowing,
);

Widget _app(
  GlobalKey<NavigatorState> navigator,
  Widget home, {
  bool reducesMotion = false,
  ThemeMode mode = ThemeMode.light,
  StratumThemeSet? themes,
  bool slidesBelow = false,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  navigatorKey: navigator,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
    transitionsBuilder: slidesBelow ? _slidesOut : _noTransition,
  ),
  builder: (context, child) {
    Widget app = StratumThemeApplication(
      themes: themes ?? defaultThemeSet,
      themeMode: mode,
      child: Directionality(textDirection: TextDirection.ltr, child: child!),
    );
    if (reducesMotion) app = ReduceMotionScope(reduceMotion: true, child: app);
    return app;
  },
  home: home,
);

Widget _noTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) => child;

/// A page that slides out by the secondary animation of the route above, as a
/// page that follows the route over it does.
Widget _slidesOut(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) => SlideTransition(
  position: secondaryAnimation.drive(
    Tween(begin: Offset.zero, end: const Offset(-1, 0)),
  ),
  child: child,
);

/// A page list entry whose route slides out under the route over it.
class _SlidingPage extends Page<void> {
  const new(this.child) : super(key: const ValueKey('sliding'));

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => PageRouteBuilder<void>(
    settings: this,
    pageBuilder: (context, _, _) => child,
    transitionsBuilder: _slidesOut,
  );
}

/// A navigator over a page list, as a declarative router builds it.
Widget _pagesApp(
  List<Page<Object?>> pages, {
  ThemeMode mode = ThemeMode.light,
}) => MaterialApp(
  builder: (context, _) => StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: mode,
    child: Navigator(pages: pages, onDidRemovePage: (_) {}),
  ),
);

/// A page holding one tagged source box at [alignment].
Widget _home({
  Object tag = _tag,
  Alignment alignment = const Alignment(-0.6, -0.5),
  ValueKey<String>? key,
}) => Stack(
  children: [
    const ColoredBox(key: ValueKey('lower'), color: Color(0xFF0000FF)),
    Align(
      alignment: alignment,
      child: SizedBox(
        width: 120,
        height: 80,
        child: SharedElement(
          tag: tag,
          borderRadius: _corners,
          fit: BoxFit.cover,
          child: ColoredBox(
            key: key ?? _sourceKey,
            color: const Color(0xFFFF0000),
          ),
        ),
      ),
    ),
  ],
);

Widget _page() => const ColoredBox(key: _pageKey, color: Color(0xFF00FF00));

ContainerTransformRoute<void> _route({
  Object tag = _tag,
  AnimationStyle? motion,
  Widget? page,
}) => ContainerTransformRoute<void>(
  builder: (_) => page ?? _page(),
  sourceTag: tag,
  motion: motion,
);

ContainerTransformPage<void> _pageOf(
  Object tag, {
  AnimationStyle? motion,
  Widget? child,
}) => ContainerTransformPage<void>(
  key: const ValueKey('container'),
  sourceTag: tag,
  motion: motion,
  child: child ?? _page(),
);

const _homePage = MaterialPage<void>(
  key: ValueKey('homePage'),
  child: SizedBox.expand(),
);

AnimationStyle _slowOf(WidgetTester tester) =>
    StratumThemeApplication.maybeOf(tester.element(find.byKey(_sourceKey)))!
        .animation
        .slow;

/// Pumps the two frames after a push or pop: the first starts the flight, the
/// second makes the route tick for the first time past its start.
Future<void> _startFlight(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

/// The clip the growing view draws, in the page's own space.
RRect _clip(WidgetTester tester) {
  final render = tester.renderObject<RenderClipRRect>(
    find.descendant(of: _growing, matching: find.byType(ClipRRect)),
  );
  return render.clipper!.getClip(render.size);
}

void _expectClip(
  WidgetTester tester, {
  required Rect source,
  required double progress,
}) {
  final clip = _clip(tester);
  final expected = Rect.lerp(source, _view, progress)!;
  expect(clip.left, closeTo(expected.left, 0.01));
  expect(clip.top, closeTo(expected.top, 0.01));
  expect(clip.right, closeTo(expected.right, 0.01));
  expect(clip.bottom, closeTo(expected.bottom, 0.01));
  expect(clip.tlRadiusX, closeTo(_corners.topLeft.x * (1 - progress), 0.01));
}

/// How opaque the page paints now.
double _pageOpacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.ancestor(
        of: find.byKey(_pageKey),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

/// The color the scrim's box paints now.
Color? _scrimColor(WidgetTester tester) => tester
    .widget<ContainerLayout>(
      find.descendant(
        of: find.byType(Scrim),
        matching: find.byType(ContainerLayout),
      ),
    )
    .style
    ?.backgroundColor;

Color _scrimToken(WidgetTester tester) {
  final theme = tester.element(find.byType(Scrim)).theme;
  final color = theme.color.background.defaults.normalInverse;
  return color.withValues(alpha: color.a * theme.data.opacity.scrim);
}

void main() {
  late GlobalKey<NavigatorState> navigator;

  setUp(() {
    SharedElementRegistry.instance.reset();
    navigator = GlobalKey<NavigatorState>();
  });

  testWidgets('lerps the clip from the source rect to the page rect on push '
      'and back on pop', (tester) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final source = tester.getRect(find.byKey(_sourceKey));
    final level = _slowOf(tester);
    final route = _route();

    navigator.currentState!.push(route);
    await _startFlight(tester);

    expect(_growing, findsOneWidget);
    expect(route.animation!.value, inExclusiveRange(0, 1));
    _expectClip(
      tester,
      source: source,
      progress: level.curve!.transform(route.animation!.value),
    );

    await tester.pump(level.duration! * 0.3);
    _expectClip(
      tester,
      source: source,
      progress: level.curve!.transform(route.animation!.value),
    );

    await tester.pumpAndSettle();
    expect(_growing, findsNothing);
    expect(tester.getRect(find.byKey(_pageKey)), _view);
    expect(_pageOpacity(tester), 1);

    navigator.currentState!.pop();
    await _startFlight(tester);

    expect(_growing, findsOneWidget);
    _expectClip(
      tester,
      source: source,
      progress: level.curve!.transform(route.animation!.value),
    );

    await tester.pumpAndSettle();
    expect(_screen, findsNothing);
    expect(
      SharedElementRegistry.instance.isInFlight(_tag, tester.view),
      isFalse,
    );
    for (final element in tester.stateList<SharedElementState>(
      find.byType(SharedElement, skipOffstage: false),
    )) {
      expect(element.isHidden, isFalse);
    }
  });

  testWidgets('builds the same growth from a ContainerTransformPage in a '
      'pages list', (tester) async {
    await tester.pumpWidget(
      _pagesApp([MaterialPage<void>(key: _homePage.key, child: _home())]),
    );
    final source = tester.getRect(find.byKey(_sourceKey));
    final level = _slowOf(tester);

    await tester.pumpWidget(
      _pagesApp([
        MaterialPage<void>(key: _homePage.key, child: _home()),
        _pageOf(_tag),
      ]),
    );
    await _startFlight(tester);

    expect(_growing, findsOneWidget);
    final route = ModalRoute.of(tester.element(find.byKey(_pageKey)))!;
    _expectClip(
      tester,
      source: source,
      progress: level.curve!.transform(route.animation!.value),
    );

    await tester.pumpAndSettle();
    expect(_growing, findsNothing);
    expect(tester.getRect(find.byKey(_pageKey)), _view);
  });

  group('the page below', () {
    testWidgets('keeps the lower page static behind the scrim token', (
      tester,
    ) async {
      await tester.pumpWidget(_app(navigator, _home()));
      final lower = tester.getRect(find.byKey(const ValueKey('lower')));
      final level = _slowOf(tester);
      final route = _route();

      navigator.currentState!.push(route);
      await _startFlight(tester);

      expect(find.byType(Scrim), findsOneWidget);
      expect(find.byKey(const ValueKey('lower')), findsOneWidget);
      expect(tester.getRect(find.byKey(const ValueKey('lower'))), lower);
      expect(_scrimColor(tester), _scrimToken(tester));
      final scrim = tester.widget<Scrim>(find.byType(Scrim));
      expect(
        scrim.animation.value,
        level.curve!.transform(route.animation!.value),
      );
      expect(scrim.dismissible, isFalse);

      await tester.pumpAndSettle();
      expect(scrim.animation.value, 1);
      expect(tester.getRect(find.byKey(const ValueKey('lower'))), lower);
    });

    testWidgets('holds a lower page that follows the route over it still, by '
        'push', (tester) async {
      await tester.pumpWidget(_app(navigator, _home(), slidesBelow: true));
      final lower = tester.getRect(find.byKey(const ValueKey('lower')));

      navigator.currentState!.push(_route());
      await _startFlight(tester);
      expect(tester.getRect(find.byKey(const ValueKey('lower'))), lower);

      await tester.pumpAndSettle();
      navigator.currentState!.pop();
      await _startFlight(tester);
      expect(tester.getRect(find.byKey(const ValueKey('lower'))), lower);
      await tester.pumpAndSettle();

      // A plain route does move that lower page, so the rect above is not a
      // page that never moves.
      navigator.currentState!.push(
        PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox()),
      );
      await _startFlight(tester);
      expect(
        tester.getRect(find.byKey(const ValueKey('lower'))).left,
        lessThan(lower.left),
      );
    });

    testWidgets('holds a lower page that follows the route over it still, in '
        'a pages list', (tester) async {
      Widget pages(List<Page<Object?>> list) => _pagesApp(list);
      final home = _SlidingPage(_home());
      await tester.pumpWidget(pages([home]));
      final lower = tester.getRect(find.byKey(const ValueKey('lower')));

      await tester.pumpWidget(pages([home, _pageOf(_tag)]));
      await _startFlight(tester);

      expect(_growing, findsOneWidget);
      expect(tester.getRect(find.byKey(const ValueKey('lower'))), lower);
    });

    testWidgets('theme look: follows a theme that restyles the scrim', (
      tester,
    ) async {
      await tester.pumpWidget(_app(navigator, _home()));
      navigator.currentState!.push(_route());
      await _startFlight(tester);
      final light = _scrimColor(tester);
      expect(light, _scrimToken(tester));

      await tester.pumpWidget(_app(navigator, _home(), mode: ThemeMode.dark));
      await tester.pump();

      final dark = _scrimColor(tester);
      expect(dark, isNot(light));
      expect(dark, _scrimToken(tester));
    });
  });

  testWidgets('crossfades the page content in during the early open window', (
    tester,
  ) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final level = _slowOf(tester);
    final duration = level.duration!;
    final route = _route();

    navigator.currentState!.push(route);
    await tester.pump();
    final inScreen = find.descendant(
      of: _growing,
      matching: find.byKey(_sourceKey),
    );
    expect(_pageOpacity(tester), 0);

    // A quarter into the window, the fade runs on the level's curve.
    await tester.pump(duration * 0.0625);
    final eased = level.curve!.transform(0.25);
    expect(eased, isNot(closeTo(0.25, 0.01)));
    expect(_pageOpacity(tester), closeTo(eased, 0.01));

    await tester.pump(duration * 0.0625);
    expect(route.animation!.value, closeTo(0.125, 0.001));
    expect(_pageOpacity(tester), closeTo(level.curve!.transform(0.5), 0.01));
    expect(inScreen, findsOneWidget);

    await tester.pump(duration * 0.125);
    expect(_pageOpacity(tester), closeTo(1, 0.01));

    await tester.pump(duration * 0.1);
    expect(_pageOpacity(tester), 1);
    expect(inScreen, findsNothing);
    expect(_growing, findsOneWidget);

    await tester.pumpAndSettle();
    expect(_pageOpacity(tester), 1);
  });

  group('the motion level', () {
    testWidgets(
      'uses the slow AnimationStyle and the standard curve with equal '
      'reverse duration',
      (tester) async {
        const slow = Duration(milliseconds: 333);
        final themes = StratumThemeSet(light: motionTheme(slow: slow));
        await tester.pumpWidget(_app(navigator, _home(), themes: themes));
        final source = tester.getRect(find.byKey(_sourceKey));
        final level = _slowOf(tester);
        final route = _route();

        expect(level.duration, slow);
        navigator.currentState!.push(route);
        await _startFlight(tester);

        expect(route.transitionDuration, slow);
        expect(route.reverseTransitionDuration, slow);
        final linear = route.animation!.value;
        final eased = level.curve!.transform(linear);
        expect(eased, isNot(closeTo(linear, 0.01)));
        _expectClip(tester, source: source, progress: eased);

        await tester.pump(slow);
        expect(route.animation!.status, AnimationStatus.completed);
        navigator.currentState!.pop();
        await tester.pump();
        await tester.pump(slow + const Duration(milliseconds: 1));
        expect(route.animation!.status, AnimationStatus.dismissed);
      },
    );

    testWidgets("takes the page's own motion level in place of the theme's", (
      tester,
    ) async {
      const own = AnimationStyle(
        duration: Duration(milliseconds: 600),
        curve: Curves.linear,
      );
      await tester.pumpWidget(_app(navigator, _home()));
      final source = tester.getRect(find.byKey(_sourceKey));
      final route = _route(motion: own);

      navigator.currentState!.push(route);
      await _startFlight(tester);

      expect(route.transitionDuration, own.duration);
      expect(route.reverseTransitionDuration, own.duration);
      _expectClip(tester, source: source, progress: route.animation!.value);
      expect(route.animation!.value, closeTo(100 / 600, 0.001));

      await tester.pump(const Duration(milliseconds: 501));
      expect(route.animation!.status, AnimationStatus.completed);
    });

    testWidgets("takes a ContainerTransformPage's own motion level", (
      tester,
    ) async {
      const own = AnimationStyle(
        duration: Duration(milliseconds: 600),
        curve: Curves.linear,
      );
      await tester.pumpWidget(
        _pagesApp([MaterialPage<void>(key: _homePage.key, child: _home())]),
      );
      final source = tester.getRect(find.byKey(_sourceKey));

      await tester.pumpWidget(
        _pagesApp([
          MaterialPage<void>(key: _homePage.key, child: _home()),
          _pageOf(_tag, motion: own),
        ]),
      );
      await _startFlight(tester);

      final route = ModalRoute.of(tester.element(find.byKey(_pageKey)))!;
      expect(route.transitionDuration, own.duration);
      _expectClip(tester, source: source, progress: route.animation!.value);
    });
  });

  group('the flight rules', () {
    testWidgets('reverses from where it is on a pop during the open', (
      tester,
    ) async {
      await tester.pumpWidget(_app(navigator, _home()));
      final source = tester.getRect(find.byKey(_sourceKey));
      final level = _slowOf(tester);
      final route = _route();
      navigator.currentState!.push(route);
      await _startFlight(tester);
      await tester.pump(level.duration! * 0.3);
      final from = route.animation!.value;

      navigator.currentState!.pop();
      await tester.pump();

      expect(route.animation!.value, closeTo(from, 0.001));
      _expectClip(
        tester,
        source: source,
        progress: level.curve!.transform(from),
      );

      await tester.pump(level.duration! * 0.1);
      expect(route.animation!.value, lessThan(from));
      _expectClip(
        tester,
        source: source,
        progress: level.curve!.transform(route.animation!.value),
      );

      await tester.pumpAndSettle();
      expect(_screen, findsNothing);
      expect(
        SharedElementRegistry.instance.isInFlight(_tag, tester.view),
        isFalse,
      );
    });

    testWidgets('starts no second pair for a tagged push while that tag is '
        'airborne', (tester) async {
      await tester.pumpWidget(_app(navigator, _home()));
      navigator.currentState!.push(_route());
      await _startFlight(tester);
      expect(
        SharedElementRegistry.instance.isInFlight(_tag, tester.view),
        isTrue,
      );

      final again = _route(page: const SizedBox.expand(key: ValueKey('again')));
      navigator.currentState!.push(again);
      await _startFlight(tester);

      expect(_growing, findsOneWidget);
      expect(again.animation!.value, lessThan(1));
      final fading = tester.widget<FadeTransition>(
        find.ancestor(
          of: find.byKey(const ValueKey('again')),
          matching: find.byType(FadeTransition),
        ),
      );
      expect(fading.opacity.value, allOf(greaterThan(0), lessThan(1)));
    });

    testWidgets('follows a back swipe that drives the route', (tester) async {
      await tester.pumpWidget(_app(navigator, _home()));
      final source = tester.getRect(find.byKey(_sourceKey));
      final route = _route();
      navigator.currentState!.push(route);
      await tester.pumpAndSettle();

      route
        ..handleStartBackGesture()
        ..handleUpdateBackGestureProgress(progress: 0.75);
      await tester.pump();
      await tester.pump();
      route.handleUpdateBackGestureProgress(progress: 0.25);
      await tester.pump();

      expect(_growing, findsOneWidget);
      _expectClip(tester, source: source, progress: 0.25);

      route.handleCommitBackGesture();
      await tester.pumpAndSettle();
      expect(_screen, findsNothing);
      expect(
        SharedElementRegistry.instance.isInFlight(_tag, tester.view),
        isFalse,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets("returns to the current item's source after the page paged to "
        'another item', (tester) async {
      final key = GlobalKey<NavigatorState>();
      Widget two() => Stack(
        children: [
          _home(tag: 'a'),
          _home(
            tag: 'b',
            alignment: const Alignment(0.7, 0.6),
            key: const ValueKey('sourceB'),
          ),
        ],
      );
      Widget app(Object tag) => MaterialApp(
        builder: (context, _) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Navigator(
            key: key,
            pages: [
              MaterialPage<void>(key: _homePage.key, child: two()),
              _pageOf(tag),
            ],
            onDidRemovePage: (_) {},
          ),
        ),
      );
      await tester.pumpWidget(app('a'));
      final sourceB = tester.getRect(find.byKey(const ValueKey('sourceB')));
      final level = _slowOf(tester);
      await tester.pumpAndSettle();

      await tester.pumpWidget(app('b'));
      key.currentState!.pop();
      await _startFlight(tester);

      expect(_growing, findsOneWidget);
      final route = ModalRoute.of(tester.element(find.byKey(_pageKey)))!;
      _expectClip(
        tester,
        source: sourceB,
        progress: level.curve!.transform(route.animation!.value),
      );
    });

    testWidgets('follows a left-edge swipe on iOS and pops past half', (
      tester,
    ) async {
      await tester.pumpWidget(_app(navigator, _home()));
      final source = tester.getRect(find.byKey(_sourceKey));
      final route = _route();
      navigator.currentState!.push(route);
      await tester.pumpAndSettle();

      final finger = await tester.startGesture(const Offset(5, 300));
      await finger.moveBy(const Offset(200, 0));
      await tester.pump();
      await tester.pump();
      await finger.moveBy(const Offset(200, 0));
      await tester.pump();

      expect(route.animation!.value, inExclusiveRange(0.2, 0.8));
      expect(_growing, findsOneWidget);
      _expectClip(tester, source: source, progress: route.animation!.value);

      await finger.moveBy(const Offset(200, 0));
      await finger.up();
      await tester.pumpAndSettle();
      expect(find.byKey(_pageKey), findsNothing);
      expect(
        SharedElementRegistry.instance.isInFlight(_tag, tester.view),
        isFalse,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('fades an unpaired page where it sits over the scrim', (
      tester,
    ) async {
      await tester.pumpWidget(_app(navigator, _home(tag: 'other')));
      final level = _slowOf(tester);
      final route = _route();

      navigator.currentState!.push(route);
      await _startFlight(tester);

      expect(_growing, findsNothing);
      expect(find.byType(Scrim), findsOneWidget);
      expect(tester.getRect(find.byKey(_pageKey)), _view);
      expect(
        _pageOpacity(tester),
        closeTo(level.curve!.transform(route.animation!.value), 0.001),
      );

      await tester.pumpAndSettle();
      expect(_pageOpacity(tester), 1);

      navigator.currentState!.pop();
      await _startFlight(tester);

      expect(_growing, findsNothing);
      expect(tester.getRect(find.byKey(_pageKey)), _view);
      expect(
        _pageOpacity(tester),
        closeTo(level.curve!.transform(route.animation!.value), 0.001),
      );
    });
  });

  group('reduced motion', () {
    final settings = {
      "the app's ReduceMotionScope": (WidgetTester tester) => true,
      "the platform's reduceMotion": (WidgetTester tester) {
        tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        return false;
      },
    };

    for (final MapEntry(key: name, value: apply) in settings.entries) {
      testWidgets(
        'reduced motion: fades the page in place of growing, push and pop, '
        'with $name',
        (tester) async {
          final scoped = apply(tester);
          await tester.pumpWidget(
            _app(navigator, _home(), reducesMotion: scoped),
          );
          final source = tester.getRect(find.byKey(_sourceKey));
          final level = _slowOf(tester);
          final route = _route();

          navigator.currentState!.push(route);
          await _startFlight(tester);

          expect(_growing, findsNothing);
          expect(tester.getRect(find.byKey(_pageKey)), _view);
          expect(tester.getRect(find.byKey(_sourceKey)), source);
          expect(
            _pageOpacity(tester),
            closeTo(level.curve!.transform(route.animation!.value), 0.001),
          );
          expect(_pageOpacity(tester), allOf(greaterThan(0), lessThan(1)));

          await tester.pumpAndSettle();
          expect(_pageOpacity(tester), 1);

          navigator.currentState!.pop();
          await _startFlight(tester);

          expect(_growing, findsNothing);
          expect(tester.getRect(find.byKey(_pageKey)), _view);
          expect(
            _pageOpacity(tester),
            closeTo(level.curve!.transform(route.animation!.value), 0.001),
          );

          await tester.pumpAndSettle();
          expect(
            tester
                .widget<FadeTransition>(
                  find.ancestor(
                    of: find.byKey(_sourceKey),
                    matching: find.byType(FadeTransition),
                  ),
                )
                .opacity
                .value,
            1,
          );
        },
      );
    }
  });

  testWidgets('screen reader and focus: reads the open page as its own route '
      'and gives focus back to the source on close', (tester) async {
    final semantics = tester.ensureSemantics();
    final sourceFocus = FocusNode();
    addTearDown(sourceFocus.dispose);
    await tester.pumpWidget(
      _app(navigator, Focus(focusNode: sourceFocus, child: _home())),
    );
    sourceFocus.requestFocus();
    await tester.pump();

    navigator.currentState!.push(
      _route(
        page: Semantics(label: 'Detail page', child: _page()),
      ),
    );
    await tester.pumpAndSettle();

    expect(sourceFocus.hasFocus, isFalse);
    final route = find.ancestor(
      of: find.byKey(_pageKey),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.scopesRoute == true,
      ),
    );
    expect(tester.getSemantics(route.first), isSemantics(scopesRoute: true));
    expect(find.bySemanticsLabel('Detail page'), findsOneWidget);

    navigator.currentState!.pop();
    await tester.pumpAndSettle();

    expect(sourceFocus.hasFocus, isTrue);
    semantics.dispose();
  });

  testWidgets('pointer and drag: closes the page by a tap on its own control, '
      'with no drag', (tester) async {
    await tester.pumpWidget(_app(navigator, _home()));
    final source = tester.getRect(find.byKey(_sourceKey));
    final level = _slowOf(tester);
    final route = _route(
      page: Builder(
        builder: (context) => GestureDetector(
          key: const ValueKey('close'),
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pop(),
          child: const SizedBox.expand(key: _pageKey),
        ),
      ),
    );
    navigator.currentState!.push(route);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('close')));
    await _startFlight(tester);

    expect(_growing, findsOneWidget);
    _expectClip(
      tester,
      source: source,
      progress: level.curve!.transform(route.animation!.value),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(_pageKey), findsNothing);
  });
}
