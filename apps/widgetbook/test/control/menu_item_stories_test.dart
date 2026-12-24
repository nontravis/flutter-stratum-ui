import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/menu_item.stories.dart';
import 'package:stratum_ui_widgetbook/control/menu_item_knobs.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

final _page = MenuItemRowComponent;
final _catalog = [_page];

void main() {
  testWidgets('the Variants cells of each kind show the parts the design shows '
      'by default', (tester) async {
    await openStory<MenuItemRow>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );
    // One section per kind comes first, with a cell per size.
    final items = tester
        .widgetList<MenuItemRow>(find.byType(MenuItemRow))
        .map((row) => row.item)
        .take(MenuRowKind.values.length * 3)
        .toList();

    var checked = 0;
    for (final item in items) {
      final parts = switch (item) {
        StratumMenuItemAction(
          :final badge,
          :final lead,
          :final shortcut,
          :final submenu,
        ) =>
          (badge, lead, shortcut != null && submenu != null, false),
        StratumMenuItemCheckbox(
          :final badge,
          :final lead,
          :final shortcut,
          :final value,
        ) ||
        StratumMenuItemRadio(
          :final badge,
          :final lead,
          :final shortcut,
          :final value,
        ) ||
        StratumMenuItemToggle(
          :final badge,
          :final lead,
          :final shortcut,
          :final value,
        ) => (badge, lead, shortcut != null, value),
        StratumMenuItemGroupHeading(:final badge, :final lead) => (
          badge,
          lead,
          true,
          false,
        ),
        _ => null,
      };
      if (parts == null) continue;
      final (badge, lead, hasEndParts, isOn) = parts;

      expect(badge, isA<StratumMenuItemBadgeText>(), reason: '$item');
      expect(lead, isNull, reason: '$item');
      expect(hasEndParts, isTrue, reason: '$item');
      expect(isOn, isFalse, reason: '$item');
      checked++;
    }

    expect(checked, 18, reason: 'six kinds at three sizes');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story shows a checked checkbox, radio, and toggle '
      'row, enabled and disabled', (tester) async {
    await openStory<MenuItemRow>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );
    final checked = {
      for (final row in tester.widgetList<MenuItemRow>(
        find.byType(MenuItemRow),
      ))
        if (row.item
            case StratumMenuItemCheckbox(value: true) ||
                StratumMenuItemRadio(value: true) ||
                StratumMenuItemToggle(value: true))
          (row.item.runtimeType, row.disabled),
    };

    expect(checked, hasLength(6));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground starts a radio cleared, and the value knob sets '
      'and clears it', (tester) async {
    await openStory<MenuItemRow>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await pickKnob(tester, 'item', MenuRowKind.radio.name);
    bool isChecked() {
      final row = tester.widget<MenuItemRow>(find.byType(MenuItemRow));
      return (row.item as StratumMenuItemRadio).value;
    }

    expect(isChecked(), isFalse);

    await tester.tap(find.byType(MenuItemRow));
    await tester.pump();
    expect(isChecked(), isTrue);

    await pickKnob(tester, 'value', 'true');
    expect(isChecked(), isTrue);
    await pickKnob(tester, 'value', 'false');

    expect(isChecked(), isFalse);
    await tester.pumpWidget(const SizedBox());
  });
}
