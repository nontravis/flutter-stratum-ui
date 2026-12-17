import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/application/stratum_application.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/hardware_keyboard_presence.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_resolution.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../themes/theme_runtime_fakes.dart';

const _channel = MethodChannel('stratum_ui/hardware_keyboard');

const _boxKey = Key('box');

const _primaryS = [StratumKey.primary(), StratumKey.character('S')];

/// A "save" shortcut that counts its runs.
class _Save {
  int runs = 0;

  late final StratumKeyboardShortcut shortcut = StratumKeyboardShortcut(
    id: 'save',
    keys: _primaryS,
    onInvoked: () => runs++,
  );
}

/// A scope declaring [save] around a focused box; [setup] wraps the scope
/// when given.
Widget _scope(_Save save, {Widget Function(Widget scope)? setup}) {
  final scope = StratumShortcutScope(
    shortcuts: [save.shortcut],
    child: const Focus(
      key: _boxKey,
      autofocus: true,
      child: SizedBox.square(dimension: 10),
    ),
  );
  return Directionality(
    textDirection: TextDirection.ltr,
    child: setup?.call(scope) ?? scope,
  );
}

/// A scope under a setup with [visibility].
Widget _setup(_Save save, StratumShortcutHintVisibility visibility) => _scope(
  save,
  setup: (scope) => ShortcutSetup(
    overrides: const {},
    hintVisibility: visibility,
    child: scope,
  ),
);

bool _showsCaps(WidgetTester tester, _Save save) => resolveShortcut(
  tester.element(find.byKey(_boxKey)),
  save.shortcut,
).showsCaps;

/// Answers the start-up question of the native keyboard check with
/// [connected].
void _answerAtStart(WidgetTester tester, {required bool connected}) {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    _channel,
    (call) async => call.method == 'isKeyboardConnected' ? connected : null,
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _channel,
      null,
    ),
  );
}

/// Sends the native keyboard check's change call with [connected].
Future<void> _report(WidgetTester tester, {required bool connected}) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    _channel.name,
    _channel.codec.encodeMethodCall(MethodCall('keyboardConnected', connected)),
    (_) {},
  );
  await tester.pump();
}

Future<void> _pressPrimaryS(WidgetTester tester) async {
  final primary = defaultTargetPlatform == TargetPlatform.macOS
      ? LogicalKeyboardKey.metaLeft
      : LogicalKeyboardKey.controlLeft;
  await tester.sendKeyDownEvent(primary);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
  await tester.sendKeyUpEvent(primary);
  await tester.pump();
}

/// Answers each start-up question of the native keyboard check with the
/// next of [answers], once the test completes it.
void _answerLater(WidgetTester tester, List<Completer<bool>> answers) {
  var asked = 0;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    _channel,
    (call) => answers[asked++].future,
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _channel,
      null,
    ),
  );
}

/// Lets a completed answer cross the channel, then pumps it in: the reply
/// arrives on the real event loop, which fake time never runs.
Future<void> _pumpAnswer(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
}

/// Whether a handler took the native keyboard check's change call.
Future<bool> _isHeard(WidgetTester tester) async {
  ByteData? reply;
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    _channel.name,
    _channel.codec.encodeMethodCall(
      const MethodCall('keyboardConnected', true),
    ),
    (data) => reply = data,
  );
  return reply != null;
}

KeyDownEvent _keyDown(
  PhysicalKeyboardKey physical,
  LogicalKeyboardKey logical,
) => KeyDownEvent(
  physicalKey: physical,
  logicalKey: logical,
  timeStamp: Duration.zero,
);

