import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart'
    show ModalPageHeaderScope;
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

enum _Kind { checkbox, radio, toggle }

/// The two press targets of a split row.
enum _Side { control, text }

const _triggerKey = Key('trigger');
const _afterKey = Key('after');

const _above = 'Cut';
const _split = 'Sync';
const _below = 'Paste';

const _box = Size(1280, 800);
const _phone = Size(390, 844);

const LogicalKeyboardKey _down = LogicalKeyboardKey.arrowDown;
const LogicalKeyboardKey _up = LogicalKeyboardKey.arrowUp;
const LogicalKeyboardKey _left = LogicalKeyboardKey.arrowLeft;
const LogicalKeyboardKey _right = LogicalKeyboardKey.arrowRight;

/// The arrow from the control of a [kind] row to its text on the screen, and
/// the one back.
(LogicalKeyboardKey toText, LogicalKeyboardKey toControl) _arrowsOf(
  _Kind kind, [
  TextDirection direction = TextDirection.ltr,
]) => (kind == _Kind.toggle) == (direction == TextDirection.ltr)
    ? (_left, _right)
    : (_right, _left);

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

final Finder _anyControl = find.byWidgetPredicate(
  (widget) =>
      widget is StratumCheckbox ||
      widget is StratumRadio<bool> ||
      widget is StratumToggle,
);

/// The control or the text of the selection row named [label].
Finder _partOf(_Side side, String label) => switch (side) {
  _Side.control => find.descendant(of: _row(label), matching: _anyControl),
  _Side.text => find.text(label),
};

/// The tap surface of one side of the split row named [label].
Finder _sideOf(_Side side, [String label = _split]) => find
    .ancestor(of: _partOf(side, label), matching: find.byType(StratumInkWell))
    .first;

/// Whether primary focus sits on or inside [target].
bool _hasFocusIn(Finder target) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  final element = target.evaluate().single;
  var found = identical(focused, element);
  focused.visitAncestorElements((ancestor) {
    found = found || identical(ancestor, element);
    return !found;
  });
  return found;
}

void _expectFocusOn(_Side side, {String label = _split, String? reason}) {
  expect(_hasFocusIn(_sideOf(side, label)), isTrue, reason: reason);
}

/// Whether the [side] of the split row draws its focus ring; a side whose ring
/// is held back builds no border.
bool _hasRing(WidgetTester tester, _Side side) => tester
    .widgetList<StratumFocusBorder>(
      find.descendant(
        of: _sideOf(side),
        matching: find.byType(StratumFocusBorder),
      ),
    )
    .any((border) => border.state == FullWidgetState.focused);

Finder get _handle => find.byWidgetPredicate(
  (widget) => widget is ContainerLayout && widget.semantics?.label == 'Dismiss',
);

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Future<void> _pressTab(WidgetTester tester, {bool isBackward = false}) async {
  if (isBackward) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await _key(tester, LogicalKeyboardKey.tab);
  if (isBackward) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pumpAndSettle();
}

