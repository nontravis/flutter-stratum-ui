import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/rolling_number.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _minus = '\u2212';

/// Well inside a roll, which takes the normal duration.
const _midRoll = Duration(milliseconds: 60);

/// What the platform clipboard holds.
String? _clipboard;

Finder get _subject => find.byType(StratumNumberText);
Finder get _rollingDigits => find.byType(RollingDigit);

/// [child] in an app, which owns the copy shortcut of the platform.
Widget _app(Widget child, {TextDirection textDirection = TextDirection.ltr}) =>
    MaterialApp(home: themedHost(child, textDirection: textDirection));

/// [child] after a word, in the selection area of a page.
Widget _page(Widget child) => _app(
  SelectionArea(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [const Text('To:'), child],
    ),
  ),
);

Future<void> _drag(WidgetTester tester, Finder over) async {
  final rect = tester.getRect(over);
  final mouse = await tester.startGesture(
    rect.centerLeft + const Offset(1, 0),
    kind: PointerDeviceKind.mouse,
  );
  await tester.pump();
  await mouse.moveTo(rect.centerRight - const Offset(1, 0));
  await tester.pump();
  await mouse.up();
  await tester.pump();
}

/// Presses the copy shortcut of the platform and returns the clipboard.
Future<String?> _copy(WidgetTester tester) async {
  final modifier = switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => LogicalKeyboardKey.metaLeft,
    _ => LogicalKeyboardKey.controlLeft,
  };
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
  await tester.sendKeyUpEvent(modifier);
  await tester.pump();
  return _clipboard;
}

/// Rests a mouse on the number until its tooltip had time to open.
Future<TestGesture> _rest(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(_subject));
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
  return mouse;
}

/// Lets the timers of a press and of a tooltip end.
Future<void> _leave(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUp(() {
    _clipboard = null;
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          switch (call.method) {
            case 'Clipboard.setData':
              final data = call.arguments as Map<Object?, Object?>;
              _clipboard = data['text'] as String?;
            case 'Clipboard.getData':
              return {'text': _clipboard};
            case 'Clipboard.hasStrings':
              return {'value': _clipboard != null};
          }
          return null;
        });
  });
  tearDown(
    () => TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null),
  );

  group("in a page's selection area a number", () {
    testWidgets('joins the selection', (tester) async {
      await tester.pumpWidget(
        _page(
          const StratumNumberText(
            -1234.5,
            prefix: r'$',
            suffix: 'USD',
            showSuffixSpace: true,
          ),
        ),
      );
      await _drag(tester, find.byType(Row));

      expect(await _copy(tester), 'To:$_minus\$1,234.50 USD');
      await _leave(tester);
    });

    testWidgets('gives its short form alone while its full form shows', (
      tester,
    ) async {
      await tester.pumpWidget(
        _page(const StratumNumberText(1234567, isCompact: true)),
      );
      final mouse = await _rest(tester);
      expect(find.byType(StratumSimpleTooltip), findsOneWidget);

      tester
          .state<SelectableRegionState>(find.byType(SelectableRegion))
          .selectAll();
      await tester.pump();
      Actions.invoke(
        tester.element(find.text('To:')),
        CopySelectionTextIntent.copy,
      );

      expect(_clipboard, 'To:1.2M');
      await mouse.removePointer();
      await _leave(tester);
    });
  });

  testWidgets('a copy while the digits move takes the new number whole', (
    tester,
  ) async {
    Widget number(num value) =>
        _page(StratumNumberText(value, isRolling: true));
    await tester.pumpWidget(number(1234.5));
    await tester.pumpWidget(number(1299.7));
    await tester.pump(_midRoll);
    expect(_rollingDigits, findsNWidgets(3));

    await _drag(tester, _subject);

    expect(await _copy(tester), '1,299.70');
    await _leave(tester);
  });
}
