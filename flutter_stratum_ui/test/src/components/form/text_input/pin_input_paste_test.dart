import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kSecondaryButton;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart' show defaultThemeSet;

/// How long a test waits for the menu to fade in or out.
const _settle = Duration(milliseconds: 400);

const _touchPlatforms = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

/// The clipboard of the platform; [readGate] holds a read open, and
/// [readError] fails it.
void _mockClipboard(
  WidgetTester tester,
  String? text, {
  Future<void>? readGate,
  PlatformException? readError,
}) {
  final messenger = tester.binding.defaultBinaryMessenger;
  Future<Object?> answer(MethodCall call) async {
    switch (call.method) {
      case 'Clipboard.getData':
        await readGate;
        if (readError != null) throw readError;
        return text == null ? null : {'text': text};
      case 'Clipboard.hasStrings':
        return {'value': text != null && text.isNotEmpty};
    }
    return null;
  }

  messenger.setMockMethodCallHandler(SystemChannels.platform, answer);
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
}

/// [child] under the Stratum theme, an overlay, and the app's editing keys.
Widget _app(Widget child, {SelectTooltipActionsBuilder? appWide}) =>
    MaterialApp(
      builder: (context, home) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        componentPartDefaults: appWide == null
            ? null
            : (theme) => {
                StratumSelectTooltip: StratumSelectTooltipDefaults(
                  actionsBuilder: appWide,
                ),
              },
        child: home!,
      ),
      home: Scaffold(body: Center(child: child)),
    );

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
}) => StratumPinInput(
  semanticLabel: 'Verification code',
  secure: false,
  controller: handles.controller,
  focusNode: handles.focusNode,
  disabled: disabled,
);

Finder get _row => find.byType(PinInputCells);

Finder get _tooltip => find.byType(StratumSelectTooltip);

/// The items of the open menu in order, each by its own label, else its
/// action's name.
List<String> _labels(WidgetTester tester) => [
  for (final item in tester.widget<StratumSelectTooltip>(_tooltip).items!)
    item.label ?? item.action.name,
];

String _drawn(WidgetTester tester) => tester
    .widgetList<Text>(find.descendant(of: _row, matching: find.byType(Text)))
    .map((text) => text.data)
    .join();

/// The platform's keyboard sets the editor's whole text.
Future<void> _platformSets(WidgetTester tester, String text) async {
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    ),
  );
  await tester.pump();
}

/// Taps the row and types [code].
Future<void> _type(WidgetTester tester, String code) async {
  await tester.tapAt(tester.getCenter(_row));
  await tester.pump();
  await _platformSets(tester, code);
}

Future<void> _longPress(WidgetTester tester) async {
  await tester.longPressAt(tester.getCenter(_row));
  await tester.pump(_settle);
}

Future<void> _rightClick(WidgetTester tester) async {
  await tester.tapAt(
    tester.getCenter(_row),
    buttons: kSecondaryButton,
    kind: PointerDeviceKind.mouse,
  );
  await tester.pump(_settle);
}

Future<void> _pressPaste(WidgetTester tester) async {
  await tester.tap(find.descendant(of: _tooltip, matching: find.text('Paste')));
  await tester.pump();
  await tester.pump(_settle);
}

Future<void> _pressPasteKeys(WidgetTester tester) async {
  final modifier = switch (debugDefaultTargetPlatformOverride ??
      defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => LogicalKeyboardKey.metaLeft,
    _ => LogicalKeyboardKey.controlLeft,
  };
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
  await tester.sendKeyUpEvent(modifier);
  await tester.pump(_settle);
}

