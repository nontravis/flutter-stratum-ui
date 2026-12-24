import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _width = 600.0;

/// The field under the app's text editing keys, such as Backspace.
Widget _host(Widget child) => DefaultTextEditingShortcuts(
  child: themedHost(SizedBox(width: _width, child: child)),
);

/// The calls the field made to the app, in order.
class _Calls {
  final changed = <String>[];
  final completed = <String>[];
}

/// Tells whether anything still listens to it.
class _ListenedController extends TextEditingController {
  new({super.text});

  bool get isListened => hasListeners;
}

/// A controller, disposed with the test.
TextEditingController _controllerOf([String code = '']) {
  final controller = TextEditingController(text: code);
  addTearDown(controller.dispose);
  return controller;
}

/// A focus node, disposed with the test.
FocusNode _focusNodeOf() {
  final focusNode = FocusNode();
  addTearDown(focusNode.dispose);
  return focusNode;
}

StratumPinInput _field(
  _Calls calls, {
  TextEditingController? controller,
  FocusNode? focusNode,
  int length = 6,
  bool autofocus = false,
  String? errorText,
}) => StratumPinInput(
  semanticLabel: 'Verification code',
  length: length,
  controller: controller,
  focusNode: focusNode,
  autofocus: autofocus,
  errorText: errorText,
  secure: false,
  onChanged: calls.changed.add,
  onCompleted: calls.completed.add,
);

Finder get _row => find.byType(PinInputCells);

EditableText _editor(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText));

/// What the cells show, left to right.
String _drawn(WidgetTester tester) => tester
    .widgetList<Text>(find.descendant(of: _row, matching: find.byType(Text)))
    .map((text) => text.data)
    .join();

/// Taps the middle of the row, which focuses the field.
Future<void> _focus(WidgetTester tester) async {
  await tester.tapAt(tester.getCenter(_row));
  await tester.pump();
}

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

/// The keyboard inserts [text] where [controller] holds the caret.
Future<void> _insert(
  WidgetTester tester,
  TextEditingController controller,
  String text,
) async {
  final selection = controller.selection;
  final caret = selection.start + text.length;
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: controller.text.replaceRange(selection.start, selection.end, text),
      selection: TextSelection.collapsed(offset: caret),
    ),
  );
  await tester.pump();
}

Future<void> _backspace(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
  await tester.pump();
}

