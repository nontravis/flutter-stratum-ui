import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _sentinel = '​';
const _minimumRemoveWidth = 24.0;

Finder get _input => find.descendant(
  of: find.byType(StratumTagInput),
  matching: find.byType(EditableText),
);

Finder get _tags => find.byType(StratumTag);

Finder _tag(String label) => find.widgetWithText(StratumTag, label);

Finder _removeOf(String label) => find.descendant(
  of: _tag(label),
  matching: find.byType(StratumBadgeCloseButton),
);

EditableText _editable(WidgetTester tester) =>
    tester.widget<EditableText>(_input);

String _typed(WidgetTester tester) =>
    _editable(tester).controller.text.replaceAll(_sentinel, '');

/// The labels of the tags whose own focus border draws its ring: the border
/// nearest above each tag, not the field's.
List<String> _selected(WidgetTester tester) => [
  for (final element in _tags.evaluate())
    if (_ringAbove(tester, element).state == FullWidgetState.focused)
      (element.widget as StratumTag).label,
];

StratumFocusBorder _ringAbove(WidgetTester tester, Element tag) {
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

/// The alpha of the ring the focus border nearest above the tag [label] paints
/// this frame, the last `drawDRRect` under it.
double _ringAlpha(WidgetTester tester, String label) {
  late double alpha;
  expect(
    tester.renderObject(
      find.byWidget(_ringAbove(tester, _tag(label).evaluate().single)),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        alpha = arguments.whereType<Paint>().single.color.a;
      }
      return true;
    }),
  );
  return alpha;
}

/// [child] under the platform's text editing shortcuts, as an app has them.
Widget _host(Widget child, {TextDirection textDirection = TextDirection.ltr}) =>
    themedHost(
      textDirection: textDirection,
      DefaultTextEditingShortcuts(child: child),
    );

Widget _field({
  List<String> value = const [],
  FocusNode? focusNode,
  FocusNode? before,
  FocusNode? after,
  WidgetSize? size,
  double? customWidth,
  String? placeholder,
  int maxLines = 3,
  TextDirection textDirection = TextDirection.ltr,
  ValueChanged<List<String>>? onChanged,
}) => _host(
  textDirection: textDirection,
  SizedBox(
    width: 300,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (before != null)
          Focus(
            focusNode: before,
            child: const SizedBox(width: 10, height: 10),
          ),
        StratumTagInput(
          label: 'Emails',
          value: value,
          focusNode: focusNode,
          size: size,
          customWidth: customWidth,
          placeholder: placeholder,
          maxLines: maxLines,
          onChanged: onChanged ?? (_) {},
        ),
        if (after != null)
          Focus(focusNode: after, child: const SizedBox(width: 10, height: 10)),
      ],
    ),
  ),
);

/// A field whose app keeps the list it is handed, as an app does.
class _Holder extends StatefulWidget {
  const new({required this.initial, required this.calls, this.focusNode});

  final List<String> initial;
  final List<List<String>> calls;
  final FocusNode? focusNode;

  @override
  State<_Holder> createState() => _HolderState();
}

class _HolderState extends State<_Holder> {
  late List<String> _value = widget.initial;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 300,
    child: StratumTagInput(
      label: 'Emails',
      value: _value,
      focusNode: widget.focusNode,
      onChanged: (next) {
        widget.calls.add(next);
        setState(() => _value = next);
      },
    ),
  );
}

