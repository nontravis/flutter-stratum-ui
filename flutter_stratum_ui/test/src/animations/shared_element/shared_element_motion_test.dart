import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_registry.dart';
import 'package:flutter_stratum_ui/src/extensions/reduce_motion_scope.dart'
    show ReduceMotionScope;
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../components/common/fakes/fake_stratum_theme.dart';

const _tag = 'item';
const _slow = Duration(milliseconds: 1000);

final Finder _flight = find.byType(SharedElementFlightView);

/// The destination's box in the flight, which is the flight's rect.
final Finder _drawn = find
    .descendant(of: _flight, matching: find.byType(ColoredBox))
    .last;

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
  ),
  builder: (context, child) {
    Widget app = StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: ThemeMode.light,
      child: Directionality(textDirection: TextDirection.ltr, child: child!),
    );
    if (reducesMotion) app = ReduceMotionScope(reduceMotion: true, child: app);
    return app;
  },
  home: home,
);

/// A page holding one tagged box of [size] at [alignment], keyed [name].
Widget _page(
  String name, {
  Alignment alignment = Alignment.topLeft,
  Size size = const Size(60, 40),
  AnimationStyle? motion,
  Object tag = _tag,
}) => Align(
  alignment: alignment,
  child: SizedBox.fromSize(
    size: size,
    child: SharedElement(
      tag: tag,
      motion: motion,
      child: ColoredBox(key: ValueKey(name), color: const Color(0xFFFF0000)),
    ),
  ),
);

Widget _destination({AnimationStyle? motion}) => _page(
  'dest',
  alignment: Alignment.bottomRight,
  size: const Size(120, 90),
  motion: motion,
);

PageRoute<void> _plainRoute(Widget page) =>
    MaterialPageRoute<void>(builder: (_) => page);

PageRoute<void> _route(Widget page, {Duration duration = _slow}) =>
    PageRouteBuilder<void>(
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      pageBuilder: (context, _, _) => page,
    );

Rect _rectOf(WidgetTester tester, String name) => tester.getRect(
  find.descendant(
    of: find.byType(SharedElement),
    matching: find.byKey(ValueKey(name)),
  ),
);

void _expectRect(Rect actual, Rect expected) {
  expect(actual.left, closeTo(expected.left, 0.01));
  expect(actual.top, closeTo(expected.top, 0.01));
  expect(actual.right, closeTo(expected.right, 0.01));
  expect(actual.bottom, closeTo(expected.bottom, 0.01));
}

/// Expects the flight to be [progress] of the way from source to destination.
void _expectProgress(WidgetTester tester, double progress) => _expectRect(
  tester.getRect(_drawn),
  Rect.lerp(_rectOf(tester, 'source'), _rectOf(tester, 'dest'), progress)!,
);

double _progressOf(WidgetTester tester) =>
    tester.widget<SharedElementFlightView>(_flight).progress.value;

