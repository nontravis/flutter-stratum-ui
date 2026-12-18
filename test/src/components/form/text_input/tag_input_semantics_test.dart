import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Emails';

Finder get _input => find.descendant(
  of: find.byType(StratumTagInput),
  matching: find.byType(EditableText),
);

/// A field whose app keeps the list it is handed, as an app does.
class _Holder extends StatefulWidget {
  const new({
    required this.initial,
    this.label = _label,
    this.semanticLabel,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.disabled = false,
    this.removeLabel,
    this.addedLabel,
    this.duplicateLabel,
    this.selectedTagLabel,
  });

  final List<String> initial;
  final String? label;
  final String? semanticLabel;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final bool disabled;
  final String? removeLabel;
  final String Function(String value)? addedLabel;
  final String Function(String value)? duplicateLabel;
  final String Function(String value)? selectedTagLabel;

  @override
  State<_Holder> createState() => _HolderState();
}

class _HolderState extends State<_Holder> {
  late List<String> _value = widget.initial;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 300,
    child: StratumTagInput(
      label: widget.label,
      semanticLabel: widget.semanticLabel,
      placeholder: widget.placeholder,
      helperText: widget.helperText,
      errorText: widget.errorText,
      disabled: widget.disabled,
      removeLabel: widget.removeLabel,
      addedLabel: widget.addedLabel,
      duplicateLabel: widget.duplicateLabel,
      selectedTagLabel: widget.selectedTagLabel,
      value: _value,
      onChanged: (next) => setState(() => _value = next),
    ),
  );
}

/// [child] under the platform's text editing shortcuts, as an app has them,
/// shown in [locale] when one is given.
Widget _host(Widget child, {Locale? locale}) {
  final field = themedHost(DefaultTextEditingShortcuts(child: child));
  if (locale == null) return field;
  return Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: field,
  );
}

/// The messages of each `announce` event, in order.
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

/// The field's own node, then its children as a screen reader walks them.
SemanticsNode _frameNode(WidgetTester tester) =>
    tester.getSemantics(find.byType(StratumFieldFrame));

/// The scroll node that holds the rows: the one child of the field's node that
/// scrolls.
SemanticsNode _rowsNode(WidgetTester tester) =>
    _frameNode(tester)
        .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
        .singleWhere((node) => node.getSemanticsData().scrollExtentMax != null);

/// The nodes a screen reader walks inside the field, in order: the children of
/// the rows' scroll node, which holds the tags and the one text field.
List<SemanticsNode> _readingOrder(WidgetTester tester) =>
    _rowsNode(tester)
        .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder);

SemanticsNode _removeNode(WidgetTester tester, String value) =>
    _readingOrder(tester).singleWhere((node) => node.label == 'Remove $value');

Future<void> _focusAndType(WidgetTester tester, String text) async {
  await tester.showKeyboard(_input);
  await tester.enterText(_input, text);
  await tester.pump();
}

