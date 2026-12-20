import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_registry.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../components/common/fakes/fake_stratum_theme.dart';

const _tag = 'item';
const _transition = Duration(milliseconds: 300);

const _red = Color(0xFFFF0000);

final Finder _flight = find.byType(SharedElementFlightView);

/// The destination's box in the flight, drawn over the fading source's, whose
/// rect is the flight's rect.
final Finder _drawn = find
    .descendant(of: _flight, matching: find.byType(ColoredBox))
    .last;

Widget _app(
  GlobalKey<NavigatorState> navigator,
  Widget home, {
  bool opaque = true,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  navigatorKey: navigator,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    opaque: opaque,
    transitionDuration: _transition,
    reverseTransitionDuration: _transition,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, child) => StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(textDirection: TextDirection.ltr, child: child!),
  ),
  home: home,
);

/// A page holding one tagged box of [size] at [alignment], keyed [name].
Widget _page(
  String name, {
  Alignment alignment = Alignment.topLeft,
  Size size = const Size(60, 40),
  Object tag = _tag,
}) => Align(
  alignment: alignment,
  child: SizedBox.fromSize(
    size: size,
    child: SharedElement(
      tag: tag,
      child: ColoredBox(key: ValueKey(name), color: const Color(0xFFFF0000)),
    ),
  ),
);

Widget _destination() =>
    _page('dest', alignment: Alignment.bottomRight, size: const Size(120, 90));

PageRoute<void> _route(Widget page, {bool opaque = true}) =>
    PageRouteBuilder<void>(
      opaque: opaque,
      transitionDuration: _transition,
      reverseTransitionDuration: _transition,
      pageBuilder: (context, _, _) => page,
    );

PageRoute<void> _transitionRoute(
  Widget page,
  RouteTransitionsBuilder transitionsBuilder,
) => PageRouteBuilder<void>(
  transitionDuration: _transition,
  reverseTransitionDuration: _transition,
  pageBuilder: (context, _, _) => page,
  transitionsBuilder: transitionsBuilder,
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

/// How far along the flight is: 0 at the source, 1 at the destination.
double _progress(WidgetTester tester) => tester
    .widget<SharedElementFlightView>(find.byType(SharedElementFlightView))
    .progress
    .value;

/// Runs the flight on to half of its clock, 100 ms of the theme's 200 ms.
Future<void> _midFlight(WidgetTester tester) =>
    tester.pump(const Duration(milliseconds: 100));

/// Pumps the two frames after a push or pop: the first starts the flight, the
/// second draws it.
Future<void> _startFlight(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

List<SharedElementState> _elements(WidgetTester tester) =>
    tester.stateList<SharedElementState>(find.byType(SharedElement)).toList();

SharedElementState _stateOf(WidgetTester tester, String name) =>
    tester.state<SharedElementState>(
      find.ancestor(
        of: find.byKey(ValueKey(name)),
        matching: find.byType(SharedElement),
      ),
    );

/// How opaque the element holding the box keyed [name] paints now.
double _opacityOf(
  WidgetTester tester,
  String name, {
  bool skipOffstage = true,
}) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.ancestor(
          of: find.byKey(ValueKey(name), skipOffstage: skipOffstage),
          matching: find.byType(SharedElement, skipOffstage: skipOffstage),
        ),
        matching: find.byType(FadeTransition, skipOffstage: skipOffstage),
      ),
    )
    .opacity
    .value;

/// The curve of the theme's normal level, which an element fades on.
Curve _normalCurveOf(WidgetTester tester) => StratumThemeApplication.maybeOf(
  tester.element(find.byType(SharedElement).first),
)!.animation.normal.curve!;

void _expectNothingHidden(WidgetTester tester) {
  for (final element in _elements(tester)) {
    expect(element.isHidden, isFalse);
  }
}

