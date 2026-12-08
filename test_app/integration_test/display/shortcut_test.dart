// Proves, on a desktop engine, that a Command key down sent through the
// engine's key message path sinks a listening cap, while the app's
// Command+K shortcut still runs and the focused field keeps its text.
//
//   flutter test integration_test/display/shortcut_test.dart -d macos
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';

import '../common/support/physical_key.dart';

/// Long enough for the cap's sink to finish on any bundled theme.
const _settle = Duration(milliseconds: 300);

/// The text of the line that starts with [prefix].
String _line(WidgetTester tester, String prefix) => tester
    .widgetList<Text>(find.byType(Text))
    .map((text) => text.data ?? '')
    .firstWhere((text) => text.startsWith(prefix));

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'a Command key down from the engine sinks the listening cap while the '
    "app's Command+K shortcut runs and the field keeps its text",
    (tester) async {
      final controller = await StratumThemeController.preload(
        googleFontsTimeout: Duration.zero,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        FixtureApp(fixtureId: 'display/shortcut', themeController: controller),
      );
      await tester.pump(_settle);
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump(_settle);

      await tester.sendPhysicalKeyDownEvent(
        LogicalKeyboardKey.metaLeft,
        platform: 'macos',
      );
      await tester.pump(_settle);
      final capWhileHeld = _line(tester, 'Command cap:');
      await tester.sendPhysicalKeyEvent(
        LogicalKeyboardKey.keyK,
        platform: 'macos',
      );
      await tester.pump(_settle);
      final runs = _line(tester, 'Shortcut runs:');
      await tester.sendPhysicalKeyUpEvent(
        LogicalKeyboardKey.metaLeft,
        platform: 'macos',
      );
      await tester.pump(_settle);

      expect(capWhileHeld, 'Command cap: down');
      expect(runs, 'Shortcut runs: 1');
      expect(_line(tester, 'Command cap:'), 'Command cap: up');
      expect(_line(tester, 'Echo:'), 'Echo: abc');
    },
  );
}
