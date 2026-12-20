// Proves on a real browser that the app wrapper turns the browser's own
// context menu off, so a secondary click on a Stratum field shows the actions
// list, one on an app's own selectable area shows it too, and a field with no
// working action opens nothing while the browser menu stays closed. Other
// hosts have no browser menu, so every case skips there (`kIsWeb`):
//
//   flutter test integration_test/overlay/select_tooltip_web_test.dart -d chrome
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/overlay/select_tooltip_web_test.dart \
//     -d web-server --browser-name=chrome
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

/// A mouse secondary click at the centre of the widget [key] names.
Future<void> _rightClick(WidgetTester tester, Key key) async {
  await tester.tapAt(
    tester.getCenter(find.byKey(key)),
    buttons: kSecondaryButton,
    kind: PointerDeviceKind.mouse,
  );
  await tester.pumpAndSettle();
}

/// Expects the select tooltip open as the actions list.
void _expectList(WidgetTester tester) {
  final tooltip = find.byType(StratumSelectTooltip);
  expect(tooltip, findsOneWidget);
  expect(
    tester.widget<StratumSelectTooltip>(tooltip).layout,
    StratumSelectTooltipLayout.vertical,
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('right-click on a Stratum text input shows the actions list in '
      'place of the browser menu', (tester) async {
    await _launch(tester);

    await _rightClick(tester, selectTooltipFixtureInputKey);

    _expectList(tester);
  }, skip: !kIsWeb);

  testWidgets('right-click on a field shows the actions list in place of the '
      'browser menu', (tester) async {
    await _launch(tester);
    expect(BrowserContextMenu.enabled, isFalse);

    await _rightClick(tester, selectTooltipFixtureFieldKey);

    _expectList(tester);
  }, skip: !kIsWeb);

  testWidgets('a field with no working action opens nothing and leaves the '
      'browser menu closed', (tester) async {
    await _launch(tester);

    await _rightClick(tester, selectTooltipFixtureEmptyKey);

    final editor = find.descendant(
      of: find.byKey(selectTooltipFixtureEmptyKey),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(editor).focusNode.hasFocus, isTrue);
    expect(find.byType(StratumSelectTooltip), findsNothing);
    expect(BrowserContextMenu.enabled, isFalse);
  }, skip: !kIsWeb);

  testWidgets('right-click on an app\'s own selectable area shows the actions '
      'list', (tester) async {
    await _launch(tester);

    await _rightClick(tester, selectTooltipFixtureAreaKey);

    _expectList(tester);
  }, skip: !kIsWeb);
}