Future<void> _pumpHolder(
  WidgetTester tester, {
  List<String> initial = const ['a', 'b', 'c'],
  required List<List<String>> calls,
  FocusNode? focusNode,
  TextDirection textDirection = TextDirection.ltr,
}) => tester.pumpWidget(
  _host(
    textDirection: textDirection,
    _Holder(initial: initial, calls: calls, focusNode: focusNode),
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

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

Future<void> _focus(WidgetTester tester) async {
  await tester.showKeyboard(_input);
  await tester.pump();
}

/// What a soft keyboard sends when Backspace deletes the one character it
/// holds before the caret.
Future<void> _softBackspace(WidgetTester tester) async {
  tester.testTextInput.updateEditingValue(
    const TextEditingValue(selection: TextSelection.collapsed(offset: 0)),
  );
  await tester.pump();
}

Rect _semanticsRect(WidgetTester tester, String label) {
  final node = tester.getSemantics(find.bySemanticsLabel(label));
  var rect = node.rect;
  for (SemanticsNode? up = node; up != null; up = up.parent) {
    final transform = up.transform;
    if (transform != null) rect = MatrixUtils.transformRect(transform, rect);
  }
  final scale = tester.view.devicePixelRatio;
  return Rect.fromLTRB(
    rect.left / scale,
    rect.top / scale,
    rect.right / scale,
    rect.bottom / scale,
  );
}

void main() {
  group('StratumTagInput remove button', () {
    testWidgets('remove button sends the list without its tag and keeps focus '
        'where it was', (tester) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(value: const ['a', 'b', 'c'], onChanged: calls.add),
      );
      await _focus(tester);

      await tester.tap(_removeOf('b'));
      await tester.pump();

      expect(calls, [
        ['a', 'c'],
      ]);
      expect(_editable(tester).focusNode.hasPrimaryFocus, isTrue);
    });

    testWidgets('remove buttons take no Tab stop', (tester) async {
      final before = FocusNode();
      final after = FocusNode();
      addTearDown(before.dispose);
      addTearDown(after.dispose);
      await tester.pumpWidget(
        _field(value: const ['a', 'b'], before: before, after: after),
      );
      await _focus(tester);

      FocusManager.instance.primaryFocus!.nextFocus();
      await tester.pump();
      expect(after.hasPrimaryFocus, isTrue);

      await _focus(tester);
      FocusManager.instance.primaryFocus!.previousFocus();
      await tester.pump();
      expect(before.hasPrimaryFocus, isTrue);
    });

    testWidgets("another tag's remove button removes it and clears the "
        'selection', (tester) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(value: const ['a', 'b', 'c'], onChanged: calls.add),
      );
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['c']);

      await tester.tap(_removeOf('a'));
      await tester.pump();

      expect(calls, [
        ['b', 'c'],
      ]);
      expect(_selected(tester), isEmpty);
    });
  });

  group('StratumTagInput keys', () {
    testWidgets('one Backspace on an empty input removes the last tag and '
        'selects none', (tester) async {
      final calls = <List<String>>[];
      await _pumpHolder(tester, initial: const ['a', 'b'], calls: calls);
      await _focus(tester);

      await _key(tester, LogicalKeyboardKey.backspace);

      expect(calls, [
        ['a'],
      ]);
      expect(_selected(tester), isEmpty);
      expect(_editable(tester).focusNode.hasPrimaryFocus, isTrue);
    });

    testWidgets('a held Backspace removes the last tag once and its repeats '
        'remove no tag', (tester) async {
      final calls = <List<String>>[];
      await _pumpHolder(tester, calls: calls);
      await _focus(tester);

      await simulateKeyDownEvent(LogicalKeyboardKey.backspace);
      await simulateKeyRepeatEvent(LogicalKeyboardKey.backspace);
      await simulateKeyRepeatEvent(LogicalKeyboardKey.backspace);
      await simulateKeyUpEvent(LogicalKeyboardKey.backspace);
      await tester.pump();

      expect(calls, [
        ['a', 'b'],
      ]);
      expect(_editable(tester).controller.text, _sentinel);

      await _key(tester, LogicalKeyboardKey.backspace);

      expect(calls, [
        ['a', 'b'],
        ['a'],
      ]);
    });

    testWidgets('a held Backspace still deletes typed characters and removes '
        'no tag', (tester) async {
      final calls = <List<String>>[];
      await _pumpHolder(tester, calls: calls);
      await _focus(tester);
      await tester.enterText(_input, 'xyz');
      await tester.pump();

      await simulateKeyDownEvent(LogicalKeyboardKey.backspace);
      await simulateKeyRepeatEvent(LogicalKeyboardKey.backspace);
      await tester.pump();

      expect(_typed(tester), 'x');
      expect(calls, isEmpty);
    });

    testWidgets('Backspace on a selected tag removes that tag and not the '
        'last', (tester) async {
      final calls = <List<String>>[];
      await _pumpHolder(tester, calls: calls);
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['b']);

      await _key(tester, LogicalKeyboardKey.backspace);

      expect(calls, [
        ['a', 'c'],
      ]);
      expect(_selected(tester), isEmpty);
    });

    testWidgets('Backspace with typed text deletes a character and selects '
        'nothing', (tester) async {
      await _pumpHolder(tester, initial: const ['a', 'b'], calls: []);
      await _focus(tester);
      await tester.enterText(_input, 'xy');
      await tester.pump();

      await _key(tester, LogicalKeyboardKey.backspace);

      expect(_typed(tester), 'x');
      expect(_selected(tester), isEmpty);
    });

    testWidgets('back arrow at the input start selects the last tag and the '
        'arrows move between tags', (tester) async {
      await _pumpHolder(tester, calls: []);
      await _focus(tester);

      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['c']);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['b']);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['a']);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['a']);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_selected(tester), ['b']);
    });

    testWidgets('back arrow inside the typed text moves the caret and selects '
        'nothing until the caret reaches the start', (tester) async {
      await _pumpHolder(tester, calls: []);
      await _focus(tester);
      await tester.enterText(_input, 'x');
      await tester.pump();

      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), isEmpty);
      expect(_editable(tester).controller.selection.baseOffset, 0);

      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['c']);
    });

    testWidgets('forward arrow past the last tag returns the caret to the '
        'input', (tester) async {
      await _pumpHolder(tester, calls: []);
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['c']);

      await _key(tester, LogicalKeyboardKey.arrowRight);

      expect(_selected(tester), isEmpty);
      expect(_editable(tester).focusNode.hasPrimaryFocus, isTrue);
      expect(_editable(tester).controller.selection.isValid, isTrue);
      expect(_editable(tester).controller.selection.isCollapsed, isTrue);
    });

    testWidgets('right to left swaps the arrows', (tester) async {
      await _pumpHolder(tester, calls: [], textDirection: TextDirection.rtl);
      await _focus(tester);

      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), isEmpty);

      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_selected(tester), ['c']);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_selected(tester), ['b']);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['c']);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), isEmpty);
    });

    testWidgets('Escape clears the selection', (tester) async {
      await _pumpHolder(tester, calls: []);
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['c']);

      await _key(tester, LogicalKeyboardKey.escape);

      expect(_selected(tester), isEmpty);
    });

    testWidgets('Delete removes a middle tag and keeps the others in order', (
      tester,
    ) async {
      final calls = <List<String>>[];
      await _pumpHolder(tester, calls: calls);
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['b']);

      await _key(tester, LogicalKeyboardKey.delete);

      expect(calls, [
        ['a', 'c'],
      ]);
      expect(_selected(tester), isEmpty);
    });

    testWidgets('typing with a selection clears it and types the character, '
        'focus kept', (tester) async {
      await _pumpHolder(tester, calls: []);
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['c']);

      await tester.enterText(_input, 'x');
      await tester.pump();

      expect(_selected(tester), isEmpty);
      expect(_typed(tester), 'x');
      expect(_editable(tester).focusNode.hasPrimaryFocus, isTrue);

      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['c']);
      await _key(tester, LogicalKeyboardKey.keyY);
      expect(_selected(tester), isEmpty);
      expect(_editable(tester).focusNode.hasPrimaryFocus, isTrue);
    });

    testWidgets('a tap in the input clears the selection', (tester) async {
      await _pumpHolder(tester, calls: []);
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['c']);

      await tester.tap(_input);
      await tester.pump();

      expect(_selected(tester), isEmpty);
    });

    testWidgets('a tap in an empty input keeps the caret after the sentinel, '
        'so a soft Backspace still removes the last tag', (tester) async {
      final calls = <List<String>>[];
      await _pumpHolder(tester, initial: const ['a', 'b'], calls: calls);
      await _focus(tester);

      await tester.tapAt(tester.getTopLeft(_input) + const Offset(0.5, 4));
      await tester.pump();

      expect(_editable(tester).controller.selection.baseOffset, 1);
      await _softBackspace(tester);
      expect(calls, [
        ['a'],
      ]);
    });

    testWidgets("a tap at the caret's own offset clears a selected tag", (
      tester,
    ) async {
      await _pumpHolder(tester, calls: []);
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['c']);

      _editable(tester).controller.selection = const TextSelection.collapsed(
        offset: 1,
      );
      await tester.tapAt(tester.getTopRight(_input) - const Offset(1, -4));
      await tester.pump();

      expect(_selected(tester), isEmpty);
    });

    testWidgets('a new list of the same length clears the selection', (
      tester,
    ) async {
      await tester.pumpWidget(_field(value: const ['a', 'b', 'c']));
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['c']);

      await tester.pumpWidget(_field(value: const ['x', 'a', 'b']));
      await tester.pump();

      expect(_selected(tester), isEmpty);
    });

    testWidgets('Delete with no selection and Backspace with no tags change '
        'nothing', (tester) async {
      final calls = <List<String>>[];
      await _pumpHolder(tester, calls: calls);
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.delete);
      expect(calls, isEmpty);
      expect(_selected(tester), isEmpty);

      await tester.pumpWidget(_field(onChanged: calls.add));
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.backspace);
      await _softBackspace(tester);
      expect(calls, isEmpty);
      expect(tester.testTextInput.editingState!['text'], _sentinel);
    });

    testWidgets('select all then cut on an empty input selects no tag', (
      tester,
    ) async {
      await _pumpHolder(tester, initial: const ['a', 'b'], calls: []);
      await _focus(tester);
      _editable(tester).controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 1,
      );
      await tester.pump();

      await _softBackspace(tester);

      expect(_selected(tester), isEmpty);
      expect(tester.testTextInput.editingState!['text'], _sentinel);
    });

    testWidgets('a new value without the selected tag leaves no selection '
        'past the list', (tester) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(value: const ['a', 'b', 'c'], onChanged: calls.add),
      );
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['c']);

      await tester.pumpWidget(
        _field(value: const ['a', 'b'], onChanged: calls.add),
      );
      await tester.pump();
      expect(_selected(tester), isEmpty);

      await _key(tester, LogicalKeyboardKey.delete);
      expect(calls, isEmpty);
    });
  });

  group('StratumTagInput app lists', () {
    testWidgets('a list the app changes in place leaves no stale selection '
        'and a later key removes nothing', (tester) async {
      final calls = <List<String>>[];
      final tags = ['a', 'b', 'c'];
      late StateSetter rebuild;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return SizedBox(
                width: 300,
                child: StratumTagInput(
                  label: 'Emails',
                  value: tags,
                  onChanged: calls.add,
                ),
              );
            },
          ),
        ),
      );
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['c']);

      rebuild(() => tags.removeRange(0, 3));
      await tester.pump();
      expect(_selected(tester), isEmpty);

      await _key(tester, LogicalKeyboardKey.delete);
      await _key(tester, LogicalKeyboardKey.backspace);
      expect(tester.takeException(), isNull);
      expect(calls, isEmpty);
    });

    testWidgets('two keys in one frame act on the list the first one sent', (
      tester,
    ) async {
      final events = _recordAnnouncements(tester);
      final calls = <List<String>>[];
      await _pumpHolder(tester, calls: calls);
      await _focus(tester);

      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      }
      await tester.pump();

      expect(calls, [
        ['a', 'b'],
        ['a'],
        <String>[],
      ]);
      expect(events, ['Removed c', 'Removed b', 'Removed a']);
      expect(_selected(tester), isEmpty);
    });

    testWidgets('two remove buttons pressed in one frame each remove the tag '
        'they were drawn for', (tester) async {
      final calls = <List<String>>[];
      await _pumpHolder(tester, calls: calls);

      await tester.tap(_removeOf('a'));
      await tester.tap(_removeOf('b'));
      await tester.pump();

      expect(calls, [
        ['b', 'c'],
        ['c'],
      ]);
    });

    testWidgets('a removal the app refuses leaves the next key acting on the '
        'tags drawn', (tester) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(value: const ['a', 'b', 'c'], onChanged: calls.add),
      );
      await _focus(tester);
      await _key(tester, LogicalKeyboardKey.backspace);
      expect(calls, [
        ['a', 'b'],
      ]);

      await _key(tester, LogicalKeyboardKey.backspace);
      expect(calls, [
        ['a', 'b'],
        ['a', 'b'],
      ]);
    });

    testWidgets('with no onChanged the tags draw no remove button and the '
        'removal keys do nothing', (tester) async {
      final events = _recordAnnouncements(tester);
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 300,
            child: StratumTagInput(label: 'Emails', value: ['a', 'b']),
          ),
        ),
      );
      await _focus(tester);

      expect(find.byType(StratumBadgeCloseButton), findsNothing);
      await _key(tester, LogicalKeyboardKey.backspace);
      await _key(tester, LogicalKeyboardKey.backspace);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await _key(tester, LogicalKeyboardKey.delete);
      await _softBackspace(tester);

      expect(_selected(tester), isEmpty);
      expect(events, isEmpty);
    });

    testWidgets('with an onChanged the tags draw a remove button', (
      tester,
    ) async {
      await tester.pumpWidget(
        _field(value: const ['a', 'b'], onChanged: (_) {}),
      );

      expect(find.byType(StratumBadgeCloseButton), findsNWidgets(2));
    });
  });

  group('StratumTagInput announcements', () {
    testWidgets('each removal path announces once and moves no focus', (
      tester,
    ) async {
      final events = _recordAnnouncements(tester);
      final calls = <List<String>>[];
      await _pumpHolder(
        tester,
        initial: const ['a', 'b', 'c', 'd'],
        calls: calls,
      );
      await _focus(tester);

      await tester.tap(_removeOf('b'));
      await tester.pump();
      expect(events, ['Removed b']);
      expect(_editable(tester).focusNode.hasPrimaryFocus, isTrue);

      events.clear();
      await _key(tester, LogicalKeyboardKey.backspace);
      expect(events, ['Removed d']);
      expect(_editable(tester).focusNode.hasPrimaryFocus, isTrue);

      events.clear();
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await _key(tester, LogicalKeyboardKey.delete);
      expect(events, ['c, press Backspace to remove', 'Removed c']);
      expect(_editable(tester).focusNode.hasPrimaryFocus, isTrue);
      expect(calls, [
        ['a', 'c', 'd'],
        ['a', 'c'],
        ['a'],
      ]);
    });
  });

  group('StratumTagInput tap area', () {
    for (final size in [
      WidgetSize.large,
      WidgetSize.medium,
      WidgetSize.small,
    ]) {
      for (final platform in [
        TargetPlatform.iOS,
        TargetPlatform.android,
        TargetPlatform.macOS,
        TargetPlatform.linux,
      ]) {
        testWidgets('target size: a remove button tap area is as tall as its '
            'tag and at least the minimum width at every size, no shared area '
            'across rows: ${size.name} on ${platform.name}', (tester) async {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _field(
              value: const ['T0', 'T1', 'T2', 'T3'],
              size: size,
              customWidth: 140,
              maxLines: 4,
            ),
          );

          expect(
            {for (var i = 0; i < 4; i++) tester.getTopLeft(_tag('T$i')).dy},
            hasLength(greaterThan(1)),
            reason: 'the tags wrap onto several rows',
          );
          final rects = [
            for (var i = 0; i < 4; i++) _semanticsRect(tester, 'Remove T$i'),
          ];
          for (var i = 0; i < 4; i++) {
            final tag = tester.getRect(_tag('T$i'));
            expect(rects[i].height, moreOrLessEquals(tag.height));
            expect(rects[i].width, greaterThanOrEqualTo(_minimumRemoveWidth));
            expect(
              tag.inflate(0.01).expandToInclude(rects[i]),
              tag.inflate(0.01),
            );
            for (var j = i + 1; j < 4; j++) {
              expect(rects[i].overlaps(rects[j]), isFalse);
            }
          }
          if (size != WidgetSize.small) {
            await expectLater(
              tester,
              meetsGuideline(
                const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
              ),
            );
          }
          handle.dispose();
        });
      }
    }
  });

  group('StratumTagInput selection ring', () {
    testWidgets('keyboard and focus: the selected tag draws a painted focus '
        'ring and the other tags paint none', (tester) async {
      await _pumpHolder(tester, calls: []);
      await _focus(tester);
      await tester.pumpAndSettle();
      expect(_ringAlpha(tester, 'c'), 0);

      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();

      expect(_ringAlpha(tester, 'c'), greaterThan(0));
      expect(_ringAlpha(tester, 'a'), 0);
      expect(_ringAlpha(tester, 'b'), 0);
      expect(_tags, findsNWidgets(3));
    });
  });

  group('StratumTagInput soft keyboard', () {
    testWidgets('a soft-keyboard Backspace on an empty input removes the last '
        'tag at once', (tester) async {
      final calls = <List<String>>[];
      await _pumpHolder(tester, initial: const ['a', 'b'], calls: calls);
      await _focus(tester);

      await _softBackspace(tester);

      expect(calls, [
        ['a'],
      ]);
      expect(_selected(tester), isEmpty);
      expect(tester.testTextInput.editingState!['text'], _sentinel);
    });

    testWidgets('a hardware Backspace that also deletes the sentinel counts '
        'once', (tester) async {
      final calls = <List<String>>[];
      await _pumpHolder(tester, initial: const ['a', 'b'], calls: calls);
      await _focus(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await _softBackspace(tester);

      expect(calls, [
        ['a'],
      ]);
    });

    testWidgets('the sentinel never reaches the value, a commit, or the text '
        'field node', (tester) async {
      final handle = tester.ensureSemantics();
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(placeholder: 'Add emails', onChanged: calls.add),
      );
      await _focus(tester);

      expect(find.text('Add emails'), findsOneWidget);
      expect(tester.getSemantics(_input).value, '');

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(calls, isEmpty);

      await tester.enterText(_input, 'x');
      await tester.pump();
      expect(find.text('Add emails'), findsNothing);
      expect(tester.getSemantics(_input).value, 'x');

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(calls, [
        ['x'],
      ]);
      expect(calls.single.single.contains(_sentinel), isFalse);
      handle.dispose();
    });
  });
}