void main() {
  testWidgets('each edit hands over the whole code once', (tester) async {
    final calls = _Calls();
    await tester.pumpWidget(_host(_field(calls)));
    await _focus(tester);

    await _platformSets(tester, '4');
    await _platformSets(tester, '42');
    await _platformSets(tester, '42a');
    await _backspace(tester);
    await _platformSets(tester, '987654');

    expect(calls.changed, ['4', '42', '4', '987654']);
    expect(calls.completed, ['987654']);
  });

  testWidgets('a write by the app and a selection change call no change '
      'callback', (tester) async {
    final calls = _Calls();
    final controller = _controllerOf('42');
    await tester.pumpWidget(_host(_field(calls, controller: controller)));
    await _focus(tester);

    controller.text = '427';
    await tester.pump();
    controller.selection = const TextSelection.collapsed(offset: 1);
    await tester.pump();

    expect(_drawn(tester), '427');
    expect(calls.changed, isEmpty);
  });

  testWidgets('the last digit reports the code once', (tester) async {
    final calls = _Calls();
    await tester.pumpWidget(_host(_field(calls)));
    await _focus(tester);
    await _platformSets(tester, '12345');
    expect(calls.completed, isEmpty);

    await _platformSets(tester, '123456');
    await _platformSets(tester, '1234567');

    expect(calls.changed, ['12345', '123456']);
    expect(calls.completed, ['123456']);
  });

  testWidgets('a tap on a full field reports nothing', (tester) async {
    final calls = _Calls();
    await tester.pumpWidget(_host(_field(calls)));
    await _focus(tester);
    await _platformSets(tester, '123456');

    await _focus(tester);

    expect(calls.completed, ['123456']);
  });

  testWidgets('emptying and refilling the last cell reports again', (
    tester,
  ) async {
    final calls = _Calls();
    await tester.pumpWidget(_host(_field(calls)));
    await _focus(tester);
    await _platformSets(tester, '123456');

    await _backspace(tester);
    await _platformSets(tester, '123457');

    expect(calls.completed, ['123456', '123457']);
  });

  testWidgets('an app write that fills the code reports once', (tester) async {
    final calls = _Calls();
    final controller = _controllerOf();
    await tester.pumpWidget(_host(_field(calls, controller: controller)));

    controller.text = '123456';
    await tester.pump();
    controller.text = '654321';
    await tester.pump();

    expect(calls.completed, ['123456']);
    expect(calls.changed, isEmpty);
  });

  testWidgets('an app write out of rule is written back at once and reported '
      'once', (tester) async {
    final calls = _Calls();
    final controller = _controllerOf();
    await tester.pumpWidget(_host(_field(calls, controller: controller)));

    controller.text = '12ab3456789';

    expect(controller.text, '123456');
    expect(controller.selection, const TextSelection.collapsed(offset: 6));
    expect(calls.completed, ['123456']);
    expect(calls.changed, isEmpty);
  });

  testWidgets('a value out of rule at first show is cut, written back, and '
      'reported once', (tester) async {
    final calls = _Calls();
    final controller = _controllerOf('12ab3456789');

    await tester.pumpWidget(_host(_field(calls, controller: controller)));
    expect(_drawn(tester), '123456');
    await tester.pump();

    expect(controller.text, '123456');
    expect(calls.completed, ['123456']);
    expect(calls.changed, isEmpty);
  });

  testWidgets('a full value in rule at first show reports nothing', (
    tester,
  ) async {
    final calls = _Calls();
    final controller = _controllerOf('123456');

    await tester.pumpWidget(_host(_field(calls, controller: controller)));
    await tester.pump();

    expect(_drawn(tester), '123456');
    expect(calls.completed, isEmpty);
    expect(calls.changed, isEmpty);
  });

  for (final (text, left) in [('1234567', '12345'), ('123a', '12')]) {
    testWidgets('one Backspace empties the last drawn cell after the app set '
        '$text', (tester) async {
      final calls = _Calls();
      final controller = _controllerOf(text);
      await tester.pumpWidget(_host(_field(calls, controller: controller)));
      await _focus(tester);

      await _backspace(tester);

      expect(controller.text, left);
      expect(_drawn(tester), left);
      expect(calls.changed, [left]);
    });
  }

  testWidgets('writing back rebuilds an app listener without an error', (
    tester,
  ) async {
    final calls = _Calls();
    final controller = _controllerOf('12a');

    await tester.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder(
              valueListenable: controller,
              builder: (_, value, _) => Text('typed ${value.text}'),
            ),
            _field(calls, controller: controller),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('typed 12'), findsOneWidget);
  });

  testWidgets('an app that clears the controller or disables the field in a '
      'callback gets the code and no error', (tester) async {
    final controller = _controllerOf();
    final completed = <String>[];
    var disabled = false;
    var clears = true;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (_, setState) => StratumPinInput(
            semanticLabel: 'Verification code',
            controller: controller,
            disabled: disabled,
            onChanged: (code) {
              if (clears && code.length == 6) controller.clear();
            },
            onCompleted: (code) {
              completed.add(code);
              if (!clears) setState(() => disabled = true);
            },
          ),
        ),
      ),
    );
    await _focus(tester);

    await _platformSets(tester, '123456');

    expect(tester.takeException(), isNull);
    expect(controller.text, isEmpty);
    expect(completed, ['123456']);

    clears = false;
    await _platformSets(tester, '654321');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(completed, ['123456', '654321']);
    expect(_editor(tester).focusNode.hasFocus, isFalse);
  });

  testWidgets('a full code replaced by another one is reported as entered, '
      'even when the change callback writes the controller', (tester) async {
    for (final written in ['', '999999']) {
      final controller = _controllerOf('111111');
      final completed = <String>[];
      await tester.pumpWidget(
        _host(
          StratumPinInput(
            semanticLabel: 'Verification code',
            controller: controller,
            onChanged: (_) => controller.text = written,
            onCompleted: completed.add,
          ),
        ),
      );
      await _focus(tester);

      await _platformSets(tester, '222222');

      expect(completed, ['222222'], reason: written);
      expect(controller.text, written);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the change callback comes before the completion callback', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpWidget(
      _host(
        StratumPinInput(
          semanticLabel: 'Verification code',
          onChanged: (code) => log.add('changed $code'),
          onCompleted: (code) => log.add('completed $code'),
        ),
      ),
    );
    await _focus(tester);

    await _platformSets(tester, '123456');

    expect(log, ['changed 123456', 'completed 123456']);
  });

  testWidgets('an app that disables the field on the change and clears it on '
      'the completion gets the code and no error', (tester) async {
    final controller = _controllerOf();
    final completed = <String>[];
    var disabled = false;
    late StateSetter rebuild;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (_, setState) {
            rebuild = setState;
            return StratumPinInput(
              semanticLabel: 'Verification code',
              controller: controller,
              disabled: disabled,
              onChanged: (code) {
                if (code.length == 6) setState(() => disabled = true);
              },
              onCompleted: (code) {
                completed.add(code);
                controller.clear();
              },
            );
          },
        ),
      ),
    );
    await _focus(tester);

    await _platformSets(tester, '123456');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(completed, ['123456']);
    expect(controller.text, isEmpty);

    rebuild(() => disabled = false);
    await tester.pump();
    await _focus(tester);
    await _platformSets(tester, '654321');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(completed, ['123456', '654321']);
  });

  testWidgets('a full controller swapped in with a shorter length reports '
      'once', (tester) async {
    final calls = _Calls();
    await tester.pumpWidget(
      _host(_field(calls, controller: _controllerOf('12'))),
    );
    final next = _controllerOf('123456');

    await tester.pumpWidget(_host(_field(calls, controller: next, length: 4)));
    expect(_drawn(tester), '1234');
    await tester.pump();

    expect(next.text, '1234');
    expect(calls.completed, ['1234']);
    expect(calls.changed, isEmpty);
  });

  testWidgets('a swapped controller, a swapped focus node, and a shorter '
      'length each take effect', (tester) async {
    final calls = _Calls();
    final first = _ListenedController(text: '12');
    addTearDown(first.dispose);
    final second = _controllerOf('34567');
    final node = _focusNodeOf();
    await tester.pumpWidget(_host(_field(calls, controller: first)));

    await tester.pumpWidget(_host(_field(calls, controller: second)));
    expect(first.isListened, isFalse);
    first.text = '999999';
    await tester.pump();
    expect(_drawn(tester), '34567');

    await tester.pumpWidget(
      _host(_field(calls, controller: second, focusNode: node)),
    );
    await _focus(tester);
    expect(node.hasFocus, isTrue);

    await tester.pumpWidget(
      _host(_field(calls, controller: second, focusNode: node, length: 4)),
    );
    expect(_drawn(tester), '3456');
    await tester.pump();

    expect(second.text, '3456');
    expect(first.text, '999999');
    expect(calls.completed, isEmpty);
    expect(calls.changed, isEmpty);
  });

  testWidgets('a swapped controller moves a caret inside its code to the end '
      'of a focused field', (tester) async {
    final calls = _Calls();
    final first = _controllerOf();
    final second = _controllerOf('427')
      ..selection = const TextSelection.collapsed(offset: 1);
    await tester.pumpWidget(_host(_field(calls, controller: first)));
    await _focus(tester);

    await tester.pumpWidget(_host(_field(calls, controller: second)));
    await tester.pump();
    await _insert(tester, second, '9');

    expect(second.text, '4279');
  });

  testWidgets('swapping a partly filled controller for a full one reports '
      'once', (tester) async {
    final calls = _Calls();
    await tester.pumpWidget(
      _host(_field(calls, controller: _controllerOf('12'))),
    );

    await tester.pumpWidget(
      _host(_field(calls, controller: _controllerOf('123456'))),
    );
    await tester.pump();

    expect(calls.completed, ['123456']);
    expect(calls.changed, isEmpty);
  });

  testWidgets('swapping a full controller for another full one reports '
      'nothing', (tester) async {
    final calls = _Calls();
    await tester.pumpWidget(
      _host(_field(calls, controller: _controllerOf('123456'))),
    );

    await tester.pumpWidget(
      _host(_field(calls, controller: _controllerOf('654321'))),
    );
    await tester.pump();

    expect(_drawn(tester), '654321');
    expect(calls.completed, isEmpty);
  });

  testWidgets('a shorter length that the typed code fills reports nothing', (
    tester,
  ) async {
    final calls = _Calls();
    final controller = _controllerOf();
    await tester.pumpWidget(_host(_field(calls, controller: controller)));
    await _focus(tester);
    await _platformSets(tester, '12345');

    await tester.pumpWidget(
      _host(_field(calls, controller: controller, length: 5)),
    );
    await tester.pump();
    await tester.pumpWidget(
      _host(_field(calls, controller: controller, length: 4)),
    );
    await tester.pump();

    expect(controller.text, '1234');
    expect(calls.completed, isEmpty);
  });

  testWidgets('the next edit that fills the shorter code reports once', (
    tester,
  ) async {
    final calls = _Calls();
    final controller = _controllerOf();
    await tester.pumpWidget(_host(_field(calls, controller: controller)));
    await _focus(tester);
    await _platformSets(tester, '12345');
    await tester.pumpWidget(
      _host(_field(calls, controller: controller, length: 5)),
    );
    await tester.pump();

    await _backspace(tester);
    await _platformSets(tester, '12346');

    expect(calls.completed, ['12346']);
  });

  testWidgets("dropping the app's controller keeps the code and reports "
      'nothing', (tester) async {
    for (final code in ['427', '427190']) {
      final calls = _Calls();
      await tester.pumpWidget(
        _host(_field(calls, controller: _controllerOf(code))),
      );

      await tester.pumpWidget(_host(_field(calls)));
      await tester.pump();

      expect(_editor(tester).controller.text, code);
      expect(_drawn(tester), code);
      expect(calls.changed, isEmpty);
      expect(calls.completed, isEmpty);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('autofocus takes focus at first show', (tester) async {
    await tester.pumpWidget(_host(_field(_Calls(), autofocus: true)));
    await tester.pump();

    expect(_editor(tester).focusNode.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets("the caller's focus node moves focus to the field", (
    tester,
  ) async {
    final node = _focusNodeOf();
    await tester.pumpWidget(_host(_field(_Calls(), focusNode: node)));
    await tester.pump();
    expect(node.hasFocus, isFalse);

    node.requestFocus();
    await tester.pump();

    expect(node.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('a completed code and a new error keep focus, the keyboard, and '
      'the digits', (tester) async {
    final calls = _Calls();
    final controller = _controllerOf();
    final node = _focusNodeOf();
    Widget field({String? errorText}) => _host(
      _field(
        calls,
        controller: controller,
        focusNode: node,
        errorText: errorText,
      ),
    );
    await tester.pumpWidget(field());
    await _focus(tester);
    await _platformSets(tester, '123456');

    await tester.pumpWidget(field(errorText: 'Wrong code'));
    await tester.pumpAndSettle();

    expect(node.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(controller.text, '123456');
    expect(_drawn(tester), '123456');
  });

  testWidgets('typing goes on while an error shows', (tester) async {
    final calls = _Calls();
    await tester.pumpWidget(_host(_field(calls, errorText: 'Wrong code')));
    await _focus(tester);

    await _platformSets(tester, '4');

    expect(_drawn(tester), '4');
    expect(calls.changed, ['4']);
    expect(find.text('Wrong code'), findsOneWidget);
  });
}
