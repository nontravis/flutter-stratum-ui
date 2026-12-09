import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/pressed_key_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(PressedKeySource.resetForTesting);

  testWidgets('registers no handler while nothing listens', (tester) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);

    expect(PressedKeySource.instance.hasHandler, isFalse);
  });

  testWidgets('shows a key held before a builder first reads it', (
    tester,
  ) async {
    bool? downAtFirstBuild;
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);

    await tester.pumpWidget(
      ValueListenableBuilder<Set<LogicalKeyboardKey>>(
        valueListenable: PressedKeySource.instance,
        builder: (context, down, _) {
          downAtFirstBuild ??= const StratumKey.command().isDownIn(down);
          return const SizedBox();
        },
      ),
    );

    expect(downAtFirstBuild, isTrue);
  });

  testWidgets(
    'drops its handler at the last listener and registers it again for a '
    'new one',
    (tester) async {
      final source = PressedKeySource.instance;
      void first() {}
      void second() {}

      source
        ..addListener(first)
        ..addListener(second)
        ..removeListener(first);
      expect(source.hasHandler, isTrue);
      source.removeListener(second);
      expect(source.hasHandler, isFalse);
      final seenBeforeDrop = source.keyEventCount;
      await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
      expect(source.keyEventCount, seenBeforeDrop, reason: 'no handler took B');
      _listen();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);

      expect(source.hasHandler, isTrue);
      expect(source.value, {LogicalKeyboardKey.keyA});
    },
  );

  testWidgets(
    'takes a key calmly when an earlier handler drops the last listener '
    'during that key',
    (tester) async {
      final source = PressedKeySource.instance;
      void listener() {}
      bool dropListener(KeyEvent event) {
        source.removeListener(listener);
        return false;
      }

      HardwareKeyboard.instance.addHandler(dropListener);
      addTearDown(() => HardwareKeyboard.instance.removeHandler(dropListener));
      source.addListener(listener);

      final handled = await tester.sendKeyEvent(LogicalKeyboardKey.keyC);

      expect(tester.takeException(), isNull);
      expect(handled, isFalse);
      expect(source.hasHandler, isFalse);
    },
  );

  testWidgets('reports a key already held when the first listener comes', (
    tester,
  ) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);

    _listen();

    expect(
      const StratumKey.command().isDownIn(PressedKeySource.instance.value),
      isTrue,
    );
  });

  group('marks each side of each modifier down until its release', () {
    for (final (key, logicalKey) in [
      (const StratumKey.shift(), LogicalKeyboardKey.shiftLeft),
      (const StratumKey.shift(), LogicalKeyboardKey.shiftRight),
      (const StratumKey.control(), LogicalKeyboardKey.controlLeft),
      (const StratumKey.control(), LogicalKeyboardKey.controlRight),
      (const StratumKey.option(), LogicalKeyboardKey.altLeft),
      (const StratumKey.option(), LogicalKeyboardKey.altRight),
      (const StratumKey.command(), LogicalKeyboardKey.metaLeft),
      (const StratumKey.command(), LogicalKeyboardKey.metaRight),
    ]) {
      testWidgets(logicalKey.debugName!, (tester) async {
        _listen();

        await tester.sendKeyDownEvent(logicalKey);
        final downWhileHeld = key.isDownIn(PressedKeySource.instance.value);
        await tester.sendKeyUpEvent(logicalKey);

        expect(downWhileHeld, isTrue);
        expect(key.isDownIn(PressedKeySource.instance.value), isFalse);
      });
    }
  });

  testWidgets('holds two keys together and releases each alone', (
    tester,
  ) async {
    _listen();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS);
    final both = PressedKeySource.instance.value;
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);

    expect(both, {LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.keyS});
    expect(PressedKeySource.instance.value, {LogicalKeyboardKey.keyS});
  });

  testWidgets('notifies once for a held key however often it repeats', (
    tester,
  ) async {
    final notifications = _listen();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);
    for (var i = 0; i < 30; i++) {
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyA);
    }

    expect(notifications(), 1);
  });

  testWidgets(
    'clears a held key when the app leaves the resumed state, with no '
    'release sent',
    (tester) async {
      final notifications = _listen();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      final afterInactive = PressedKeySource.instance.value;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final notifiedBeforeRelease = notifications();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      expect(afterInactive, isEmpty);
      expect(
        const StratumKey.shift().isDownIn(PressedKeySource.instance.value),
        isFalse,
      );
      expect(notifiedBeforeRelease, 2);
      expect(notifications(), 2, reason: 'a late release changes nothing');
    },
  );

  testWidgets(
    'leaves a key held at a lifecycle clear out of a later first listener '
    'until a fresh press',
    (tester) async {
      final source = PressedKeySource.instance;
      void first() {}
      source.addListener(first);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      source.removeListener(first);
      final unwatched = source.value;

      _listen();
      final reseeded = source.value;
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      final pressedAgain = source.value;
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      expect(unwatched, isEmpty);
      expect(reseeded, isEmpty);
      expect(pressedAgain, {LogicalKeyboardKey.shiftLeft});
    },
  );

  testWidgets(
    'leaves every key to the app shortcuts and a focused field as if nothing '
    'listened',
    (tester) async {
      var shortcutRuns = 0;
      final field = TextEditingController.fromValue(
        const TextEditingValue(
          text: 'abc',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );
      addTearDown(field.dispose);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Shortcuts(
            shortcuts: const {SingleActivator(LogicalKeyboardKey.f5): _Probe()},
            child: Actions(
              actions: {
                _Probe: CallbackAction<_Probe>(onInvoke: (_) => shortcutRuns++),
              },
              child: Material(
                child: TextField(controller: field, focusNode: focus),
              ),
            ),
          ),
        ),
      );
      focus.requestFocus();
      await tester.pump();

      final handledAlone = await _pressAll(tester);
      _listen();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.backspace);
      final seenByListener = PressedKeySource.instance.value;
      await tester.sendKeyUpEvent(LogicalKeyboardKey.backspace);
      final handledListened = await _pressAll(tester);

      expect(seenByListener, {LogicalKeyboardKey.backspace});
      expect(handledListened, handledAlone);
      expect(handledAlone.last, isFalse, reason: 'nothing binds F6');
      expect(shortcutRuns, 2);
      expect(field.text, isEmpty);
    },
  );
}

/// Adds a listener that counts its notifications, removed when the test
/// ends, and returns the count so far.
int Function() _listen() {
  final source = PressedKeySource.instance;
  var count = 0;
  void listener() => count++;
  source.addListener(listener);
  addTearDown(() => source.removeListener(listener));
  return () => count;
}

/// Presses Backspace in the focused field, the probe shortcut, and a key
/// nothing binds, and returns whether each key event was handled.
Future<List<bool>> _pressAll(WidgetTester tester) async => [
  await tester.sendKeyEvent(LogicalKeyboardKey.backspace),
  await tester.sendKeyEvent(LogicalKeyboardKey.f5),
  await tester.sendKeyEvent(LogicalKeyboardKey.f6),
];

class _Probe extends Intent {
  const new();
}
