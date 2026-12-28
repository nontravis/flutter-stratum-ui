import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input_item.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../common/drawn_look.dart';

const _label = 'Emails';
const _helper = 'Helper words';
const _placeholder = 'Add emails';
const _disabledOpacity = 0.31;

Finder get _subject => find.byType(StratumTagInput);
Finder get _input =>
    find.descendant(of: _subject, matching: find.byType(EditableText));
Finder get _tags => find.byType(StratumTag);
Finder get _removeButtons => find.byType(StratumBadgeCloseButton);
Finder _tag(String label) => find.widgetWithText(StratumTag, label);
Finder _removeOf(String label) => find.descendant(
  of: _tag(label),
  matching: find.byType(StratumBadgeCloseButton),
);

/// The default theme with a disabled opacity no other value equals, so a fade
/// applied twice cannot pass for one.
final StratumThemeData _theme = fakeTheme.copyWith(
  opacity: StratumOpacityTokens.fromMap({
    'disabled': _disabledOpacity,
    'scrim': 0.5,
    'media-plate': 0.6,
  }),
);

/// [child] under the platform's text editing shortcuts and the default Tab
/// keys, in a focused scope so the first key press reaches them.
Widget _host(Widget child) => themedHost(
  theme: _theme,
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(
        autofocus: true,
        child: DefaultTextEditingShortcuts(
          child: SizedBox(width: 320, child: child),
        ),
      ),
    ),
  ),
);

Widget _field({
  List<String> value = const ['a', 'b'],
  FocusNode? focusNode,
  bool readOnly = false,
  bool disabled = false,
  bool loading = false,
  StratumTextInputLeftItem? leftItem,
  StratumTextInputRightItem? rightItem,
  ValueChanged<List<String>>? onChanged,
}) => StratumTagInput(
  label: _label,
  value: value,
  focusNode: focusNode,
  readOnly: readOnly,
  disabled: disabled,
  loading: loading,
  leftItem: leftItem,
  rightItem: rightItem,
  onChanged: onChanged ?? (_) {},
);

String _typed(WidgetTester tester) => tester
    .widget<EditableText>(_input)
    .controller
    .text
    .replaceAll('\u200B', '');

