import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show DefaultMaterialLocalizations, ThemeMode;

import '../fakes/fake_stratum_theme.dart';

const _apple = TargetPlatformVariant({TargetPlatform.macOS});

/// The platform text bindings hand Escape to the platform on macOS; elsewhere
/// the field's own dismiss action answers it.
const _escapePaths = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.macOS,
});

/// Counts the runs of one shortcut.
class _Runs {
  int count = 0;

  /// A shortcut on [keys] that counts its runs.
  StratumKeyboardShortcut on(List<StratumKey> keys, {bool disabled = false}) =>
      StratumKeyboardShortcut(
        id: 'shortcut',
        keys: keys,
        disabled: disabled,
        onInvoked: () => count++,
      );
}

/// An app whose screen scope holds [shortcut] and a focused text field
/// editing [controller]; [around] wraps the scope.
Future<void> _pumpField(
  WidgetTester tester,
  StratumKeyboardShortcut shortcut,
  TextEditingController controller, {
  Widget Function(Widget scope) around = _bare,
  Widget Function(TextEditingController controller) field = _textInput,
}) async {
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      localizationsDelegates: const [
        DefaultWidgetsLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultCupertinoLocalizations.delegate,
      ],
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: child!,
      ),
      home: around(
        StratumShortcutScope(
          shortcuts: [shortcut],
          child: Center(child: field(controller)),
        ),
      ),
    ),
  );
  await tester.pump();
}

Widget _bare(Widget scope) => scope;

Widget _textInput(TextEditingController controller) =>
    StratumTextInput(controller: controller, autofocus: true);

/// An activator that leaves its trigger key to the caller, as the framework's
/// shortcut contract allows.
class _TriggerOnlyActivator extends ShortcutActivator {
  const new();

  @override
  Iterable<LogicalKeyboardKey> get triggers => [LogicalKeyboardKey.f6];

  @override
  bool accepts(KeyEvent event, HardwareKeyboard state) => true;

  @override
  String debugDescribeKeys() => 'F6';
}

/// The intent of an app's own binding above the scope.
class _AppIntent extends Intent {
  const new();
}

TextEditingController _controller([String text = '']) {
  final controller = TextEditingController(text: text);
  addTearDown(controller.dispose);
  return controller;
}

