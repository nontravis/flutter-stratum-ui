@TestOn('browser')
library;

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

/// Pumps a six-cell field that holds `12` and has the focus.
Future<({TextEditingController controller, FocusNode focusNode})> _pumpTyped(
  WidgetTester tester,
) async {
  final handles = _handles();
  await tester.pumpWidget(
    _app(
      StratumPinInput(
        semanticLabel: 'Verification code',
        controller: handles.controller,
        focusNode: handles.focusNode,
      ),
    ),
  );
  await tester.tapAt(tester.getCenter(find.byType(PinInputCells)));
  await tester.pump();
  tester.testTextInput.updateEditingValue(
    const TextEditingValue(
      text: '12',
      selection: TextSelection.collapsed(offset: 2),
    ),
  );
  await tester.pump();
  return handles;
}

/// The paste event of the page, as the browser sends it on a paste key.
Future<web.ClipboardEvent> _browserPaste(
  WidgetTester tester,
  String text,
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
  web.document.body!.dispatchEvent(event);
  await tester.pump();
  return event;
}

void main() {
  testWidgets('a browser paste of exactly the missing digits replaces the '
      'code', (tester) async {
    final handles = await _pumpTyped(tester);

    final event = await _browserPaste(tester, '3456');

    expect(handles.controller.text, '3456');
    expect(event.defaultPrevented, isTrue);
  });

  testWidgets('a browser paste of one digit replaces the code', (tester) async {
    final handles = await _pumpTyped(tester);

    await _browserPaste(tester, '7');

    expect(handles.controller.text, '7');
  });

  testWidgets('a browser paste of letters leaves the digits and inserts '
      'nothing', (tester) async {
    final handles = await _pumpTyped(tester);

    final event = await _browserPaste(tester, 'ab');

    expect(handles.controller.text, '12');
    expect(event.defaultPrevented, isTrue);
  });

  testWidgets("a field without focus leaves the page's paste alone", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const StratumPinInput(semanticLabel: 'Verification code')),
    );
    expect((await _browserPaste(tester, '7')).defaultPrevented, isFalse);

    final handles = await _pumpTyped(tester);
    handles.focusNode.unfocus();
    await tester.pump();
    expect((await _browserPaste(tester, '7')).defaultPrevented, isFalse);
    expect(handles.controller.text, '12');

    handles.focusNode.requestFocus();
    await tester.pump();
    await tester.pumpWidget(_app(const SizedBox()));
    expect((await _browserPaste(tester, '7')).defaultPrevented, isFalse);
  });
}
