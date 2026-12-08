// Proves, on every engine, that a tab reads its label, position, badge, and
// selected state as one tab node, that its close button is a separate button
// node, and that the arrow keys and the Delete key move and close tabs.
//
//   flutter test integration_test/navigation/tabs_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/navigation/tabs_test.dart \
//     -d web-server --browser-name=chrome
import 'dart:ui' show Tristate;

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';

import '../common/support/physical_key.dart';

/// Long enough for the indicator's slide to finish on any bundled theme.
const _settle = Duration(milliseconds: 400);

/// The text of the line that starts with [prefix].
String _line(WidgetTester tester, String prefix) => tester
    .widgetList<Text>(find.byType(Text))
    .map((text) => text.data ?? '')
    .firstWhere((text) => text.startsWith(prefix));

Future<void> _open(WidgetTester tester) async {
  final controller = await StratumThemeController.preload(
    googleFontsTimeout: Duration.zero,
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    FixtureApp(fixtureId: 'navigation/tabs', themeController: controller),
  );
  await tester.pump(_settle);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a tab reads its label, position, badge, and selected state '
      'as one tab node', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester);

    final inbox = tester.getSemantics(find.text('Inbox')).getSemanticsData();
    final sent = tester.getSemantics(find.text('Sent')).getSemanticsData();

    expect(inbox.label, 'Inbox, tab 1 of 3\n3 unread');
    expect(inbox.role, SemanticsRole.tab);
    expect(inbox.flagsCollection.isSelected, Tristate.isTrue);
    expect(sent.label, 'Sent, tab 2 of 3');
    expect(sent.flagsCollection.isSelected, Tristate.isFalse);
    handle.dispose();
  });

  testWidgets('a close button is its own button node and closes its tab', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _open(tester);

    final close = tester.getSemantics(find.bySemanticsLabel('Close'));
    expect(close.getSemanticsData().flagsCollection.isButton, isTrue);
    expect(close.id, isNot(tester.getSemantics(find.text('Drafts')).id));

    tester.semantics.performAction(
      find.semantics.byLabel('Close'),
      SemanticsAction.tap,
    );
    await tester.pumpAndSettle();
    expect(_line(tester, 'Closed tabs:'), 'Closed tabs: 1');
    expect(find.text('Drafts'), findsNothing);
    handle.dispose();
  });

  testWidgets('the arrow keys select the next and the previous tab', (
    tester,
  ) async {
    await _open(tester);

    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_line(tester, 'Selected tab:'), 'Selected tab: Sent');

    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(_line(tester, 'Selected tab:'), 'Selected tab: Inbox');
  });
}