/// Moves focus from the control of the split row, where it is, to [side].
Future<void> _goTo(WidgetTester tester, _Kind kind, _Side side) async {
  _expectFocusOn(_Side.control);
  if (side == _Side.text) await _key(tester, _arrowsOf(kind).$1);
  _expectFocusOn(side, reason: kind.name);
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

/// Moves [mouse] onto [target] and rests it there.
Future<void> _rest(
  WidgetTester tester,
  TestGesture mouse,
  Finder target,
) async {
  await mouse.moveTo(tester.getCenter(target));
  await tester.pump(menuHoverRest);
  await tester.pumpAndSettle();
}

void main() {
  late StratumOverlayController controller;
  late ValueNotifier<List<StratumMenuItem>> rows;

  /// What the sides ran, in order.
  late List<_Side> pressed;

  setUp(() {
    controller = StratumOverlayController();
    rows = ValueNotifier(const []);
    pressed = [];
    addTearDown(controller.dispose);
    addTearDown(rows.dispose);
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    FocusVisibility.resetForTesting();
  });

  StratumMenuItem selection(
    _Kind kind, {
    String label = _split,
    bool isSplit = true,
    bool disabled = false,
    bool loading = false,
  }) {
    void onChanged(bool _) => pressed.add(_Side.control);
    final onContentPressed = isSplit ? () => pressed.add(_Side.text) : null;
    return switch (kind) {
      _Kind.checkbox => StratumMenuItem.checkbox(
        label: label,
        value: false,
        disabled: disabled,
        loading: loading,
        onChanged: onChanged,
        onContentPressed: onContentPressed,
      ),
      _Kind.radio => StratumMenuItem.radio(
        label: label,
        value: false,
        disabled: disabled,
        loading: loading,
        onChanged: onChanged,
        onContentPressed: onContentPressed,
      ),
      _Kind.toggle => StratumMenuItem.toggle(
        label: label,
        value: false,
        disabled: disabled,
        loading: loading,
        onChanged: onChanged,
        onContentPressed: onContentPressed,
      ),
    };
  }

  /// [row] between two plain rows.
  List<StratumMenuItem> between(StratumMenuItem row) => [
    const StratumMenuItem.action(label: _above),
    row,
    const StratumMenuItem.action(label: _below),
  ];

  /// Opens a menu of [items], anchored in a window of [size] at the tablet size
  /// or above and in a sheet below it. Focus lands on the first row.
  Future<void> open(
    WidgetTester tester,
    List<StratumMenuItem> items, {
    TextDirection direction = TextDirection.ltr,
    Size size = _box,
    bool isLazy = false,
  }) async {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (controller.isOpen) {
      controller.close();
      await tester.pumpAndSettle();
    }
    rows.value = items;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: ModalPageHeaderScope(
            builder: buildModalPageHeader,
            child: Directionality(textDirection: direction, child: child!),
          ),
        ),
        home: Align(
          alignment: AlignmentDirectional.topStart,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ValueListenableBuilder(
                valueListenable: rows,
                builder: (context, live, _) => StratumPopupMenu(
                  triggerLabel: 'Edit',
                  items: live,
                  controller: controller,
                  matchesTriggerWidth: isLazy,
                  child: StratumInkWell(
                    key: _triggerKey,
                    onTap: () {},
                    child: const SizedBox(width: 240, height: 48),
                  ),
                ),
              ),
              StratumInkWell(
                key: _afterKey,
                onTap: () {},
                child: const SizedBox.square(dimension: 48),
              ),
            ],
          ),
        ),
      ),
    );
    controller.open();
    await tester.pumpAndSettle();
    expect(
      find.byType(ModalLayout),
      size == _phone ? findsOneWidget : findsNothing,
    );
  }

  /// Opens a menu with a split [kind] row in the middle and moves focus to its
  /// [side].
  Future<void> openOn(
    WidgetTester tester,
    _Kind kind,
    _Side side, {
    Size size = _box,
  }) async {
    await open(tester, between(selection(kind)), size: size);
    await _key(tester, _down);
    await _goTo(tester, kind, side);
  }

  /// Opens the submenu of the one row of a menu, which holds a split [kind]
  /// row, by the arrow toward the end of the text.
  Future<void> openSubmenu(
    WidgetTester tester,
    _Kind kind, {
    Size size = _box,
  }) async {
    await open(tester, [
      StratumMenuItem.action(label: 'Share', submenu: [selection(kind)]),
    ], size: size);
    await _key(tester, _right);
    _expectFocusOn(_Side.control);
  }

  testWidgets('keyboard and focus: opening, Up, Down, Home, End, and a typed '
      'letter land on the control', (tester) async {
    for (final kind in _Kind.values) {
      await open(tester, [
        selection(kind, label: 'First'),
        const StratumMenuItem.action(label: _above),
        selection(kind, label: 'Middle'),
        const StratumMenuItem.action(label: _below),
        selection(kind, label: 'Last'),
      ]);
      _expectFocusOn(_Side.control, label: 'First', reason: kind.name);

      for (final (move, keys, label) in [
        ('End', [LogicalKeyboardKey.end], 'Last'),
        ('Home', [LogicalKeyboardKey.home], 'First'),
        ('Down', [_down, _down], 'Middle'),
        ('Up', [_down, _up], 'Middle'),
        ('a letter', [LogicalKeyboardKey.keyL], 'Last'),
      ]) {
        for (final key in keys) {
          await _key(tester, key);
        }
        _expectFocusOn(
          _Side.control,
          label: label,
          reason: '${kind.name}, $move',
        );
      }
      // Lets the typed letters run out before the next menu.
      await tester.pump(menuTypeAheadReset);
    }
  });

  testWidgets('keyboard and focus: Up and Down on the text go to the row above '
      'and below', (tester) async {
    for (final kind in _Kind.values) {
      for (final (key, label) in [(_up, _above), (_down, _below)]) {
        await openOn(tester, kind, _Side.text);

        await _key(tester, key);

        expect(_hasFocusIn(_row(label)), isTrue, reason: '${kind.name} $label');
      }
    }
  });

  for (final kind in _Kind.values) {
    for (final direction in TextDirection.values) {
      testWidgets(
        'keyboard and focus: the arrow toward the other side moves there and '
        'back, ${kind.name}, ${direction.name}',
        (tester) async {
          final (toText, toControl) = _arrowsOf(kind, direction);
          await open(tester, [selection(kind)], direction: direction);
          _expectFocusOn(_Side.control);

          await _key(tester, toText);
          _expectFocusOn(_Side.text);

          await _key(tester, toControl);
          _expectFocusOn(_Side.control);
        },
      );
    }
  }

  testWidgets('keyboard and focus: an arrow with no side toward it leaves '
      'focus on its side', (tester) async {
    for (final kind in _Kind.values) {
      final (toText, toControl) = _arrowsOf(kind);
      for (final (side, away) in [
        (_Side.control, toControl),
        (_Side.text, toText),
      ]) {
        await openOn(tester, kind, side);

        await _key(tester, away);

        _expectFocusOn(side, reason: kind.name);
        expect(controller.isOpen, isTrue, reason: kind.name);
      }
    }
  });

  testWidgets('keyboard and focus: in a submenu, the arrow that goes back '
      'crosses to a side first, then closes it', (tester) async {
    for (final (kind, start, other) in [
      (_Kind.checkbox, _Side.text, _Side.control),
      (_Kind.toggle, _Side.control, _Side.text),
    ]) {
      await openSubmenu(tester, kind);
      await _goTo(tester, kind, start);

      await _key(tester, _left);
      _expectFocusOn(other, reason: kind.name);

      await _key(tester, _left);
      expect(_row(_split), findsNothing, reason: kind.name);
      expect(_hasFocusIn(_row('Share')), isTrue, reason: kind.name);
    }
  });

  testWidgets('keyboard and focus: in a page of a sheet, the arrow that goes '
      'back crosses to a side first, then leaves the page', (tester) async {
    for (final (kind, start, other) in [
      (_Kind.checkbox, _Side.text, _Side.control),
      (_Kind.toggle, _Side.control, _Side.text),
    ]) {
      await openSubmenu(tester, kind, size: _phone);
      await _goTo(tester, kind, start);

      await _key(tester, _left);
      _expectFocusOn(other, reason: kind.name);

      await _key(tester, _left);
      expect(_row(_split), findsNothing, reason: kind.name);
      expect(_hasFocusIn(_row('Share')), isTrue, reason: kind.name);
      expect(controller.isOpen, isTrue, reason: kind.name);
    }
  });

  testWidgets('keyboard and focus: Enter and Space press the side that holds '
      'focus', (tester) async {
    for (final kind in _Kind.values) {
      for (final side in _Side.values) {
        for (final key in [
          LogicalKeyboardKey.enter,
          LogicalKeyboardKey.space,
        ]) {
          await openOn(tester, kind, side);
          pressed.clear();

          await _key(tester, key);

          final reason = '${kind.name}, ${side.name}, ${key.keyLabel}';
          expect(pressed, [side], reason: reason);
          expect(
            controller.isOpen,
            side == _Side.control && kind != _Kind.radio,
            reason: reason,
          );
        }
      }
    }
  });

  testWidgets('keyboard and focus: Tab from either side goes where it goes '
      'from a whole row', (tester) async {
    for (final side in _Side.values) {
      for (final (isBackward, next) in [
        (false, _afterKey),
        (true, _triggerKey),
      ]) {
        final reason = '${side.name}, backward $isBackward';
        await openOn(tester, _Kind.checkbox, side);
        await _pressTab(tester, isBackward: isBackward);
        expect(controller.isOpen, isFalse, reason: reason);
        expect(_hasFocusIn(find.byKey(next)), isTrue, reason: reason);

        await openOn(tester, _Kind.checkbox, side, size: _phone);
        await _pressTab(tester, isBackward: isBackward);
        expect(controller.isOpen, isTrue, reason: 'sheet, $reason');
        expect(_hasFocusIn(_handle), isTrue, reason: 'sheet, $reason');
      }
    }
  });

  for (final side in _Side.values) {
    testWidgets('keyboard and focus: a Tab back into a sheet list lands on the '
        'control of the row that held focus on its ${side.name} side', (
      tester,
    ) async {
      for (final isBackward in [false, true]) {
        await openOn(tester, _Kind.checkbox, side, size: _phone);
        await _pressTab(tester);
        expect(_hasFocusIn(_handle), isTrue);

        await _pressTab(tester, isBackward: isBackward);

        _expectFocusOn(_Side.control, reason: 'backward $isBackward');
      }
    });
  }

  testWidgets('keyboard and focus: a held arrow back in a submenu crosses to '
      'the other side, then closes it', (tester) async {
    await openSubmenu(tester, _Kind.checkbox);
    await _goTo(tester, _Kind.checkbox, _Side.text);

    await tester.sendKeyDownEvent(_left);
    await tester.pumpAndSettle();
    _expectFocusOn(_Side.control);

    await tester.sendKeyRepeatEvent(_left);
    await tester.pumpAndSettle();
    await tester.sendKeyUpEvent(_left);

    expect(_row(_split), findsNothing);
    expect(_hasFocusIn(_row('Share')), isTrue);
  });

  testWidgets('keyboard and focus: a disabled and a loading split row are '
      'passed over', (tester) async {
    for (final kind in _Kind.values) {
      for (final (name, blocked) in [
        ('disabled', selection(kind, disabled: true)),
        ('loading', selection(kind, loading: true)),
      ]) {
        await open(tester, between(selection(kind)));
        rows.value = between(blocked);
        await tester.pump();

        for (final (key, label) in [(_down, _below), (_up, _above)]) {
          await tester.sendKeyEvent(key);
          await tester.pump();

          expect(
            _hasFocusIn(_row(label)),
            isTrue,
            reason: '$name ${kind.name}, to $label',
          );
        }
        // Stops the skeletons, which move without end.
        rows.value = const [];
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('keyboard and focus: the ring draws around the focused side '
      'alone', (tester) async {
    for (final kind in _Kind.values) {
      for (final (side, other) in [
        (_Side.control, _Side.text),
        (_Side.text, _Side.control),
      ]) {
        await openOn(tester, kind, side);

        expect(_hasRing(tester, side), isTrue, reason: kind.name);
        expect(_hasRing(tester, other), isFalse, reason: kind.name);
      }
    }
  });

  testWidgets('a pointer that rests on a side focuses that side with no ring, '
      'and a key draws the ring again', (tester) async {
    final (toText, toControl) = _arrowsOf(_Kind.checkbox);
    final mouse = await _mouse(tester);
    for (final (side, other, toOther) in [
      (_Side.control, _Side.text, toText),
      (_Side.text, _Side.control, toControl),
    ]) {
      await mouse.moveTo(Offset.zero);
      await open(tester, between(selection(_Kind.checkbox)));
      await _key(tester, _down);
      await _key(tester, _up);

      await _rest(tester, mouse, _sideOf(side));
      _expectFocusOn(side);
      expect(_hasRing(tester, side), isFalse, reason: side.name);
      expect(_hasRing(tester, other), isFalse, reason: side.name);

      // The pointer still rests on the side focus leaves.
      await _key(tester, toOther);
      _expectFocusOn(other);
      expect(_hasRing(tester, other), isTrue, reason: side.name);
      expect(_hasRing(tester, side), isFalse, reason: side.name);
    }
  });

  testWidgets('a pointer that passes over a side moves no focus', (
    tester,
  ) async {
    final mouse = await _mouse(tester);
    await open(tester, between(selection(_Kind.checkbox)));

    for (final side in _Side.values) {
      await mouse.moveTo(tester.getCenter(_sideOf(side)));
      await tester.pump(menuHoverRest ~/ 2);
    }
    await mouse.moveTo(Offset.zero);
    await tester.pump(menuHoverRest);
    await tester.pumpAndSettle();

    expect(_hasFocusIn(_row(_above)), isTrue);
  });

  testWidgets(
    'focus stays on the row when its content callback comes or goes',
    (tester) async {
      for (final kind in _Kind.values) {
        for (final (from, wasSplit) in [
          (_Side.control, false),
          (_Side.control, true),
          (_Side.text, true),
        ]) {
          final reason = '${kind.name}, split $wasSplit, ${from.name}';
          await open(tester, between(selection(kind, isSplit: wasSplit)));
          await _key(tester, _down);
          if (from == _Side.text) await _goTo(tester, kind, from);

          rows.value = between(selection(kind, isSplit: !wasSplit));
          await tester.pumpAndSettle();

          // The whole row is the surface around its control.
          _expectFocusOn(_Side.control, reason: reason);
          await _key(tester, _down);
          expect(_hasFocusIn(_row(_below)), isTrue, reason: reason);
        }
      }
    },
  );

  testWidgets('a row the pointer focused draws no ring when its content '
      'callback goes', (tester) async {
    final mouse = await _mouse(tester);
    await open(tester, between(selection(_Kind.checkbox)));
    await _key(tester, _down);
    await _key(tester, _up);
    await _rest(tester, mouse, _sideOf(_Side.text));

    rows.value = between(selection(_Kind.checkbox, isSplit: false));
    await tester.pumpAndSettle();

    _expectFocusOn(_Side.control);
    expect(_hasRing(tester, _Side.control), isFalse);
  });

  testWidgets('a pointer rest cut short by the text side leaving moves no '
      'focus, then or once the side is back', (tester) async {
    final mouse = await _mouse(tester);
    await open(tester, between(selection(_Kind.checkbox)));
    await mouse.moveTo(tester.getCenter(_sideOf(_Side.text)));
    await tester.pump(menuHoverRest ~/ 2);

    rows.value = between(selection(_Kind.checkbox, isSplit: false));
    await tester.pump();
    await tester.pump(menuHoverRest);
    rows.value = between(selection(_Kind.checkbox));
    await tester.pumpAndSettle();

    expect(_hasFocusIn(_row(_above)), isTrue);
  });

  for (final (name, disabled) in [('disabled', true), ('loading', false)]) {
    testWidgets('a pointer rest on a row that turns $name before it ends moves '
        'no focus once the row is usable again, and a key still draws its '
        'ring', (tester) async {
      final mouse = await _mouse(tester);
      for (final isSplit in [false, true]) {
        final usable = between(selection(_Kind.checkbox, isSplit: isSplit));
        await mouse.moveTo(Offset.zero);
        await open(tester, usable);
        await mouse.moveTo(tester.getCenter(_sideOf(_Side.text)));
        await tester.pump(menuHoverRest ~/ 2);

        rows.value = between(
          selection(
            _Kind.checkbox,
            isSplit: isSplit,
            disabled: disabled,
            loading: !disabled,
          ),
        );
        await tester.pump();
        await tester.pump(menuHoverRest);
        rows.value = usable;
        await tester.pumpAndSettle();

        final reason = 'split $isSplit';
        expect(_hasFocusIn(_row(_above)), isTrue, reason: reason);
        await _key(tester, _down);
        _expectFocusOn(_Side.control, reason: reason);
        expect(_hasRing(tester, _Side.control), isTrue, reason: reason);
      }
    });
  }

  testWidgets('a pointer that was still while the row became split moves focus '
      'to the side it then moves on', (tester) async {
    final mouse = await _mouse(tester);
    for (final side in _Side.values) {
      await mouse.moveTo(Offset.zero);
      await open(tester, between(selection(_Kind.checkbox)));
      final place = tester.getCenter(_sideOf(side));
      controller.close();
      await tester.pumpAndSettle();
      await mouse.moveTo(place);

      await open(tester, between(selection(_Kind.checkbox, isSplit: false)));
      rows.value = between(selection(_Kind.checkbox));
      await tester.pumpAndSettle();
      expect(_hasFocusIn(_row(_above)), isTrue, reason: side.name);

      await mouse.moveBy(const Offset(1, 0));
      await tester.pump(menuHoverRest);
      await tester.pumpAndSettle();

      _expectFocusOn(side, reason: side.name);
    }
  });

  testWidgets('Down Arrow reaches a split row a lazy list has not built yet', (
    tester,
  ) async {
    const count = 60;
    await open(
      tester,
      [
        for (var i = 0; i < count; i++)
          StratumMenuItem.action(label: 'Row $i', disabled: i > 0),
        selection(_Kind.checkbox),
        const StratumMenuItem.action(label: _below),
      ],
      size: _phone,
      isLazy: true,
    );
    expect(_row(_split), findsNothing);

    await _key(tester, _down);
    _expectFocusOn(_Side.control);

    await _key(tester, _right);
    await _key(tester, _down);
    expect(_hasFocusIn(_row(_below)), isTrue);
  });
}
