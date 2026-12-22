import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/popup_menu.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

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
