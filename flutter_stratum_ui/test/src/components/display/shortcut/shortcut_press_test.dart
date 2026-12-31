import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/pressed_key_source.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'cap_glyph.dart';

const _command = StratumKey.command();
const _shift = StratumKey.shift();
const _c = StratumKey.character('C');

/// The help shortcut, on the key that types `?`.
final _help = StratumKeyboardShortcut(
  id: 'help',
  keys: const [StratumKey.character('?')],
  onInvoked: () {},
);

/// The top of the text [value], which moves down with its sunk cap.
double _top(WidgetTester tester, String value) =>
    tester.getTopLeft(capGlyph(value)).dy;

/// The groups of both sizes over a list of keys, with nothing set.
Map<String, Widget Function(List<StratumKey> keys)> get _groups => {
  'StratumShortcutGroup': (keys) => StratumShortcutGroup(keys: keys),
  'StratumLargeShortcutGroup': (keys) => StratumLargeShortcutGroup(keys: keys),
};

/// Each shortcut widget showing the key C, with nothing set, or with
/// `pressesOnKey` false.
Map<String, Widget> _widgets({bool off = false}) => {
  'StratumShortcut': off
      ? const StratumShortcut(keyboardKey: _c, pressesOnKey: false)
      : const StratumShortcut(keyboardKey: _c),
  'StratumShortcutGroup': off
      ? const StratumShortcutGroup(keys: [_c], pressesOnKey: false)
      : const StratumShortcutGroup(keys: [_c]),
  'StratumLargeShortcut': off
      ? const StratumLargeShortcut(keyboardKey: _c, pressesOnKey: false)
      : const StratumLargeShortcut(keyboardKey: _c),
  'StratumLargeShortcutGroup': off
      ? const StratumLargeShortcutGroup(keys: [_c], pressesOnKey: false)
      : const StratumLargeShortcutGroup(keys: [_c]),
};

/// Holds [keys] down and settles; the test releases every key at its end.
Future<void> _hold(WidgetTester tester, List<LogicalKeyboardKey> keys) async {
  for (final key in keys) {
    await tester.sendKeyDownEvent(key);
  }
  await tester.pumpAndSettle();
}

Future<void> _release(
  WidgetTester tester,
  List<LogicalKeyboardKey> keys,
) async {
  for (final key in keys) {
    await tester.sendKeyUpEvent(key);
  }
  await tester.pumpAndSettle();
}

const _d = StratumKey.character('D');

/// Every raised cap set that a capital or a small C could move, with the
/// text of the caps it shows.
Map<String, (Widget, List<String>)> get _typedInto => {
  'a lone StratumShortcut': (
    const StratumShortcut(keyboardKey: _c),
    const ['C'],
  ),
  'a lone StratumLargeShortcut': (
    const StratumLargeShortcut(keyboardKey: _c),
    const ['C'],
  ),
  for (final MapEntry(key: name, value: group) in _groups.entries) ...{
    'a Shift and C $name': (group(const [_shift, _c]), const ['⇧', 'C']),
    'a C and D $name': (group(const [_c, _d]), const ['C', 'D']),
  },
};

/// A text field that has the focus on its first build, under the editing
/// bindings an app puts at its root, which give the field its arrows and
/// Backspace.
Widget _field(TextEditingController controller, FocusNode focusNode) =>
    DefaultTextEditingShortcuts(
      child: EditableText(
        controller: controller,
        focusNode: focusNode,
        autofocus: true,
        style: const TextStyle(),
        cursorColor: const Color(0xFF000000),
        backgroundCursorColor: const Color(0xFF000000),
      ),
    );

/// [child] below a text field that has the focus.
Widget _besideField(
  Widget child,
  TextEditingController controller,
  FocusNode focusNode,
) => themedHost(
  Column(
    mainAxisSize: MainAxisSize.min,
    children: [_field(controller, focusNode), child],
  ),
);

