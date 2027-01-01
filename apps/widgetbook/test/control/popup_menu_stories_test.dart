import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_presentation.dart'
    show MenuSheet;
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/horizontal_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/popup_menu.stories.dart';
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../feedback/gallery_support.dart';
import '../support/open_story.dart';
import '../support/own_face.dart';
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

void main() {
  // Figma draws in Inter; the test font draws every glyph one em wide and
  // makes the sample rows wider than Figma's.
  drawFaceAs(
    'Inter',
    family: 'InterPopupMenu',
    files: ['../example/assets/google_fonts/inter/Inter-Regular.ttf'],
  );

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
      ('style=FLOAT, size=LARGE · 40002273:365243', ModalLayoutStyle.float),
      (
        'style=BOTTOM_SHEET, size=LARGE · 40002273:366830',
        ModalLayoutStyle.bottomSheet,
      ),
    ].indexed) {
      final sheet = find.byType(MenuSheet).at(index);
      expect(find.text(caption), findsOneWidget);
      expect(tester.getSize(sheet).width, 380, reason: caption);
      expect(ModalLayoutScope.maybeOf(tester.element(sheet))?.style, type);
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

  testWidgets('the Example story draws the Figma examples in order, each an '
      'open menu 280 px wide with its own name', (tester) async {
    await openGallery<StratumHorizontalSlider>(tester, _page);

    expect(captionsOf(tester), [
      'A wallet account',
      'Switch to another project',
      'Filter flights by time',
      'Filter by label',
      'Edit a slide',
      'A team workspace',
      'Choose which alerts to get',
      'Show or hide a calendar',
    ]);
    final menus = tester.widgetList<MenuList>(find.byType(MenuList)).toList();
    expect(
      [for (final menu in menus) menu.semanticLabel],
      [
        'Wallet account',
        'Projects',
        'Flight times',
        'Labels',
        'Slide actions',
        'Workspace',
        'Alert settings',
        'Calendars',
      ],
    );
    for (var i = 0; i < menus.length; i++) {
      expect(tester.getSize(find.byType(MenuList).at(i)).width, 280);
    }
    expect(
      tester.getSize(find.widgetWithText(StratumButton, 'Book a demo')).width,
      240,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a checkbox, a radio, and a toggle of a gallery menu change, '
      'and a row with nothing to do reports its press', (tester) async {
    await openGallery<StratumHorizontalSlider>(tester, _page);

    for (final (label, before) in const [
      ('Core', false),
      ('API', true),
      ('Admin', false),
      ('Search', true),
      ('Renderer', false),
      ('Redesign', false),
    ]) {
      expect(_valueOf(tester, label), before, reason: label);
    }
    await press(tester, find.text('Core'));
    expect(_valueOf(tester, 'Core'), isTrue);

    expect(_valueOf(tester, 'August 26'), isTrue);
    await press(tester, find.text('August 27'));
    expect(_valueOf(tester, 'August 26'), isFalse);
    expect(_valueOf(tester, 'August 27'), isTrue);

    for (final (label, before) in const [
      ('Security alerts', false),
      ('Birthdays', false),
      ('Dark mode', false),
    ]) {
      expect(_valueOf(tester, label), before, reason: label);
    }
    await press(
      tester,
      find.descendant(
        of: _row('Security alerts'),
        matching: find.byType(StratumToggle),
      ),
    );
    expect(_valueOf(tester, 'Security alerts'), isTrue);
    await press(tester, find.text('Dark mode'));
    expect(_valueOf(tester, 'Dark mode'), isTrue);

    await press(tester, find.text('Security alerts'));
    expect(find.text('Security alerts called'), findsOneWidget);
    await press(tester, find.text('View all projects'));
    expect(find.text('View all projects called'), findsOneWidget);
    await press(tester, find.text('Book a demo'));
    expect(find.text('Book a demo called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('both flight sliders stand at 30 and 70 percent and move', (
    tester,
  ) async {
    await openGallery<StratumHorizontalSlider>(tester, _page);
    final sliders = find.byType(StratumHorizontalSlider);
    (double, double) positions(int index) {
      final slider = tester.widget<StratumHorizontalSlider>(sliders.at(index));
      final span = slider.maximum - slider.minimum;
      return (
        (slider.startValue! - slider.minimum) / span,
        (slider.endValue! - slider.minimum) / span,
      );
    }

    for (var i = 0; i < 2; i++) {
      expect(positions(i).$1, closeTo(0.3, 0.001), reason: '$i');
      expect(positions(i).$2, closeTo(0.7, 0.001), reason: '$i');
    }
    for (var i = 0; i < 2; i++) {
      final before = positions(i);
      await tester.ensureVisible(sliders.at(i));
      await tester.pump();
      await tester.tapAt(tester.getCenter(sliders.at(i)) + const Offset(0, 14));
      await tester.pump(const Duration(seconds: 1));

      expect(positions(i), isNot(before), reason: '$i');
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the submenu row of the team workspace opens', (tester) async {
    await openGallery<StratumHorizontalSlider>(tester, _page);

    await press(tester, find.text('Members & guests'));

    expect(find.text('Invite people'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Dark mode toggle of the team workspace is on in the dark '
      'theme', (tester) async {
    await openScenario<StratumHorizontalSlider>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      toolbar: const {
        'locale': {'name': 'en'},
        'theme': {'name': 'default · Dark'},
      },
      catalog: _catalog,
    );

    expect(_valueOf(tester, 'Dark mode'), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the slide commands run by their own keys and by a press of '
      'their row, and Paste waits for a Cut or a Copy', (tester) async {
    await openGallery<StratumHorizontalSlider>(tester, _page);

    Future<void> control(LogicalKeyboardKey key) => pressShortcut(tester, key);
    await control(LogicalKeyboardKey.keyV);
    expect(find.text('Paste called'), findsNothing);

    for (final (key, name) in [
      (LogicalKeyboardKey.keyM, 'New slide'),
      (LogicalKeyboardKey.keyX, 'Cut'),
      (LogicalKeyboardKey.keyC, 'Copy'),
      (LogicalKeyboardKey.keyV, 'Paste'),
      (LogicalKeyboardKey.keyD, 'Duplicate'),
    ]) {
      await control(key);
      expect(find.text('$name called'), findsOneWidget, reason: name);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(find.text('Delete called'), findsOneWidget);

    await press(tester, find.text('Skip slide'));
    expect(find.text('Skip slide called'), findsOneWidget);
    await press(tester, find.text('New slide'));
    expect(find.text('New slide called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no slide key runs while the reader types in the search field or '
      'works in another example', (tester) async {
    await openGallery<StratumHorizontalSlider>(tester, _page);

    Future<void> pressAll() async {
      for (final key in [
        LogicalKeyboardKey.keyM,
        LogicalKeyboardKey.keyX,
        LogicalKeyboardKey.keyC,
        LogicalKeyboardKey.keyV,
        LogicalKeyboardKey.keyD,
      ]) {
        await pressShortcut(tester, key);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();
    }

    // The catalog around the gallery has a search field of its own.
    await press(
      tester,
      find.descendant(
        of: find.byType(ExampleGallery),
        matching: find.byType(EditableText),
      ),
    );
    await pressAll();
    expect(find.textContaining('called'), findsNothing);

    Focus.of(tester.element(find.text('Help'))).requestFocus();
    await tester.pump();
    await pressAll();
    expect(find.textContaining('called'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Tab leaves a gallery menu for the next one and Shift and Tab '
      'comes back, while arrow keys stay inside', (tester) async {
    await openGallery<StratumHorizontalSlider>(tester, _page);
    final menus = find.byType(MenuList);
    Focus.of(tester.element(find.text('Disconnect'))).requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_hasFocusIn(menus.at(0)), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_hasFocusIn(menus.at(1)), isTrue);

    await _shiftTab(tester);
    expect(_hasFocusIn(_row('Disconnect')), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Tab leaves an open menu of the Variants story and Shift and Tab '
      'comes back', (tester) async {
    await openStory<StratumPopupMenu>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      toolbar: const {
        'locale': {'name': 'en'},
      },
      catalog: _catalog,
    );
    final menu = find.byType(MenuList).first;
    final label = find.descendant(of: menu, matching: find.text('Menu item 4'));
    Focus.of(tester.element(label)).requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_hasFocusIn(menu), isFalse);

    await _shiftTab(tester);
    expect(
      _hasFocusIn(find.ancestor(of: label, matching: find.byType(MenuItemRow))),
      isTrue,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a typed text filters the labels, a text that matches none says '
      'so, and Delete filters clears the checks', (tester) async {
    await openGallery<StratumHorizontalSlider>(tester, _page);
    final field = find.descendant(
      of: find.byType(MenuList).at(3),
      matching: find.byType(EditableText),
    );
    await press(tester, field);

    await tester.enterText(field, 'RE');
    await tester.pump();
    for (final label in const ['Core', 'Renderer', 'Redesign']) {
      expect(_row(label), findsOneWidget, reason: label);
    }
    for (final label in const ['API', 'Admin', 'Search']) {
      expect(_row(label), findsNothing, reason: label);
    }
    expect(find.text('No matching label'), findsNothing);

    await tester.enterText(field, 'zzz');
    await tester.pump();
    expect(_row('Core'), findsNothing);
    expect(find.text('No matching label'), findsOneWidget);

    await tester.enterText(field, '');
    await tester.pump();
    await press(tester, find.text('Delete filters'));
    for (final label in const ['API', 'Search']) {
      expect(_valueOf(tester, label), isFalse, reason: label);
    }
    expect(find.text('Delete filters called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}

/// Presses Tab with Shift held.
Future<void> _shiftTab(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump();
}

/// The row of a gallery menu labelled [label].
Finder _row(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(MenuItemRow));

/// The checked or on state of the row labelled [label].
bool _valueOf(WidgetTester tester, String label) =>
    switch (tester.widget<MenuItemRow>(_row(label)).item) {
      StratumMenuItemCheckbox(:final value) ||
      StratumMenuItemRadio(:final value) ||
      StratumMenuItemToggle(:final value) => value,
      final item => throw StateError('$item holds no value'),
    };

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
