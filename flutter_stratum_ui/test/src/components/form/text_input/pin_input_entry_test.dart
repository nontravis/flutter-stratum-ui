import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _dot = '•';
const _wideParent = 600.0;
const _narrowParent = 120.0;

/// The field under the app's text editing and Tab keys, between two stops,
/// in a focused scope so the first Tab press reaches them.
Widget _host(
  Widget child, {
  double width = _wideParent,
  FocusNode? before,
  FocusNode? after,
}) => DefaultTextEditingShortcuts(
  child: Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(
        autofocus: true,
        child: themedHost(
          SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (before != null)
                  Focus(focusNode: before, child: const SizedBox.square()),
                child,
                if (after != null)
                  Focus(focusNode: after, child: const SizedBox.square()),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);

/// A controller and a focus node, disposed with the test.
({TextEditingController controller, FocusNode focusNode}) _handles({
  String code = '',
}) {
  final controller = TextEditingController(text: code);
  final focusNode = FocusNode();
  addTearDown(controller.dispose);
  addTearDown(focusNode.dispose);
  return (controller: controller, focusNode: focusNode);
}

StratumPinInput _field(
  ({TextEditingController controller, FocusNode focusNode}) handles, {
  int length = 6,
  bool secure = false,
}) => StratumPinInput(
  semanticLabel: 'Verification code',
  length: length,
  controller: handles.controller,
  focusNode: handles.focusNode,
  secure: secure,
);

Finder get _editable => find.byType(EditableText);

Finder get _row => find.byType(PinInputCells);

Finder get _cells =>
    find.descendant(of: _row, matching: find.byType(ContainerLayout));

/// What the cells show, left to right.
String _drawn(WidgetTester tester) => tester
    .widgetList<Text>(find.descendant(of: _row, matching: find.byType(Text)))
    .map((text) => text.data)
    .join();

/// Taps the middle of [target]; the editor behind the cells takes the hit.
Future<void> _tap(WidgetTester tester, Finder target) =>
    tester.tapAt(tester.getCenter(target));

/// The platform's keyboard or autofill sets the editor's whole text.
Future<void> _platformSets(WidgetTester tester, String text) async {
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    ),
  );
  await tester.pump();
}

/// Taps the row, then types [text] one character at a time.
Future<void> _type(
  WidgetTester tester,
  TextEditingController controller,
  String text,
) async {
  await _tap(tester, _row);
  await tester.pump();
  for (final rune in text.runes) {
    await _platformSets(
      tester,
      '${controller.text}${String.fromCharCode(rune)}',
    );
  }
}

TextSelection _endOf(String text) =>
    TextSelection.collapsed(offset: text.length);

/// Longer than the editor waits before it records a value for undo.
const _undoThrottle = Duration(seconds: 1);

/// A focused field that took a whole code the app has since cleared.
Future<
  ({
    TextEditingController controller,
    FocusNode focusNode,
    List<String> completed,
  })
>
_pumpClearedByApp(WidgetTester tester) async {
  final handles = _handles();
  final completed = <String>[];
  await tester.pumpWidget(
    _host(
      StratumPinInput(
        semanticLabel: 'Verification code',
        controller: handles.controller,
        focusNode: handles.focusNode,
        onCompleted: completed.add,
      ),
    ),
  );
  await _type(tester, handles.controller, '123456');
  await tester.pump(_undoThrottle);
  handles.controller.clear();
  await tester.pump(_undoThrottle);
  return (
    controller: handles.controller,
    focusNode: handles.focusNode,
    completed: completed,
  );
}

Future<void> _refocus(WidgetTester tester, FocusNode focusNode) async {
  focusNode.unfocus();
  await tester.pump();
  focusNode.requestFocus();
  await tester.pump();
}

/// The undo or redo of the iOS keyboard and gestures.
Future<void> _platformUndo(WidgetTester tester, String direction) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.undoManager.name,
    SystemChannels.undoManager.codec.encodeMethodCall(
      MethodCall('UndoManagerClient.handleUndo', [direction]),
    ),
    (_) {},
  );
  await tester.pump();
}

