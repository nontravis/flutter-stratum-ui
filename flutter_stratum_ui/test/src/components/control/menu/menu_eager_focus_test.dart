import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _triggerKey = Key('trigger');

void main() {
  testWidgets('an eager menu whose initial focus row lies past its viewport '
      'opens with that row visible', (tester) async {
    await tester.pumpWidget(
      themedHost(
        StratumPopupMenu(
          triggerLabel: 'Menu',
          initialFocusIndex: 40,
          items: [
            for (var i = 0; i < 60; i++)
              StratumMenuItem.action(label: 'Row $i', onPressed: () {}),
          ],
          child: const SizedBox(key: _triggerKey, width: 120, height: 40),
        ),
      ),
    );

    await tester.tap(find.byKey(_triggerKey));
    await tester.pumpAndSettle();

    final list = tester.getRect(find.byType(MenuList));
    final row = tester.getRect(find.widgetWithText(MenuItemRow, 'Row 40'));
    expect(list.contains(row.center), isTrue);
  });

  testWidgets('Down Arrow past the last visible row of an eager menu scrolls '
      'the focused row into view', (tester) async {
    await tester.pumpWidget(
      themedHost(
        StratumPopupMenu(
          triggerLabel: 'Menu',
          initialFocusIndex: 0,
          items: [
            for (var i = 0; i < 60; i++)
              StratumMenuItem.action(label: 'Row $i', onPressed: () {}),
          ],
          child: const SizedBox(key: _triggerKey, width: 120, height: 40),
        ),
      ),
    );
    await tester.tap(find.byKey(_triggerKey));
    await tester.pumpAndSettle();

    for (var i = 0; i < 30; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }

    final list = tester.getRect(find.byType(MenuList));
    final row = tester.getRect(find.widgetWithText(MenuItemRow, 'Row 30'));
    expect(list.contains(row.center), isTrue);
  });
}
