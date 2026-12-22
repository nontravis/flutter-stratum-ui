@TestOn('browser')
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/hardware_keyboard_presence.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_resolution.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_test/flutter_test.dart';

const _boxKey = Key('box');

final _save = StratumKeyboardShortcut(
  id: 'save',
  keys: const [StratumKey.primary(), StratumKey.character('S')],
  onInvoked: () {},
);

Widget _page() => Directionality(
  textDirection: TextDirection.ltr,
  child: StratumShortcutScope(
    shortcuts: [_save],
    child: const Focus(
      key: _boxKey,
      autofocus: true,
      child: SizedBox.square(dimension: 100),
    ),
  ),
);

bool _showsCaps(WidgetTester tester) =>
    resolveShortcut(tester.element(find.byKey(_boxKey)), _save).showsCaps;

Future<void> _touch(WidgetTester tester) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.byKey(_boxKey)),
    kind: PointerDeviceKind.touch,
  );
  await gesture.up();
  await tester.pump();
}

void main() {
  tearDown(HardwareKeyboardPresence.debugReset);

  group('The hint visibility on the web under auto', () {
    testWidgets('the caps show at the start, before any input', (tester) async {
      await tester.pumpWidget(_page());

      expect(_showsCaps(tester), isTrue);
    });

    testWidgets('a touch hides the caps', (tester) async {
      await tester.pumpWidget(_page());

      await _touch(tester);

      expect(_showsCaps(tester), isFalse);
    });

    testWidgets('a hardware key after a touch shows the caps again', (
      tester,
    ) async {
      await tester.pumpWidget(_page());
      await _touch(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.pump();

      expect(_showsCaps(tester), isTrue);
    });

    testWidgets('a touch after the last scope unmounts changes nothing', (
      tester,
    ) async {
      await tester.pumpWidget(_page());
      await tester.pumpWidget(const SizedBox.square(dimension: 100));

      await tester.tapAt(const Offset(10, 10), kind: PointerDeviceKind.touch);

      expect(HardwareKeyboardPresence.instance.value, isTrue);
    });
  });
}
