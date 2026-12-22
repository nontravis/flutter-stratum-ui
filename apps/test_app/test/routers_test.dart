import 'package:flutter/widgets.dart' show ValueKey;
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';

import 'support/router_probe.dart';

/// A flight in the overlay that moves a tagged element between two pages.
final Finder _flight = find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString() == 'SharedElementFlightView',
);

/// The page of a container transform growing out of its source.
final Finder _growth = find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString() == 'SharedElementScreenView',
);

Finder _key(String name) => find.byKey(ValueKey(name));

Future<StratumThemeController> _preload(WidgetTester tester) async =>
    (await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    ))!;

/// Taps [name] and lets the route start moving, so a flight is in the overlay.
Future<void> _tapAndStart(WidgetTester tester, String name) async {
  await tester.tap(_key(name));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
}

/// Opens a page, checks its flight, goes back, and opens the overlay, on one
/// router, with its screens in a nested stack or in the root one.
Future<void> _prove(
  WidgetTester tester,
  StratumThemeController theme,
  RouterKind kind, {
  required bool nested,
}) async {
  await tester.pumpWidget(routerProbe(kind, nested: nested, theme: theme));
  await tester.pumpAndSettle();
  expect(_key('home'), findsOneWidget);
  expect(_key('outside'), nested ? findsOneWidget : findsNothing);

  await _tapAndStart(tester, 'openTransition');
  expect(_flight, findsOneWidget);
  await tester.pumpAndSettle();
  expect(_flight, findsNothing);
  expect(_key('transitionPage'), findsOneWidget);
  expect(_key('outside'), nested ? findsOneWidget : findsNothing);
  await tester.tap(_key('back'));
  await tester.pumpAndSettle();
  expect(_key('transitionPage'), findsNothing);
  expect(_key('home'), findsOneWidget);

  await _tapAndStart(tester, 'openContainer');
  expect(_growth, findsOneWidget);
  await tester.pumpAndSettle();
  expect(_key('containerPage'), findsOneWidget);
  expect(_key('outside'), nested ? findsOneWidget : findsNothing);
  await tester.tap(_key('back'));
  await tester.pumpAndSettle();
  expect(_key('containerPage'), findsNothing);
  expect(_key('home'), findsOneWidget);

  if (kind == RouterKind.navigator) {
    await _tapAndStart(tester, 'openContainerRoute');
    expect(_growth, findsOneWidget);
    await tester.pumpAndSettle();
    expect(_growth, findsOneWidget);
    expect(_key('containerRoutePage'), findsOneWidget);
    expect(_key('outside'), nested ? findsOneWidget : findsNothing);
    await tester.tap(_key('back'));
    await tester.pumpAndSettle();
    expect(_key('containerRoutePage'), findsNothing);
    expect(_growth, findsNothing);
    expect(_key('home'), findsOneWidget);
  }

  await tester.tap(_key('openOverlay'));
  await tester.pumpAndSettle();
  expect(_key('overlayBody'), findsOneWidget);
  await tester.tap(_key('closeOverlay'));
  await tester.pumpAndSettle();
  expect(_key('overlayBody'), findsNothing);
  expect(_key('home'), findsOneWidget);
}

void main() {
  for (final entry in const {
    RouterKind.navigator: 'Navigator',
    RouterKind.goRouter: 'go_router',
    RouterKind.autoRoute: 'auto_route',
  }.entries) {
    testWidgets('mounts a route, a page, a transition, an overlay, and a '
        'shared flight under ${entry.value}', (tester) async {
      final theme = await _preload(tester);

      await _prove(tester, theme, entry.key, nested: false);
      await _prove(tester, theme, entry.key, nested: true);
    });
  }
}
