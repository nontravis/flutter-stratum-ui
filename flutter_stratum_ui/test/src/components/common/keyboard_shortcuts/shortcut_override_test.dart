import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/application/stratum_application.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/reserved_web_keys.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_resolution.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../themes/theme_runtime_fakes.dart';
import '../fakes/assertion_matchers.dart';

const _boxKey = Key('box');

const _primaryS = [StratumKey.primary(), StratumKey.character('S')];
const _primaryShiftS = [
  StratumKey.primary(),
  StratumKey.shift(),
  StratumKey.character('S'),
];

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

/// A scope of [shortcuts] under a setup holding [overrides], with a focused
/// box inside it.
Widget _setup(
  Map<String, StratumShortcutOverride> overrides,
  List<StratumKeyboardShortcut> shortcuts, {
  bool skipsEqualKeysCheck = false,
  bool skipsReservedKeysCheck = false,
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: ShortcutSetup(
    overrides: overrides,
    child: StratumShortcutScope(
      shortcuts: shortcuts,
      debugSkipsEqualKeysCheck: skipsEqualKeysCheck,
      debugSkipsReservedKeysCheck: skipsReservedKeysCheck,
      child: const Focus(
        key: _boxKey,
        autofocus: true,
        child: SizedBox.square(dimension: 10),
      ),
    ),
  ),
);

/// Presses [modifiers] and [key] together.
Future<void> _press(
  WidgetTester tester,
  List<LogicalKeyboardKey> modifiers, [
  LogicalKeyboardKey key = LogicalKeyboardKey.keyS,
]) async {
  for (final modifier in modifiers) {
    await tester.sendKeyDownEvent(modifier);
  }
  await tester.sendKeyEvent(key);
  for (final modifier in modifiers.reversed) {
    await tester.sendKeyUpEvent(modifier);
  }
  await tester.pump();
}

const List<LogicalKeyboardKey> _control = [LogicalKeyboardKey.controlLeft];
const List<LogicalKeyboardKey> _command = [LogicalKeyboardKey.metaLeft];
const List<LogicalKeyboardKey> _controlShift = [
  LogicalKeyboardKey.controlLeft,
  LogicalKeyboardKey.shiftLeft,
];

/// Control, Shift, and S for "save" on Windows alone.
final _windowsOnly = {
  'save': StratumShortcutOverride.platforms({
    TargetPlatform.windows: const [
      StratumKey.control(),
      StratumKey.shift(),
      StratumKey.character('S'),
    ],
  }),
};

ResolvedShortcut _resolve(WidgetTester tester, StratumKeyboardShortcut s) =>
    resolveShortcut(tester.element(find.byKey(_boxKey)), s);

void main() {
  group('A shortcut override by id', () {
    testWidgets('new keys run the action, the declared keys run nothing, and '
        'the shortcut resolves to the new keys', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save', _primaryS);
      await tester.pumpWidget(
        _setup({'save': StratumShortcutOverride.keys(_primaryShiftS)}, [save]),
      );

      await _press(tester, _control);
      expect(runs.of('save'), 0);
      await _press(tester, _controlShift);
      expect(runs.of('save'), 1);
      expect(_resolve(tester, save).keys, const [
        StratumKey.control(),
        StratumKey.shift(),
        StratumKey.character('S'),
      ]);
    });

    testWidgets('keys for one platform run there in place of the declared '
        'keys', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save', _primaryS);
      await tester.pumpWidget(_setup(_windowsOnly, [save]));

      await _press(tester, _control);
      await _press(tester, _controlShift);

      expect(runs.of('save'), 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('a platform with no entry keeps the declared keys', (
      tester,
    ) async {
      final runs = _Runs();
      final save = runs.shortcut('save', _primaryS);
      await tester.pumpWidget(_setup(_windowsOnly, [save]));

      await _press(tester, _command);

      expect(runs.of('save'), 1);
      expect(_resolve(tester, save).keys, const [
        StratumKey.command(),
        StratumKey.character('S'),
      ]);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('off runs nothing on the declared keys, shows no caps, and '
        'leaves the keys to an outer scope', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save', _primaryS);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ShortcutSetup(
            overrides: const {'save': StratumShortcutOverride.off()},
            child: StratumShortcutScope(
              shortcuts: [runs.shortcut('store', _primaryS)],
              child: StratumShortcutScope(
                shortcuts: [save],
                child: const Focus(
                  key: _boxKey,
                  autofocus: true,
                  child: SizedBox.square(dimension: 10),
                ),
              ),
            ),
          ),
        ),
      );

      await _press(tester, _control);
      final resolved = _resolve(tester, save);

      expect(runs.of('save'), 0);
      expect(runs.of('store'), 1);
      expect(resolved.canRun, isFalse);
      expect(resolved.showsCaps, isFalse);
      expect(resolved.run, isNull);
      expect(resolved.keys, isEmpty);
    });

    testWidgets('an override for an id no scope declares raises no error, and '
        'a scope that declares the id later takes it', (tester) async {
      final runs = _Runs();
      final overrides = {
        'export': StratumShortcutOverride.keys(_primaryShiftS),
      };
      await tester.pumpWidget(_setup(overrides, const []));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        _setup(overrides, [runs.shortcut('export', _primaryS)]),
      );
      await _press(tester, _control);
      await _press(tester, _controlShift);

      expect(runs.of('export'), 1);
    });

    testWidgets('a changed override reaches a mounted scope', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save', _primaryS);
      await tester.pumpWidget(_setup(const {}, [save]));
      await tester.pumpWidget(
        _setup({'save': StratumShortcutOverride.keys(_primaryShiftS)}, [save]),
      );

      await _press(tester, _control);
      await _press(tester, _controlShift);

      expect(runs.of('save'), 1);
      expect(_resolve(tester, save).keys, const [
        StratumKey.control(),
        StratumKey.shift(),
        StratumKey.character('S'),
      ]);
    });

    testWidgets('an override onto the keys of another shortcut in one scope '
        'fails an assert naming both ids', (tester) async {
      final runs = _Runs();
      await tester.pumpWidget(
        _setup(
          {'save as': StratumShortcutOverride.keys(_primaryS)},
          [
            runs.shortcut('save', _primaryS),
            runs.shortcut('save as', _primaryShiftS),
          ],
        ),
      );

      final error = tester.takeException();
      expect(error, isAssertionNaming("'save'"));
      expect(error, isAssertionNaming("'save as'"));
    });

    testWidgets('an override onto a reserved web key fails an assert, and a '
        'release build binds nothing and hides the caps', (tester) async {
      debugIsWebOverride = true;
      addTearDown(() => debugIsWebOverride = null);
      final runs = _Runs();
      final close = runs.shortcut('close', _primaryS);
      final overrides = {
        'close': StratumShortcutOverride.keys(const [
          StratumKey.primary(),
          StratumKey.character('W'),
        ]),
      };
      await tester.pumpWidget(_setup(overrides, [close]));
      final error = tester.takeException();

      await tester.pumpWidget(
        _setup(overrides, [close], skipsReservedKeysCheck: true),
      );
      await _press(tester, _control, LogicalKeyboardKey.keyW);
      final resolved = _resolve(tester, close);

      expect(error, isAssertionNaming("'close'"));
      expect(runs.of('close'), 0);
      expect(resolved.showsCaps, isFalse);
    });

    testWidgets('StratumApplication hands its overrides to the scopes under '
        'its app', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save', _primaryS);
      await tester.pumpWidget(
        StratumApplication(
          controller: await StratumThemeController.preload(
            bundle: FakeThemeBundle(),
          ),
          shortcutOverrides: {
            'save': StratumShortcutOverride.keys(_primaryShiftS),
          },
          appBuilder: (context, stratum) => WidgetsApp(
            color: const Color(0xFF000000),
            builder: (context, _) => StratumShortcutScope(
              shortcuts: [save],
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

      await _press(tester, _control);
      await _press(tester, _controlShift);

      expect(runs.of('save'), 1);
    });
  });
}