void main() {
  tearDown(PressedKeySource.resetForTesting);

  for (final MapEntry(key: name, value: (widget, glyphs))
      in _typedInto.entries) {
    testWidgets('$name stays still while a person types a capital and a '
        'small c in a focused field', (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(_besideField(widget, controller, focusNode));
      await tester.pumpAndSettle();
      List<double> tops() => [for (final glyph in glyphs) _top(tester, glyph)];
      final rest = tops();

      await _hold(tester, [LogicalKeyboardKey.shiftLeft]);
      final shift = tops();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyC, character: 'C');
      await tester.pumpAndSettle();
      final capital = tops();
      await _release(tester, [
        LogicalKeyboardKey.keyC,
        LogicalKeyboardKey.shiftLeft,
      ]);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyC, character: 'c');
      await tester.pumpAndSettle();
      final small = tops();
      await _release(tester, [LogicalKeyboardKey.keyC]);

      expect(shift, rest, reason: 'Shift before the capital');
      expect(capital, rest, reason: 'capital C');
      expect(small, rest, reason: 'small c');
    });

    testWidgets('$name sinks with no field focused', (tester) async {
      await tester.pumpWidget(themedHost(widget));
      final rest = _top(tester, 'C');

      await _hold(tester, [LogicalKeyboardKey.shiftLeft]);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyC, character: 'C');
      await tester.pumpAndSettle();
      final held = _top(tester, 'C');
      await _release(tester, [
        LogicalKeyboardKey.keyC,
        LogicalKeyboardKey.shiftLeft,
      ]);

      expect(held, greaterThan(rest));
    });
  }

  for (final (name, cap) in <(String, Widget Function(StratumKey key))>[
    // Built from an argument, so never const: a parent rebuild updates it.
    ('StratumShortcut', (key) => StratumShortcut(keyboardKey: key)),
    ('StratumLargeShortcut', (key) => StratumLargeShortcut(keyboardKey: key)),
  ]) {
    testWidgets('a field removed above a $name while Enter is down throws '
        'nothing', (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      Widget host({required bool field}) => themedHost(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [if (field) _field(controller, focusNode), cap(_c)],
        ),
      );
      await tester.pumpWidget(host(field: true));
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);

      await tester.pumpWidget(host(field: false));

      expect(tester.takeException(), isNull);
      await _release(tester, [LogicalKeyboardKey.enter]);
    });

    testWidgets('a field page swapped for a $name while Shift is down throws '
        'nothing', (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(themedHost(_field(controller, focusNode)));
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);

      await tester.pumpWidget(themedHost(Center(child: cap(_c))));

      expect(tester.takeException(), isNull);
      await _release(tester, [LogicalKeyboardKey.shiftLeft]);
    });

    testWidgets('a $name that appears while its typed letter is held in a '
        'field stays still, also as the key repeats', (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      Widget host({required bool results}) => themedHost(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [_field(controller, focusNode), if (results) cap(_c)],
        ),
      );
      await tester.pumpWidget(host(results: false));
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyC, character: 'c');

      await tester.pumpWidget(host(results: true));
      final first = _top(tester, 'C');
      await tester.pumpAndSettle();
      final settled = _top(tester, 'C');
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyC, character: 'c');
      await tester.pumpAndSettle();
      final repeated = _top(tester, 'C');
      await _release(tester, [LogicalKeyboardKey.keyC]);

      expect(
        (first, settled, repeated),
        (_top(tester, 'C'), _top(tester, 'C'), _top(tester, 'C')),
      );
    });

    testWidgets('a $name whose key focuses a search field stays sunk until '
        'the key goes up', (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        themedHost(
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.slash):
                  focusNode.requestFocus,
            },
            child: Focus(
              autofocus: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EditableText(
                    controller: controller,
                    focusNode: focusNode,
                    style: const TextStyle(),
                    cursorColor: const Color(0xFF000000),
                    backgroundCursorColor: const Color(0xFF000000),
                  ),
                  cap(const StratumKey.character('/')),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rest = _top(tester, '/');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.slash, character: '/');
      await tester.pumpAndSettle();
      final held = _top(tester, '/');
      final focused = focusNode.hasPrimaryFocus;
      await _release(tester, [LogicalKeyboardKey.slash]);

      expect(focused, isTrue);
      expect(held, greaterThan(rest));
      expect(_top(tester, '/'), rest);
    });

    for (final (glyph, key) in [
      ('Tab', LogicalKeyboardKey.tab),
      ('↵', LogicalKeyboardKey.enter),
      ('C', LogicalKeyboardKey.keyC),
    ]) {
      testWidgets('a $name for $glyph stays still after the focus left the '
          'field that took the key', (tester) async {
        final controller = TextEditingController();
        final focusNode = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(
          _besideField(cap(StratumKey.character(glyph)), controller, focusNode),
        );
        await tester.pumpAndSettle();
        final rest = _top(tester, glyph);
        await tester.sendKeyDownEvent(key);
        await tester.pumpAndSettle();

        focusNode.unfocus();
        await tester.pumpAndSettle();
        final left = _top(tester, glyph);
        await _release(tester, [key]);

        expect(left, rest);
      });
    }

    testWidgets('a $name stays still when the field that took its letter '
        'leaves the tree', (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      Widget host({required bool field}) => themedHost(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [if (field) _field(controller, focusNode), cap(_c)],
        ),
      );
      await tester.pumpWidget(host(field: true));
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyC, character: 'c');
      await tester.pumpAndSettle();

      await tester.pumpWidget(host(field: false));
      await tester.pumpAndSettle();
      final gone = _top(tester, 'C');
      await _release(tester, [LogicalKeyboardKey.keyC]);

      expect(gone, _top(tester, 'C'));
    });
  }

  testWidgets('a letter typed in a field after the app comes back with Command '
      'still recorded moves no cap', (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      _besideField(
        const StratumShortcut(keyboardKey: _c),
        controller,
        focusNode,
      ),
    );
    await tester.pumpAndSettle();
    final rest = _top(tester, 'C');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyC, character: 'c');
    await tester.pumpAndSettle();
    final typed = _top(tester, 'C');
    await _release(tester, [
      LogicalKeyboardKey.keyC,
      LogicalKeyboardKey.metaLeft,
    ]);

    expect(typed, rest);
  });

  testWidgets('a Shift held before the focus entered a field lifts when a '
      'letter is typed there', (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      themedHost(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EditableText(
              controller: controller,
              focusNode: focusNode,
              style: const TextStyle(),
              cursorColor: const Color(0xFF000000),
              backgroundCursorColor: const Color(0xFF000000),
            ),
            const StratumShortcutGroup(keys: [_shift, _c]),
          ],
        ),
      ),
    );
    final shift = _top(tester, '⇧');
    await _hold(tester, [LogicalKeyboardKey.shiftLeft]);
    final before = _top(tester, '⇧');
    focusNode.requestFocus();
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyC, character: 'C');
    await tester.pumpAndSettle();
    final typed = _top(tester, '⇧');
    await _release(tester, [
      LogicalKeyboardKey.keyC,
      LogicalKeyboardKey.shiftLeft,
    ]);

    expect(before, greaterThan(shift));
    expect(typed, shift);
  });

  testWidgets('a cap that appears with an autofocus field while Enter is down '
      'stays still from its first frame', (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(themedHost(const SizedBox()));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);

    await tester.pumpWidget(
      _besideField(
        const StratumShortcut(keyboardKey: StratumKey.character('↵')),
        controller,
        focusNode,
      ),
    );
    final first = _top(tester, '↵');
    await tester.pumpAndSettle();
    final settled = _top(tester, '↵');
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    final repeated = _top(tester, '↵');
    await _release(tester, [LogicalKeyboardKey.enter]);

    expect(focusNode.hasPrimaryFocus, isTrue);
    expect(
      (first, settled, repeated),
      (_top(tester, '↵'), _top(tester, '↵'), _top(tester, '↵')),
    );
  });

  for (final (glyph, key) in [
    ('←', LogicalKeyboardKey.arrowLeft),
    ('⌫', LogicalKeyboardKey.backspace),
  ]) {
    testWidgets('Shift with $glyph in a focused field moves no cap, during '
        'and after', (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _besideField(
          StratumShortcutGroup(keys: [_shift, StratumKey.character(glyph)]),
          controller,
          focusNode,
        ),
      );
      await tester.pumpAndSettle();
      List<double> tops() => [_top(tester, '⇧'), _top(tester, glyph)];
      final rest = tops();

      await _hold(tester, [LogicalKeyboardKey.shiftLeft, key]);
      final during = tops();
      await _release(tester, [key]);
      final after = tops();
      await _release(tester, [LogicalKeyboardKey.shiftLeft]);

      expect(during, rest, reason: 'during');
      expect(after, rest, reason: 'after');
    });
  }

  for (final (glyph, key) in [
    ('F5', LogicalKeyboardKey.f5),
    ('Esc', LogicalKeyboardKey.escape),
  ]) {
    testWidgets('both caps of Shift and $glyph sink and come back when the '
        'shortcut runs in a focused field', (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      final keys = [_shift, StratumKey.character(glyph)];
      var runs = 0;
      await tester.pumpWidget(
        themedHost(
          StratumShortcutScope(
            shortcuts: [
              StratumKeyboardShortcut(
                id: 'run',
                keys: keys,
                onInvoked: () => runs++,
              ),
            ],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(controller, focusNode),
                StratumShortcutGroup(keys: keys),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shift = _top(tester, '⇧');
      final other = _top(tester, glyph);

      await _hold(tester, [LogicalKeyboardKey.shiftLeft, key]);
      final held = (_top(tester, '⇧'), _top(tester, glyph));
      await _release(tester, [key, LogicalKeyboardKey.shiftLeft]);

      expect(runs, 1);
      expect(held.$1, greaterThan(shift));
      expect(held.$2, greaterThan(other));
      expect((_top(tester, '⇧'), _top(tester, glyph)), (shift, other));
    });
  }

  for (final (name, widget) in <(String, Widget)>[
    (
      'a lone cap',
      const StratumShortcut(keyboardKey: StratumKey.character('?')),
    ),
    (
      'a large cap',
      const StratumLargeShortcut(keyboardKey: StratumKey.character('?')),
    ),
    (
      'a menu row',
      StratumShortcutScope(
        shortcuts: [_help],
        child: SizedBox(
          width: 320,
          child: MenuItemRow(
            item: StratumMenuItem.action(label: 'Help', shortcut: _help),
            size: WidgetSize.medium,
          ),
        ),
      ),
    ),
  ]) {
    testWidgets('the ? cap of $name sinks while the key that typed ? is down', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(widget));
      await tester.pumpAndSettle();
      final rest = _top(tester, '?');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.slash, character: '?');
      await tester.pumpAndSettle();
      final held = _top(tester, '?');
      await _release(tester, [
        LogicalKeyboardKey.slash,
        LogicalKeyboardKey.shiftLeft,
      ]);

      expect(held, greaterThan(rest));
      expect(_top(tester, '?'), rest);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('the ? cap stays still while a field takes the typed ?', (
    tester,
  ) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      _besideField(
        const StratumShortcut(keyboardKey: StratumKey.character('?')),
        controller,
        focusNode,
      ),
    );
    await tester.pumpAndSettle();
    final rest = _top(tester, '?');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.slash, character: '?');
    await tester.pumpAndSettle();
    final held = _top(tester, '?');
    await _release(tester, [LogicalKeyboardKey.slash]);

    expect(held, rest);
  });

  testWidgets('a Shift held in a field sinks once Command joins it', (
    tester,
  ) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      _besideField(
        const StratumShortcutGroup(keys: [_command, _shift, _c]),
        controller,
        focusNode,
      ),
    );
    await tester.pumpAndSettle();
    final shift = _top(tester, '⇧');

    await _hold(tester, [
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.metaLeft,
    ]);
    final joined = _top(tester, '⇧');
    await _release(tester, [
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.shiftLeft,
    ]);

    expect(joined, greaterThan(shift));
  });

  for (final MapEntry(key: name, value: group) in _groups.entries) {
    testWidgets('a Command and C $name sinks in a focused field', (
      tester,
    ) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _besideField(group(const [_command, _c]), controller, focusNode),
      );
      await tester.pumpAndSettle();
      final command = _top(tester, '⌘');
      final c = _top(tester, 'C');

      await _hold(tester, [
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.keyC,
      ]);

      expect(_top(tester, '⌘'), greaterThan(command));
      expect(_top(tester, 'C'), greaterThan(c));
      await _release(tester, [
        LogicalKeyboardKey.keyC,
        LogicalKeyboardKey.metaLeft,
      ]);
    });
  }

  for (final MapEntry(key: name, value: widget) in _widgets().entries) {
    testWidgets('$name with nothing set sinks its cap while the key is down '
        'and lifts it on release', (tester) async {
      await tester.pumpWidget(themedHost(widget));
      final rest = _top(tester, 'C');

      await _hold(tester, [LogicalKeyboardKey.keyC]);
      final held = _top(tester, 'C');
      await _release(tester, [LogicalKeyboardKey.keyC]);

      expect(held, greaterThan(rest));
      expect(_top(tester, 'C'), rest);
    });
  }

  for (final MapEntry(key: name, value: widget) in _widgets(
    off: true,
  ).entries) {
    testWidgets('$name with pressesOnKey false keeps its cap still and adds '
        'no keyboard handler', (tester) async {
      await tester.pumpWidget(themedHost(widget));
      final rest = _top(tester, 'C');

      await _hold(tester, [LogicalKeyboardKey.keyC]);

      expect(_top(tester, 'C'), rest);
      expect(PressedKeySource.instance.hasHandler, isFalse);
      await _release(tester, [LogicalKeyboardKey.keyC]);
    });
  }

  for (final MapEntry(key: name, value: group) in _groups.entries) {
    testWidgets("$name sinks a letter only while the group's modifier is "
        'down with it', (tester) async {
      await tester.pumpWidget(themedHost(group(const [_command, _c])));
      final command = _top(tester, '⌘');
      final c = _top(tester, 'C');

      await _hold(tester, [LogicalKeyboardKey.keyC]);
      final alone = (_top(tester, '⌘'), _top(tester, 'C'));
      await _hold(tester, [LogicalKeyboardKey.metaLeft]);
      final both = (_top(tester, '⌘'), _top(tester, 'C'));
      await _release(tester, [LogicalKeyboardKey.metaLeft]);
      final lifted = (_top(tester, '⌘'), _top(tester, 'C'));
      await _release(tester, [LogicalKeyboardKey.keyC]);

      expect(alone, (command, c));
      expect(both.$1, greaterThan(command));
      expect(both.$2, greaterThan(c));
      expect(lifted, (command, c));
    });

    testWidgets('$name sinks only the cap of a modifier held alone', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(group(const [_command, _c])));
      final command = _top(tester, '⌘');
      final c = _top(tester, 'C');

      await _hold(tester, [LogicalKeyboardKey.metaLeft]);

      expect(_top(tester, '⌘'), greaterThan(command));
      expect(_top(tester, 'C'), c);
      await _release(tester, [LogicalKeyboardKey.metaLeft]);
    });

    testWidgets('$name takes either side of each modifier, and needs every '
        'one of them', (tester) async {
      await tester.pumpWidget(themedHost(group(const [_command, _shift, _c])));
      final c = _top(tester, 'C');

      await _hold(tester, [
        LogicalKeyboardKey.metaRight,
        LogicalKeyboardKey.keyC,
      ]);
      final oneModifier = _top(tester, 'C');
      await _hold(tester, [LogicalKeyboardKey.shiftRight]);
      final everyModifier = _top(tester, 'C');
      await _release(tester, [
        LogicalKeyboardKey.keyC,
        LogicalKeyboardKey.shiftRight,
        LogicalKeyboardKey.metaRight,
      ]);

      expect(oneModifier, c);
      expect(everyModifier, greaterThan(c));
    });

    testWidgets('$name with no modifier sinks each cap on its key alone', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(group(const [StratumKey.character('G'), _c])),
      );
      final g = _top(tester, 'G');
      final c = _top(tester, 'C');

      await _hold(tester, [LogicalKeyboardKey.keyC]);

      expect(_top(tester, 'G'), g);
      expect(_top(tester, 'C'), greaterThan(c));
      await _release(tester, [LogicalKeyboardKey.keyC]);
    });
  }

  for (final (name, widget) in <(String, Widget)>[
    (
      'a disabled StratumShortcut',
      const StratumShortcut(keyboardKey: _c, disabled: true),
    ),
    (
      'a disabled StratumLargeShortcut',
      const StratumLargeShortcut(keyboardKey: _c, disabled: true),
    ),
    (
      'a StratumShortcutGroup under StratumDisabled',
      const StratumDisabled(
        disabled: true,
        child: StratumShortcutGroup(keys: [_c]),
      ),
    ),
    (
      'a StratumLargeShortcutGroup under StratumDisabled',
      const StratumDisabled(
        disabled: true,
        child: StratumLargeShortcutGroup(keys: [_c]),
      ),
    ),
  ]) {
    testWidgets('$name, dimmed, does not sink', (tester) async {
      await tester.pumpWidget(themedHost(widget));
      await tester.pumpAndSettle();
      final rest = _top(tester, 'C');

      await _hold(tester, [LogicalKeyboardKey.keyC]);

      expect(_top(tester, 'C'), rest);
      await _release(tester, [LogicalKeyboardKey.keyC]);
    });
  }

  testWidgets('a cap dimmed while its key is down lifts', (tester) async {
    const group = StratumShortcutGroup(keys: [_c]);
    Widget host({required bool disabled}) =>
        themedHost(StratumDisabled(disabled: disabled, child: group));
    await tester.pumpWidget(host(disabled: false));
    final rest = _top(tester, 'C');
    await _hold(tester, [LogicalKeyboardKey.keyC]);

    await tester.pumpWidget(host(disabled: true));
    await tester.pumpAndSettle();

    expect(_top(tester, 'C'), rest);
    await _release(tester, [LogicalKeyboardKey.keyC]);
  });

  testWidgets('caps sunk with nothing set lift when the app leaves the '
      'foreground', (tester) async {
    await tester.pumpWidget(
      themedHost(const StratumShortcutGroup(keys: [_command, _c])),
    );
    final command = _top(tester, '⌘');
    final c = _top(tester, 'C');
    await _hold(tester, [LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.keyC]);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    final away = (_top(tester, '⌘'), _top(tester, 'C'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _release(tester, [
      LogicalKeyboardKey.keyC,
      LogicalKeyboardKey.metaLeft,
    ]);

    expect(away, (command, c));
  });

  testWidgets('every key event still reaches the app while caps listen', (
    tester,
  ) async {
    final seen = <LogicalKeyboardKey>[];
    final results = <bool>[];
    await tester.pumpWidget(
      themedHost(
        Focus(
          autofocus: true,
          onKeyEvent: (_, event) {
            if (event is KeyDownEvent) seen.add(event.logicalKey);
            return KeyEventResult.handled;
          },
          child: const StratumShortcutGroup(keys: [_command, _c]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final key in [LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.keyC]) {
      results.add(await tester.sendKeyDownEvent(key));
    }
    await _release(tester, [
      LogicalKeyboardKey.keyC,
      LogicalKeyboardKey.metaLeft,
    ]);

    expect(seen, [LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.keyC]);
    expect(results, [isTrue, isTrue]);
  });

  testWidgets('a page of 200 raised caps adds one keyboard handler', (
    tester,
  ) async {
    await tester.pumpWidget(
      themedHost(
        SingleChildScrollView(
          child: Wrap(
            children: [
              for (var i = 0; i < 200; i++)
                const StratumShortcut(keyboardKey: _c),
            ],
          ),
        ),
      ),
    );
    final caps = find.text('C');
    final rest = tester.getTopLeft(caps.last).dy;

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyC);
    final calls = PressedKeySource.instance.keyEventCount;
    await tester.pumpAndSettle();

    expect(caps, findsNWidgets(200));
    expect(calls, 1);
    expect(tester.getTopLeft(caps.last).dy, greaterThan(rest));
    await _release(tester, [LogicalKeyboardKey.keyC]);
  });
}
