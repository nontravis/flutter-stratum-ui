import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/assertion_matchers.dart';

/// A scope holding [shortcuts] over a focused box.
Widget _scope(
  List<StratumKeyboardShortcut> shortcuts, {
  bool skipsCheck = false,
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: StratumShortcutScope(
    shortcuts: shortcuts,
    debugSkipsEqualKeysCheck: skipsCheck,
    child: const Focus(autofocus: true, child: SizedBox.square(dimension: 10)),
  ),
);

StratumKeyboardShortcut _shortcut(
  String id,
  List<StratumKey> keys, [
  List<String>? runs,
]) =>
    StratumKeyboardShortcut(id: id, keys: keys, onInvoked: () => runs?.add(id));

void main() {
  group('StratumShortcutScope with equal keys', () {
    testWidgets('a second shortcut with the keys of another in one scope '
        'fails an assert naming both ids', (tester) async {
      await tester.pumpWidget(
        _scope([
          _shortcut('save', const [
            StratumKey.control(),
            StratumKey.character('S'),
          ]),
          _shortcut('store', const [
            StratumKey.character('s'),
            StratumKey.control(label: 'Ctrl'),
          ]),
        ]),
      );

      final error = tester.takeException();
      expect(error, isAssertionNaming("'save'"));
      expect(error, isAssertionNaming("'store'"));
    });

    testWidgets('primary counts as the key it resolves to', (tester) async {
      await tester.pumpWidget(
        _scope([
          _shortcut('save', const [
            StratumKey.primary(),
            StratumKey.character('S'),
          ]),
          _shortcut('store', const [
            StratumKey.control(),
            StratumKey.character('S'),
          ]),
        ]),
      );

      expect(tester.takeException(), isAssertionNaming("'store'"));
    });

    testWidgets('keys that differ by one modifier pass', (tester) async {
      await tester.pumpWidget(
        _scope([
          _shortcut('save', const [
            StratumKey.control(),
            StratumKey.character('S'),
          ]),
          _shortcut('save as', const [
            StratumKey.control(),
            StratumKey.option(),
            StratumKey.character('S'),
          ]),
        ]),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('keys that differ only by shift on a letter pass', (
      tester,
    ) async {
      await tester.pumpWidget(
        _scope([
          _shortcut('save', const [
            StratumKey.control(),
            StratumKey.character('S'),
          ]),
          _shortcut('save as', const [
            StratumKey.control(),
            StratumKey.shift(),
            StratumKey.character('S'),
          ]),
        ]),
      );

      expect(tester.takeException(), isNull);
    });

    final shiftCountingKeys = {
      'a named key': const StratumKey.character('↓'),
      'a named key drawn as a glyph': const StratumKey.character(
        '⇥',
        logicalKey: LogicalKeyboardKey.tab,
      ),
      'a digit': const StratumKey.character('1'),
      'a letter of any script': const StratumKey.character('é'),
    };
    for (final MapEntry(key: name, value: key) in shiftCountingKeys.entries) {
      testWidgets('keys that differ only by shift on $name pass', (
        tester,
      ) async {
        await tester.pumpWidget(
          _scope([
            _shortcut('move', [key]),
            _shortcut('extend', [const StratumKey.shift(), key]),
          ]),
        );

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('keys that differ only by shift on a symbol are equal', (
      tester,
    ) async {
      await tester.pumpWidget(
        _scope([
          _shortcut('help', const [StratumKey.character('?')]),
          _shortcut('shifted help', const [
            StratumKey.shift(),
            StratumKey.character('?'),
          ]),
        ]),
      );

      expect(tester.takeException(), isAssertionNaming("'shifted help'"));
    });

    testWidgets('a second shortcut with the id of another in one scope '
        'fails an assert naming the id', (tester) async {
      await tester.pumpWidget(
        _scope([
          _shortcut('save', const [
            StratumKey.control(),
            StratumKey.character('S'),
          ]),
          _shortcut('save', const [
            StratumKey.control(),
            StratumKey.character('D'),
          ]),
        ]),
      );

      expect(tester.takeException(), isAssertionNaming("'save'"));
    });

    testWidgets('with the assert skipped the shortcut declared last runs', (
      tester,
    ) async {
      final runs = <String>[];
      const keys = [StratumKey.control(), StratumKey.character('S')];
      await tester.pumpWidget(
        _scope([
          _shortcut('save', keys, runs),
          _shortcut('store', keys, runs),
        ], skipsCheck: true),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

      expect(runs, ['store']);
    });
  });
}