void main() {
  testWidgets('typed digits fill the cells in order', (tester) async {
    final handles = _handles();
    await tester.pumpWidget(_host(_field(handles)));

    await _type(tester, handles.controller, '427');

    expect(handles.controller.text, '427');
    expect(_drawn(tester), '427');
  });

  testWidgets('a letter and a digit past the last cell change nothing', (
    tester,
  ) async {
    final handles = _handles(code: '12345');
    await tester.pumpWidget(_host(_field(handles)));

    await _type(tester, handles.controller, 'a19');

    expect(handles.controller.text, '123451');
    expect(handles.controller.selection, _endOf('123451'));
    expect(_drawn(tester), '123451');
  });

  testWidgets('a typed Thai numeral changes nothing', (tester) async {
    final handles = _handles(code: '12');
    await tester.pumpWidget(_host(_field(handles)));

    await _type(tester, handles.controller, '๓');

    expect(handles.controller.text, '12');
    expect(_drawn(tester), '12');
  });

  testWidgets("a character outside the basic plane in the app's text is not "
      'drawn', (tester) async {
    final handles = _handles(code: '1\u{1F600}2');

    await tester.pumpWidget(_host(_field(handles)));

    expect(tester.takeException(), isNull);
    expect(_drawn(tester), '12');
  });

  for (final secure in [true, false]) {
    testWidgets('the field asks for a number keyboard and one-time-code '
        'autofill, obscured only when secure: $secure', (tester) async {
      final handles = _handles();
      await tester.pumpWidget(_host(_field(handles, secure: secure)));

      await _tap(tester, _row);
      await tester.pump();

      final client = tester.testTextInput.setClientArgs!;
      final keyboard = client['inputType']! as Map<String, dynamic>;
      final autofill = client['autofill']! as Map<String, dynamic>;
      expect(keyboard['name'], 'TextInputType.number');
      expect(keyboard['password'], secure);
      expect(autofill['hints'], [AutofillHints.oneTimeCode]);
      // What the editor asks for: the autofill group drops it on the way.
      expect(
        tester
            .state<EditableTextState>(_editable)
            .textInputConfiguration
            .enableIMEPersonalizedLearning,
        isFalse,
      );
      expect(client['obscureText'], secure);
      expect(client['autocorrect'], isFalse);
      expect(client['enableSuggestions'], isFalse);
    });
  }

  testWidgets('a typed digit on a secure field shows as a dot at once and '
      'nowhere in clear', (tester) async {
    final handles = _handles();
    await tester.pumpWidget(_host(_field(handles, secure: true)));

    await _type(tester, handles.controller, '4');

    expect(_drawn(tester), _dot);
    final editor = tester.widget<EditableText>(_editable);
    expect(editor.style.color!.a, 0);
    expect(editor.showCursor, isFalse);
    expect(editor.selectionColor, isNull);
  });

  testWidgets('autofill replaces typed digits', (tester) async {
    final handles = _handles();
    await tester.pumpWidget(_host(_field(handles)));
    await _type(tester, handles.controller, '12');

    await _platformSets(tester, '98 76 54');

    expect(handles.controller.text, '987654');
    expect(_drawn(tester), '987654');
  });

  testWidgets('the platform is never asked to save the code', (tester) async {
    final handles = _handles();
    await tester.pumpWidget(_host(_field(handles)));
    await _type(tester, handles.controller, '12');
    tester.testTextInput.log.clear();

    await tester.pumpWidget(_host(const SizedBox()));

    final saves = tester.testTextInput.log
        .where((call) => call.method == 'TextInput.finishAutofillContext')
        .map((call) => call.arguments);
    expect(saves, [false]);
  });

  testWidgets('undo and redo keys leave a code the app cleared empty', (
    tester,
  ) async {
    final field = await _pumpClearedByApp(tester);
    await _refocus(tester, field.focusNode);
    final modifier = defaultTargetPlatform == TargetPlatform.macOS
        ? LogicalKeyboardKey.metaLeft
        : LogicalKeyboardKey.controlLeft;

    for (final isRedo in [false, true]) {
      await tester.sendKeyDownEvent(modifier);
      if (isRedo) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      if (isRedo) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(modifier);
      await tester.pump(_undoThrottle);

      expect(field.controller.text, '', reason: 'redo: $isRedo');
    }
    expect(field.completed, ['123456']);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('the iOS undo channel leaves a code the app cleared empty, after '
      'every focus gain', (tester) async {
    final states = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.undoManager,
      (call) async {
        states.add(call.arguments);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.undoManager,
        null,
      ),
    );
    final field = await _pumpClearedByApp(tester);

    for (var gain = 1; gain <= 3; gain++) {
      expect(UndoManager.client, isNull, reason: 'focus gain $gain');
      expect(states.last, {
        'canUndo': false,
        'canRedo': false,
      }, reason: 'focus gain $gain');
      await _platformUndo(tester, 'undo');
      await _platformUndo(tester, 'redo');
      expect(field.controller.text, '', reason: 'focus gain $gain');
      await _refocus(tester, field.focusNode);
    }
    expect(field.completed, ['123456']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a swapped or autofocused focus node gives iOS no undo', (
    tester,
  ) async {
    final first = _handles();
    final second = _handles();
    Widget field(FocusNode focusNode) => _host(
      StratumPinInput(
        semanticLabel: 'Verification code',
        focusNode: focusNode,
        autofocus: true,
      ),
    );
    await tester.pumpWidget(field(first.focusNode));
    await tester.pump();
    expect(first.focusNode.hasFocus, isTrue);
    expect(UndoManager.client, isNull, reason: 'autofocus');

    await tester.pumpWidget(field(second.focusNode));
    second.focusNode.requestFocus();
    await tester.pump();

    expect(second.focusNode.hasFocus, isTrue);
    expect(UndoManager.client, isNull, reason: 'swapped node');

    // A new field state takes the node over while it keeps the focus.
    await tester.pumpWidget(
      _host(
        StratumPinInput(
          key: UniqueKey(),
          semanticLabel: 'Verification code',
          focusNode: second.focusNode,
        ),
      ),
    );
    await tester.pump();

    expect(UndoManager.client, isNull, reason: 'replaced field');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('pointer and drag: one tap on a cell, a gap, or the space '
      'beside the cells focuses the field', (tester) async {
    final handles = _handles(code: '12');
    await tester.pumpWidget(_host(_field(handles)));
    final row = tester.getRect(_row);
    final gap = Offset(
      (tester.getRect(_cells.at(0)).right + tester.getRect(_cells.at(1)).left) /
          2,
      row.center.dy,
    );
    final points = {
      'a cell': tester.getCenter(_cells.at(4)),
      'a gap': gap,
      'beside the cells': row.centerLeft + const Offset(2, 0),
    };
    expect(row.width, _wideParent);

    for (final MapEntry(key: place, value: point) in points.entries) {
      handles.focusNode.unfocus();
      await tester.pump();

      await tester.tapAt(point);
      await tester.pump();

      expect(handles.focusNode.hasFocus, isTrue, reason: place);
      expect(handles.controller.selection, _endOf('12'), reason: place);
    }
  });

  testWidgets('a cell narrower than a finger still focuses the field', (
    tester,
  ) async {
    final handles = _handles();
    await tester.pumpWidget(
      _host(_field(handles, length: 8), width: _narrowParent),
    );
    expect(tester.getSize(_cells.first).width, lessThan(24));

    await _tap(tester, _cells.first);
    await tester.pump();

    expect(handles.focusNode.hasFocus, isTrue);
  });

  testWidgets('a tap on a focused field asks for the keyboard again', (
    tester,
  ) async {
    final handles = _handles();
    await tester.pumpWidget(_host(_field(handles)));
    await _tap(tester, _row);
    await tester.pump();
    tester.testTextInput.hide();
    tester.testTextInput.log.clear();

    await _tap(tester, _row);
    await tester.pump();

    expect(
      tester.testTextInput.log.map((call) => call.method),
      contains('TextInput.show'),
    );
  });

  testWidgets('Backspace empties the last filled cell', (tester) async {
    final handles = _handles();
    await tester.pumpWidget(_host(_field(handles)));
    await _type(tester, handles.controller, '427');

    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();

    expect(handles.controller.text, '42');
    expect(_drawn(tester), '42');
  });

  testWidgets('arrow keys and select all leave the caret at the end', (
    tester,
  ) async {
    final handles = _handles(code: '427');
    await tester.pumpWidget(_host(_field(handles)));
    await _tap(tester, _row);
    await tester.pump();

    for (final key in [
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowUp,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();

      expect(handles.controller.selection, _endOf('427'), reason: '$key');
    }
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(handles.controller.selection, _endOf('427'), reason: 'select all');
  });

  testWidgets('a code the app sets leaves the caret at the end', (
    tester,
  ) async {
    final handles = _handles(code: '42');
    await tester.pumpWidget(_host(_field(handles)));
    await _tap(tester, _row);
    await tester.pump();

    handles.controller.value = const TextEditingValue(
      text: '4271',
      selection: TextSelection.collapsed(offset: 1),
    );
    await tester.pump();
    expect(handles.controller.selection, _endOf('4271'));
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();

    expect(handles.controller.text, '427');
  });

  testWidgets('a caret the app left inside the code moves to the end on '
      'focus', (tester) async {
    final handles = _handles(code: '427');
    handles.controller.selection = const TextSelection.collapsed(offset: 1);
    await tester.pumpWidget(_host(_field(handles)));

    await _tap(tester, _row);
    await tester.pump();

    expect(handles.controller.selection, _endOf('427'));
  });

  testWidgets('a mouse press on a cell of a focused field keeps the focus', (
    tester,
  ) async {
    final handles = _handles(code: '42');
    await tester.pumpWidget(TapRegionSurface(child: _host(_field(handles))));
    handles.focusNode.requestFocus();
    await tester.pump();

    final press = await tester.startGesture(
      tester.getCenter(_cells.at(1)),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(handles.focusNode.hasFocus, isTrue);
    await press.up();
  }, variant: TargetPlatformVariant.desktop());

  testWidgets("an app's focus node disposes the field's own one", (
    tester,
  ) async {
    final handles = _handles();
    await tester.pumpWidget(
      _host(const StratumPinInput(semanticLabel: 'Verification code')),
    );
    final own = tester.widget<EditableText>(_editable).focusNode;

    await tester.pumpWidget(
      _host(
        StratumPinInput(
          semanticLabel: 'Verification code',
          focusNode: handles.focusNode,
        ),
      ),
    );

    expect(
      () => ChangeNotifier.debugAssertNotDisposed(own),
      throwsFlutterError,
    );
    expect(
      tester.widget<EditableText>(_editable).focusNode,
      same(handles.focusNode),
    );
  });

  testWidgets('two Tab presses enter and leave the field', (tester) async {
    final handles = _handles();
    final before = FocusNode();
    final after = FocusNode();
    addTearDown(before.dispose);
    addTearDown(after.dispose);
    await tester.pumpWidget(
      _host(_field(handles), before: before, after: after),
    );
    before.requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(handles.focusNode.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    expect(after.hasPrimaryFocus, isTrue);
  });

  testWidgets('a focus node of its own takes the tap when the app gives none', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const StratumPinInput(semanticLabel: 'Verification code')),
    );

    await _tap(tester, _row);
    await tester.pump();

    expect(tester.widget<EditableText>(_editable).focusNode.hasFocus, isTrue);
  });
}
