import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/reserved_web_keys.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_choices.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_resolution.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_choice_result.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_setting_store.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_settings_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_settings_scope.dart';
import 'package:flutter_test/flutter_test.dart';

const _boxKey = Key('box');

const _primaryS = [StratumKey.primary(), StratumKey.character('S')];
const _primaryO = [StratumKey.primary(), StratumKey.character('O')];
const _controlJ = [StratumKey.control(), StratumKey.character('J')];
const _controlO = [StratumKey.control(), StratumKey.character('O')];

const List<LogicalKeyboardKey> _control = [LogicalKeyboardKey.controlLeft];
const List<LogicalKeyboardKey> _controlShift = [
  LogicalKeyboardKey.controlLeft,
  LogicalKeyboardKey.shiftLeft,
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

const Widget _focusedBox = Focus(
  key: _boxKey,
  autofocus: true,
  child: SizedBox.square(dimension: 10),
);

/// [child] under a shortcut setup holding [overrides], under a settings
/// scope of [settings] when one is given.
Widget _app(
  Widget child, {
  Map<String, StratumShortcutOverride> overrides = const {},
  StratumWidgetSettingsController? settings,
}) {
  final setup = ShortcutSetup(overrides: overrides, child: child);
  return Directionality(
    textDirection: TextDirection.ltr,
    child: settings == null
        ? setup
        : StratumWidgetSettings(controller: settings, child: setup),
  );
}

/// One scope of [shortcuts] around the focused box.
Widget _scope(List<StratumKeyboardShortcut> shortcuts) =>
    StratumShortcutScope(shortcuts: shortcuts, child: _focusedBox);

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

StratumShortcutChoices _choices(WidgetTester tester) =>
    StratumShortcutChoices.of(tester.element(find.byKey(_boxKey)));

ResolvedShortcut _resolve(WidgetTester tester, StratumKeyboardShortcut s) =>
    resolveShortcut(tester.element(find.byKey(_boxKey)), s);

Future<StratumWidgetSettingsController> _settings(
  WidgetTester tester, [
  StratumMemorySettingStore? store,
]) async {
  final controller = await StratumWidgetSettingsController.preload(
    store: store ?? StratumMemorySettingStore(),
  );
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  group('An EndUser shortcut choice', () {
    testWidgets('free new keys run the action, the old keys run nothing, and '
        'the shortcut resolves to the new keys', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save', _primaryS);
      await tester.pumpWidget(_app(_scope([save])));

      final result = await _choices(tester).setKeys('save', _controlJ);
      await tester.pump();
      await _press(tester, _control);
      await _press(tester, _control, LogicalKeyboardKey.keyJ);

      expect(result, const StratumShortcutChoiceResult.done());
      expect(runs.of('save'), 1);
      expect(_resolve(tester, save).keys, _controlJ);
    });

    testWidgets('turning a single-character shortcut off runs nothing and '
        'hides its caps', (tester) async {
      final runs = _Runs();
      final next = runs.shortcut('next', const [StratumKey.character('J')]);
      await tester.pumpWidget(_app(_scope([next])));

      await _choices(tester).turnOff('next');
      await tester.pump();
      await _press(tester, const [], LogicalKeyboardKey.keyJ);
      final resolved = _resolve(tester, next);

      expect(runs.of('next'), 0);
      expect(resolved.canRun, isFalse);
      expect(resolved.showsCaps, isFalse);
      expect(resolved.keys, isEmpty);
    });

    testWidgets('a reset returns changed keys to the declared keys', (
      tester,
    ) async {
      final runs = _Runs();
      final save = runs.shortcut('save', _primaryS);
      await tester.pumpWidget(_app(_scope([save])));

      final choices = _choices(tester);
      await choices.setKeys('save', _controlJ);
      await choices.reset('save');
      await tester.pump();
      await _press(tester, _control, LogicalKeyboardKey.keyJ);
      await _press(tester, _control);

      expect(runs.of('save'), 1);
      expect(_resolve(tester, save).keys, const [
        StratumKey.control(),
        StratumKey.character('S'),
      ]);
    });

    testWidgets('a reset after turning off turns the shortcut on with the '
        'declared keys', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save', _primaryS);
      await tester.pumpWidget(_app(_scope([save])));

      final choices = _choices(tester);
      await choices.turnOff('save');
      await choices.reset('save');
      await tester.pump();
      await _press(tester, _control);

      expect(runs.of('save'), 1);
      expect(_resolve(tester, save).showsCaps, isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('a choice wins over the app override, whose keys run nothing, '
        'and a reset brings the override back', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save', _primaryS);
      final overrides = {
        'save': StratumShortcutOverride.keys(const [
          StratumKey.control(),
          StratumKey.shift(),
          StratumKey.character('S'),
        ]),
      };
      await tester.pumpWidget(_app(_scope([save]), overrides: overrides));

      await _choices(tester).setKeys('save', _controlJ);
      await tester.pump();
      await _press(tester, _controlShift);
      await _press(tester, _control, LogicalKeyboardKey.keyJ);
      final chosenRuns = runs.of('save');

      await _choices(tester).reset('save');
      await tester.pump();
      await _press(tester, _controlShift);

      expect(chosenRuns, 1);
      expect(runs.of('save'), 2);
    });

    group('keys another shortcut holds are refused with its id, and the old '
        'keys stay', () {
      Future<void> expectTaken(
        WidgetTester tester,
        _Runs runs,
        Widget scopes,
      ) async {
        await tester.pumpWidget(_app(scopes));

        final result = await _choices(tester).setKeys('save', _controlO);
        await tester.pump();
        await _press(tester, _control);
        await _press(tester, _control, LogicalKeyboardKey.keyO);

        expect(result, const StratumShortcutChoiceResult.taken('open'));
        expect(runs.of('save'), 1);
        expect(runs.of('open'), 1);
      }

      testWidgets('in the same scope', (tester) async {
        final runs = _Runs();
        await expectTaken(
          tester,
          runs,
          _scope([
            runs.shortcut('save', _primaryS),
            runs.shortcut('open', _primaryO),
          ]),
        );
      });

      testWidgets('in an outer scope', (tester) async {
        final runs = _Runs();
        await expectTaken(
          tester,
          runs,
          StratumShortcutScope(
            shortcuts: [runs.shortcut('open', _primaryO)],
            child: _scope([runs.shortcut('save', _primaryS)]),
          ),
        );
      });

      testWidgets('in an inner scope', (tester) async {
        final runs = _Runs();
        await expectTaken(
          tester,
          runs,
          StratumShortcutScope(
            shortcuts: [runs.shortcut('save', _primaryS)],
            child: _scope([runs.shortcut('open', _primaryO)]),
          ),
        );
      });
    });

    testWidgets('keys only a sibling scope holds are free', (tester) async {
      final runs = _Runs();
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              _scope([runs.shortcut('save', _primaryS)]),
              StratumShortcutScope(
                shortcuts: [runs.shortcut('open', _primaryO)],
                child: const SizedBox.square(dimension: 10),
              ),
            ],
          ),
        ),
      );

      final result = await _choices(tester).setKeys('save', _controlO);

      expect(result, const StratumShortcutChoiceResult.done());
    });

    testWidgets('a reserved web key is refused on the web, naming the key, '
        'and the old keys stay', (tester) async {
      debugIsWebOverride = true;
      addTearDown(() => debugIsWebOverride = null);
      final runs = _Runs();
      await tester.pumpWidget(_app(_scope([runs.shortcut('save', _primaryS)])));

      final result = await _choices(tester).setKeys('save', const [
        StratumKey.control(),
        StratumKey.character('W'),
      ]);
      await tester.pump();
      await _press(tester, _control);

      expect(
        result,
        const StratumShortcutChoiceResult.reserved(StratumKey.character('W')),
      );
      expect(runs.of('save'), 1);
    });

    testWidgets('the same keys are free off the web', (tester) async {
      debugIsWebOverride = false;
      addTearDown(() => debugIsWebOverride = null);
      final runs = _Runs();
      await tester.pumpWidget(_app(_scope([runs.shortcut('save', _primaryS)])));

      final result = await _choices(tester).setKeys('save', const [
        StratumKey.control(),
        StratumKey.character('W'),
      ]);

      expect(result, const StratumShortcutChoiceResult.done());
    });

    testWidgets('with no shortcut setup above, a choice holds for the session '
        'with no error', (tester) async {
      final runs = _Runs();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: _scope([runs.shortcut('save', _primaryS)]),
        ),
      );
      await _choices(tester).setKeys('save', _controlJ);
      await tester.pump();
      await _press(tester, _control, LogicalKeyboardKey.keyJ);

      expect(runs.of('save'), 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('with no widget settings above the setup, a choice holds for '
        'the session with no error', (tester) async {
      final runs = _Runs();
      await tester.pumpWidget(_app(_scope([runs.shortcut('save', _primaryS)])));

      await _choices(tester).turnOff('save');
      await tester.pump();
      await _press(tester, _control);

      expect(runs.of('save'), 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a choice kept through widget settings holds on a fresh '
        'controller over the same store, labels and primary included', (
      tester,
    ) async {
      final store = StratumMemorySettingStore();
      final chosen = [
        const StratumKey.primary(label: 'Mod'),
        const StratumKey.character(
          '%',
          logicalKey: LogicalKeyboardKey.percent,
          label: 'Per:cent',
        ),
      ];
      final runs = _Runs();
      final save = runs.shortcut('save', _primaryS);
      final first = await _settings(tester, store);
      await tester.pumpWidget(_app(_scope([save]), settings: first));
      await _choices(tester).setKeys('save', chosen);
      await tester.pump();

      final second = await _settings(tester, store);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(_scope([save]), settings: second));

      expect(_resolve(tester, save).keys, const [
        StratumKey.control(label: 'Mod'),
        StratumKey.character(
          '%',
          logicalKey: LogicalKeyboardKey.percent,
          label: 'Per:cent',
        ),
      ]);
    });

    testWidgets('a stored value no key reads back is no choice', (
      tester,
    ) async {
      final store = StratumMemorySettingStore(
        values: {
          'stratum/d/stratum.keyboard_shortcuts/i/save/keys': const [
            'not a key',
          ],
        },
      );
      final runs = _Runs();
      final save = runs.shortcut('save', _primaryS);
      final settings = await _settings(tester, store);
      await tester.pumpWidget(_app(_scope([save]), settings: settings));

      await _press(tester, _control);

      expect(runs.of('save'), 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a kept choice equal to the keys of a scope mounted later '
        'raises no assert', (tester) async {
      final runs = _Runs();
      final settings = await _settings(tester);
      await tester.pumpWidget(
        _app(_scope([runs.shortcut('save', _primaryS)]), settings: settings),
      );
      await _choices(tester).setKeys('save', _controlO);
      await tester.pump();

      await tester.pumpWidget(
        _app(
          _scope([
            runs.shortcut('save', _primaryS),
            runs.shortcut('open', _primaryO),
          ]),
          settings: settings,
        ),
      );

      expect(tester.takeException(), isNull);
    });

    for (final (name, keys) in [
      ('no keys', const <StratumKey>[]),
      ('modifiers only', const [StratumKey.control(), StratumKey.shift()]),
      (
        'two keys besides the modifiers',
        const [
          StratumKey.control(),
          StratumKey.character('J'),
          StratumKey.character('K'),
        ],
      ),
    ]) {
      testWidgets('$name are refused as invalid with no error, and the old '
          'keys stay', (tester) async {
        final runs = _Runs();
        final store = StratumMemorySettingStore();
        final settings = await _settings(tester, store);
        await tester.pumpWidget(
          _app(_scope([runs.shortcut('save', _primaryS)]), settings: settings),
        );

        final result = await _choices(tester).setKeys('save', keys);
        await tester.pump();
        await _press(tester, _control);

        expect(result, const StratumShortcutChoiceResult.invalid());
        expect(runs.of('save'), 1);
        expect(store.values, isEmpty);
      });
    }

    testWidgets('a choice under a scope with no setup above stays in that '
        'tree and goes with it', (tester) async {
      final runs = _Runs();
      Widget tree() => Directionality(
        textDirection: TextDirection.ltr,
        child: _scope([runs.shortcut('save', _primaryS)]),
      );
      await tester.pumpWidget(tree());
      await _choices(tester).setKeys('save', _controlJ);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(tree());
      await _press(tester, _control);

      expect(runs.of('save'), 1);
    });
  });
}
