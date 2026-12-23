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

({TextEditingController controller, FocusNode focusNode}) _handles() {
  final controller = TextEditingController();
  final focusNode = FocusNode();
  addTearDown(controller.dispose);
  addTearDown(focusNode.dispose);
  return (controller: controller, focusNode: focusNode);
}

Widget _app(Widget child) => MaterialApp(
  builder: (context, home) => StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: home!,
  ),
  home: Scaffold(body: Center(child: child)),
);

/// The longest wait the engine puts off its replies and its blur checks by.
const _engineDelay = Duration(seconds: 1);

/// A widget test over the engine's own inputs, with no semantics tree, so that
/// the engine types into its plain input. The engine keeps that choice for the
/// whole page, which is why the semantics tree has a file of its own.
void _testInPage(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(description, semanticsEnabled: false, (tester) async {
    _useEngineInputs(tester);
    await body(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(_engineDelay);
  });
}

/// Lets the engine handle the framework's messages, which a widget test drops,
/// so that it builds the inputs a browser pastes into.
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

/// Pumps a six-cell field that holds [code] and has the focus.
Future<({TextEditingController controller, FocusNode focusNode})> _pumpFocused(
  WidgetTester tester, {
  String code = '12',
  ValueChanged<String>? onCompleted,
}) async {
  final handles = _handles();
  await tester.pumpWidget(
    _app(
      StratumPinInput(
        semanticLabel: 'Verification code',
        controller: handles.controller,
        focusNode: handles.focusNode,
        onCompleted: onCompleted,
      ),
    ),
  );
  handles.controller.text = code;
  await tester.tapAt(tester.getCenter(find.byType(PinInputCells)));
  await tester.pump(_engineDelay);
  return handles;
}

web.Element _element(String selector) {
  final element = web.document.querySelector(selector);
  expect(element, isNotNull, reason: selector);
  return element!;
}

/// The paste event of the page, as the browser sends it on a paste key, at
/// [target] or else at the engine's input.
Future<web.ClipboardEvent> _browserPaste(
  WidgetTester tester,
  String text, {
  web.Element? target,
}) async {
  final data = web.DataTransfer()..setData('text/plain', text);
  final event = web.ClipboardEvent(
    'paste',
    web.ClipboardEventInit(
      bubbles: true,
      cancelable: true,
      clipboardData: data,
    ),
  );
  (target ?? _element('flutter-view input.flt-text-editing')).dispatchEvent(
    event,
  );
  await tester.pump();
  return event;
}

/// Types [digits] into the engine's input as the browser does, so that the
/// browser's own history holds them.
Future<void> _typeInBrowser(WidgetTester tester, String digits) async {
  for (var i = 0; i < digits.length; i++) {
    expect(web.document.execCommand('insertText', false, digits[i]), isTrue);
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(_engineDelay);
}

/// The browser's own undo and then redo, as its menu and keys run them.
Future<void> _browserUndoRedo(WidgetTester tester) async {
  for (final command in ['undo', 'redo']) {
    expect(web.document.execCommand(command), isTrue, reason: command);
    await tester.pump(_engineDelay);
  }
}

void main() {
  _testInPage('a browser paste of exactly the missing digits replaces the '
      'code', (tester) async {
    final handles = await _pumpFocused(tester);

    final event = await _browserPaste(tester, '3456');

    expect(handles.controller.text, '3456');
    expect(event.defaultPrevented, isTrue);
  });

  _testInPage('a browser paste of one digit replaces the code', (tester) async {
    final handles = await _pumpFocused(tester);

    await _browserPaste(tester, '7');

    expect(handles.controller.text, '7');
  });

  _testInPage('a browser paste of letters leaves the digits and inserts '
      'nothing', (tester) async {
    final handles = await _pumpFocused(tester);

    final event = await _browserPaste(tester, 'ab');

    expect(handles.controller.text, '12');
    expect(event.defaultPrevented, isTrue);
  });

  _testInPage("a field without focus leaves the page's paste alone", (
    tester,
  ) async {
    Future<web.ClipboardEvent> pasteInView() =>
        _browserPaste(tester, '7', target: _element('flutter-view'));

    await tester.pumpWidget(
      _app(const StratumPinInput(semanticLabel: 'Verification code')),
    );
    expect((await pasteInView()).defaultPrevented, isFalse);

    final handles = await _pumpFocused(tester);
    handles.focusNode.unfocus();
    await tester.pump();
    expect((await pasteInView()).defaultPrevented, isFalse);
    expect(handles.controller.text, '12');

    handles.focusNode.requestFocus();
    await tester.pump();
    await tester.pumpWidget(_app(const SizedBox()));
    expect((await pasteInView()).defaultPrevented, isFalse);
  });

  _testInPage('a swapped focus node stops the listening until the field has '
      'the focus again', (tester) async {
    final handles = await _pumpFocused(tester);
    final next = _handles().focusNode;

    await tester.pumpWidget(
      _app(
        StratumPinInput(
          semanticLabel: 'Verification code',
          controller: handles.controller,
          focusNode: next,
        ),
      ),
    );
    await tester.pump();
    final event = await _browserPaste(
      tester,
      '7',
      target: _element('flutter-view'),
    );

    expect(next.hasFocus, isFalse);
    expect(event.defaultPrevented, isFalse);
    expect(handles.controller.text, '12');

    next.requestFocus();
    await tester.pump(_engineDelay);
    await _browserPaste(tester, '7', target: _element('flutter-view'));

    expect(handles.controller.text, '7');
  });

  _testInPage("the browser's undo and redo bring no cleared code back", (
    tester,
  ) async {
    final completed = <String>[];
    final handles = await _pumpFocused(
      tester,
      code: '',
      onCompleted: completed.add,
    );
    await _typeInBrowser(tester, '123456');
    handles.controller.clear();
    await tester.pump(_engineDelay);

    await _browserUndoRedo(tester);

    expect(handles.controller.text, '');
    expect(completed, ['123456']);

    await _typeInBrowser(tester, '9');
    await _browserUndoRedo(tester);

    expect(handles.controller.text, '9');

    // The input got the code back, so the next digit joins it.
    await _typeInBrowser(tester, '8');

    expect(handles.controller.text, '98');
    expect(completed, ['123456']);
  });

  _testInPage('a plain input event, as a password manager sends, throws '
      'nothing and hands over the digits', (tester) async {
    final handles = await _pumpFocused(tester, code: '');
    final errors = <String>[];
    final onError = (web.ErrorEvent event) {
      errors.add(event.message);
      event.preventDefault();
    }.toJS;
    web.window.addEventListener('error', onError);
    addTearDown(() => web.window.removeEventListener('error', onError));

    (_element('flutter-view input.flt-text-editing') as web.HTMLInputElement)
      ..value = '654321'
      ..dispatchEvent(web.Event('input', web.EventInit(bubbles: true)));
    await tester.pump(_engineDelay);

    expect(errors, isEmpty);
    expect(handles.controller.text, '654321');
  });

  _testInPage("a paste or an undo in the host page's own input stays with the "
      'page', (tester) async {
    final handles = await _pumpFocused(tester);
    final input = web.HTMLInputElement();
    web.document.body!.appendChild(input);
    addTearDown(() => input.parentNode?.removeChild(input));

    final event = await _browserPaste(tester, '7', target: input);

    expect(handles.focusNode.hasFocus, isTrue);
    expect(event.defaultPrevented, isFalse);
    expect(handles.controller.text, '12');

    final heard = <String>[];
    input
      ..value = '99'
      ..addEventListener(
        'input',
        (web.InputEvent event) {
          heard.add(event.inputType);
        }.toJS,
      )
      ..dispatchEvent(
        web.InputEvent(
          'input',
          web.InputEventInit(inputType: 'historyUndo', bubbles: true),
        ),
      );
    await tester.pump();

    expect(heard, ['historyUndo']);
    expect(input.value, '99');
  });
}
