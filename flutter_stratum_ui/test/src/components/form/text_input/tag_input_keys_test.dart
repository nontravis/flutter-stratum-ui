import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _sentinel = '\u200B';

Finder get _input => find.descendant(
  of: find.byType(StratumTagInput),
  matching: find.byType(EditableText),
);

EditableText _editable(WidgetTester tester) =>
    tester.widget<EditableText>(_input);

String _typed(WidgetTester tester) =>
    _editable(tester).controller.text.replaceAll(_sentinel, '');

/// [child] under the app's default Tab keys, in a focused scope so the first
/// Tab press reaches them.
Widget _host(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(
        autofocus: true,
        child: DefaultTextEditingShortcuts(child: child),
      ),
    ),
  ),
);

/// A field with a focus stop after it, so a Tab that moves on has a place to
/// land, and the list the app holds.
Widget _field({
  required FocusNode before,
  required FocusNode after,
  List<String> value = const [],
  bool readOnly = false,
  ValueChanged<List<String>>? onChanged,
}) => _host(
  SizedBox(
    width: 300,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Focus(focusNode: before, child: const SizedBox(width: 10, height: 10)),
        StratumTagInput(
          label: 'Emails',
          value: value,
          readOnly: readOnly,
          onChanged: onChanged,
        ),
        Focus(focusNode: after, child: const SizedBox(width: 10, height: 10)),
      ],
    ),
  ),
);

/// Presses and releases [key] with no frame pumped in between, so a commit the
/// press itself makes is told from one a later frame makes on blur.
Future<void> _press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool isRepeat = false,
}) async {
  await simulateKeyDownEvent(key);
  if (isRepeat) await simulateKeyRepeatEvent(key);
  await simulateKeyUpEvent(key);
}

Future<void> _focusAndType(WidgetTester tester, String text) async {
  await tester.showKeyboard(_input);
  await tester.enterText(_input, text);
  await tester.pump();
}

void main() {
  group('StratumTagInput Tab', () {
    late FocusNode before;
    late FocusNode after;

    setUp(() {
      before = FocusNode();
      after = FocusNode();
    });

    tearDown(() {
      before.dispose();
      after.dispose();
    });

    testWidgets('Tab with typed text commits it and keeps the caret in the '
        'input', (tester) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(before: before, after: after, onChanged: calls.add),
      );
      await _focusAndType(tester, ' d ');

      await _press(tester, LogicalKeyboardKey.tab);
      await tester.pump();

      expect(calls, [
        ['d'],
      ]);
      expect(_editable(tester).focusNode.hasPrimaryFocus, isTrue);
      expect(after.hasFocus, isFalse);
    });

    testWidgets('typing goes on after a Tab commit', (tester) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(before: before, after: after, onChanged: calls.add),
      );
      await _focusAndType(tester, 'd');
      await _press(tester, LogicalKeyboardKey.tab);
      await tester.pumpWidget(
        _field(
          before: before,
          after: after,
          value: const ['d'],
          onChanged: calls.add,
        ),
      );

      await tester.enterText(_input, 'e');
      await tester.pump();
      await _press(tester, LogicalKeyboardKey.tab);
      await tester.pump();

      expect(calls.last, ['d', 'e']);
      expect(_editable(tester).focusNode.hasPrimaryFocus, isTrue);
    });

    testWidgets('Tab on an empty input moves focus on', (tester) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(before: before, after: after, onChanged: calls.add),
      );
      await tester.showKeyboard(_input);

      await _press(tester, LogicalKeyboardKey.tab);
      await tester.pump();

      expect(after.hasPrimaryFocus, isTrue);
      expect(calls, isEmpty);
    });

    testWidgets('Tab on blank-only text moves focus on and commits nothing', (
      tester,
    ) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(before: before, after: after, onChanged: calls.add),
      );
      await _focusAndType(tester, '   ');

      await _press(tester, LogicalKeyboardKey.tab);
      await tester.pump();

      expect(after.hasPrimaryFocus, isTrue);
      expect(calls, isEmpty);
    });

    testWidgets('a second Tab with no typing since a committing Tab moves '
        'focus on when the app left the piece out', (tester) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(
          before: before,
          after: after,
          value: const ['a'],
          onChanged: calls.add,
        ),
      );
      await _focusAndType(tester, 'd');

      await _press(tester, LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_editable(tester).focusNode.hasPrimaryFocus, isTrue);
      expect(_typed(tester), 'd');
      final committed = calls.length;

      await _press(tester, LogicalKeyboardKey.tab);

      expect(calls, hasLength(committed));
      expect(after.hasPrimaryFocus, isTrue);
    });

    testWidgets('Tab commits again after typing since the committing Tab', (
      tester,
    ) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(
          before: before,
          after: after,
          value: const ['a'],
          onChanged: calls.add,
        ),
      );
      await _focusAndType(tester, 'd');
      await _press(tester, LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.enterText(_input, 'de');
      await tester.pump();
      await _press(tester, LogicalKeyboardKey.tab);

      expect(calls.last, ['a', 'de']);
      expect(_editable(tester).focusNode.hasPrimaryFocus, isTrue);
    });

    testWidgets('Tab while an input method composes commits nothing and moves '
        'focus on', (tester) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(before: before, after: after, onChanged: calls.add),
      );
      await tester.showKeyboard(_input);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'ni',
          selection: TextSelection.collapsed(offset: 2),
          composing: TextRange(start: 0, end: 2),
        ),
      );
      await tester.pump();

      await _press(tester, LogicalKeyboardKey.tab);

      expect(calls, isEmpty);
      expect(after.hasPrimaryFocus, isTrue);
    });

    testWidgets('Shift+Tab moves focus back and commits the typed text on '
        'leave', (tester) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(before: before, after: after, onChanged: calls.add),
      );
      await _focusAndType(tester, 'd');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await _press(tester, LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(calls, isEmpty);
      await tester.pump();
      await tester.pump();

      expect(before.hasPrimaryFocus, isTrue);
      expect(calls, [
        ['d'],
      ]);
    });

    testWidgets('Tab in a read only field moves focus on and commits nothing', (
      tester,
    ) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(
          before: before,
          after: after,
          value: const ['a'],
          readOnly: true,
          onChanged: calls.add,
        ),
      );
      _editable(tester).focusNode.requestFocus();
      await tester.pump();

      await _press(tester, LogicalKeyboardKey.tab);
      await tester.pump();

      expect(after.hasPrimaryFocus, isTrue);
      expect(calls, isEmpty);
      expect(find.byType(StratumTag), findsOneWidget);
    });
  });
}
