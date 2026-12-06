// Proves, on every engine, that a tree row reads its text, level, position,
// and open state, that a screen reader's expand and collapse actions open and
// close it, and that the right and left arrows do the same from the keyboard.
//
//   flutter test integration_test/navigation/tree_view_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/navigation/tree_view_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';

import '../common/support/physical_key.dart';

/// Long enough for a row's slide to finish on any bundled theme.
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
    FixtureApp(fixtureId: 'navigation/tree_view', themeController: controller),
  );
  await tester.pump(_settle);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a row reads its text, level, position, and open state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _open(tester);

    expect(
      tester.getSemantics(find.text('Documents')).label,
      'Documents, level 1, 1 of 2, Collapsed',
    );
    expect(
      tester.getSemantics(find.text('Pictures')).label,
      'Pictures, level 1, 2 of 2',
    );
    handle.dispose();
  });

  testWidgets('a screen reader opens and closes a row by its expand and '
      'collapse actions', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester);

    tester.semantics.performAction(
      find.semantics.byLabel(RegExp('^Documents')),
      SemanticsAction.expand,
    );
    await tester.pumpAndSettle();
    expect(_line(tester, 'Open rows:'), 'Open rows: docs');
    expect(
      tester.getSemantics(find.text('Documents')).label,
      'Documents, level 1, 1 of 2, Expanded',
    );
    expect(
      tester.getSemantics(find.text('Invoices')).label,
      'Invoices, level 2, 1 of 2',
    );

    tester.semantics.performAction(
      find.semantics.byLabel(RegExp('^Documents')),
      SemanticsAction.collapse,
    );
    await tester.pumpAndSettle();
    expect(_line(tester, 'Open rows:'), 'Open rows: ');
    handle.dispose();
  });

  testWidgets('the right and left arrows open and close the tracked row', (
    tester,
  ) async {
    await _open(tester);

    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_line(tester, 'Open rows:'), 'Open rows: docs');

    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(_line(tester, 'Open rows:'), 'Open rows: ');
  });
}
