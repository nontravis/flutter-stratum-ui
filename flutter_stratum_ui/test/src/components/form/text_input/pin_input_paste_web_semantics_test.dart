@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:web/web.dart' as web;

import '../../common/fakes/fake_stratum_theme.dart' show defaultThemeSet;

/// The longest wait the engine puts off its replies and its blur checks by.
const _engineDelay = Duration(seconds: 1);

/// The input the engine types into while its semantics tree is on. It keeps
/// that choice for the whole page, so these cases have a file of their own.
const _semanticsInput = 'flutter-view input[data-semantics-role="text-field"]';

/// Lets the engine handle the framework's messages and semantics updates, which
/// a widget test drops, so that it builds the inputs a browser pastes into.
void _useEngineInputs(WidgetTester tester) {
  ui_web.TestEnvironment.setUp(
    const ui_web.TestEnvironment(
      forceTestFonts: true,
      disableFontFallbacks: true,
      defaultToTestUrlStrategy: true,
    ),
  );
  tester.testTextInput.unregister();
  addTearDown(() {
    tester.testTextInput.register();
    ui_web.TestEnvironment.setUp(const ui_web.TestEnvironment.flutterTester());
  });
}

Future<web.ClipboardEvent> _browserPaste(
  WidgetTester tester,
  String text,
  web.Element target,
) async {
  final data = web.DataTransfer()..setData('text/plain', text);
  final event = web.ClipboardEvent(
    'paste',
    web.ClipboardEventInit(
      bubbles: true,
      cancelable: true,
      clipboardData: data,
    ),
  );
  target.dispatchEvent(event);
  await tester.pump();
  return event;
}

/// A widget test over the engine's semantics tree and the inputs it holds.
void _testWithSemantics(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(description, (tester) async {
    _useEngineInputs(tester);
    final handle = tester.ensureSemantics();
    await body(tester);
    handle.dispose();
    // Releases the handle the binding holds while the engine's tree is on.
    tester.platformDispatcher.semanticsEnabledTestValue = false;
    addTearDown(tester.platformDispatcher.clearSemanticsEnabledTestValue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(_engineDelay);
  });
}

/// Pumps a six-cell field that holds [code] and has the focus.
Future<({TextEditingController controller, FocusNode focusNode})> _pumpFocused(
  WidgetTester tester, {
  String code = '12',
  ValueChanged<String>? onCompleted,
}) async {
  final controller = TextEditingController(text: code);
  final focusNode = FocusNode();
  addTearDown(controller.dispose);
  addTearDown(focusNode.dispose);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, home) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: home!,
      ),
      home: Scaffold(
        body: Center(
          child: StratumPinInput(
            semanticLabel: 'Verification code',
            controller: controller,
            focusNode: focusNode,
            onCompleted: onCompleted,
          ),
        ),
      ),
    ),
  );
  await tester.tapAt(tester.getCenter(find.byType(PinInputCells)));
  await tester.pump(_engineDelay);
  return (controller: controller, focusNode: focusNode);
}

/// An input of a platform view, in the wrapper the engine puts around every one
/// of them, with the DOM focus a script gave it.
Future<web.HTMLInputElement> _focusPlatformViewInput(
  WidgetTester tester,
  FocusNode fieldFocusNode,
) async {
  final platformView = web.document.createElement('flt-platform-view');
  final input = web.HTMLInputElement();
  platformView.appendChild(input);
  web.document.querySelector('flutter-view')!.appendChild(platformView);
  addTearDown(() => platformView.parentNode?.removeChild(platformView));

  input.focus();
  await tester.pump(_engineDelay);

  expect(
    web.document.activeElement?.parentElement?.localName,
    'flt-platform-view',
  );
  expect(fieldFocusNode.hasFocus, isTrue);
  return input;
}

void main() {
  _testWithSemantics('with semantics on, a paste into the field replaces the '
      'code and a paste into the host page stays with the page', (
    tester,
  ) async {
    final handles = await _pumpFocused(tester);

    final input = web.HTMLInputElement();
    web.document.body!.appendChild(input);
    addTearDown(() => input.parentNode?.removeChild(input));
    final outside = await _browserPaste(tester, '9', input);

    expect(handles.focusNode.hasFocus, isTrue);
    expect(outside.defaultPrevented, isFalse);
    expect(handles.controller.text, '12');

    final field = web.document.querySelector(_semanticsInput);
    expect(field, isNotNull, reason: _semanticsInput);
    final inside = await _browserPaste(tester, '7', field!);

    expect(inside.defaultPrevented, isTrue);
    expect(handles.controller.text, '7');
  });

  _testWithSemantics("with semantics on, the browser's undo and redo bring no "
      'cleared code back', (tester) async {
    final completed = <String>[];
    final handles = await _pumpFocused(
      tester,
      code: '',
      onCompleted: completed.add,
    );
    expect(
      web.document.activeElement?.getAttribute('data-semantics-role'),
      'text-field',
    );
    for (final digit in '123456'.split('')) {
      expect(web.document.execCommand('insertText', false, digit), isTrue);
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(_engineDelay);
    handles.controller.clear();
    await tester.pump(_engineDelay);

    for (final command in ['undo', 'redo']) {
      expect(web.document.execCommand(command), isTrue, reason: command);
      await tester.pump(_engineDelay);
    }

    expect(handles.controller.text, '');
    expect(completed, ['123456']);
  });

  _testWithSemantics("with semantics on, a platform view's input keeps its own "
      'undo', (tester) async {
    final handles = await _pumpFocused(tester, code: '123456');
    final input = await _focusPlatformViewInput(tester, handles.focusNode);
    final heard = <String>[];
    input.addEventListener(
      'input',
      (web.InputEvent event) {
        heard.add(event.inputType);
      }.toJS,
    );

    expect(web.document.execCommand('insertText', false, 'card'), isTrue);
    expect(web.document.execCommand('undo'), isTrue);
    await tester.pump(_engineDelay);

    expect(input.value, '');
    expect(heard, ['insertText', 'historyUndo']);
  });

  _testWithSemantics("with semantics on, a platform view's input keeps its own "
      'paste', (tester) async {
    final handles = await _pumpFocused(tester, code: '123456');
    final input = await _focusPlatformViewInput(tester, handles.focusNode);

    final event = await _browserPaste(tester, '987', input);

    expect(event.defaultPrevented, isFalse);
    expect(handles.controller.text, '123456');
  });
}
