// Proves on a device that an EndUser's shortcut choice is kept through the
// default widget settings store: it survives a rebuild of the app on a fresh
// controller preloaded from the same store, a reset by id drops that one, a
// reset of all settings drops every one, and a user switch loads that user's
// choices.
//
//   flutter test integration_test/common/keyboard_shortcuts_test.dart -d macos
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _boxKey = Key('box');

const _userId = 'keyboard-shortcuts-user';

/// The storage-key head of every kept shortcut choice of the device box.
const _devicePrefix = 'stratum/d/stratum.keyboard_shortcuts/';

const _controlS = [StratumKey.control(), StratumKey.character('S')];
const _controlO = [StratumKey.control(), StratumKey.character('O')];
const _controlJ = [StratumKey.control(), StratumKey.character('J')];

/// Counts the runs of each shortcut id.
class _Runs {
  final Map<String, int> _counts = {};

  int of(String id) => _counts[id] ?? 0;

  StratumKeyboardShortcut shortcut(String id, List<StratumKey> keys) =>
      StratumKeyboardShortcut(
        id: id,
        keys: keys,
        onInvoked: () => _counts[id] = of(id) + 1,
      );
}

/// Mounts an app over [settings] with "save" on Control S and "open" on
/// Control O around a focused box.
Future<void> _launch(
  WidgetTester tester,
  StratumThemeController theme,
  StratumWidgetSettingsController settings,
  _Runs runs,
) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    StratumApplication(
      controller: theme,
      widgetSettings: settings,
      appBuilder: (context, stratum) => WidgetsApp(
        color: const Color(0xFF000000),
        builder: (context, _) => StratumShortcutScope(
          shortcuts: [
            runs.shortcut('save', _controlS),
            runs.shortcut('open', _controlO),
          ],
          child: const Focus(
            key: _boxKey,
            autofocus: true,
            child: SizedBox.square(dimension: 10),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

StratumShortcutChoices _choices(WidgetTester tester) =>
    StratumShortcutChoices.of(tester.element(find.byKey(_boxKey)));

/// Presses Control and [key] together.
Future<void> _pressControl(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump();
}

/// Clears the device box and the test user's box of the default store.
Future<void> _clearStore() async {
  final settings = await StratumWidgetSettingsController.preload();
  await settings.resetAll();
  await settings.clearUser(_userId);
  settings.dispose();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a shortcut choice kept through the default store survives a '
      'restart, goes with a reset by id or of all settings, and follows a '
      'user switch', (tester) async {
    await _clearStore();
    addTearDown(_clearStore);
    final theme = await StratumThemeController.preload();
    addTearDown(theme.dispose);
    final runs = _Runs();

    final first = await StratumWidgetSettingsController.preload();
    addTearDown(first.dispose);
    await _launch(tester, theme, first, runs);
    final choices = _choices(tester);
    await choices.setKeys('save', _controlJ);
    await choices.turnOff('open');
    final stored = await StratumSharedPreferencesSettingStore().read(
      _devicePrefix,
    );
    expect(stored, hasLength(2), reason: 'both choices reached the store');

    final settings = await StratumWidgetSettingsController.preload();
    addTearDown(settings.dispose);
    await _launch(tester, theme, settings, runs);
    await _pressControl(tester, LogicalKeyboardKey.keyJ);
    await _pressControl(tester, LogicalKeyboardKey.keyO);
    expect(runs.of('save'), 1, reason: 'the kept keys run after a restart');
    expect(runs.of('open'), 0, reason: 'a kept off stays off after a restart');

    await settings.resetId('stratum.keyboard_shortcuts', 'save');
    await tester.pump();
    await _pressControl(tester, LogicalKeyboardKey.keyS);
    await _pressControl(tester, LogicalKeyboardKey.keyO);
    expect(runs.of('save'), 2, reason: 'a reset by id drops that choice');
    expect(runs.of('open'), 0, reason: 'a reset by id keeps the others');

    await settings.resetAll();
    await tester.pump();
    await _pressControl(tester, LogicalKeyboardKey.keyO);
    expect(runs.of('open'), 1, reason: 'a reset of all drops every choice');

    await settings.switchUser(_userId);
    await tester.pump();
    await _choices(tester).setKeys('save', _controlJ);
    await settings.switchUser(null);
    await tester.pump();
    await _pressControl(tester, LogicalKeyboardKey.keyS);
    expect(runs.of('save'), 3, reason: 'the device box has no choice');

    await settings.switchUser(_userId);
    await tester.pump();
    await _pressControl(tester, LogicalKeyboardKey.keyJ);
    expect(runs.of('save'), 4, reason: "a switch loads that user's choice");
  });
}
