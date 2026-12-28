import 'dart:async';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _error = 'Wrong code';
const _reference = 'Reference: A1B2';
const _wideParent = 600.0;

({TextEditingController controller, FocusNode focusNode}) _handles([
  String code = '',
]) {
  final controller = TextEditingController(text: code);
  final focusNode = FocusNode();
  addTearDown(controller.dispose);
  addTearDown(focusNode.dispose);
  return (controller: controller, focusNode: focusNode);
}

StratumPinInput _field(
  ({TextEditingController controller, FocusNode focusNode}) handles, {
  bool disabled = false,
  String? errorText,
  String? reference,
}) => StratumPinInput(
  semanticLabel: 'Verification code',
  controller: handles.controller,
  focusNode: handles.focusNode,
  secure: false,
  disabled: disabled,
  errorText: errorText,
  reference: reference,
);

Widget _host(Widget child, {StratumThemeData? theme, FocusNode? before}) =>
    DefaultTextEditingShortcuts(
      child: Shortcuts(
        shortcuts: WidgetsApp.defaultShortcuts,
        child: Actions(
          actions: WidgetsApp.defaultActions,
          child: FocusScope(
            autofocus: true,
            child: themedHost(
              theme: theme,
              TapRegionSurface(
                child: SizedBox(
                  width: _wideParent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (before != null)
                        Focus(
                          focusNode: before,
                          child: const SizedBox.square(),
                        ),
                      child,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

/// [field] under a disabled component, or an enabled one.
Widget _under(Widget field, {required bool disabled}) =>
    StratumDisabled(disabled: disabled, child: field);

Finder get _row => find.byType(PinInputCells);

Finder get _cells =>
    find.descendant(of: _row, matching: find.byType(ContainerLayout));

Finder get _caret =>
    find.descendant(of: _row, matching: find.byType(ColoredBox));

/// Every fade that draws its child below full opacity.
Finder get _fades => find.byWidgetPredicate(
  (widget) => widget is AnimatedOpacity && widget.opacity < 1,
);

List<Color> _painted(WidgetTester tester, int index) {
  final colors = <Color>[];
  expect(
    tester.renderObject(_cells.at(index)),
    paints..everything((method, arguments) {
      colors.addAll(arguments.whereType<Paint>().map((paint) => paint.color));
      return true;
    }),
  );
  return colors;
}

StratumTheme _tokens(WidgetTester tester) =>
    StratumTheme.of(tester.element(_row));

SemanticsNode _node(WidgetTester tester) => find.semantics
    .byPredicate((node) => node.flagsCollection.isTextField)
    .evaluate()
    .single;

/// Answers the clipboard with [text], once [gate] completes where given.
void _mockClipboard(WidgetTester tester, String text, {Completer<void>? gate}) {
  final messenger = tester.binding.defaultBinaryMessenger;
  Future<Object?> answer(MethodCall call) async {
    if (call.method == 'Clipboard.hasStrings') return {'value': true};
    if (call.method != 'Clipboard.getData') return null;
    await gate?.future;
    return {'text': text};
  }

  messenger.setMockMethodCallHandler(SystemChannels.platform, answer);
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
}

Future<void> _focus(WidgetTester tester) async {
  await tester.tapAt(tester.getCenter(_cells.first));
  await tester.pumpAndSettle();
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  return mouse;
}

void main() {
  testWidgets("a disabled field fades whole at the theme's disabled opacity, "
      'its lines included', (tester) async {
    for (final theme in [
      fakeTheme,
      fakeTheme.copyWith(
        opacity: StratumOpacityTokens.fromMap({
          'disabled': 0.25,
          'scrim': fakeTheme.opacity.scrim,
          'media-plate': 0.6,
        }),
      ),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        _host(
          theme: theme,
          _field(
            _handles('123'),
            disabled: true,
            errorText: _error,
            reference: 'A1B2',
          ),
        ),
      );

      final reason = '${theme.opacity.disabled}';
      expect(
        tester.widget<AnimatedOpacity>(_fades).opacity,
        theme.opacity.disabled,
        reason: reason,
      );
      for (final part in [_row, find.text(_error), find.text(_reference)]) {
        expect(
          find.ancestor(of: part, matching: _fades),
          findsOneWidget,
          reason: reason,
        );
      }
    }
    expect(fakeTheme.opacity.disabled, 0.5);
  });

  testWidgets('disabling a field that shows an error drops the negative cells, '
      'fades the error, and still reads it as the hint', (tester) async {
    final handle = tester.ensureSemantics();
    final handles = _handles('12');
    await tester.pumpWidget(_host(_field(handles, errorText: _error)));
    final border = _tokens(tester).color.border;
    expect(_painted(tester, 0), contains(isSameColorAs(border.color.negative)));

    await tester.pumpWidget(
      _host(_field(handles, errorText: _error, disabled: true)),
    );
    await tester.pumpAndSettle();

    expect(
      _painted(tester, 0),
      contains(isSameColorAs(border.defaults.normal)),
    );
    expect(
      _painted(tester, 0),
      isNot(contains(isSameColorAs(border.color.negative))),
    );
    expect(
      find.ancestor(of: find.text(_error), matching: _fades),
      findsOneWidget,
    );
    expect(_node(tester).hint, _error);
    handle.dispose();
  });

  testWidgets('screen reader: a disabled code field reads as disabled and '
      'offers no edit', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(_field(_handles('12'), disabled: true)));

    final node = _node(tester);
    expect(node, isSemantics(hasEnabledState: true, isEnabled: false));
    for (final action in [
      SemanticsAction.tap,
      SemanticsAction.paste,
      SemanticsAction.setText,
    ]) {
      expect(node.getSemanticsData().hasAction(action), isFalse);
    }
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('a disabled field takes no tap, Tab, key, long press, or '
      'assistive edit', (tester) async {
    final handle = tester.ensureSemantics();
    final handles = _handles('12');
    final before = FocusNode();
    addTearDown(before.dispose);
    _mockClipboard(tester, '999');
    await tester.pumpWidget(
      _host(before: before, _field(handles, disabled: true)),
    );
    before.requestFocus();
    await tester.pump();

    await tester.tapAt(tester.getCenter(_cells.first));
    await tester.longPressAt(tester.getCenter(_cells.first));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit5);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    final node = _node(tester);
    node.owner!.performAction(node.id, SemanticsAction.setText, '55');
    node.owner!.performAction(node.id, SemanticsAction.paste);
    await tester.pumpAndSettle();

    expect(handles.focusNode.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('Paste'), findsNothing);
    expect(handles.controller.text, '12');
    expect(_caret, findsNothing);
    handle.dispose();
  });

  testWidgets('disabling a focused field drops focus and closes the keyboard, '
      'and the focus node takes it back once enabled', (tester) async {
    final handles = _handles('12');
    await tester.pumpWidget(_host(_field(handles)));
    await _focus(tester);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.pumpWidget(_host(_field(handles, disabled: true)));
    await tester.pumpAndSettle();
    expect(handles.focusNode.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(_caret, findsNothing);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.pumpWidget(_host(_field(handles)));
    handles.focusNode.requestFocus();
    await tester.pumpAndSettle();
    expect(handles.focusNode.hasFocus, isTrue);
    expect(_caret, findsOneWidget);
  });

  testWidgets('mouse cursor: the forbidden cursor over a disabled row, with no '
      'hover border', (tester) async {
    await tester.pumpWidget(_host(_field(_handles(), disabled: true)));
    final border = _tokens(tester).color.border.defaults;
    final mouse = await _mouse(tester);
    final row = tester.getRect(_row);

    for (final at in [
      tester.getCenter(_cells.first),
      tester.getRect(_cells.first).centerRight + const Offset(6, 0),
      row.centerLeft + const Offset(4, 0),
    ]) {
      await mouse.moveTo(at);
      await tester.pumpAndSettle();

      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.forbidden,
        reason: '$at',
      );
      expect(_painted(tester, 0), contains(isSameColorAs(border.normal)));
    }
  });

  testWidgets('a disabled ancestor disables the field and fades it once', (
    tester,
  ) async {
    final handles = _handles('12');
    Widget field({required bool disabled}) =>
        _host(_under(_field(handles, errorText: _error), disabled: disabled));
    await tester.pumpWidget(field(disabled: false));
    await _focus(tester);

    await tester.pumpWidget(field(disabled: true));
    await tester.pumpAndSettle();

    expect(_fades, findsOneWidget);
    expect(handles.focusNode.hasFocus, isFalse);
    expect(_caret, findsNothing);
    final border = _tokens(tester).color.border;
    expect(
      _painted(tester, 0),
      contains(isSameColorAs(border.defaults.normal)),
    );
  });

  testWidgets('a paste read that ends after a disabled ancestor comes changes '
      'nothing', (tester) async {
    final gate = Completer<void>();
    _mockClipboard(tester, '999', gate: gate);
    final handles = _handles('12');
    Widget field({required bool disabled}) =>
        _host(_under(_field(handles), disabled: disabled));
    await tester.pumpWidget(field(disabled: false));
    await _focus(tester);
    Actions.invoke(
      tester.element(find.byType(EditableText)),
      const PasteTextIntent(SelectionChangedCause.keyboard),
    );

    await tester.pumpWidget(field(disabled: true));
    gate.complete();
    await tester.pumpAndSettle();

    expect(handles.controller.text, '12');
  });
}
