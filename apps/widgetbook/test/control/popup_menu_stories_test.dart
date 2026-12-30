import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_presentation.dart'
    show MenuSheet;
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/popup_menu.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';
import '../support/press_shortcut.dart';

final _catalog = <Component>[StratumPopupMenuComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Popup menu',
);

/// Pumps past the sheet's slide; the preset's loading row never settles.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

/// Loads Inter, the font Figma draws in, since the test font draws every glyph
/// one em wide and makes the sample rows wider than Figma's.
Future<void> _loadInter() {
  final loader = FontLoader('Inter')
    ..addFont(
      Future(
        () => ByteData.sublistView(
          File('../example/assets/google_fonts/inter/Inter-Regular.ttf')
              .readAsBytesSync(),
        ),
      ),
    );
  return loader.load();
}

void main() {
  setUpAll(_loadInter);

  testWidgets('each size cell of the Variants story draws the rows and the '
      'width of the Figma variant its caption names', (tester) async {
    await openStory<StratumPopupMenu>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      toolbar: const {
        'locale': {'name': 'en'},
      },
      catalog: _catalog,
    );

    for (final (index, (caption, width)) in const [
      ('style=POPUP, size=SMALL · 55839:95188', 160.0),
      ('style=POPUP, size=MEDIUM · 55839:94578', 180.0),
      ('style=POPUP, size=LARGE · 55839:94023', 200.0),
    ].indexed) {
      final menu = find.byType(MenuList).at(index);
      expect(find.text(caption), findsOneWidget);
      expect(tester.getSize(menu).width, width, reason: caption);
      expect(
        [
          for (final row in tester.widgetList<MenuItemRow>(
            find.descendant(of: menu, matching: find.byType(MenuItemRow)),
          ))
            (row.item as StratumMenuItemAction).label,
        ],
        ['Menu item 1', 'Menu item 2', 'Menu item 3', 'Menu item 4'],
      );
    }
    expect(find.text('three rows loading · no Figma variant'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('each sheet cell of the Variants story draws the menu in the '
      'sheet of the Figma variant its caption names', (tester) async {
    await openStory<StratumPopupMenu>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      toolbar: const {
        'locale': {'name': 'en'},
      },
      catalog: _catalog,
    );

    for (final (index, (caption, type)) in const [
      ('style=FLOAT, size=LARGE · 40002273:365243', ModalLayoutType.floating),
      (
        'style=BOTTOM_SHEET, size=LARGE · 40002273:366830',
        ModalLayoutType.bottomSheet,
      ),
    ].indexed) {
      final sheet = find.byType(MenuSheet).at(index);
      expect(find.text(caption), findsOneWidget);
      expect(tester.getSize(sheet).width, 380, reason: caption);
      expect(ModalLayoutScope.maybeOf(tester.element(sheet))?.type, type);
      for (final text in const [
        'Popover heading',
        'Menu item 1',
        'Menu item 2',
        'Menu item 3',
        'Menu item 4',
      ]) {
        expect(
          find.descendant(of: sheet, matching: find.text(text)),
          findsOneWidget,
          reason: '$caption: $text',
        );
      }
      expect(
        tester
            .getSize(
              find
                  .descendant(of: sheet, matching: find.byType(MenuItemRow))
                  .first,
            )
            .height,
        48,
      );
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Popup menu Playground offers Split settings, whose rows are '
      'split, and reports a press of the text', (tester) async {
    await openStory<StratumPopupMenu>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      toolbar: const {
        'locale': {'name': 'en'},
      },
      catalog: _catalog,
    );
    await pickKnob(tester, 'items', 'Split settings');

    await tester.tap(find.byType(StratumPopupMenu));
    await _settle(tester);

    final items = [
      for (final row in tester.widgetList<MenuItemRow>(
        find.byType(MenuItemRow),
      ))
        row.item,
    ];
    expect(
      [for (final item in items) (item.runtimeType, MenuItemRow.isSplit(item))],
      [
        (StratumMenuItemToggle, true),
        (StratumMenuItemCheckbox, true),
        (StratumMenuItemRadio, true),
        (StratumMenuItemAction, false),
      ],
    );

    await tester.tap(find.text('Dark mode'));
    await _settle(tester);

    expect(find.text('onContentPressed called'), findsOneWidget);
    expect(find.text('onChanged called'), findsNothing);
    expect(find.byType(MenuItemRow), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a menu with a submenu row opens in a sheet on a phone, its '
      'submenu as a page of that sheet', (tester) async {
    await openStory<StratumPopupMenu>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      toolbar: const {
        'viewport': {'name': 'mobile'},
      },
      catalog: _catalog,
    );
    await pickKnob(tester, 'items', 'Submenu and loading row');

    await tester.tap(find.byType(StratumPopupMenu));
    await _settle(tester);

    expect(find.byType(ModalLayout), findsOneWidget);

    await tester.tap(find.text('Recent'));
    await _settle(tester);

    expect(find.byType(ModalLayout), findsOneWidget);
    expect(find.text('Monthly report'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _settle(tester);

    expect(find.byType(ModalLayout), findsOneWidget);
    expect(find.text('Recent'), findsOneWidget);
    expect(find.text('Monthly report'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a menu sheet on a phone takes focus on its first row and moves '
      'it by Down Arrow', (tester) async {
    await openStory<StratumPopupMenu>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      toolbar: const {
        'viewport': {'name': 'mobile'},
      },
      catalog: _catalog,
    );

    await tester.tap(find.byType(StratumPopupMenu));
    await _settle(tester);

    expect(find.byType(ModalLayout), findsOneWidget);
    final rows = find.descendant(
      of: find.byType(ModalLayout),
      matching: find.byType(MenuItemRow),
    );
    expect(_hasFocusIn(rows.at(0)), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();

    expect(_hasFocusIn(rows.at(1)), isTrue);
    expect(_hasFocusIn(rows.at(0)), isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground reports the keys of the copy and the paste row, '
      'and a press of the row by its own name', (tester) async {
    await openStory<StratumPopupMenu>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      toolbar: const {
        'locale': {'name': 'en'},
      },
      catalog: _catalog,
    );
    final copied = find.text('copy shortcut called');
    final pasted = find.text('paste shortcut called');

    await pressShortcut(tester, LogicalKeyboardKey.keyC);
    expect(copied, findsOneWidget, reason: 'closed');
    await pressShortcut(tester, LogicalKeyboardKey.keyV);
    expect(pasted, findsOneWidget);
    expect(copied, findsNothing);

    await tester.tap(find.byType(StratumPopupMenu));
    await _settle(tester);
    await pressShortcut(tester, LogicalKeyboardKey.keyC);
    expect(find.byType(MenuItemRow), findsNothing);
    expect(copied, findsOneWidget, reason: 'open');

    await pressShortcut(tester, LogicalKeyboardKey.keyV);
    await pressShortcut(tester, LogicalKeyboardKey.keyC);
    expect(copied, findsOneWidget, reason: 'after it closed');
    expect(pasted, findsNothing);

    await tester.tap(find.byType(StratumPopupMenu));
    await _settle(tester);
    await tester.tap(find.text('Copy'));
    await _settle(tester);
    expect(find.text('onPressed called'), findsOneWidget);
    expect(copied, findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (language, copied, pasted, copy) in const [
    ('en', 'Copied "Budget plan"', 'Pasted "Budget plan"', 'Copy'),
    ('th', 'คัดลอก "แผนงบประมาณ" แล้ว', 'วาง "แผนงบประมาณ" แล้ว', 'คัดลอก'),
  ]) {
    testWidgets('the editor scene says what the keys and a press of a row did: '
        '$language', (tester) async {
      await openScenario<StratumPopupMenu>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        'Editor - edit commands with their shortcuts',
        toolbar: {
          'locale': {'name': language},
        },
        catalog: _catalog,
      );
      final trigger = find.byType(StratumPopupMenu);

      await pressShortcut(tester, LogicalKeyboardKey.keyC);
      expect(find.text(copied), findsOneWidget, reason: 'closed');
      await pressShortcut(tester, LogicalKeyboardKey.keyV);
      expect(find.text(pasted), findsOneWidget);
      expect(find.text(copied), findsNothing);

      await tester.tap(trigger);
      await _settle(tester);
      await pressShortcut(tester, LogicalKeyboardKey.keyC);
      expect(find.text(copied), findsOneWidget, reason: 'open');

      await pressShortcut(tester, LogicalKeyboardKey.keyV);
      await pressShortcut(tester, LogicalKeyboardKey.keyC);
      expect(find.text(copied), findsOneWidget, reason: 'after it closed');
      await pressShortcut(tester, LogicalKeyboardKey.keyV);

      await tester.tap(trigger);
      await _settle(tester);
      await tester.tap(find.text(copy));
      await _settle(tester);
      expect(find.text(copied), findsOneWidget, reason: 'a press');
      await tester.pumpWidget(const SizedBox());
    });
  }
}

/// Whether primary focus sits on or inside the one widget [target] finds.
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
