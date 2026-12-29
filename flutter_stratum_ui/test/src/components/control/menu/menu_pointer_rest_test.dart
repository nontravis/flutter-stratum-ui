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
