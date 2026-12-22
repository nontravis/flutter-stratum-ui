// Proves on a real engine that a touch long-press on a field and on an app's
// own selectable area opens the row of actions above the selection.
//
//   flutter test integration_test/overlay/select_tooltip_test.dart -d <device>
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/overlay/select_tooltip_fixture.dart';

/// Mounts the fixture under the app wrapper, the way an app mounts it.
Future<void> _launch(WidgetTester tester) async {
  final theme = await StratumThemeController.preload();
  addTearDown(theme.dispose);
  await tester.pumpWidget(
    StratumApplication(
      controller: theme,
      appBuilder: (context, stratum) => MaterialApp(
        builder: stratum.builder,
        home: const Scaffold(body: SelectTooltipFixture()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The rect of the one select tooltip on screen.
Rect _tooltipRect(WidgetTester tester) =>
    tester.getRect(find.byType(StratumSelectTooltip));

/// The one select tooltip on screen.
StratumSelectTooltip _tooltip(WidgetTester tester) =>
    tester.widget<StratumSelectTooltip>(find.byType(StratumSelectTooltip));

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('long-press on a real engine opens the row beside the '
      'selection of a field', (tester) async {
    await _launch(tester);

    await tester.longPress(find.byKey(selectTooltipFixtureFieldKey));
    await tester.pumpAndSettle();

    expect(find.byType(StratumSelectTooltip), findsOneWidget);
    expect(_tooltip(tester).layout, StratumSelectTooltipLayout.horizontal);
    expect(
      _tooltipRect(tester).bottom,
      lessThanOrEqualTo(
        tester.getRect(find.byKey(selectTooltipFixtureFieldKey)).center.dy,
      ),
    );
  });

  testWidgets('target size: each select tooltip button meets the platform '
      'size', (tester) async {
    final handle = tester.ensureSemantics();
    await _launch(tester);

    await tester.longPress(find.byKey(selectTooltipFixtureFieldKey));
    await tester.pumpAndSettle();

    expect(find.byType(StratumSelectTooltip), findsOneWidget);
    await expectLater(
      tester,
      meetsGuideline(
        defaultTargetPlatform == TargetPlatform.iOS
            ? iOSTapTargetGuideline
            : androidTapTargetGuideline,
      ),
    );
    handle.dispose();
  });

  testWidgets('long-press on a real engine opens the row beside the '
      'selection of an app\'s own selectable area', (tester) async {
    await _launch(tester);

    await tester.longPress(find.byKey(selectTooltipFixtureAreaKey));
    await tester.pumpAndSettle();

    expect(find.byType(StratumSelectTooltip), findsOneWidget);
    expect(_tooltip(tester).layout, StratumSelectTooltipLayout.horizontal);
    expect(
      _tooltipRect(tester).bottom,
      lessThanOrEqualTo(
        tester.getRect(find.byKey(selectTooltipFixtureAreaKey)).center.dy,
      ),
    );
  });
}