/// The labels of the tags whose own focus border draws its ring.
List<String> _selected(WidgetTester tester) => [
  for (final element in _tags.evaluate())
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

/// The opacity [target] draws at, every fade above it multiplied.
double _opacityOf(Finder target) {
  var product = 1.0;
  for (final element
      in find
          .ancestor(
            of: target,
            matching: find.byWidgetPredicate(
              (widget) => widget is Opacity || widget is AnimatedOpacity,
            ),
          )
          .evaluate()) {
    final widget = element.widget;
    product *= switch (widget) {
      Opacity(:final opacity) => opacity,
      AnimatedOpacity(:final opacity) => opacity,
      _ => 1.0,
    };
  }
  return product;
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

void main() {
  group('StratumTagInput read only', () {
    testWidgets('read only draws tags with no remove button', (tester) async {
      await tester.pumpWidget(_host(_field(readOnly: true)));

      expect(_tags, findsNWidgets(2));
      expect(_removeButtons, findsNothing);
    });

    testWidgets('read only ignores typing, paste, Enter, Backspace, Delete, '
        'and the arrows', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _host(
          _field(readOnly: true, focusNode: focusNode, onChanged: calls.add),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async =>
            call.method == 'Clipboard.getData' ? {'text': 'x, y'} : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      for (final key in [
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.backspace,
        LogicalKeyboardKey.backspace,
        LogicalKeyboardKey.delete,
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.comma,
      ]) {
        await _press(tester, key);
      }
      tester
          .state<EditableTextState>(_input)
          .userUpdateTextEditingValue(
            const TextEditingValue(
              text: 'x, y',
              selection: TextSelection.collapsed(offset: 4),
            ),
            SelectionChangedCause.keyboard,
          );
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyX, character: 'x');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyX);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await _press(tester, LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();

      expect(calls, isEmpty);
      expect(_typed(tester), '');
      expect(_selected(tester), isEmpty);
      expect(_tags, findsNWidgets(2));
      expect(tester.widget<EditableText>(_input).readOnly, isTrue);
    });

    testWidgets('read only holds one Tab stop and reads the label, each tag, '
        'and the read only flag', (tester) async {
      final handle = tester.ensureSemantics();
      final before = FocusNode();
      final after = FocusNode();
      final field = FocusNode();
      addTearDown(() {
        before.dispose();
        after.dispose();
        field.dispose();
      });
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Focus(focusNode: before, child: const SizedBox(height: 10)),
              _field(readOnly: true, focusNode: field),
              Focus(focusNode: after, child: const SizedBox(height: 10)),
            ],
          ),
        ),
      );
      before.requestFocus();
      await tester.pump();

      await _press(tester, LogicalKeyboardKey.tab);
      expect(field.hasFocus, isTrue);
      await _press(tester, LogicalKeyboardKey.tab);
      expect(field.hasFocus, isFalse);
      expect(after.hasFocus, isTrue);

      final frame = tester.getSemantics(find.byType(StratumFieldFrame));
      final rows = frame
          .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
          .singleWhere(
            (node) => node.getSemanticsData().scrollExtentMax != null,
          )
          .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder);
      expect(rows.map((node) => node.label), ['a', 'b', _label]);
      expect(
        rows.last,
        isSemantics(
          label: _label,
          isTextField: true,
          isReadOnly: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      handle.dispose();
    });
  });

  for (final mode in ['read only', 'disabled']) {
    testWidgets('$mode commits no text typed before the field turned $mode', (
      tester,
    ) async {
      final focusNode = FocusNode();
      final other = FocusNode();
      addTearDown(() {
        focusNode.dispose();
        other.dispose();
      });
      final calls = <List<String>>[];
      Widget host({required bool locked}) => _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _field(
              focusNode: focusNode,
              readOnly: locked && mode == 'read only',
              disabled: locked && mode == 'disabled',
              onChanged: calls.add,
            ),
            Focus(focusNode: other, child: const SizedBox(height: 10)),
          ],
        ),
      );
      await tester.pumpWidget(host(locked: false));
      await tester.showKeyboard(_input);
      await tester.enterText(_input, 'z');
      await tester.pump();

      await tester.pumpWidget(host(locked: true));
      other.requestFocus();
      await tester.pump();
      await tester.pump();

      expect(calls, isEmpty);
    });
  }

  for (final mode in ['read only', 'disabled']) {
    testWidgets('$mode clears the selected tag when the field locks', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(_host(_field(focusNode: focusNode)));
      focusNode.requestFocus();
      await tester.pump();
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      expect(_selected(tester), ['b']);

      await tester.pumpWidget(
        _host(
          _field(
            focusNode: focusNode,
            readOnly: mode == 'read only',
            disabled: mode == 'disabled',
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(_selected(tester), isEmpty);
    });
  }

  group('StratumTagInput disabled', () {
    testWidgets('disabled draws an icon item at the disabled opacity once', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _field(
            disabled: true,
            leftItem: const StratumTextInputLeftItem.icon(
              icon: IconData(0xe001),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(
        _opacityOf(
          find.descendant(
            of: find.byType(TextInputItem),
            matching: find.byType(Icon),
          ),
        ),
        _disabledOpacity,
      );
    });

    testWidgets('a right button item with no press action draws at the '
        "theme's disabled opacity, reads as disabled, and takes no Tab stop "
        'or press, under the forbidden c‍ursor', (tester) async {
      final handle = tester.ensureSemantics();
      final focusNode = FocusNode();
      final after = FocusNode();
      addTearDown(focusNode.dispose);
      addTearDown(after.dispose);
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(
                focusNode: focusNode,
                rightItem: const StratumTextInputRightItem.button(
                  label: 'Add',
                  onPressed: null,
                ),
              ),
              Focus(
                focusNode: after,
                child: const SizedBox.square(dimension: 8),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_opacityOf(find.text('Add')), _disabledOpacity);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Add')),
        isSemantics(
          label: 'Add',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      expect(
        await cursorAt(tester, tester.getCenter(find.text('Add'))),
        SystemMouseCursors.forbidden,
      );
      focusNode.requestFocus();
      await tester.pump();
      await _press(tester, LogicalKeyboardKey.tab);
      expect(after.hasFocus, isTrue);
      handle.dispose();
    });

    testWidgets('a disabled field fades a right button item with no press '
        'action once', (tester) async {
      await tester.pumpWidget(
        _host(
          _field(
            disabled: true,
            rightItem: const StratumTextInputRightItem.button(
              label: 'Add',
              onPressed: null,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_opacityOf(find.text('Add')), _disabledOpacity);
    });

    testWidgets('disabled field: each item, tag, tag remove button, and '
        'dropdown item draws at full opacity under the field fade', (
      tester,
    ) async {
      for (final field in [
        ({required bool disabled}) => _field(
          disabled: disabled,
          leftItem: const StratumTextInputLeftItem.icon(icon: IconData(0xe001)),
        ),
      ]) {
        Future<List<(String, Color?, double)>> draw(Widget child) async {
          await tester.pumpWidget(_host(child));
          await tester.pumpAndSettle();
          return drawnLook(_subject);
        }

        await tester.pumpWidget(const SizedBox());
        final enabled = await draw(field(disabled: false));

        expect(
          await draw(field(disabled: true)),
          fadedLook(enabled, _disabledOpacity),
        );
        expect(
          await draw(
            StratumDisabled(
              disabled: true,
              dims: false,
              child: field(disabled: false),
            ),
          ),
          enabled,
        );
      }
    });

    testWidgets("disabled fades to the theme's disabled opacity and takes no "
        'focus, tap, or key', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _host(
          _field(
            disabled: true,
            loading: true,
            focusNode: focusNode,
            leftItem: const StratumTextInputLeftItem.icon(
              icon: IconData(0xe001),
            ),
            onChanged: calls.add,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(_opacityOf(_tag('a')), _disabledOpacity);
      expect(
        _opacityOf(find.byType(StratumSpinnerIndeterminate)),
        _disabledOpacity,
      );

      await tester.tapAt(tester.getCenter(_input));
      await tester.pump();
      focusNode.requestFocus();
      await tester.pump();
      await _press(tester, LogicalKeyboardKey.tab);
      await _press(tester, LogicalKeyboardKey.backspace);
      await _press(tester, LogicalKeyboardKey.enter);

      expect(focusNode.hasFocus, isFalse);
      expect(calls, isEmpty);
      expect(_selected(tester), isEmpty);
      expect(_tags, findsNWidgets(2));
    });

    testWidgets('disabled: the whole field fades once at the theme disabled '
        'opacity', (tester) async {
      Widget field(List<String> value) => _host(
        StratumTagInput(
          label: _label,
          helperText: _helper,
          placeholder: _placeholder,
          value: value,
          disabled: true,
          leftItem: const StratumTextInputLeftItem.icon(icon: IconData(0xe001)),
          onChanged: (_) {},
        ),
      );
      await tester.pumpWidget(field(const ['a']));
      await tester.pumpAndSettle();
      final box = find
          .descendant(of: _subject, matching: find.byType(ContainerLayout))
          .first;
      final fadedLayers = find.ancestor(
        of: box,
        matching: find.byWidgetPredicate(
          (widget) =>
              (widget is Opacity && widget.opacity < 1) ||
              (widget is AnimatedOpacity && widget.opacity < 1),
        ),
      );
      expect(fadedLayers, findsOneWidget);
      expect(
        find.descendant(
          of: find.descendant(
            of: _subject,
            matching: find.byType(StratumDisabled),
          ),
          matching: fadedLayers,
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<AnimatedOpacity>(fadedLayers).opacity,
        _disabledOpacity,
      );
      for (final part in [
        find.text(_label),
        find.text(_helper),
        _tag('a'),
        find.byType(TextInputItem),
      ]) {
        expect(_opacityOf(part), _disabledOpacity);
      }
      final ink = _theme.color.text.defaults;
      expect(
        tester.widget<ContainerLayout>(box).style!.backgroundColor,
        _theme.color.background.control.inputOutlined,
      );
      final editable = tester.widget<EditableText>(_input);
      expect(editable.style.color, ink.primary);
      expect(editable.cursorColor, ink.primary);
      expect(
        tester
            .widget<Icon>(
              find.descendant(
                of: find.byType(TextInputItem),
                matching: find.byType(Icon),
              ),
            )
            .color,
        _theme.color.icon.defaults.secondary,
      );

      await tester.pumpWidget(field(const []));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text(_placeholder)).style!.color,
        ink.secondary,
      );
    });

    testWidgets('a disabled field with an error, focused and hovered, '
        'draws the normal look', (tester) async {
      final box = find
          .descendant(of: _subject, matching: find.byType(ContainerLayout))
          .first;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      Widget field({required bool disabled}) => _host(
        StratumTagInput(
          label: _label,
          value: const ['a'],
          onChanged: (_) {},
          errorText: 'Required',
          focusNode: focusNode,
          disabled: disabled,
        ),
      );
      await tester.pumpWidget(field(disabled: false));
      focusNode.requestFocus();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(box));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      await tester.pumpWidget(field(disabled: true));
      await tester.pumpAndSettle();

      final style = tester.widget<ContainerLayout>(box).style!;
      expect(
        style.backgroundColor,
        _theme.color.background.control.inputOutlined,
      );
      expect(style.border!.top.color, _theme.color.border.defaults.normal);
    });

    testWidgets('toggling disabled keeps the typed text, the tags, and the '
        'open-able list', (tester) async {
      final calls = <List<String>>[];
      Widget field({required bool disabled}) =>
          _host(_field(disabled: disabled, onChanged: calls.add));
      await tester.pumpWidget(field(disabled: false));
      await tester.enterText(_input, 'ann');
      await tester.pump();

      await tester.pumpWidget(field(disabled: true));
      await tester.pumpAndSettle();
      expect(_typed(tester), 'ann');
      expect(_tags, findsNWidgets(2));
      expect(calls, isEmpty);
      expect(_opacityOf(_input), _disabledOpacity);

      await tester.pumpWidget(field(disabled: false));
      await tester.pumpAndSettle();
      expect(_typed(tester), 'ann');
      expect(_opacityOf(_input), 1);
      await tester.showKeyboard(_input);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(calls, [
        ['a', 'b', 'ann'],
      ]);
    });

    testWidgets('disabled keeps the remove buttons drawn and they take no '
        'press', (tester) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _host(_field(disabled: true, onChanged: calls.add)),
      );
      expect(_removeButtons, findsNWidgets(2));

      await tester.tap(_removeOf('a'), warnIfMissed: false);
      await tester.pump();

      expect(calls, isEmpty);
      expect(_tags, findsNWidgets(2));
    });

    testWidgets('disabled reads as disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_field(disabled: true)));

      expect(
        tester.getSemantics(_input),
        isSemantics(
          label: _label,
          isTextField: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('mouse cursor: a disabled field shows the forbidden pointer '
        'over each tappable part, a remove button included', (tester) async {
      await tester.pumpWidget(
        _host(
          withCursorSentinel(
            _field(
              disabled: true,
              leftItem: const StratumTextInputLeftItem.icon(
                icon: IconData(0xe001),
              ),
              rightItem: StratumTextInputRightItem.icon(
                icon: const IconData(0xe002),
                semanticLabel: 'Open',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      final box = tester.getRect(find.byType(StratumFieldFrame));
      final items = find.byType(TextInputItem);
      final spots = <String, Offset>{
        'tag': tester.getCenter(_tag('a')),
        'remove button': tester.getCenter(_removeOf('b')),
        'input': tester.getCenter(_input),
        'left item': tester.getCenter(items.first),
        'right item': tester.getCenter(items.last),
        'padding': box.bottomRight - const Offset(3, 3),
      };

      for (final MapEntry(:key, :value) in spots.entries) {
        expect(
          await cursorAt(tester, value),
          SystemMouseCursors.forbidden,
          reason: key,
        );
      }
    });

    testWidgets("disabled form field follows the field family's disabled "
        'rule', (tester) async {
      final handle = tester.ensureSemantics();
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          StratumDisabled(
            disabled: true,
            child: _field(loading: true, focusNode: focusNode),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      focusNode.requestFocus();
      await tester.pump();

      expect(focusNode.hasFocus, isFalse);
      expect(
        tester.getSemantics(_input),
        isSemantics(
          label: '$_label\nLoading',
          isTextField: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      expect(_opacityOf(_tag('a')), _disabledOpacity);
      expect(
        _opacityOf(find.byType(StratumSpinnerIndeterminate)),
        _disabledOpacity,
      );
      handle.dispose();
    });
  });
}
