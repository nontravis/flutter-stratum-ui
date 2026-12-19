import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/reserved_web_keys.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_resolution.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/assertion_matchers.dart';

StratumKeyboardShortcut _shortcut(List<StratumKey> keys, List<String> runs) =>
    StratumKeyboardShortcut(
      id: 'close',
      keys: keys,
      onInvoked: () => runs.add('close'),
    );

/// A scope holding [shortcut] over a focused box, which reads its own
/// resolution into [resolved].
Widget _scope(
  StratumKeyboardShortcut shortcut, {
  List<ResolvedShortcut>? resolved,
  bool skipsCheck = false,
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: StratumShortcutScope(
    shortcuts: [shortcut],
    debugSkipsReservedKeysCheck: skipsCheck,
    child: Focus(
      autofocus: true,
      child: Builder(
        builder: (context) {
          resolved?.add(resolveShortcut(context, shortcut));
          return const SizedBox.square(dimension: 10);
        },
      ),
    ),
  ),
);

void main() {
  tearDown(() => debugIsWebOverride = null);

  group('reservedWebKeyOf', () {
    const modifiers = {
      'control': StratumKey.control(),
      'command': StratumKey.command(),
      'primary': StratumKey.primary(),
    };

    for (final MapEntry(key: name, value: modifier) in modifiers.entries) {
      test('on the web $name plus W, T, N, or Q is reserved, Shift held or '
          'not', () {
        for (final letter in ['W', 'T', 'N', 'q']) {
          final plain = [modifier, StratumKey.character(letter)];
          final shifted = [modifier, const StratumKey.shift(), plain.last];

          expect(reservedWebKeyOf(plain, isWeb: true), plain.last);
          expect(reservedWebKeyOf(shifted, isWeb: true), plain.last);
        }
      });
    }

    test('on the web a letter named by its hardware key is reserved', () {
      final keys = [
        const StratumKey.control(),
        const StratumKey.character('x', logicalKey: LogicalKeyboardKey.keyW),
      ];

      expect(reservedWebKeyOf(keys, isWeb: true), keys.last);
    });

    test('off the web nothing is reserved', () {
      const keys = [StratumKey.control(), StratumKey.character('W')];

      expect(reservedWebKeyOf(keys, isWeb: false), isNull);
    });

    test('on the web other letters and other modifiers are not reserved', () {
      const unreserved = [
        [StratumKey.control(), StratumKey.character('S')],
        [StratumKey.character('W')],
        [StratumKey.option(), StratumKey.character('W')],
        [StratumKey.control(), StratumKey.option(), StratumKey.character('W')],
      ];

      for (final keys in unreserved) {
        expect(reservedWebKeyOf(keys, isWeb: true), isNull);
      }
    });
  });

  group('StratumShortcutScope with a reserved web key', () {
    const reservedKeys = [StratumKey.control(), StratumKey.character('W')];

    testWidgets('on the web a declaration fails an assert naming the id', (
      tester,
    ) async {
      debugIsWebOverride = true;

      await tester.pumpWidget(_scope(_shortcut(reservedKeys, [])));

      expect(tester.takeException(), isAssertionNaming("'close'"));
    });

    testWidgets('off the web the shortcut runs as declared', (tester) async {
      debugIsWebOverride = false;
      final runs = <String>[];
      final resolved = <ResolvedShortcut>[];

      await tester.pumpWidget(
        _scope(_shortcut(reservedKeys, runs), resolved: resolved),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

      expect(runs, ['close']);
      expect(resolved.last.canRun, isTrue);
      expect(resolved.last.showsCaps, isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('on the web in release the shortcut binds nothing and hides '
        'its caps', (tester) async {
      debugIsWebOverride = true;
      final runs = <String>[];
      final resolved = <ResolvedShortcut>[];

      await tester.pumpWidget(
        _scope(
          _shortcut(reservedKeys, runs),
          resolved: resolved,
          skipsCheck: true,
        ),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

      expect(runs, isEmpty);
      expect(resolved.last.canRun, isFalse);
      expect(resolved.last.run, isNull);
      expect(resolved.last.showsCaps, isFalse);
    });
  });
}