void main() {
  tearDown(HardwareKeyboardPresence.debugReset);

  group('The hint visibility', () {
    testWidgets('under auto on a desktop, the caps show with no keyboard '
        'reported', (tester) async {
      final save = _Save();
      await tester.pumpWidget(_setup(save, StratumShortcutHintVisibility.auto));

      expect(_showsCaps(tester, save), isTrue);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('always shows the caps on Android with no keyboard', (
      tester,
    ) async {
      _answerAtStart(tester, connected: false);
      final save = _Save();
      await tester.pumpWidget(
        _setup(save, StratumShortcutHintVisibility.always),
      );
      await tester.pump();

      expect(_showsCaps(tester, save), isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('never, set on the app, hides the caps on macOS while the '
        "shortcut's keys still run it", (tester) async {
      final save = _Save();
      await tester.pumpWidget(
        StratumApplication(
          controller: await StratumThemeController.preload(
            bundle: FakeThemeBundle(),
          ),
          shortcutHintVisibility: StratumShortcutHintVisibility.never,
          appBuilder: (context, stratum) => WidgetsApp(
            color: const Color(0xFF000000),
            builder: (context, _) => _scope(save),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_showsCaps(tester, save), isFalse);
      await _pressPrimaryS(tester);
      expect(save.runs, 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a setup changed from auto to never hides the caps', (
      tester,
    ) async {
      final save = _Save();
      await tester.pumpWidget(_setup(save, StratumShortcutHintVisibility.auto));
      await tester.pumpWidget(
        _setup(save, StratumShortcutHintVisibility.never),
      );

      expect(_showsCaps(tester, save), isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets(
      'under auto on iOS and Android, the caps follow the keyboard '
      'the platform reports',
      (tester) async {
        _answerAtStart(tester, connected: true);
        final save = _Save();
        await tester.pumpWidget(
          _setup(save, StratumShortcutHintVisibility.auto),
        );
        await tester.pump();
        expect(_showsCaps(tester, save), isTrue);

        await _report(tester, connected: false);
        expect(_showsCaps(tester, save), isFalse);

        await _report(tester, connected: true);
        expect(_showsCaps(tester, save), isTrue);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );

    testWidgets('with no setup above, a scope follows the keyboard as under '
        'auto', (tester) async {
      _answerAtStart(tester, connected: false);
      final save = _Save();
      await tester.pumpWidget(_scope(save));
      await tester.pump();
      expect(_showsCaps(tester, save), isFalse);

      await _report(tester, connected: true);
      expect(_showsCaps(tester, save), isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('with no plugin to answer, the caps hide on Android', (
      tester,
    ) async {
      final save = _Save();
      await tester.pumpWidget(_setup(save, StratumShortcutHintVisibility.auto));
      await tester.pump();

      expect(_showsCaps(tester, save), isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('unmounting the last setup and scope stops following the '
        'platform', (tester) async {
      _answerAtStart(tester, connected: false);
      final save = _Save();
      await tester.pumpWidget(_setup(save, StratumShortcutHintVisibility.auto));
      await tester.pump();
      expect(await _isHeard(tester), isTrue);

      await tester.pumpWidget(const SizedBox());

      expect(await _isHeard(tester), isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('a change reported before the start-up answer outdates that '
        'answer', (tester) async {
      final answer = Completer<bool>();
      _answerLater(tester, [answer]);
      final save = _Save();
      await tester.pumpWidget(_setup(save, StratumShortcutHintVisibility.auto));

      await _report(tester, connected: true);
      answer.complete(false);
      await _pumpAnswer(tester);

      expect(_showsCaps(tester, save), isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('the answer to an earlier start is dropped', (tester) async {
      final earlier = Completer<bool>();
      final later = Completer<bool>();
      _answerLater(tester, [earlier, later]);
      final save = _Save();
      await tester.pumpWidget(_setup(save, StratumShortcutHintVisibility.auto));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_setup(save, StratumShortcutHintVisibility.auto));

      later.complete(false);
      await _pumpAnswer(tester);
      earlier.complete(true);
      await _pumpAnswer(tester);

      expect(_showsCaps(tester, save), isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });

  group('A key event on the web', () {
    test('from an identified physical key counts as a hardware keyboard', () {
      expect(
        HardwareKeyboardPresence.isHardwareKeyEvent(
          _keyDown(PhysicalKeyboardKey.keyA, LogicalKeyboardKey.keyA),
        ),
        isTrue,
      );
    });

    test('from a soft keyboard does not count', () {
      const unidentified = PhysicalKeyboardKey(0x1700000000);
      for (final event in [
        _keyDown(unidentified, LogicalKeyboardKey.keyA),
        _keyDown(PhysicalKeyboardKey.keyA, LogicalKeyboardKey.process),
        _keyDown(PhysicalKeyboardKey.keyA, LogicalKeyboardKey.unidentified),
      ]) {
        expect(HardwareKeyboardPresence.isHardwareKeyEvent(event), isFalse);
      }
    });
  });
}
