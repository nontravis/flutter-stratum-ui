import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

final StratumLabels _labels = builtInLabelsFor(const Locale('en'));

Finder get _input => find.descendant(
  of: find.byType(StratumTagInput),
  matching: find.byType(EditableText),
);

/// The typed text, without the zero-width character the input keeps while it
/// holds none.
String _text(WidgetTester tester) => tester
    .widget<EditableText>(_input)
    .controller
    .text
    .replaceAll('\u200B', '');

Widget _field({
  List<String> value = const [],
  FocusNode? focusNode,
  FocusNode? other,
  bool readOnly = false,
  ValueChanged<List<String>>? onChanged,
}) => themedHost(
  SizedBox(
    width: 300,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StratumTagInput(
          label: 'Emails',
          value: value,
          focusNode: focusNode,
          readOnly: readOnly,
          onChanged: onChanged,
        ),
        if (other != null)
          Focus(focusNode: other, child: const SizedBox(width: 10, height: 10)),
      ],
    ),
  ),
);

List<String> _recordAnnouncements(WidgetTester tester) {
  final events = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        events.add((map['data'] as Map)['message'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return events;
}

Future<void> _focusAndType(WidgetTester tester, String text) async {
  await tester.showKeyboard(_input);
  await tester.enterText(_input, text);
  await tester.pump();
}

Future<void> _enter(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

void main() {
  testWidgets('Enter in the frame of a removal sends the list the removal '
      'left, with the new value last', (tester) async {
    final calls = <List<String>>[];
    await tester.pumpWidget(
      _field(value: ['a', 'b', 'c'], onChanged: calls.add),
    );
    await tester.showKeyboard(_input);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    tester.testTextInput.enterText('d');
    await _enter(tester);

    expect(calls, [
      ['a', 'b'],
      ['a', 'b', 'd'],
    ]);
  });

  testWidgets('Enter sends the whole list with the new value last and keeps '
      'the text until the app takes it', (tester) async {
    final calls = <List<String>>[];
    await tester.pumpWidget(_field(value: ['a', 'b'], onChanged: calls.add));

    await _focusAndType(tester, 'c');
    await _enter(tester);

    expect(calls, [
      ['a', 'b', 'c'],
    ]);
    expect(_text(tester), 'c');

    await tester.pumpWidget(
      _field(value: ['a', 'b', 'c'], onChanged: calls.add),
    );

    expect(_text(tester), '');
    expect(find.byType(StratumTag), findsNWidgets(3));
  });

  for (final path in ['comma', 'action key', 'Tab away']) {
    testWidgets('comma, action key, and Tab away each commit: $path', (
      tester,
    ) async {
      final calls = <List<String>>[];
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(_field(other: other, onChanged: calls.add));

      switch (path) {
        case 'comma':
          await _focusAndType(tester, 'd,');
        case 'action key':
          await _focusAndType(tester, 'd');
          await _enter(tester);
        default:
          await _focusAndType(tester, 'd');
          other.requestFocus();
          await tester.pump();
          await tester.pump();
      }

      expect(calls, [
        ['d'],
      ]);
    });
  }

  testWidgets('Enter on an empty input changes nothing and keeps focus', (
    tester,
  ) async {
    var changes = 0;
    await tester.pumpWidget(_field(onChanged: (_) => changes++));

    await tester.showKeyboard(_input);
    await _enter(tester);

    expect(changes, 0);
    expect(_text(tester), '');
    expect(tester.widget<EditableText>(_input).focusNode.hasFocus, isTrue);
  });

  testWidgets('Enter on blank text clears it and announces nothing', (
    tester,
  ) async {
    final events = _recordAnnouncements(tester);
    var changes = 0;
    await tester.pumpWidget(_field(onChanged: (_) => changes++));

    await _focusAndType(tester, '   ');
    await _enter(tester);

    expect(changes, 0);
    expect(_text(tester), '');
    expect(events, isEmpty);
  });

  testWidgets('focus stays on the input after an Enter commit and after an '
      'empty Enter, and no blur commit follows', (tester) async {
    final calls = <List<String>>[];
    await tester.pumpWidget(_field(onChanged: calls.add));

    await _focusAndType(tester, 'a');
    await _enter(tester);
    await tester.pumpWidget(_field(value: ['a'], onChanged: calls.add));
    await _enter(tester);
    await tester.pump();

    expect(tester.widget<EditableText>(_input).focusNode.hasFocus, isTrue);
    expect(calls.length, 1);
  });

  testWidgets('composing text commits nothing on Enter', (tester) async {
    final calls = <List<String>>[];
    await tester.pumpWidget(_field(onChanged: calls.add));
    await tester.showKeyboard(_input);

    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'ni',
        selection: TextSelection.collapsed(offset: 2),
        composing: TextRange(start: 0, end: 2),
      ),
    );
    await tester.pump();
    await _enter(tester);

    expect(calls, isEmpty);
    expect(_text(tester), 'ni');
  });

  testWidgets('duplicate clears the input and announces once', (tester) async {
    final events = _recordAnnouncements(tester);
    final calls = <List<String>>[];
    await tester.pumpWidget(_field(value: ['a'], onChanged: calls.add));

    await _focusAndType(tester, ' a ');
    await _enter(tester);

    expect(calls, isEmpty);
    expect(_text(tester), '');
    expect(events, [_labels.tagDuplicateLabel('a')]);
  });

  testWidgets('Enter in the frame of a comma commit announces each outcome '
      'once and sends the list once', (tester) async {
    final events = _recordAnnouncements(tester);
    final calls = <List<String>>[];
    var value = ['a'];
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => _field(
          value: value,
          onChanged: (next) {
            calls.add(next);
            setState(() => value = next);
          },
        ),
      ),
    );
    await tester.showKeyboard(_input);

    await tester.enterText(_input, 'c, a');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump();

    expect(calls, [
      ['a', 'c'],
    ]);
    expect(events, [
      [_labels.tagAddedLabel('c'), _labels.tagDuplicateLabel('a')].join(', '),
    ]);
  });

  testWidgets('paste commits every piece in one announcement', (tester) async {
    final events = _recordAnnouncements(tester);
    final calls = <List<String>>[];
    var value = ['a'];
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => _field(
          value: value,
          onChanged: (next) {
            calls.add(next);
            setState(() => value = next);
          },
        ),
      ),
    );

    await _focusAndType(tester, 'b, a\nc');

    expect(calls, [
      ['a', 'b', 'c'],
    ]);
    expect(events, [
      [
        _labels.tagAddedLabel('b'),
        _labels.tagDuplicateLabel('a'),
        _labels.tagAddedLabel('c'),
      ].join(', '),
    ]);
    expect(_text(tester), '');
  });

  testWidgets('left-out pasted pieces return to the input', (tester) async {
    final events = _recordAnnouncements(tester);
    await tester.pumpWidget(_field(onChanged: (_) {}));

    await _focusAndType(tester, 'a, x, y');
    await tester.pumpWidget(_field(value: ['a'], onChanged: (_) {}));

    expect(_text(tester), 'x, y');
    expect(events, [_labels.tagAddedLabel('a')]);

    await _focusAndType(tester, 'x, yz');
    expect(_text(tester), 'x, yz');
  });

  testWidgets('the field limits no count and checks no value', (tester) async {
    final calls = <List<String>>[];
    final many = [for (var i = 0; i < 50; i++) 'v$i'];
    await tester.pumpWidget(_field(value: many, onChanged: calls.add));

    await _focusAndType(tester, 'not an email');
    await _enter(tester);

    expect(calls.single, [...many, 'not an email']);
  });

  testWidgets('a focus node swapped between builds keeps the blur commit and '
      'drops the old listener', (tester) async {
    final calls = <List<String>>[];
    final first = FocusNode();
    final second = FocusNode();
    final other = FocusNode();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    addTearDown(other.dispose);
    await tester.pumpWidget(
      _field(focusNode: first, other: other, onChanged: calls.add),
    );
    // ignore: invalid_use_of_protected_member, the swap check reads the node.
    final before = first.hasListeners;
    await tester.pumpWidget(
      _field(focusNode: second, other: other, onChanged: calls.add),
    );

    expect(before, isTrue);
    // ignore: invalid_use_of_protected_member, the swap check reads the node.
    expect(first.hasListeners, isFalse);

    await _focusAndType(tester, 'q');
    other.requestFocus();
    await tester.pump();
    await tester.pump();

    expect(calls, [
      ['q'],
    ]);
  });

  testWidgets('dispose with a pending commit sends no announcement and no '
      'change', (tester) async {
    final events = _recordAnnouncements(tester);
    final calls = <List<String>>[];
    await tester.pumpWidget(_field(value: ['a'], onChanged: calls.add));
    await _focusAndType(tester, 'b');
    await _enter(tester);

    await tester.pumpWidget(themedHost(const SizedBox()));
    await tester.pump();

    expect(calls.length, 1);
    expect(events, isEmpty);
  });

  testWidgets('a new value with nothing pending keeps the typed text', (
    tester,
  ) async {
    await tester.pumpWidget(_field(value: ['a'], onChanged: (_) {}));
    await _focusAndType(tester, 'xy');

    await tester.pumpWidget(_field(value: ['a', 'b'], onChanged: (_) {}));

    expect(_text(tester), 'xy');
  });

  testWidgets('a paste over left-out text commits its pieces', (tester) async {
    final calls = <List<String>>[];
    await tester.pumpWidget(_field(onChanged: calls.add));
    await _focusAndType(tester, 'a, x, y');
    await tester.pumpWidget(_field(value: ['a'], onChanged: calls.add));
    expect(_text(tester), 'x, y');

    await _focusAndType(tester, 'm, n');

    expect(calls.last, ['a', 'm', 'n']);
  });

  testWidgets('a mixed commit the app refuses announces each outcome once', (
    tester,
  ) async {
    final events = _recordAnnouncements(tester);
    await tester.pumpWidget(_field(value: ['a'], onChanged: (_) {}));

    await _focusAndType(tester, 'b, a');
    await tester.pumpWidget(_field(value: ['a'], onChanged: (_) {}));
    await tester.pump();

    expect(events, [_labels.tagDuplicateLabel('a')]);
    expect(_text(tester), 'b');

    await tester.pumpWidget(_field(value: ['a', 'b'], onChanged: (_) {}));

    expect(events, [
      _labels.tagDuplicateLabel('a'),
      _labels.tagAddedLabel('b'),
    ]);
    expect(_text(tester), '');
  });

  testWidgets('an unrelated value change keeps a slow commit waiting', (
    tester,
  ) async {
    final events = _recordAnnouncements(tester);
    await tester.pumpWidget(_field(value: ['a', 'z'], onChanged: (_) {}));
    await _focusAndType(tester, 'b');
    await _enter(tester);

    await tester.pumpWidget(_field(value: ['a'], onChanged: (_) {}));

    expect(_text(tester), 'b');
    expect(events, isEmpty);

    await tester.pumpWidget(_field(value: ['a', 'b'], onChanged: (_) {}));

    expect(_text(tester), '');
    expect(events, [_labels.tagAddedLabel('b')]);
  });

  for (final path in ['Enter', 'Tab away']) {
    testWidgets('a refused piece commits again on $path after the app changes '
        'its list for another reason', (tester) async {
      final calls = <List<String>>[];
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _field(value: ['a', 'b', 'c'], other: other, onChanged: calls.add),
      );
      await _focusAndType(tester, 'd');
      await _enter(tester);
      expect(calls, [
        ['a', 'b', 'c', 'd'],
      ]);

      await tester.pumpWidget(
        _field(value: ['b', 'c'], other: other, onChanged: calls.add),
      );
      if (path == 'Enter') {
        await _enter(tester);
      } else {
        other.requestFocus();
        await tester.pump();
        await tester.pump();
      }

      expect(calls, [
        ['a', 'b', 'c', 'd'],
        ['b', 'c', 'd'],
      ]);
    });
  }

  testWidgets('Enter and Tab away in one frame commit the pending text once', (
    tester,
  ) async {
    final calls = <List<String>>[];
    final other = FocusNode();
    addTearDown(other.dispose);
    await tester.pumpWidget(_field(other: other, onChanged: calls.add));
    await _focusAndType(tester, 'd');

    await tester.testTextInput.receiveAction(TextInputAction.done);
    other.requestFocus();
    await tester.pump();
    await tester.pump();

    expect(calls, [
      ['d'],
    ]);
  });

  testWidgets('a remove button press while text is typed commits nothing', (
    tester,
  ) async {
    final calls = <List<String>>[];
    await tester.pumpWidget(_field(value: ['a', 'b'], onChanged: calls.add));
    await _focusAndType(tester, 'q');

    await tester.tap(find.byType(StratumBadgeCloseButton).first);
    await tester.pump();
    await tester.pump();

    expect(calls, [
      ['b'],
    ]);
    expect(_text(tester), 'q');
  });

  for (final comma in ['\u060C', '\uFF0C', '\u3001']) {
    testWidgets('a typed ${comma.codeUnitAt(0).toRadixString(16)} commits the '
        'text before it', (tester) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(_field(onChanged: calls.add));

      await _focusAndType(tester, 'd$comma');

      expect(calls, [
        ['d'],
      ]);
    });
  }

  testWidgets('read only turned on while a commit waits clears the input and '
      'sends nothing more', (tester) async {
    final calls = <List<String>>[];
    await tester.pumpWidget(_field(onChanged: calls.add));
    await _focusAndType(tester, 'a');
    await _enter(tester);
    expect(_text(tester), 'a');

    await tester.pumpWidget(
      _field(value: ['a'], readOnly: true, onChanged: calls.add),
    );
    await tester.pump();

    expect(_text(tester), '');
    expect(calls, [
      ['a'],
    ]);
  });

  testWidgets('a comma while composing commits nothing', (tester) async {
    final calls = <List<String>>[];
    await tester.pumpWidget(_field(onChanged: calls.add));
    await tester.showKeyboard(_input);

    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'ni,',
        selection: TextSelection.collapsed(offset: 3),
        composing: TextRange(start: 0, end: 3),
      ),
    );
    await tester.pump();

    expect(calls, isEmpty);
    expect(_text(tester), 'ni,');
  });

  for (final comma in ['\u060C', '\uFF0C', '\u3001']) {
    testWidgets('a pasted ${comma.codeUnitAt(0).toRadixString(16)} splits the '
        'text into tags like a comma', (tester) async {
      final calls = <List<String>>[];
      var value = <String>[];
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _field(
            value: value,
            onChanged: (next) {
              calls.add(next);
              setState(() => value = next);
            },
          ),
        ),
      );

      await _focusAndType(tester, 'a${comma}b');

      expect(calls, [
        ['a', 'b'],
      ]);
      expect(_text(tester), '');
    });
  }

  testWidgets('a paste with no separator stays as typed text', (tester) async {
    final calls = <List<String>>[];
    await tester.pumpWidget(_field(onChanged: calls.add));

    await _focusAndType(tester, 'abc def');

    expect(calls, isEmpty);
    expect(_text(tester), 'abc def');
  });

  testWidgets('a long pending text in a medium field draws with no '
      'overflow', (tester) async {
    await tester.pumpWidget(_field(onChanged: (_) {}));

    await _focusAndType(tester, 'long' * 60);
    await _enter(tester);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(StratumTagInput)).width, 300);
  });
}