/// Records each text the field puts on the clipboard.
List<String> _mockClipboard(WidgetTester tester) {
  final copied = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        final arguments = call.arguments as Map<Object?, Object?>;
        copied.add(arguments['text']! as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return copied;
}

/// Presses Control and [key] together, Control being primary off Apple
/// platforms.
Future<void> _pressPrimary(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}

void main() {
  group('StratumShortcutScope with a focused text field', () {
    testWidgets('a letter, digit, or punctuation key runs no shortcut and '
        'stays with the field', (tester) async {
      final cases = {
        'S': LogicalKeyboardKey.keyS,
        '7': LogicalKeyboardKey.digit7,
        ',': LogicalKeyboardKey.comma,
      };
      for (final MapEntry(key: character, value: key) in cases.entries) {
        final runs = _Runs();
        await _pumpField(
          tester,
          runs.on([StratumKey.character(character)]),
          _controller(),
        );

        final isHandled = await tester.sendKeyEvent(key);

        expect(runs.count, 0, reason: character);
        expect(isHandled, isFalse, reason: character);
      }
    });

    testWidgets('a letter typed with Shift held runs no shortcut', (
      tester,
    ) async {
      final runs = _Runs();
      await _pumpField(
        tester,
        runs.on(const [StratumKey.shift(), StratumKey.character('S')]),
        _controller(),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      final isHandled = await tester.sendKeyEvent(
        LogicalKeyboardKey.keyS,
        character: 'S',
      );
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      expect(runs.count, 0);
      expect(isHandled, isFalse);
    });

    testWidgets('Space runs no shortcut and stays with the field', (
      tester,
    ) async {
      final runs = _Runs();
      await _pumpField(
        tester,
        runs.on(const [StratumKey.character('Space')]),
        _controller(),
      );

      final isHandled = await tester.sendKeyEvent(LogicalKeyboardKey.space);

      expect(runs.count, 0);
      expect(isHandled, isFalse);
    });

    testWidgets('a character key with command held runs its shortcut', (
      tester,
    ) async {
      final runs = _Runs();
      await _pumpField(
        tester,
        runs.on(const [StratumKey.command(), StratumKey.character('S')]),
        _controller(),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);

      expect(runs.count, 1);
    }, variant: _apple);

    testWidgets('a key that prints nothing and that the field leaves '
        'unhandled runs its shortcut', (tester) async {
      final runs = _Runs();
      await _pumpField(
        tester,
        runs.on(const [
          StratumKey.character('F5', logicalKey: LogicalKeyboardKey.f5),
        ]),
        _controller(),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.f5);

      expect(runs.count, 1);
    });

    testWidgets('Escape stays with the field and runs no shortcut', (
      tester,
    ) async {
      final runs = _Runs();
      await _pumpField(
        tester,
        runs.on(const [StratumKey.character('Esc')]),
        _controller(),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);

      expect(runs.count, 0);
    }, variant: _escapePaths);

    testWidgets("an app's own binding above the scope does not beat the "
        "scope's shortcut", (tester) async {
      final runs = _Runs();
      var appRuns = 0;
      await _pumpField(
        tester,
        runs.on(const [
          StratumKey.character('F5', logicalKey: LogicalKeyboardKey.f5),
        ]),
        _controller(),
        around: (scope) => Shortcuts(
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.f5): _AppIntent(),
          },
          child: Actions(
            actions: {
              _AppIntent: CallbackAction<_AppIntent>(
                onInvoke: (_) => appRuns++,
              ),
            },
            child: scope,
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.f5);

      expect(runs.count, 1);
      expect(appRuns, 0);
    });

    testWidgets('primary and C with text selected copies it and runs no '
        'shortcut', (tester) async {
      final copied = _mockClipboard(tester);
      final runs = _Runs();
      final controller = _controller('hello');
      await _pumpField(
        tester,
        runs.on(const [StratumKey.primary(), StratumKey.character('C')]),
        controller,
      );
      controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 5,
      );
      await tester.pump();

      await _pressPrimary(tester, LogicalKeyboardKey.keyC);

      expect(runs.count, 0);
      expect(copied, ['hello']);
    });

    testWidgets('a disabled shortcut on a key the field handles leaves the '
        'key to the field', (tester) async {
      final copied = _mockClipboard(tester);
      final runs = _Runs();
      final controller = _controller('hello');
      await _pumpField(
        tester,
        runs.on(const [
          StratumKey.primary(),
          StratumKey.character('C'),
        ], disabled: true),
        controller,
      );
      controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 5,
      );
      await tester.pump();

      await _pressPrimary(tester, LogicalKeyboardKey.keyC);

      expect(copied, ['hello']);
    });

    testWidgets('the right arrow moves the caret and runs no shortcut', (
      tester,
    ) async {
      final runs = _Runs();
      final controller = _controller('hello');
      await _pumpField(
        tester,
        runs.on(const [StratumKey.character('→')]),
        controller,
      );
      controller.selection = const TextSelection.collapsed(offset: 0);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();

      expect(runs.count, 0);
      expect(controller.selection, const TextSelection.collapsed(offset: 1));
    });
    testWidgets('Enter and keypad Enter in a multiline field stay with the '
        'field and run no shortcut', (tester) async {
      final keys = {
        'Enter': LogicalKeyboardKey.enter,
        'Keypad Enter': LogicalKeyboardKey.numpadEnter,
      };
      for (final MapEntry(key: name, value: key) in keys.entries) {
        final runs = _Runs();
        await _pumpField(
          tester,
          runs.on([StratumKey.character(name, logicalKey: key)]),
          _controller(),
          field: (controller) => StratumTextArea(controller: controller),
        );
        await tester.tap(find.byType(EditableText));
        await tester.pump();

        final isHandled = await tester.sendKeyEvent(key);

        expect(runs.count, 0, reason: name);
        expect(isHandled, isFalse, reason: name);
      }
    });

    testWidgets('Tab stays with the field and runs no shortcut', (
      tester,
    ) async {
      final runs = _Runs();
      await _pumpField(
        tester,
        runs.on(const [
          StratumKey.character('Tab', logicalKey: LogicalKeyboardKey.tab),
        ]),
        _controller(),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);

      expect(runs.count, 0);
    });

    testWidgets('a character key with control held runs its shortcut', (
      tester,
    ) async {
      final runs = _Runs();
      await _pumpField(
        tester,
        runs.on(const [StratumKey.control(), StratumKey.character('S')]),
        _controller(),
      );

      await _pressPrimary(tester, LogicalKeyboardKey.keyS);

      expect(runs.count, 1);
    });

    testWidgets('a binding whose trigger is another key does not take the '
        "scope's key", (tester) async {
      final runs = _Runs();
      await _pumpField(
        tester,
        runs.on(const [
          StratumKey.character('F5', logicalKey: LogicalKeyboardKey.f5),
        ]),
        _controller(),
        around: (scope) => Shortcuts(
          shortcuts: const {
            _TriggerOnlyActivator(): SelectAllTextIntent(
              SelectionChangedCause.keyboard,
            ),
          },
          child: scope,
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.f5);

      expect(runs.count, 1);
    });
  });
}