/// Pumps the two frames after a push or pop: the first starts the flight, the
/// second makes it tick for the first time, at no elapsed time.
Future<void> _startFlight(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

AnimationStyle _normalOf(WidgetTester tester) =>
    StratumThemeApplication.maybeOf(
      tester.element(find.byType(SharedElement).first),
    )!.animation.normal;

/// How opaque the element holding the box keyed [name] paints now.
double _opacityOf(WidgetTester tester, String name) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.ancestor(
          of: find.byKey(ValueKey(name)),
          matching: find.byType(SharedElement),
        ),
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

  testWidgets("runs a flight on the theme's normal level and standard curve "
      'under a plain MaterialPageRoute', (tester) async {
    await tester.pumpWidget(_app(navigator, _page('source')));
    final level = _normalOf(tester);
    final duration = level.duration!;
    final route = _plainRoute(_destination());

    navigator.currentState!.push(route);
    await _startFlight(tester);
    await tester.pump(duration * 0.25);

    final eased = level.curve!.transform(0.25);
    _expectProgress(tester, eased);
    expect(route.animation!.value, isNot(closeTo(eased, 0.01)));

    await tester.pump(duration * 0.75 + const Duration(milliseconds: 1));
    expect(_flight, findsNothing);
  });

  testWidgets('uses equal forward and reverse durations under a plain '
      'MaterialPageRoute', (tester) async {
    await tester.pumpWidget(_app(navigator, _page('source')));
    final level = _normalOf(tester);
    final duration = level.duration!;
    navigator.currentState!.push(_plainRoute(_destination()));
    await tester.pumpAndSettle();

    navigator.currentState!.pop();
    await _startFlight(tester);
    await tester.pump(duration * 0.25);

    _expectProgress(tester, level.curve!.transform(0.75));

    await tester.pump(duration * 0.75 + const Duration(milliseconds: 1));
    expect(_flight, findsNothing);
  });

  testWidgets("takes the element's own motion level in place of the theme's", (
    tester,
  ) async {
    const own = AnimationStyle(
      duration: Duration(milliseconds: 400),
      curve: Curves.linear,
    );
    await tester.pumpWidget(_app(navigator, _page('source')));

    navigator.currentState!.push(_route(_destination(motion: own)));
    await _startFlight(tester);
    await tester.pump(const Duration(milliseconds: 100));

    _expectProgress(tester, 0.25);

    await tester.pump(const Duration(milliseconds: 250));
    expect(_flight, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    expect(_flight, findsNothing);
  });

  testWidgets('runs back from its current value on a pop mid-open', (
    tester,
  ) async {
    await tester.pumpWidget(_app(navigator, _page('source')));
    final level = _normalOf(tester);
    final duration = level.duration!;
    navigator.currentState!.push(_route(_destination()));
    await _startFlight(tester);
    await tester.pump(duration * 0.5);
    final from = level.curve!.transform(0.5);
    _expectProgress(tester, from);

    navigator.currentState!.pop();
    await tester.pump();

    _expectProgress(tester, from);

    await tester.pump(duration * 0.25);

    _expectProgress(tester, level.curve!.transform(0.25));

    await tester.pump(duration * 0.25 + const Duration(milliseconds: 1));
    expect(_flight, findsNothing);
    expect(_opacityOf(tester, 'source'), 1);
  });

  group('a push of a tag in flight', () {
    /// Shows `other` on the home route and `source` on a see-through route
    /// over it, so two routes each show one element of the tag.
    Future<void> pumpTwoSources(WidgetTester tester) async {
      await tester.pumpWidget(
        _app(navigator, _page('other', alignment: Alignment.topRight)),
      );
      navigator.currentState!.push(
        PageRouteBuilder<void>(
          opaque: false,
          transitionDuration: Duration.zero,
          pageBuilder: (context, _, _) => _page('source'),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('refuses a pair for a tagged push while that tag is airborne; '
        'the push keeps its route animation', (tester) async {
      await pumpTwoSources(tester);
      navigator.currentState!.push(_route(_destination()));
      await _startFlight(tester);
      expect(
        SharedElementRegistry.instance.isInFlight(_tag, tester.view),
        isTrue,
      );

      final again = _route(
        _page('again', alignment: Alignment.center),
        duration: const Duration(milliseconds: 600),
      );
      navigator.currentState!.push(again);
      await _startFlight(tester);

      expect(find.byType(SharedElementFlightView), findsOneWidget);
      expect(_opacityOf(tester, 'again'), 1);
      expect(again.animation!.value, lessThan(1));
    });

    testWidgets('flies a push of that tag again once the flight ends', (
      tester,
    ) async {
      await pumpTwoSources(tester);
      navigator.currentState!.push(_route(_destination()));
      await tester.pumpAndSettle();
      expect(
        SharedElementRegistry.instance.isInFlight(_tag, tester.view),
        isFalse,
      );

      navigator.currentState!.push(
        _route(_page('again', alignment: Alignment.center)),
      );
      await _startFlight(tester);

      expect(_flight, findsOneWidget);
    });
  });

  group('a flight and its route end apart', () {
    testWidgets('keeps the popped element hidden until its route rests when '
        'the flight ends first', (tester) async {
      await tester.pumpWidget(_app(navigator, _page('source')));
      final level = _normalOf(tester);
      final route = _plainRoute(_destination());
      navigator.currentState!.push(route);
      await tester.pumpAndSettle();

      navigator.currentState!.pop();
      await _startFlight(tester);
      await tester.pump(level.duration! + const Duration(milliseconds: 1));

      expect(_flight, findsNothing);
      expect(route.animation!.status, AnimationStatus.reverse);
      expect(_opacityOf(tester, 'dest'), 0);
      expect(_opacityOf(tester, 'source'), 1);

      await tester.pumpAndSettle();
      expect(_opacityOf(tester, 'source'), 1);
    });

    testWidgets('keeps drawing a popped flight after its route rests, to the '
        "landed element's rect", (tester) async {
      await tester.pumpWidget(_app(navigator, _page('source')));
      final level = _normalOf(tester);
      final duration = level.duration!;
      final from = _rectOf(tester, 'source');
      navigator.currentState!.push(
        PageRouteBuilder<void>(
          transitionDuration: _slow,
          reverseTransitionDuration: const Duration(milliseconds: 100),
          pageBuilder: (context, _, _) => _destination(),
        ),
      );
      await tester.pumpAndSettle();
      final to = _rectOf(tester, 'dest');

      navigator.currentState!.pop();
      await _startFlight(tester);
      await tester.pump(duration * 0.25);

      expect(find.byType(SharedElement), findsOneWidget);
      expect(_flight, findsOneWidget);
      _expectRect(
        tester.getRect(_drawn),
        Rect.lerp(from, to, level.curve!.transform(0.75))!,
      );

      await tester.pump(duration * 0.7);

      _expectRect(
        tester.getRect(_drawn),
        Rect.lerp(from, to, level.curve!.transform(0.05))!,
      );

      await tester.pump(duration * 0.05 + const Duration(milliseconds: 1));
      expect(_flight, findsNothing);
      expect(_opacityOf(tester, 'source'), 1);
    });

    testWidgets('clears the tag it held when the source changes its tag '
        'mid-flight', (tester) async {
      final shown = ValueNotifier<Object>('a');
      addTearDown(shown.dispose);
      await tester.pumpWidget(
        _app(
          navigator,
          ValueListenableBuilder<Object>(
            valueListenable: shown,
            builder: (context, tag, _) => _page('source', tag: tag),
          ),
        ),
      );
      navigator.currentState!.push(_route(_page('dest', tag: 'a')));
      await _startFlight(tester);
      expect(
        SharedElementRegistry.instance.isInFlight('a', tester.view),
        isTrue,
      );

      shown.value = 'b';
      await tester.pump();
      await tester.pumpAndSettle();

      expect(
        SharedElementRegistry.instance.isInFlight('a', tester.view),
        isFalse,
      );
      expect(
        SharedElementRegistry.instance.isInFlight('b', tester.view),
        isFalse,
      );
    });

    testWidgets('clears the tag in flight when the destination unmounts '
        'mid-flight', (tester) async {
      await tester.pumpWidget(_app(navigator, _page('source')));
      final route = _route(_destination());
      navigator.currentState!.push(route);
      await _startFlight(tester);
      expect(
        SharedElementRegistry.instance.isInFlight(_tag, tester.view),
        isTrue,
      );

      navigator.currentState!.removeRoute(route);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(_flight, findsNothing);
      expect(
        SharedElementRegistry.instance.isInFlight(_tag, tester.view),
        isFalse,
      );
      expect(_opacityOf(tester, 'source'), 1);
    });
  });

  group('a back swipe', () {
    // Both boxes sit mid-page, so the page slide leaves them on screen.
    Widget source() => _page('source', alignment: const Alignment(-0.2, -0.5));
    Widget destination() => _page(
      'dest',
      alignment: const Alignment(0, 0.6),
      size: const Size(120, 90),
    );

    testWidgets('follows a back swipe that drives the route', (tester) async {
      await tester.pumpWidget(_app(navigator, source()));
      final route = _plainRoute(destination());
      navigator.currentState!.push(route);
      await tester.pumpAndSettle();

      final finger = await tester.startGesture(const Offset(5, 300));
      await finger.moveBy(const Offset(200, 0));
      await tester.pump();
      await tester.pump();
      await finger.moveBy(const Offset(200, 0));
      await tester.pump();

      expect(_flight, findsOneWidget);
      expect(route.animation!.value, inExclusiveRange(0.2, 0.8));
      _expectProgress(tester, route.animation!.value);

      await finger.moveBy(const Offset(200, 0));
      await tester.pump();

      _expectProgress(tester, route.animation!.value);

      await finger.up();
      await tester.pumpAndSettle();
      expect(_flight, findsNothing);
      expect(_opacityOf(tester, 'source'), 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('follows a predictive back that drives the route', (
      tester,
    ) async {
      await tester.pumpWidget(_app(navigator, source()));
      final route = _plainRoute(destination());
      navigator.currentState!.push(route);
      await tester.pumpAndSettle();

      route
        ..handleStartBackGesture()
        ..handleUpdateBackGestureProgress(progress: 0.75);
      await tester.pump();
      await tester.pump();
      route.handleUpdateBackGestureProgress(progress: 0.25);
      await tester.pump();

      expect(_flight, findsOneWidget);
      _expectProgress(tester, 0.25);

      route.handleCommitBackGesture();
      await tester.pumpAndSettle();
      expect(_flight, findsNothing);
      expect(_opacityOf(tester, 'source'), 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('ends at the destination when a swipe is released back to '
        'open', (tester) async {
      await tester.pumpWidget(_app(navigator, source()));
      final route = _plainRoute(destination());
      navigator.currentState!.push(route);
      await tester.pumpAndSettle();

      route
        ..handleStartBackGesture()
        ..handleUpdateBackGestureProgress(progress: 0.5);
      await tester.pump();
      await tester.pump();
      expect(_flight, findsOneWidget);

      route.handleCancelBackGesture();
      await tester.pumpAndSettle();

      expect(_flight, findsNothing);
      expect(_opacityOf(tester, 'dest'), 1);
      expect(
        SharedElementRegistry.instance.isInFlight(_tag, tester.view),
        isFalse,
      );
      for (final element in tester.stateList<SharedElementState>(
        find.byType(SharedElement, skipOffstage: false),
      )) {
        expect(element.isHidden, isFalse);
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('steps no further than the clock when the finger lets go '
        'mid-way', (tester) async {
      await tester.pumpWidget(_app(navigator, source()));
      final route = _plainRoute(destination());
      navigator.currentState!.push(route);
      await tester.pumpAndSettle();

      route
        ..handleStartBackGesture()
        ..handleUpdateBackGestureProgress(progress: 0.75);
      await tester.pump();
      await tester.pump();
      route.handleUpdateBackGestureProgress(progress: 0.25);
      await tester.pump();
      final held = _progressOf(tester);
      expect(held, closeTo(0.25, 0.001));

      navigator.currentState!.didStopUserGesture();
      await tester.pump();

      expect(_progressOf(tester), closeTo(held, 0.001));
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('reduced motion: fades the element with the finger on a '
        'predictive back', (tester) async {
      await tester.pumpWidget(_app(navigator, source(), reducesMotion: true));
      final route = _plainRoute(destination());
      navigator.currentState!.push(route);
      await tester.pumpAndSettle();

      route
        ..handleStartBackGesture()
        ..handleUpdateBackGestureProgress(progress: 0.75);
      await tester.pump();
      await tester.pump();
      route.handleUpdateBackGestureProgress(progress: 0.25);
      await tester.pump();

      expect(_flight, findsNothing);
      expect(_opacityOf(tester, 'dest'), closeTo(0.25, 0.001));
      expect(_opacityOf(tester, 'source'), closeTo(0.75, 0.001));

      route.handleCommitBackGesture();
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, 'source'), 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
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
        'reduced motion: crossfades in place under reduced motion, push and '
        'pop, with $name',
        (tester) async {
          final scoped = apply(tester);
          await tester.pumpWidget(
            _app(navigator, _page('source'), reducesMotion: scoped),
          );
          final level = _normalOf(tester);
          final duration = level.duration!;
          final sourceRect = _rectOf(tester, 'source');
          navigator.currentState!.push(_route(_destination()));
          await _startFlight(tester);
          await tester.pump(duration * 0.25);

          final shown = level.curve!.transform(0.25);
          expect(_flight, findsNothing);
          expect(_opacityOf(tester, 'dest'), closeTo(shown, 0.001));
          expect(_opacityOf(tester, 'source'), closeTo(1 - shown, 0.001));
          expect(_rectOf(tester, 'source'), sourceRect);

          await tester.pumpAndSettle();
          expect(_opacityOf(tester, 'dest'), 1);

          navigator.currentState!.pop();
          await _startFlight(tester);
          await tester.pump(duration * 0.25);

          final left = level.curve!.transform(0.75);
          expect(_flight, findsNothing);
          expect(_opacityOf(tester, 'dest'), closeTo(left, 0.001));
          expect(_opacityOf(tester, 'source'), closeTo(1 - left, 0.001));

          await tester.pumpAndSettle();
          expect(_opacityOf(tester, 'source'), 1);
        },
      );
    }

    testWidgets('reduced motion: fades the element when the app reduces '
        'motion while the platform does not', (tester) async {
      expect(
        tester.binding.platformDispatcher.accessibilityFeatures.reduceMotion,
        isFalse,
      );
      await tester.pumpWidget(
        _app(navigator, _page('source'), reducesMotion: true),
      );
      navigator.currentState!.push(_route(_destination()));
      await _startFlight(tester);
      await tester.pump(const Duration(milliseconds: 50));

      expect(_flight, findsNothing);
      expect(_opacityOf(tester, 'dest'), allOf(greaterThan(0), lessThan(1)));
    });
  });
}
