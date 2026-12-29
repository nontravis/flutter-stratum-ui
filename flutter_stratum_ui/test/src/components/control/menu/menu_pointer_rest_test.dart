import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kSecondaryMouseButton;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart'
    show ModalPageHeaderScope;
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _box = Size(1280, 800);
const _phone = Size(390, 844);

/// A window low enough for a list to scroll.
const _low = Size(400, 300);

/// A place outside every menu.
const _away = Offset(700, 700);

/// A time shorter than the pointer's rest.
const _quick = Duration(milliseconds: 50);

/// A time well past the pointer's rest.
const _long = Duration(seconds: 1);

const _submenu = [
  StratumMenuItem.action(label: 'Mail'),
  StratumMenuItem.action(label: 'Chat'),
];
const _cut = StratumMenuItem.action(label: 'Cut');
const _paste = StratumMenuItem.action(label: 'Paste');
const _share = StratumMenuItem.action(label: 'Share', submenu: _submenu);
const _plainShare = StratumMenuItem.action(label: 'Share');
const _more = StratumMenuItem.action(
  label: 'More',
  submenu: [StratumMenuItem.action(label: 'Print')],
);

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

int get _openMenus => find.byType(MenuList).evaluate().length;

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

bool _isFieldFocused(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

/// Pumps frame by frame for [duration], as a loading row never settles and a
/// timer that ends between two far frames would meet a tree out of date.
Future<void> _pumpFor(WidgetTester tester, Duration duration) async {
  const frame = Duration(milliseconds: 10);
  for (var past = Duration.zero; past < duration; past += frame) {
    await tester.pump(frame);
  }
}

Future<TestGesture> _pointer(
  WidgetTester tester, {
  PointerDeviceKind kind = PointerDeviceKind.mouse,
  int? buttons,
  Offset at = Offset.zero,
}) async {
  final pointer = buttons == null
      ? await tester.createGesture(kind: kind)
      : await tester.createGesture(kind: kind, buttons: buttons);
  await pointer.addPointer(location: at);
  addTearDown(pointer.removePointer);
  return pointer;
}

void main() {
  late StratumOverlayController controller;
  late ValueNotifier<List<StratumMenuItem>> rows;

  setUp(() {
    controller = StratumOverlayController();
    rows = ValueNotifier(const []);
    addTearDown(controller.dispose);
    addTearDown(rows.dispose);
  });

  /// Opens a menu of [items] in a window of [size]: anchored at the tablet size
  /// or above, in a sheet below it. Focus lands on the first row.
  Future<void> open(
    WidgetTester tester,
    List<StratumMenuItem> items, {
    Size size = _box,
    bool isLazy = false,
    TargetPlatform platform = TargetPlatform.macOS,
  }) async {
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    rows.value = items;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: ModalPageHeaderScope(
            builder: buildModalPageHeader,
            child: child!,
          ),
        ),
        home: Align(
          alignment: Alignment.topLeft,
          child: ValueListenableBuilder(
            valueListenable: rows,
            builder: (context, live, _) => StratumPopupMenu(
              triggerLabel: 'Edit',
              items: live,
              controller: controller,
              matchesTriggerWidth: isLazy,
              child: StratumInkWell(
                onTap: () {},
                child: const SizedBox(width: 240, height: 48),
              ),
            ),
          ),
        ),
      ),
    );
    controller.open();
    await _pumpFor(tester, _long);
    expect(
      find.byType(ModalLayout),
      size == _box ? findsNothing : findsOneWidget,
    );
  }

  for (final (kind, share) in const [
    ('an action row', _share),
    (
      'a group heading',
      StratumMenuItem.groupHeading('Share', submenu: _submenu),
    ),
  ]) {
    group('a click on $kind with a submenu', () {
      for (final (place, size) in [
        ('anchored', _box),
        ('in a sheet', _phone),
      ]) {
        for (final after in const [0, 100, 199]) {
          testWidgets(
            'keyboard and focus: $after ms after the pointer arrives, '
            'it leaves focus in the submenu, $place',
            (tester) async {
              await open(tester, [_cut, share, _paste], size: size);
              final mouse = await _pointer(tester);
              final center = tester.getCenter(_row('Share'));
              await mouse.moveTo(center);
              await tester.pump(Duration(milliseconds: after));

              await mouse.down(center);
              await mouse.up();
              await _pumpFor(tester, _long);
              expect(_hasFocusIn(_row('Mail')), isTrue);

              await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
              await tester.pumpAndSettle();
              expect(_hasFocusIn(_row('Chat')), isTrue);
            },
          );
        }
      }

      testWidgets('keyboard and focus: on a row that opened under a still '
          'pointer, it leaves focus in the submenu as the pointer then moves '
          'on the row', (tester) async {
        await open(tester, [_cut, share, _paste]);
        final center = tester.getCenter(_row('Share'));
        controller.close();
        await tester.pumpAndSettle();
        final mouse = await _pointer(tester, at: center);
        controller.open();
        await tester.pumpAndSettle();

        await mouse.down(center);
        await mouse.up();
        await _pumpFor(tester, _quick);
        await mouse.moveBy(const Offset(1, 0));
        await _pumpFor(tester, _long);

        expect(_openMenus, 2);
        expect(_hasFocusIn(_row('Mail')), isTrue);
      });

      testWidgets('keyboard and focus: the pointer that comes back to it from '
          'the submenu takes focus, and the arrow keys move from it', (
        tester,
      ) async {
        await open(tester, [_cut, share, _paste]);
        final mouse = await _pointer(tester);
        for (final label in ['Share', 'Mail', 'Share']) {
          await mouse.moveTo(tester.getCenter(_row(label)));
          await _pumpFor(tester, _long);
          expect(_hasFocusIn(_row(label)), isTrue, reason: label);
        }

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_row('Paste')), isTrue);
      });

      testWidgets('keyboard and focus: a press dragged off it before release '
          'does nothing', (tester) async {
        await open(tester, [_cut, share, _paste]);
        final mouse = await _pointer(tester);
        final center = tester.getCenter(_row('Share'));
        await mouse.moveTo(center);
        await _pumpFor(tester, _quick);

        await mouse.down(center);
        await _pumpFor(tester, _quick);
        await mouse.moveTo(_away);
        await mouse.up();
        await _pumpFor(tester, _long);

        expect(_openMenus, 1);
        expect(_hasFocusIn(_row('Cut')), isTrue);
      });

      testWidgets('a right click on it leaves the hover to open the submenu', (
        tester,
      ) async {
        await open(tester, [_cut, share, _paste]);
        final mouse = await _pointer(tester, buttons: kSecondaryMouseButton);
        final center = tester.getCenter(_row('Share'));
        await mouse.moveTo(center);
        await _pumpFor(tester, _quick);

        await mouse.down(center);
        await mouse.up();
        await _pumpFor(tester, _long);

        expect(_openMenus, 2);
        expect(_hasFocusIn(_row('Share')), isTrue);
      });
    });
  }

  group('focus in the submenu of a row', () {
    testWidgets('keyboard and focus: goes to the row when the pointer comes '
        'back from two submenus down', (tester) async {
      await open(tester, const [
        _cut,
        StratumMenuItem.action(label: 'Share', submenu: [_more]),
        _paste,
      ]);
      final mouse = await _pointer(tester);
      for (final label in ['Share', 'More', 'Print', 'Share']) {
        await mouse.moveTo(tester.getCenter(_row(label)));
        await _pumpFor(tester, _long);
        expect(_hasFocusIn(_row(label)), isTrue, reason: label);
      }

      expect(_openMenus, 2);
    });

    testWidgets('keyboard and focus: goes to the row when a key opened the '
        'submenu and the pointer then arrives from outside', (tester) async {
      await open(tester, const [_cut, _share, _paste]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _pumpFor(tester, _long);
      expect(_hasFocusIn(_row('Mail')), isTrue);

      final mouse = await _pointer(tester);
      await mouse.moveTo(tester.getCenter(_row('Share')));
      await _pumpFor(tester, _long);

      expect(_hasFocusIn(_row('Share')), isTrue);
    });

    testWidgets('keyboard and focus: goes to the row when the pointer clicked '
        'it, left for the submenu, and comes back', (tester) async {
      await open(tester, const [_cut, _share, _paste]);
      final mouse = await _pointer(tester);
      final center = tester.getCenter(_row('Share'));
      await mouse.moveTo(center);
      await _pumpFor(tester, _quick);
      await mouse.down(center);
      await mouse.up();
      await _pumpFor(tester, _long);
      await mouse.moveTo(tester.getCenter(_row('Chat')));
      await _pumpFor(tester, _long);
      expect(_hasFocusIn(_row('Chat')), isTrue);

      await mouse.moveTo(center);
      await _pumpFor(tester, _long);

      expect(_openMenus, 2);
      expect(_hasFocusIn(_row('Share')), isTrue);
    });

    testWidgets('keyboard and focus: goes to the row when the focused row of '
        'the submenu is disabled after the pointer came back', (tester) async {
      await open(tester, const [_cut, _share, _paste]);
      final mouse = await _pointer(tester);
      for (final label in ['Share', 'Mail']) {
        await mouse.moveTo(tester.getCenter(_row(label)));
        await _pumpFor(tester, _long);
      }
      expect(_hasFocusIn(_row('Mail')), isTrue);
      await mouse.moveTo(tester.getCenter(_row('Share')));
      await _pumpFor(tester, _quick);

      rows.value = const [
        _cut,
        StratumMenuItem.action(
          label: 'Share',
          submenu: [
            StratumMenuItem.action(label: 'Mail', disabled: true),
            StratumMenuItem.action(label: 'Chat'),
          ],
        ),
        _paste,
      ];
      await _pumpFor(tester, _long);

      expect(_hasFocusIn(_row('Share')), isTrue);
    });

    testWidgets('keyboard and focus: goes to the row once the pointer moves on '
        'it, when the row kept its more button and lost its submenu', (
      tester,
    ) async {
      StratumMenuItem share({required bool hasSubmenu}) =>
          StratumMenuItem.action(
            label: 'Share',
            submenu: hasSubmenu ? _submenu : null,
            morePopover: const Text('Details'),
            moreButtonLabel: 'More about Share',
          );
      await open(tester, [_cut, share(hasSubmenu: true), _paste]);
      final mouse = await _pointer(tester);
      final label = tester.getCenter(find.text('Share'));
      await mouse.moveTo(label);
      await _pumpFor(tester, _quick);
      await mouse.down(label);
      await mouse.up();
      await _pumpFor(tester, _long);
      expect(_hasFocusIn(_row('Mail')), isTrue);
      rows.value = [_cut, share(hasSubmenu: false), _paste];
      await _pumpFor(tester, _long);
      expect(_hasFocusIn(_row('Cut')), isTrue);

      await mouse.moveBy(const Offset(1, 0));
      await _pumpFor(tester, _long);

      expect(_hasFocusIn(_row('Share')), isTrue);
    });

    testWidgets('keyboard and focus: stays when the pointer clicked the row, a '
        'key moved focus, and the pointer then moves on the row', (
      tester,
    ) async {
      await open(tester, const [_cut, _share, _paste]);
      final mouse = await _pointer(tester);
      final center = tester.getCenter(_row('Share'));
      await mouse.moveTo(center);
      await _pumpFor(tester, _quick);
      await mouse.down(center);
      await mouse.up();
      await _pumpFor(tester, _long);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await mouse.moveBy(const Offset(1, 0));
      await _pumpFor(tester, _long);

      expect(_hasFocusIn(_row('Chat')), isTrue);
    });

    testWidgets('keyboard and focus: stays when a key opened the submenu of a '
        'row that opened under a still pointer, and the pointer then moves on '
        'the row', (tester) async {
      await open(tester, const [_cut, _share, _paste]);
      final center = tester.getCenter(_row('Share'));
      controller.close();
      await tester.pumpAndSettle();
      final mouse = await _pointer(tester, at: center);
      controller.open();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _pumpFor(tester, _long);
      expect(_hasFocusIn(_row('Mail')), isTrue);

      await mouse.moveBy(const Offset(1, 0));
      await _pumpFor(tester, _long);

      expect(_hasFocusIn(_row('Mail')), isTrue);
    });
  });

  group('a key pressed while the pointer rests on a row', () {
    for (final (kind, share, menusAfterMove) in const [
      ('a plain row', _plainShare, 1),
      ('a submenu row', _share, 2),
    ]) {
      for (final (name, key) in [
        ('Down Arrow', LogicalKeyboardKey.arrowDown),
        ('a typed letter', LogicalKeyboardKey.keyP),
      ]) {
        testWidgets('keyboard and focus: $name keeps focus where it put it '
            'until the pointer moves, on $kind', (tester) async {
          await open(tester, [_cut, _paste, share]);
          final mouse = await _pointer(tester);
          await mouse.moveTo(tester.getCenter(_row('Share')));
          await _pumpFor(tester, _quick);

          await tester.sendKeyEvent(key);
          await _pumpFor(tester, _long);
          expect(_hasFocusIn(_row('Paste')), isTrue);
          expect(_openMenus, 1);

          await mouse.moveBy(const Offset(1, 0));
          await _pumpFor(tester, _long);
          expect(_hasFocusIn(_row('Share')), isTrue);
          expect(_openMenus, menusAfterMove);
        });
      }
    }

    for (final (place, size, menusAfterMove) in [
      ('anchored', _box, 2),
      ('in a sheet', _phone, 1),
    ]) {
      testWidgets('keyboard and focus: Esc right after a quick click keeps the '
          'submenu closed until the pointer moves, $place', (tester) async {
        await open(tester, const [_cut, _share, _paste], size: size);
        final mouse = await _pointer(tester);
        final center = tester.getCenter(_row('Share'));
        await mouse.moveTo(center);
        await _pumpFor(tester, _quick);
        await mouse.down(center);
        await mouse.up();
        await _pumpFor(tester, _quick);
        expect(_row('Mail'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await _pumpFor(tester, _long);
        expect(_row('Mail'), findsNothing);
        expect(_hasFocusIn(_row('Share')), isTrue);

        await mouse.moveBy(const Offset(1, 0));
        await _pumpFor(tester, _long);
        expect(_openMenus, menusAfterMove);
        expect(_hasFocusIn(_row('Share')), isTrue);
      });
    }

    testWidgets('keyboard and focus: a letter that filters the rows leaves '
        'focus in the text field until the pointer moves', (tester) async {
      const field = StratumMenuItem.textField(semanticLabel: 'Search');
      await open(tester, const [field, _cut, _plainShare, _paste]);
      await tester.showKeyboard(find.byType(EditableText));
      await tester.pumpAndSettle();
      expect(_isFieldFocused(tester), isTrue);
      final mouse = await _pointer(tester);
      await mouse.moveTo(tester.getCenter(_row('Share')));
      await _pumpFor(tester, _quick);

      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      rows.value = const [field, _cut, _plainShare];
      await _pumpFor(tester, _long);
      expect(_isFieldFocused(tester), isTrue);

      await mouse.moveBy(const Offset(1, 0));
      await _pumpFor(tester, _long);
      expect(_hasFocusIn(_row('Share')), isTrue);
    });

    testWidgets('keyboard and focus: Down Arrow keeps focus where it put it '
        'when a held button moved the pointer onto the row in the same frame', (
      tester,
    ) async {
      await open(tester, const [_cut, _paste, _plainShare]);
      final mouse = await _pointer(tester);
      final cut = tester.getCenter(_row('Cut'));
      await mouse.moveTo(cut);
      await mouse.down(cut);
      await _pumpFor(tester, _quick);

      await mouse.moveTo(tester.getCenter(_row('Share')));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await _pumpFor(tester, _long);

      expect(_hasFocusIn(_row('Paste')), isTrue);
      await mouse.up();
      await _pumpFor(tester, _long);
    });

    testWidgets('keyboard and focus: the repeat of a held key ends the rest '
        'that began while it was held', (tester) async {
      await open(tester, const [_cut, _paste, _more, _share]);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
      final mouse = await _pointer(tester);
      await mouse.moveTo(tester.getCenter(_row('Share')));
      await _pumpFor(tester, _quick);

      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
      await _pumpFor(tester, _long);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);

      expect(_openMenus, 1);
      expect(_hasFocusIn(_row('More')), isTrue);
    });

    for (final key in [
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.altLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      testWidgets('${key.keyLabel} alone leaves the rest to open the submenu', (
        tester,
      ) async {
        await open(tester, const [_cut, _share]);
        final mouse = await _pointer(tester);
        await mouse.moveTo(tester.getCenter(_row('Share')));
        await _pumpFor(tester, _quick);

        await tester.sendKeyEvent(key);
        await _pumpFor(tester, _long);

        expect(_openMenus, 2);
      });
    }
  });

  testWidgets('a key released during the rest leaves it to move focus', (
    tester,
  ) async {
    await open(tester, const [_cut, _paste, _plainShare]);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    final mouse = await _pointer(tester);
    await mouse.moveTo(tester.getCenter(_row('Share')));
    await _pumpFor(tester, _quick);

    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    await _pumpFor(tester, _long);

    expect(_hasFocusIn(_row('Share')), isTrue);
  });

  testWidgets('keyboard and focus: an event of a pointer that has not moved '
      'since the menu opened under it moves no focus', (tester) async {
    await open(tester, const [_cut, _plainShare]);
    final center = tester.getCenter(_row('Share'));
    controller.close();
    await tester.pumpAndSettle();
    final mouse = await _pointer(tester, at: center);
    controller.open();
    await tester.pumpAndSettle();

    await mouse.moveTo(center);
    await _pumpFor(tester, _long);

    expect(_hasFocusIn(_row('Cut')), isTrue);
  });

  testWidgets('keyboard and focus: a key pressed after the rest ended lets the '
      'next move of the pointer on the row take focus back', (tester) async {
    await open(tester, const [_cut, _plainShare]);
    final mouse = await _pointer(tester);
    await mouse.moveTo(tester.getCenter(_row('Share')));
    await _pumpFor(tester, _long);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await _pumpFor(tester, _long);
    expect(_hasFocusIn(_row('Cut')), isTrue);

    await mouse.moveBy(const Offset(1, 0));
    await _pumpFor(tester, _long);

    expect(_hasFocusIn(_row('Share')), isTrue);
  });

  testWidgets('a rest on one row of a submenu, then on the next, moves focus '
      'each time', (tester) async {
    await open(tester, const [_cut, _share]);
    final mouse = await _pointer(tester);

    for (final label in ['Share', 'Mail', 'Chat']) {
      await mouse.moveTo(tester.getCenter(_row(label)));
      await _pumpFor(tester, _long);

      expect(_hasFocusIn(_row(label)), isTrue, reason: label);
    }
  });

  testWidgets('a rest that ends as the list scrolls, before the next frame, '
      'moves focus to its row', (tester) async {
    await open(tester, [
      for (var i = 0; i < 20; i++) StratumMenuItem.action(label: 'Row $i'),
    ], size: _low);
    final mouse = await _pointer(tester);
    await mouse.moveTo(tester.getCenter(_row('Row 2')));
    await tester.pump(menuHoverRest ~/ 2);

    tester
        .state<ScrollableState>(
          find
              .ancestor(of: _row('Row 2'), matching: find.byType(Scrollable))
              .first,
        )
        .position
        .jumpTo(1);
    await tester.pump(menuHoverRest);

    expect(tester.takeException(), isNull);
    await _pumpFor(tester, _long);
    expect(_hasFocusIn(_row('Row 2')), isTrue);
  });

  testWidgets('keyboard and focus: a pointer that leaves its row as the rest '
      'ends, before the next frame, only passes over the next row', (
    tester,
  ) async {
    await open(tester, const [_cut, _paste, _plainShare]);
    final mouse = await _pointer(tester);
    await mouse.moveTo(tester.getCenter(_row('Share')));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.binding.delayed(menuHoverRest);

    await mouse.moveTo(tester.getCenter(_row('Paste')));
    await _pumpFor(tester, _quick);
    await mouse.moveTo(_away);
    await _pumpFor(tester, _long);

    expect(_hasFocusIn(_row('Cut')), isTrue);
  });

  testWidgets('a pen that rests on a row moves focus to it', (tester) async {
    await open(tester, const [_cut, _paste]);
    final pen = await _pointer(tester, kind: PointerDeviceKind.stylus);

    await pen.moveTo(tester.getCenter(_row('Paste')));
    await _pumpFor(tester, _long);

    expect(_hasFocusIn(_row('Paste')), isTrue);
  });

  testWidgets('a pen lifted off a row it rested on moves focus there again '
      'once it comes back', (tester) async {
    await open(tester, const [_cut, _plainShare]);
    final share = tester.getCenter(_row('Share'));
    final pen = await tester.createGesture(kind: PointerDeviceKind.stylus);
    await pen.addPointer(location: share);
    await _pumpFor(tester, _long);
    expect(_hasFocusIn(_row('Share')), isTrue);
    await pen.removePointer();
    final mouse = await _pointer(tester);
    await mouse.moveTo(tester.getCenter(_row('Cut')));
    await _pumpFor(tester, _long);
    expect(_hasFocusIn(_row('Cut')), isTrue);

    await pen.addPointer(location: share + const Offset(1, 0));
    addTearDown(pen.removePointer);
    await _pumpFor(tester, _long);

    expect(_hasFocusIn(_row('Share')), isTrue);
  });

  testWidgets('a pointer removed during its rest moves no focus, though its '
      'row is built again', (tester) async {
    await open(tester, const [_cut, _plainShare], isLazy: true);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(_row('Share')));
    await _pumpFor(tester, _quick);

    await mouse.removePointer();
    rows.value = const [_cut, _plainShare, _paste];
    await _pumpFor(tester, _long);

    expect(_hasFocusIn(_row('Cut')), isTrue);
  });

  for (final isLazy in [false, true]) {
    group('a rest of the pointer in ${isLazy ? 'a lazy' : 'a plain'} list', () {
      /// Moves the pointer onto 'Share' in a menu of [before], shows [after]
      /// before the rest ends, and waits past it.
      Future<void> changeDuringRest(
        WidgetTester tester, {
        required List<StratumMenuItem> before,
        required List<StratumMenuItem> after,
      }) async {
        await open(tester, before, isLazy: isLazy);
        expect(_hasFocusIn(_row('Cut')), isTrue);
        final mouse = await _pointer(tester);
        await mouse.moveTo(tester.getCenter(_row('Share')));
        await _pumpFor(tester, _quick);

        rows.value = after;
        await _pumpFor(tester, _long);
      }

      for (final (change, last, lastAfter)
          in const <(String, StratumMenuItem, List<StratumMenuItem>)>[
            ('another row goes', _paste, []),
            (
              'a loading row becomes a result',
              StratumMenuItem.action(label: 'Loading', loading: true),
              [StratumMenuItem.action(label: 'Result')],
            ),
          ]) {
        testWidgets('moves focus to a plain row when $change', (tester) async {
          await changeDuringRest(
            tester,
            before: [_cut, _plainShare, last],
            after: [_cut, _plainShare, ...lastAfter],
          );

          expect(_hasFocusIn(_row('Share')), isTrue);
        });

        testWidgets('opens the submenu of its row when $change', (
          tester,
        ) async {
          await changeDuringRest(
            tester,
            before: [_cut, _share, last],
            after: [_cut, _share, ...lastAfter],
          );

          expect(_openMenus, 2);
          expect(_hasFocusIn(_row('Share')), isTrue);
        });
      }

      for (final (change, before, after) in const [
        (
          'a row above goes',
          [_cut, _paste, _share, _more],
          [_cut, _share, _more],
        ),
        (
          'a row above comes',
          [_cut, _share, _more],
          [_cut, _paste, _share, _more],
        ),
      ]) {
        testWidgets('keyboard and focus: moves no focus to its row once that '
            'slid out from under the pointer, as $change', (tester) async {
          await changeDuringRest(tester, before: before, after: after);

          expect(_openMenus, 1);
          expect(_hasFocusIn(_row('Cut')), isTrue);
        });
      }
    });
  }

  for (final (kind, rowOf)
      in <(String, StratumMenuItem Function({required bool disabled}))>[
        (
          'a plain row',
          ({required disabled}) =>
              StratumMenuItem.action(label: 'Share', disabled: disabled),
        ),
        (
          'a submenu row',
          ({required disabled}) => StratumMenuItem.action(
            label: 'Share',
            submenu: _submenu,
            disabled: disabled,
          ),
        ),
      ]) {
    testWidgets('keyboard and focus: $kind disabled during the rest of the '
        'pointer, then enabled after the pointer left, takes no focus', (
      tester,
    ) async {
      await open(tester, [_cut, rowOf(disabled: false)]);
      final mouse = await _pointer(tester);
      await mouse.moveTo(tester.getCenter(_row('Share')));
      await _pumpFor(tester, _quick);

      rows.value = [_cut, rowOf(disabled: true)];
      await _pumpFor(tester, _quick);
      await mouse.moveTo(_away);
      await tester.pump();
      rows.value = [_cut, rowOf(disabled: false)];
      await _pumpFor(tester, _long);

      expect(_openMenus, 1);
      expect(_hasFocusIn(_row('Cut')), isTrue);
    });
  }

  testWidgets('keyboard and focus: a row disabled and enabled again under a '
      'still pointer that rested there takes focus once the pointer moves', (
    tester,
  ) async {
    await open(tester, const [_cut, _plainShare]);
    final mouse = await _pointer(tester);
    await mouse.moveTo(tester.getCenter(_row('Share')));
    await _pumpFor(tester, _long);
    rows.value = const [
      _cut,
      StratumMenuItem.action(label: 'Share', disabled: true),
    ];
    await _pumpFor(tester, _long);
    rows.value = const [_cut, _plainShare];
    await _pumpFor(tester, _long);
    expect(_hasFocusIn(_row('Cut')), isTrue);

    await mouse.moveBy(const Offset(1, 0));
    await _pumpFor(tester, _long);

    expect(_hasFocusIn(_row('Share')), isTrue);
  });

  testWidgets('the rest of a pointer goes on when a second pointer crosses '
      'another row', (tester) async {
    await open(tester, const [_cut, _share, _paste]);
    final mouse = await _pointer(tester);
    final pen = await _pointer(tester, kind: PointerDeviceKind.stylus);
    await mouse.moveTo(tester.getCenter(_row('Share')));
    await _pumpFor(tester, _quick);

    await pen.moveTo(tester.getCenter(_row('Paste')));
    await _pumpFor(tester, _quick);
    await pen.moveTo(_away);
    await _pumpFor(tester, _long);

    expect(_openMenus, 2);
    expect(_hasFocusIn(_row('Share')), isTrue);
  });

  testWidgets('the rest of a pointer goes on when a second pointer leaves '
      'another row', (tester) async {
    await open(tester, const [_cut, _plainShare, _paste]);
    final pen = await _pointer(tester, kind: PointerDeviceKind.stylus);
    final mouse = await _pointer(tester);
    await pen.moveTo(tester.getCenter(_row('Paste')));
    await mouse.moveTo(tester.getCenter(_row('Share')));
    await _pumpFor(tester, _quick);

    await pen.moveTo(_away);
    await _pumpFor(tester, _long);

    expect(_hasFocusIn(_row('Share')), isTrue);
  });

  group('the text field of a menu', () {
    final items = [
      const StratumMenuItem.textField(semanticLabel: 'Search'),
      StratumMenuItem.checkbox(label: 'Pin', value: false, onChanged: (_) {}),
      _share,
      for (var i = 0; i < 20; i++) StratumMenuItem.action(label: 'Row $i'),
    ];

    Future<void> openAndType(
      WidgetTester tester, {
      required Size size,
      required TargetPlatform platform,
    }) async {
      await open(tester, items, size: size, platform: platform);
      await tester.enterText(find.byType(EditableText), 'a');
      await tester.pumpAndSettle();
      expect(_isFieldFocused(tester), isTrue);
    }

    void expectTyping(WidgetTester tester) {
      expect(_openMenus, 1);
      expect(_isFieldFocused(tester), isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
    }

    /// Goes down on 'Share' with [pointer] and scrolls the list by a drag.
    Future<void> dragOnShare(WidgetTester tester, TestGesture pointer) async {
      final before = tester.getTopLeft(_row('Share')).dy;
      await pointer.down(tester.getCenter(_row('Share')));
      await tester.pump();
      for (var i = 0; i < 6; i++) {
        await pointer.moveBy(const Offset(0, -20));
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(tester.getTopLeft(_row('Share')).dy, lessThan(before - 40));
      await pointer.up();
      await _pumpFor(tester, _long);
    }

    for (final (place, size) in [('anchored', _box), ('in a sheet', _phone)]) {
      testWidgets(
        'keyboard and focus: keeps focus and the keyboard on a finger '
        'tap on a checkbox row, $place',
        (tester) async {
          await openAndType(
            tester,
            size: size,
            platform: TargetPlatform.android,
          );

          await tester.tap(_row('Pin'));
          await _pumpFor(tester, _long);

          expectTyping(tester);
        },
      );
    }

    testWidgets('keyboard and focus: keeps focus and the keyboard as a pen '
        'hovers over a row, then drags to scroll', (tester) async {
      await openAndType(tester, size: _low, platform: TargetPlatform.android);
      final pen = await _pointer(tester, kind: PointerDeviceKind.stylus);
      await pen.moveTo(tester.getCenter(_row('Share')));
      await _pumpFor(tester, _quick);

      await dragOnShare(tester, pen);

      expectTyping(tester);
    });

    testWidgets('keyboard and focus: keeps focus and the keyboard as a finger '
        'drags to scroll while a mouse hovers over the row', (tester) async {
      await openAndType(tester, size: _low, platform: TargetPlatform.windows);
      final mouse = await _pointer(tester);
      await mouse.moveTo(tester.getCenter(_row('Share')));
      await _pumpFor(tester, _quick);

      await dragOnShare(tester, await tester.createGesture());

      expectTyping(tester);
    });
  });
}