Future<void> _commit(WidgetTester tester, String text) async {
  await _focusAndType(tester, text);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

/// The values of the tags whose own focus border draws its ring.
List<String> _selected(WidgetTester tester) => [
  for (final element in find.byType(StratumTag).evaluate())
    if (_ringAbove(element).state == FullWidgetState.focused)
      (element.widget as StratumTag).label,
];

StratumFocusBorder _ringAbove(Element tag) {
  final rings =
      find
          .ancestor(
            of: find.byWidget(tag.widget),
            matching: find.byType(StratumFocusBorder),
          )
          .evaluate()
          .toList()
        ..sort((a, b) => b.depth.compareTo(a.depth));
  return rings.first.widget as StratumFocusBorder;
}

void main() {
  group('StratumTagInput screen reader', () {
    testWidgets('screen reader: reads the label, then each tag in order, then '
        'one text field with the hint and the disabled and focused flags', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const _Holder(
            initial: ['a', 'b'],
            helperText: 'Press Enter after each',
          ),
        ),
      );
      await _focusAndType(tester, 'c');

      expect(
        _frameNode(tester),
        isSemantics(label: _label, hasEnabledState: true, isEnabled: true),
      );
      final nodes = _readingOrder(tester);
      expect(nodes.map((node) => node.label), [
        'a',
        'Remove a',
        'b',
        'Remove b',
        _label,
      ]);
      expect(
        nodes.last,
        isSemantics(
          label: _label,
          value: 'c',
          hint: 'Press Enter after each',
          isTextField: true,
          isMultiline: false,
          isFocused: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
          hasSetTextAction: true,
          hasSetSelectionAction: true,
          hasMoveCursorBackwardByCharacterAction: true,
          hasMoveCursorBackwardByWordAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a status message is the hint of the text '
        'field in place of the helper text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const _Holder(
            initial: ['a'],
            helperText: 'Press Enter after each',
            errorText: 'Add at least two emails',
          ),
        ),
      );

      expect(_readingOrder(tester).last.hint, 'Add at least two emails');
      handle.dispose();
    });

    testWidgets('screen reader: a disabled field reads its text field as '
        'disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const _Holder(initial: ['a'], disabled: true)),
      );

      expect(
        _readingOrder(tester).last,
        isSemantics(
          label: _label,
          isTextField: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a field with no label reads its semantic '
        'label, never the placeholder', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const _Holder(
            initial: [],
            label: null,
            semanticLabel: 'Invitees',
            placeholder: 'Add emails',
          ),
        ),
      );

      expect(find.text('Add emails'), findsOneWidget);
      expect(_frameNode(tester).label, 'Invitees');
      expect(_readingOrder(tester).single.label, 'Invitees');
      expect(find.bySemanticsLabel('Add emails'), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: each remove button reads as a button named '
        'with its value, and removeLabel replaces the word', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const _Holder(initial: ['a', 'b'])));

      for (final value in ['a', 'b']) {
        expect(
          _removeNode(tester, value),
          isSemantics(
            label: 'Remove $value',
            isButton: true,
            isFocusable: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }

      await tester.pumpWidget(
        _host(const _Holder(initial: ['a', 'b'], removeLabel: 'Delete')),
      );

      expect(
        _readingOrder(tester).map((node) => node.label),
        containsAllInOrder(['Delete a', 'Delete b']),
      );
      expect(
        _readingOrder(tester).map((node) => node.label),
        isNot(contains('Remove a')),
      );
      handle.dispose();
    });

    testWidgets('screen reader: forty tags stay reachable by a scroll action, '
        'with the one text field after the last', (tester) async {
      final handle = tester.ensureSemantics();
      final values = [for (var i = 0; i < 40; i++) 'tag$i'];
      await tester.pumpWidget(_host(_Holder(initial: values)));
      await tester.pump();

      final rows = _rowsNode(tester);
      expect(rows.getSemanticsData().hasAction(SemanticsAction.scrollUp), true);
      for (var i = 0; i < 40; i++) {
        final data = _rowsNode(tester).getSemanticsData();
        if (!data.hasAction(SemanticsAction.scrollUp)) break;
        tester.semantics.performAction(
          find.semantics.byAction(SemanticsAction.scrollUp),
          SemanticsAction.scrollUp,
        );
        await tester.pump();
      }

      final nodes = _readingOrder(tester);
      final removes = nodes.where(
        (node) => node.label.startsWith('Remove tag'),
      );
      expect(removes.map((node) => node.label), [
        for (final value in values) 'Remove $value',
      ]);
      expect(nodes.last.label, _label);
      expect(nodes.last.getSemanticsData().flagsCollection.isHidden, isFalse);
      expect(removes.last.getSemanticsData().flagsCollection.isHidden, isFalse);
      handle.dispose();
    });

    testWidgets('screen reader: a swipe reaches each remove button and '
        'selects no tag', (tester) async {
      final handle = tester.ensureSemantics();
      final events = _recordAnnouncements(tester);
      await tester.pumpWidget(_host(const _Holder(initial: ['a', 'b'])));
      await tester.showKeyboard(_input);

      for (final value in ['a', 'b']) {
        tester.semantics.performAction(
          find.semantics.byLabel('Remove $value'),
          SemanticsAction.focus,
        );
        await tester.pump();
      }

      expect(_selected(tester), isEmpty);
      expect(events, isEmpty);
      expect(
        tester.widget<EditableText>(_input).focusNode.hasPrimaryFocus,
        isTrue,
      );
      handle.dispose();
    });

    testWidgets('screen reader: a selection announces its hint once per tag', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final events = _recordAnnouncements(tester);
      await tester.pumpWidget(_host(const _Holder(initial: ['a', 'b'])));
      await tester.showKeyboard(_input);

      await _press(tester, LogicalKeyboardKey.backspace);
      await tester.pump();
      tester.element(find.byType(StratumTagInput)).markNeedsBuild();
      await tester.pump();

      expect(_selected(tester), ['b']);
      expect(events, ['b, press Backspace to remove']);

      await _press(tester, LogicalKeyboardKey.arrowLeft);

      expect(_selected(tester), ['a']);
      expect(events, [
        'b, press Backspace to remove',
        'a, press Backspace to remove',
      ]);

      await _press(tester, LogicalKeyboardKey.arrowLeft);

      expect(events, hasLength(2));
      handle.dispose();
    });

    testWidgets('screen reader: one paste announces its pieces once and a '
        'removal announces the tag once, with no picked count', (tester) async {
      final handle = tester.ensureSemantics();
      final events = _recordAnnouncements(tester);
      await tester.pumpWidget(_host(const _Holder(initial: ['a'])));

      await _commit(tester, 'b, a');

      expect(events, ['Added b, a already added']);

      await _press(tester, LogicalKeyboardKey.backspace);
      await _press(tester, LogicalKeyboardKey.backspace);

      expect(events, [
        'Added b, a already added',
        'b, press Backspace to remove',
        'Removed b',
      ]);
      expect(events.where((event) => event.contains('selected')), isEmpty);
      handle.dispose();
    });

    testWidgets("Thai app reads each outcome's Thai entry", (tester) async {
      final handle = tester.ensureSemantics();
      final events = _recordAnnouncements(tester);
      final thai = builtInLabelsFor(const Locale('th'));
      await tester.pumpWidget(
        _host(const _Holder(initial: ['a']), locale: const Locale('th')),
      );

      await _commit(tester, 'b');
      await _commit(tester, 'a');
      await _press(tester, LogicalKeyboardKey.backspace);
      await _press(tester, LogicalKeyboardKey.backspace);

      expect(events, [
        'เพิ่ม b แล้ว',
        'มี a อยู่แล้ว',
        thai.selectedTagLabel('b'),
        thai.removedItemLabel('b'),
      ]);
      expect(thai.tagAddedLabel('b'), 'เพิ่ม b แล้ว');
      expect(
        _readingOrder(tester).map((node) => node.label),
        contains(thai.removeItemLabel('a')),
      );
      handle.dispose();
    });

    testWidgets('added, duplicate, selected, and remove props replace the '
        'built-in text', (tester) async {
      final handle = tester.ensureSemantics();
      final events = _recordAnnouncements(tester);
      await tester.pumpWidget(
        _host(
          _Holder(
            initial: const ['a'],
            removeLabel: 'Drop',
            addedLabel: (value) => 'Saved $value',
            duplicateLabel: (value) => 'Have $value',
            selectedTagLabel: (value) => 'On $value',
          ),
        ),
      );

      await _commit(tester, 'b, a');
      await _press(tester, LogicalKeyboardKey.backspace);

      expect(events, ['Saved b, Have a', 'On b']);
      expect(
        _readingOrder(tester).map((node) => node.label),
        containsAllInOrder(['Drop a', 'Drop b']),
      );
      handle.dispose();
    });

    testWidgets('a builder that returns no text announces nothing', (
      tester,
    ) async {
      final events = _recordAnnouncements(tester);
      await tester.pumpWidget(
        _host(
          _Holder(
            initial: const ['a'],
            addedLabel: (value) => '',
            duplicateLabel: (value) => 'Have $value',
            selectedTagLabel: (value) => '',
          ),
        ),
      );

      await _commit(tester, 'b');
      await _press(tester, LogicalKeyboardKey.backspace);
      await _commit(tester, 'a');

      expect(events, ['Have a']);
    });

    test('an empty removeLabel asserts', () {
      expect(
        () => StratumTagInput(label: _label, removeLabel: ''),
        throwsAssertionError,
      );
    });
  });
}