void main() {
  testWidgets('a paste replaces typed digits, separators dropped and the rest '
      'cut: by the menu item', (tester) async {
    _mockClipboard(tester, '12 34 56 78');
    final handles = _handles();
    final changed = <String>[];
    final completed = <String>[];
    await tester.pumpWidget(
      _app(
        StratumPinInput(
          semanticLabel: 'Verification code',
          secure: false,
          controller: handles.controller,
          focusNode: handles.focusNode,
          onChanged: changed.add,
          onCompleted: completed.add,
        ),
      ),
    );
    await _type(tester, '98');
    changed.clear();

    await _longPress(tester);
    await _pressPaste(tester);
    await tester.pumpAndSettle();

    expect(handles.controller.text, '123456');
    expect(_drawn(tester), '123456');
    expect(changed, ['123456']);
    expect(completed, ['123456']);
    expect(_tooltip, findsNothing);
  });

  testWidgets('a paste or an autofill that turns a full code into another '
      'full one reports it once', (tester) async {
    final handles = _handles();
    final log = <String>[];
    await tester.pumpWidget(
      _app(
        StratumPinInput(
          semanticLabel: 'Verification code',
          secure: false,
          controller: handles.controller,
          focusNode: handles.focusNode,
          onChanged: (code) => log.add('changed $code'),
          onCompleted: (code) => log.add('completed $code'),
        ),
      ),
    );
    await _type(tester, '111111');
    log.clear();

    _mockClipboard(tester, '222222');
    await _pressPasteKeys(tester);
    await _platformSets(tester, '333333');
    _mockClipboard(tester, '333333');
    await _pressPasteKeys(tester);
    handles.controller.text = '444444';
    await tester.pump();
    await _platformSets(tester, '444444');

    expect(log, [
      'changed 222222',
      'completed 222222',
      'changed 333333',
      'completed 333333',
    ]);
  });

  testWidgets('a paste replaces typed digits, separators dropped and the rest '
      "cut: by the platform's paste keys", (tester) async {
    _mockClipboard(tester, '12 34 56 78');
    final handles = _handles();
    await tester.pumpWidget(_app(_field(handles)));
    await _type(tester, '98');

    await _pressPasteKeys(tester);

    expect(handles.controller.text, '123456');
    expect(
      handles.controller.selection,
      const TextSelection.collapsed(offset: 6),
    );
  }, variant: TargetPlatformVariant.all());

  testWidgets('a one-digit paste replaces the code', (tester) async {
    _mockClipboard(tester, '7');
    final handles = _handles('123456');
    await tester.pumpWidget(_app(_field(handles)));

    await _rightClick(tester);
    await _pressPaste(tester);

    expect(tester.takeException(), isNull);
    expect(handles.controller.text, '7');
    expect(
      handles.controller.selection,
      const TextSelection.collapsed(offset: 1),
    );
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('a paste of letters or Thai numerals leaves the typed digits', (
    tester,
  ) async {
    for (final text in ['abc', '๑๒๓']) {
      _mockClipboard(tester, text);
      final handles = _handles();
      await tester.pumpWidget(_app(_field(handles)));
      await _type(tester, '12');

      await _pressPasteKeys(tester);

      expect(handles.controller.text, '12', reason: text);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets("a keyboard's clipboard suggestion shorter than the code joins "
      'the typed digits, and a whole code replaces them', (tester) async {
    final handles = _handles();
    await tester.pumpWidget(_app(_field(handles)));
    await _type(tester, '12');

    await _platformSets(tester, '12789');
    expect(handles.controller.text, '12789');

    await tester.pumpWidget(const SizedBox());
    final again = _handles();
    await tester.pumpWidget(_app(_field(again)));
    await _type(tester, '12');

    await _platformSets(tester, '12987654');
    expect(again.controller.text, '987654');
  });

  for (final code in ['', '123456']) {
    testWidgets('a touch long press and a right click open the menu with Paste '
        'alone, on a field that holds "$code"', (tester) async {
      _mockClipboard(tester, '12');
      await tester.pumpWidget(_app(_field(_handles(code))));

      await _longPress(tester);
      expect(_labels(tester), ['paste']);

      await tester.tapAt(const Offset(1, 1));
      await tester.pump(_settle);
      expect(_tooltip, findsNothing);

      await _rightClick(tester);
      expect(_labels(tester), ['paste']);
    });
  }

  testWidgets('a mouse long press opens nothing', (tester) async {
    _mockClipboard(tester, '12');
    await tester.pumpWidget(_app(_field(_handles())));

    final press = await tester.startGesture(
      tester.getCenter(_row),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(seconds: 1));
    await press.up();
    await tester.pump(_settle);

    expect(_tooltip, findsNothing);
  });

  testWidgets('a filled field that was left opens the menu on a long press', (
    tester,
  ) async {
    _mockClipboard(tester, '12');
    final handles = _handles();
    await tester.pumpWidget(_app(_field(handles)));
    await _type(tester, '12');
    handles.focusNode.unfocus();
    await tester.pump();

    await _longPress(tester);

    expect(_labels(tester), ['paste']);
  }, variant: _touchPlatforms);

  testWidgets('a filled field that was left and tapped again opens the menu on '
      'a long press', (tester) async {
    _mockClipboard(tester, '12');
    final handles = _handles();
    await tester.pumpWidget(_app(_field(handles)));
    await _type(tester, '12');
    handles.focusNode.unfocus();
    await tester.pump();
    await tester.tapAt(tester.getCenter(_row));
    await tester.pump(const Duration(seconds: 1));

    await _longPress(tester);

    expect(_labels(tester), ['paste']);
  }, variant: _touchPlatforms);

  testWidgets('the menu key opens the menu on a filled field reached again by '
      'Tab', (tester) async {
    _mockClipboard(tester, '12');
    final handles = _handles();
    final before = FocusNode();
    addTearDown(before.dispose);
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Focus(focusNode: before, child: const SizedBox.square()),
            _field(handles),
          ],
        ),
      ),
    );
    await _type(tester, '12');
    before.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(handles.focusNode.hasPrimaryFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await tester.pump(_settle);

    expect(_labels(tester), ['paste']);
  });

  testWidgets('a second long press leaves the menu open', (tester) async {
    _mockClipboard(tester, '12');
    await tester.pumpWidget(_app(_field(_handles())));

    await _longPress(tester);
    await _longPress(tester);

    expect(_labels(tester), ['paste']);
  });

  testWidgets('the open menu shows no handle and no highlight', (tester) async {
    _mockClipboard(tester, '12');
    final handles = _handles('427');
    await tester.pumpWidget(_app(_field(handles)));

    await _longPress(tester);

    expect(_tooltip, findsOneWidget);
    final editor = tester.state<EditableTextState>(find.byType(EditableText));
    expect(editor.selectionOverlay!.handlesAreVisible, isFalse);
    expect(editor.widget.showSelectionHandles, isFalse);
    expect(editor.widget.selectionColor, isNull);
    expect(handles.controller.selection.isCollapsed, isTrue);
  }, variant: _touchPlatforms);

  testWidgets('no text on the clipboard opens no menu', (tester) async {
    _mockClipboard(tester, null);
    await tester.pumpWidget(_app(_field(_handles())));

    await _longPress(tester);
    expect(_tooltip, findsNothing);

    await _rightClick(tester);
    expect(_tooltip, findsNothing);
  });

  testWidgets('an item the app adds for every field stays beside Paste', (
    tester,
  ) async {
    _mockClipboard(tester, '12');
    await tester.pumpWidget(
      _app(
        _field(_handles()),
        appWide: (context, actions) => [
          ...actions,
          StratumSelectTooltipItem(
            action: StratumSelectTooltipAction.custom,
            label: 'Scan',
            onPressed: () {},
          ),
        ],
      ),
    );

    await _longPress(tester);

    expect(_labels(tester), ['paste', 'Scan']);
  });

  testWidgets('a clipboard read that ends after dispose or disable changes '
      'nothing', (tester) async {
    for (final end in ['dispose', 'disable']) {
      final gate = Completer<void>();
      _mockClipboard(tester, '987654', readGate: gate.future);
      final handles = _handles();
      await tester.pumpWidget(_app(_field(handles)));
      await _type(tester, '12');
      await _pressPasteKeys(tester);

      await tester.pumpWidget(
        _app(
          end == 'dispose' ? const SizedBox() : _field(handles, disabled: true),
        ),
      );
      gate.complete();
      await tester.pump(_settle);

      expect(tester.takeException(), isNull, reason: end);
      expect(handles.controller.text, '12', reason: end);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a failed clipboard read is reported and leaves the code', (
    tester,
  ) async {
    _mockClipboard(
      tester,
      '987654',
      readError: PlatformException(code: 'unavailable'),
    );
    final handles = _handles();
    await tester.pumpWidget(_app(_field(handles)));
    await _type(tester, '12');

    await _pressPasteKeys(tester);

    expect(
      tester.takeException(),
      isA<PlatformException>().having((e) => e.code, 'code', 'unavailable'),
    );
    expect(handles.controller.text, '12');
  });

  testWidgets('a late read of the code already shown does not take the focus '
      'back', (tester) async {
    final gate = Completer<void>();
    _mockClipboard(tester, '12', readGate: gate.future);
    final handles = _handles();
    await tester.pumpWidget(_app(_field(handles)));
    await _type(tester, '12');
    await _pressPasteKeys(tester);
    handles.focusNode.unfocus();
    await tester.pump();

    gate.complete();
    await tester.pump(_settle);

    expect(handles.focusNode.hasFocus, isFalse);
    expect(handles.controller.text, '12');
  });

  testWidgets('a late read of another code replaces it and takes no focus', (
    tester,
  ) async {
    final gate = Completer<void>();
    _mockClipboard(tester, '987654', readGate: gate.future);
    final handles = _handles();
    await tester.pumpWidget(_app(_field(handles)));
    await _type(tester, '12');
    await _pressPasteKeys(tester);
    handles.focusNode.unfocus();
    await tester.pump();

    gate.complete();
    await tester.pump(_settle);

    expect(handles.controller.text, '987654');
    expect(handles.focusNode.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