void main() {
  late GlobalKey<NavigatorState> navigator;

  setUp(() {
    SharedElementRegistry.instance.reset();
    navigator = GlobalKey<NavigatorState>();
  });

  testWidgets('flies the element between the two rects on a push and back on '
      'a pop', (tester) async {
    await tester.pumpWidget(_app(navigator, _page('source')));
    final route = _route(_destination());

    navigator.currentState!.push(route);
    await _startFlight(tester);
    await _midFlight(tester);

    expect(_flight, findsOneWidget);
    _expectRect(
      tester.getRect(_drawn),
      Rect.lerp(
        _rectOf(tester, 'source'),
        _rectOf(tester, 'dest'),
        _progress(tester),
      )!,
    );

    await tester.pumpAndSettle();
    expect(_flight, findsNothing);
    _expectNothingHidden(tester);

    navigator.currentState!.pop();
    await _startFlight(tester);
    await _midFlight(tester);

    expect(_flight, findsOneWidget);
    expect(_progress(tester), lessThan(1));
    _expectRect(
      tester.getRect(_drawn),
      Rect.lerp(
        _rectOf(tester, 'source'),
        _rectOf(tester, 'dest'),
        _progress(tester),
      )!,
    );

    await tester.pumpAndSettle();
    expect(_flight, findsNothing);
    _expectNothingHidden(tester);
  });

  testWidgets('starts the flight in the frame after the push', (tester) async {
    await tester.pumpWidget(_app(navigator, _page('source')));

    navigator.currentState!.push(_route(_destination()));
    await tester.pump();

    expect(_opacityOf(tester, 'source'), 1);
    expect(_opacityOf(tester, 'dest'), 0);
    expect(_flight, findsNothing);

    await tester.pump();

    expect(_flight, findsOneWidget);
    expect(_opacityOf(tester, 'source'), 0);
  });

  group(
    'under MaterialApp, whose hero controller lays a push out offstage',
    () {
      Widget materialApp(Widget home) => MaterialApp(
        navigatorKey: navigator,
        builder: (context, child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: child!,
        ),
        home: home,
      );

      testWidgets('paints nothing of the destination from the push on, and '
          'starts the flight in the frame after the push', (tester) async {
        await tester.pumpWidget(materialApp(_page('source')));

        navigator.currentState!.push(_route(_destination()));
        await tester.pump();

        double dest() => _opacityOf(tester, 'dest', skipOffstage: false);
        // The pushed page is laid out offstage in this frame, so it paints
        // nothing whatever its opacity reads.
        expect(_opacityOf(tester, 'source'), 1);
        expect(_flight, findsNothing);

        await tester.pump();

        expect(_flight, findsOneWidget);
        expect(_opacityOf(tester, 'source'), 0);
        expect(dest(), 0);

        await _midFlight(tester);
        expect(dest(), 0);
        await tester.pumpAndSettle();
        expect(dest(), 1);
      });
    },
  );

  testWidgets('flies back on a pop made in a post-frame callback', (
    tester,
  ) async {
    await tester.pumpWidget(_app(navigator, _page('source')));
    navigator.currentState!.push(_route(_destination()));
    await tester.pumpAndSettle();

    tester.binding.addPostFrameCallback((_) => navigator.currentState!.pop());
    tester.binding.scheduleFrame();
    // The frame that pops, the one that pairs, and the one that draws.
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(_flight, findsOneWidget);
    expect(_opacityOf(tester, 'dest'), 0);
    await tester.pumpAndSettle();
    expect(_flight, findsNothing);
  });

  testWidgets('starts the flight in the frame after the pop', (tester) async {
    await tester.pumpWidget(_app(navigator, _page('source')));
    navigator.currentState!.push(_route(_destination()));
    await tester.pumpAndSettle();

    navigator.currentState!.pop();
    await tester.pump();

    expect(_opacityOf(tester, 'dest'), 1);
    expect(_flight, findsNothing);

    await tester.pump();

    expect(_flight, findsOneWidget);
    expect(_opacityOf(tester, 'dest'), 0);
  });

  testWidgets('lays the flown child out at the drawn rect, never stretched', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(navigator, _page('source', size: const Size(40, 40))),
    );
    final route = _route(_destination());

    navigator.currentState!.push(route);
    await _startFlight(tester);
    await _midFlight(tester);

    final progress = _progress(tester);
    final size = Size.lerp(const Size(40, 40), const Size(120, 90), progress)!;
    expect(tester.getSize(_drawn).width, closeTo(size.width, 0.01));
    expect(tester.getSize(_drawn).height, closeTo(size.height, 0.01));
    _expectRect(
      tester.getRect(_drawn),
      Rect.lerp(_rectOf(tester, 'source'), _rectOf(tester, 'dest'), progress)!,
    );
  });

  testWidgets('flies from the topmost painted route that shares the tag', (
    tester,
  ) async {
    final lower = ValueNotifier<Object>('other');
    addTearDown(lower.dispose);
    await tester.pumpWidget(
      _app(
        navigator,
        ValueListenableBuilder(
          valueListenable: lower,
          builder: (_, tag, _) => _page('lower', tag: tag),
        ),
        opaque: false,
      ),
    );
    navigator.currentState!.push(
      _route(_page('upper', alignment: Alignment.bottomLeft), opaque: false),
    );
    await tester.pumpAndSettle();
    // Re-tagging registers the lower element last.
    lower.value = _tag;
    await tester.pump();

    navigator.currentState!.push(_route(_destination(), opaque: false));
    await _startFlight(tester);

    expect(_flight, findsOneWidget);
    expect(_stateOf(tester, 'upper').isHidden, isTrue);
    expect(_stateOf(tester, 'lower').isHidden, isFalse);
  });

  testWidgets('asserts, naming the tag, when two shown elements share a tag on '
      'one route', (tester) async {
    await tester.pumpWidget(
      _app(
        navigator,
        Stack(
          children: [
            _page('first'),
            _page('second', alignment: Alignment.topRight),
          ],
        ),
      ),
    );

    navigator.currentState!.push(_route(_destination()));
    await tester.pump();

    final error = tester.takeException();
    expect(error, isA<FlutterError>());
    expect(error.toString(), contains('tag $_tag'));
  });

  testWidgets('pairs again once the duplicate tag is gone after the assertion '
      'fired', (tester) async {
    final second = ValueNotifier<Object>(_tag);
    addTearDown(second.dispose);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        builder: (context, child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: child!,
        ),
        home: Stack(
          children: [
            _page('first'),
            ValueListenableBuilder(
              valueListenable: second,
              builder: (_, tag, _) =>
                  _page('second', alignment: Alignment.topRight, tag: tag),
            ),
          ],
        ),
      ),
    );
    navigator.currentState!.push(_route(_destination()));
    await tester.pump();
    expect(tester.takeException(), isA<FlutterError>());
    await tester.pumpAndSettle();
    tester.takeException();

    second.value = 'other';
    await tester.pump();
    navigator.currentState!.pop();
    await _startFlight(tester);

    expect(_flight, findsOneWidget);
  });

  testWidgets('morphs start-side corners on the right in a right-to-left '
      'page', (tester) async {
    Widget rtlPage(String name, Size size, double radius, Alignment at) =>
        Directionality(
          textDirection: TextDirection.rtl,
          child: Align(
            alignment: at,
            child: SizedBox.fromSize(
              size: size,
              child: SharedElement(
                tag: _tag,
                fit: BoxFit.cover,
                borderRadius: BorderRadiusDirectional.only(
                  topStart: Radius.circular(radius),
                ),
                child: ColoredBox(key: ValueKey(name), color: _red),
              ),
            ),
          ),
        );
    await tester.pumpWidget(
      _app(
        navigator,
        rtlPage('source', const Size(60, 40), 12, Alignment.topLeft),
      ),
    );

    navigator.currentState!.push(
      _route(rtlPage('dest', const Size(120, 90), 24, Alignment.bottomRight)),
    );
    await _startFlight(tester);
    await _midFlight(tester);

    final corners = tester
        .widget<ClipRRect>(
          find.descendant(of: _flight, matching: find.byType(ClipRRect)),
        )
        .borderRadius
        .resolve(TextDirection.ltr);
    expect(corners.topLeft, Radius.zero);
    expect(corners.topRight.x, closeTo(12 + 12 * _progress(tester), 0.01));
  });

  testWidgets('starts no flight for a tagged widget that relayouts on its own '
      'page', (tester) async {
    final alignment = ValueNotifier(Alignment.topLeft);
    addTearDown(alignment.dispose);
    await tester.pumpWidget(
      _app(
        navigator,
        ValueListenableBuilder(
          valueListenable: alignment,
          builder: (_, value, _) => _page('moving', alignment: value),
        ),
      ),
    );

    alignment.value = Alignment.bottomRight;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(_flight, findsNothing);
    _expectNothingHidden(tester);
  });

  group('leaves an unpaired push to the route transition alone', () {
    Future<void> expectNoFlight(WidgetTester tester, Widget home) async {
      await tester.pumpWidget(_app(navigator, home));

      navigator.currentState!.push(_route(_destination()));
      await _startFlight(tester);

      expect(_flight, findsNothing);
      _expectNothingHidden(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('dest')), findsOneWidget);
    }

    testWidgets('when the source is off screen', (tester) async {
      await expectNoFlight(
        tester,
        Transform.translate(
          offset: const Offset(5000, 5000),
          child: _page('source'),
        ),
      );
    });

    testWidgets('when the source is unmounted', (tester) async {
      await expectNoFlight(tester, const SizedBox.expand());
    });

    testWidgets('when the new page has no destination', (tester) async {
      await tester.pumpWidget(_app(navigator, _page('source')));

      navigator.currentState!.push(_route(const SizedBox.expand()));
      await _startFlight(tester);

      expect(_flight, findsNothing);
      _expectNothingHidden(tester);
    });
  });

  testWidgets('fades the destination element where it sits on an unpaired '
      'pop', (tester) async {
    await tester.pumpWidget(_app(navigator, const SizedBox.expand()));
    final route = _route(_destination());
    navigator.currentState!.push(route);
    await tester.pumpAndSettle();

    navigator.currentState!.pop();
    await _startFlight(tester);

    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(SharedElement),
        matching: find.byType(FadeTransition),
      ),
    );
    final linear = route.animation!.value;
    final curved = _normalCurveOf(tester).transform(linear);
    expect(_flight, findsNothing);
    expect(linear, lessThan(1));
    expect(curved, isNot(closeTo(linear, 0.01)));
    expect(fade.opacity.value, closeTo(curved, 0.001));
  });

  testWidgets('ends a flight cleanly when the source unmounts mid-flight', (
    tester,
  ) async {
    final showSource = ValueNotifier(true);
    addTearDown(showSource.dispose);
    await tester.pumpWidget(
      _app(
        navigator,
        ValueListenableBuilder(
          valueListenable: showSource,
          builder: (_, show, _) =>
              show ? _page('source') : const SizedBox.expand(),
        ),
      ),
    );
    navigator.currentState!.push(_route(_destination()));
    await _startFlight(tester);
    expect(_flight, findsOneWidget);

    showSource.value = false;
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(_flight, findsNothing);
    _expectNothingHidden(tester);
  });

  testWidgets('leaves no overlay entry and no hidden source when a route is '
      'removed mid-flight', (tester) async {
    await tester.pumpWidget(_app(navigator, const SizedBox.expand()));
    navigator.currentState!.push(_route(_page('source')));
    await tester.pumpAndSettle();
    final replacement = _route(_destination());
    navigator.currentState!.pushReplacement(replacement);
    await _startFlight(tester);
    expect(_flight, findsOneWidget);

    navigator.currentState!.removeRoute(replacement);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.takeException(), isNull);
    expect(_flight, findsNothing);
    _expectNothingHidden(tester);
    await tester.pumpAndSettle();
    expect(_flight, findsNothing);
  });

  testWidgets('follows the new rects when the window resizes mid-flight', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(navigator, _page('source')));
    final route = _route(_destination());
    navigator.currentState!.push(route);
    await _startFlight(tester);
    await _midFlight(tester);
    final before = _rectOf(tester, 'dest');

    tester.view.physicalSize = const Size(1000, 700);
    tester.view.devicePixelRatio = 1;
    await tester.pump();

    final after = _rectOf(tester, 'dest');
    expect(after, isNot(before));
    _expectRect(
      tester.getRect(_drawn),
      Rect.lerp(_rectOf(tester, 'source'), after, _progress(tester))!,
    );
  });

  group(
    'flies when the route transition hides the destination at its start',
    () {
      Future<void> expectFlight(
        WidgetTester tester,
        RouteTransitionsBuilder transitionsBuilder,
      ) async {
        await tester.pumpWidget(_app(navigator, _page('source')));

        navigator.currentState!.push(
          _transitionRoute(_destination(), transitionsBuilder),
        );
        await _startFlight(tester);

        expect(_flight, findsOneWidget);
      }

      testWidgets('a page that slides in from outside the window', (
        tester,
      ) async {
        await expectFlight(
          tester,
          (context, animation, _, child) => SlideTransition(
            position: Tween(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      });

      testWidgets('a page that fades in from nothing', (tester) async {
        await expectFlight(
          tester,
          (context, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        );
      });
    },
  );

  testWidgets('flies from a source under ExcludeSemantics', (tester) async {
    await tester.pumpWidget(
      _app(navigator, ExcludeSemantics(child: _page('source'))),
    );

    navigator.currentState!.push(_route(_destination()));
    await _startFlight(tester);

    expect(_flight, findsOneWidget);
  });

  testWidgets('pairs nothing with a tagged element inside an inactive '
      'IndexedStack child or an Offstage', (tester) async {
    await tester.pumpWidget(
      _app(
        navigator,
        Stack(
          children: [
            IndexedStack(children: [const SizedBox(), _page('stacked')]),
            Offstage(child: _page('offstage')),
          ],
        ),
      ),
    );

    navigator.currentState!.push(_route(_destination()));
    await _startFlight(tester);

    expect(_flight, findsNothing);
    _expectNothingHidden(tester);
  });

  testWidgets('flies to no destination inside an inactive IndexedStack child '
      'or an Offstage, on a push or a pop', (tester) async {
    await tester.pumpWidget(_app(navigator, _page('source')));
    final hidden = Stack(
      children: [
        IndexedStack(index: 1, children: [_destination(), const SizedBox()]),
        Offstage(child: _page('offstage', alignment: Alignment.center)),
      ],
    );

    navigator.currentState!.push(_route(hidden));
    await _startFlight(tester);

    expect(_flight, findsNothing);
    _expectNothingHidden(tester);
    await tester.pumpAndSettle();

    navigator.currentState!.pop();
    await _startFlight(tester);

    expect(_flight, findsNothing);
    _expectNothingHidden(tester);
  });

  group('pairs a source in a grid under a header only when half of it or '
      'more shows in the grid', () {
    /// Scrolls a grid of 200 px cells under a 56 px header by [offset], then
    /// pushes a destination tagged [tag].
    Future<void> pushFromGrid(
      WidgetTester tester, {
      required double offset,
      required String tag,
    }) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        _app(
          navigator,
          Column(
            children: [
              const SizedBox(height: 56, width: double.infinity),
              Expanded(
                child: GridView.count(
                  controller: scroll,
                  crossAxisCount: 4,
                  children: [
                    for (var index = 0; index < 24; index++)
                      SharedElement(
                        tag: 'cell$index',
                        child: ColoredBox(
                          key: ValueKey('cell$index'),
                          color: _red,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      scroll.jumpTo(offset);
      await tester.pump();

      navigator.currentState!.push(_route(_page('dest', tag: tag)));
      await _startFlight(tester);
    }

    testWidgets('fades in place of a flight from a cell scrolled 60% under '
        'the header', (tester) async {
      await pushFromGrid(tester, offset: 120, tag: 'cell0');

      expect(_flight, findsNothing);
      _expectNothingHidden(tester);
    });

    testWidgets('flies from a cell scrolled half under the header', (
      tester,
    ) async {
      await pushFromGrid(tester, offset: 100, tag: 'cell0');

      expect(_flight, findsOneWidget);
    });

    testWidgets('flies from a cell fully inside the grid', (tester) async {
      await pushFromGrid(tester, offset: 120, tag: 'cell4');

      expect(_flight, findsOneWidget);
    });
  });

  group('a destination whose tag changes while its route is current', () {
    late ValueNotifier<Object> shown;

    setUp(() => shown = ValueNotifier<Object>('first'));
    tearDown(() => shown.dispose());

    /// A home page with a thumbnail per tag, `first` left and `second` right.
    Widget thumbnails() => const Stack(
      children: [
        Positioned(
          left: 0,
          top: 0,
          width: 60,
          height: 40,
          child: SharedElement(
            tag: 'first',
            child: ColoredBox(key: ValueKey('first'), color: _red),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          width: 60,
          height: 40,
          child: SharedElement(
            tag: 'second',
            child: ColoredBox(key: ValueKey('second'), color: _red),
          ),
        ),
      ],
    );

    /// A pager page that shows the tag in [shown] now.
    Widget pager() => ValueListenableBuilder<Object>(
      valueListenable: shown,
      builder: (context, tag, _) => Align(
        alignment: Alignment.bottomRight,
        child: SizedBox(
          width: 120,
          height: 90,
          child: SharedElement(
            tag: tag,
            child: const ColoredBox(key: ValueKey('dest'), color: _red),
          ),
        ),
      ),
    );

    testWidgets('returns on a pop to the source that shares the tag the '
        'destination shows now', (tester) async {
      await tester.pumpWidget(_app(navigator, thumbnails()));
      final route = _route(pager());
      navigator.currentState!.push(route);
      await tester.pumpAndSettle();

      shown.value = 'second';
      await tester.pump();
      navigator.currentState!.pop();
      await _startFlight(tester);
      await _midFlight(tester);

      expect(_flight, findsOneWidget);
      _expectRect(
        tester.getRect(_drawn),
        Rect.lerp(
          _rectOf(tester, 'second'),
          _rectOf(tester, 'dest'),
          _progress(tester),
        )!,
      );
      expect(_stateOf(tester, 'second').isHidden, isTrue);
      expect(_stateOf(tester, 'first').isHidden, isFalse);

      await tester.pumpAndSettle();
      expect(_flight, findsNothing);
      _expectNothingHidden(tester);
    });

    testWidgets('pairs a push with the source under the tag it shows now', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          navigator,
          ValueListenableBuilder<Object>(
            valueListenable: shown,
            builder: (context, tag, _) => _page('source', tag: tag),
          ),
        ),
      );

      shown.value = 'second';
      await tester.pump();
      navigator.currentState!.push(_route(_page('dest', tag: 'second')));
      await _startFlight(tester);

      expect(_flight, findsOneWidget);
      expect(_stateOf(tester, 'source').isHidden, isTrue);
    });

    testWidgets('fades the element out on a pop when no source shares the '
        'current tag', (tester) async {
      await tester.pumpWidget(_app(navigator, thumbnails()));
      final route = _route(pager());
      navigator.currentState!.push(route);
      await tester.pumpAndSettle();

      shown.value = 'third';
      await tester.pump();
      navigator.currentState!.pop();
      await _startFlight(tester);

      expect(_flight, findsNothing);
      expect(route.animation!.value, lessThan(1));
      expect(
        _opacityOf(tester, 'dest'),
        closeTo(
          _normalCurveOf(tester).transform(route.animation!.value),
          0.001,
        ),
      );
      _expectNothingHidden(tester);
    });
  });
}
