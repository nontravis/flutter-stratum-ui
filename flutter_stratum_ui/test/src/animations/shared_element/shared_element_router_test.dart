import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_registry.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../components/common/fakes/fake_stratum_theme.dart';

const _tag = 'item';
const _transition = Duration(milliseconds: 300);

final Finder _flight = find.byType(SharedElementFlightView);

/// The destination's box in the flight, drawn over the fading source's.
final Finder _drawn = find
    .descendant(of: _flight, matching: find.byType(ColoredBox))
    .last;

/// A root app with no hero controller scope, as a router that builds its own
/// navigators gives.
Widget _app(GlobalKey<NavigatorState> navigator, Widget home) => WidgetsApp(
  color: const Color(0xFF000000),
  navigatorKey: navigator,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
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

Widget _element(String name, Alignment alignment, Size size) => Align(
  alignment: alignment,
  child: SizedBox.fromSize(
    size: size,
    child: SharedElement(
      tag: _tag,
      child: ColoredBox(key: ValueKey(name), color: const Color(0xFFFF0000)),
    ),
  ),
);

PageRoute<void> _route(Widget page) => PageRouteBuilder<void>(
  transitionDuration: _transition,
  reverseTransitionDuration: _transition,
  pageBuilder: (context, _, _) => page,
);

/// A navigator nested in a page, whose first page is [first].
Widget _nested(GlobalKey<NavigatorState> key, Widget first) =>
    Navigator(key: key, onGenerateRoute: (settings) => _route(first));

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

Future<void> _startFlight(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  setUp(SharedElementRegistry.instance.reset);

  testWidgets('flies a tagged pair when a page list pushes the page', (
    tester,
  ) async {
    Widget app(List<Page<Object?>> pages) => MaterialApp(
      builder: (context, _) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: Navigator(pages: pages, onDidRemovePage: (_) {}),
      ),
    );
    final home = MaterialPage<void>(
      key: const ValueKey('home'),
      child: _element('source', Alignment.topLeft, const Size(60, 40)),
    );
    await tester.pumpWidget(app([home]));

    await tester.pumpWidget(
      app([
        home,
        MaterialPage<void>(
          key: const ValueKey('next'),
          child: _element('dest', Alignment.bottomRight, const Size(120, 90)),
        ),
      ]),
    );
    await _startFlight(tester);

    expect(_flight, findsOneWidget);
    await tester.pumpAndSettle();
    expect(_flight, findsNothing);
  });

  testWidgets('flies between a nested navigator with no hero controller scope '
      'and the root navigator', (tester) async {
    final root = GlobalKey<NavigatorState>();
    final inner = GlobalKey<NavigatorState>();
    const small = Size(60, 40);
    const large = Size(120, 90);

    // Source in the nested stack, destination pushed on the root.
    await tester.pumpWidget(
      _app(root, _nested(inner, _element('source', Alignment.topLeft, small))),
    );
    final toRoot = _route(_element('dest', Alignment.bottomRight, large));
    root.currentState!.push(toRoot);
    await _startFlight(tester);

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

    // Source on the root, destination pushed on the nested stack.
    final rootKey = GlobalKey<NavigatorState>();
    final nested = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _app(
        rootKey,
        Stack(
          children: [
            _element('source', Alignment.bottomRight, large),
            _nested(nested, const SizedBox.expand()),
          ],
        ),
      ),
    );
    final toNested = _route(_element('dest', Alignment.topLeft, small));
    nested.currentState!.push(toNested);
    await _startFlight(tester);

    expect(_flight, findsOneWidget);
    _expectRect(
      tester.getRect(_drawn),
      Rect.lerp(
        _rectOf(tester, 'source'),
        _rectOf(tester, 'dest'),
        _progress(tester),
      )!,
    );
  });

  testWidgets('flies to the first page of a nested navigator that an outer '
      'route brings in, and back on its pop', (tester) async {
    final root = GlobalKey<NavigatorState>();
    final inner = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _app(root, _element('source', Alignment.topLeft, const Size(60, 40))),
    );

    root.currentState!.push(
      _route(
        _nested(
          inner,
          _element('dest', Alignment.bottomRight, const Size(120, 90)),
        ),
      ),
    );
    await _startFlight(tester);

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

    root.currentState!.pop();
    await _startFlight(tester);

    expect(_flight, findsOneWidget);
    expect(_progress(tester), lessThan(1));
    await tester.pumpAndSettle();
    expect(_flight, findsNothing);
    expect(find.byKey(const ValueKey('dest')), findsNothing);
  });
}
