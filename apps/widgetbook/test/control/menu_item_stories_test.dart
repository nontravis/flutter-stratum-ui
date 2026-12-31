import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/menu_item.stories.dart';
import 'package:stratum_ui_widgetbook/control/menu_item_knobs.dart';
import 'package:stratum_ui_widgetbook/kit/callback_report.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_catalog_path.dart';
import '../support/open_story.dart';
import '../support/press_shortcut.dart';

final _page = MenuItemRowComponent;
final _catalog = [_page];

bool _isLoading(StratumMenuItem item) => switch (item) {
  StratumMenuItemCheckbox(:final loading) ||
  StratumMenuItemRadio(:final loading) ||
  StratumMenuItemToggle(:final loading) => loading,
  _ => false,
};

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
        StratumMenuItemGroupHeading(
          :final badge,
          :final lead,
          :final submenu,
        ) =>
          (badge, lead, submenu != null, false),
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

  testWidgets('the Variants story shows a split checkbox, radio, and toggle '
      'at each size, disabled, and loading', (tester) async {
    await openStory<MenuItemRow>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );
    final split = tester
        .widgetList<MenuItemRow>(find.byType(MenuItemRow))
        .where((row) => MenuItemRow.isSplit(row.item))
        .toList();
    final kinds = [
      StratumMenuItemCheckbox,
      StratumMenuItemRadio,
      StratumMenuItemToggle,
    ];

    expect(
      [
        for (final row in split)
          (row.item.runtimeType, row.size, row.disabled, _isLoading(row.item)),
      ],
      unorderedEquals([
        for (final kind in kinds) ...[
          for (final size in const [
            WidgetSize.small,
            WidgetSize.medium,
            WidgetSize.large,
          ])
            (kind, size, false, false),
          (kind, WidgetSize.large, true, false),
          (kind, WidgetSize.large, false, true),
        ],
      ]),
    );
    for (final row in split) {
      final (lead, description) = switch (row.item) {
        StratumMenuItemCheckbox(:final lead, :final description) ||
        StratumMenuItemRadio(:final lead, :final description) ||
        StratumMenuItemToggle(
          :final lead,
          :final description,
        ) => (lead, description),
        _ => (null, null),
      };
      expect(lead, isNotNull, reason: '${row.item}');
      expect(description, isNotNull, reason: '${row.item}');
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground splits a row by its knob and reports a press of '
      'the text', (tester) async {
    await openStory<MenuItemRow>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await pickKnob(tester, 'item', MenuRowKind.checkbox.name);
    bool isSplit() => MenuItemRow.isSplit(
      tester.widget<MenuItemRow>(find.byType(MenuItemRow)).item,
    );
    expect(isSplit(), isFalse);

    await pickKnob(tester, 'split', 'true');
    expect(isSplit(), isTrue);
    await tester.tap(
      find.descendant(
        of: find.byType(MenuItemRow),
        matching: find.text('Menu item'),
      ),
    );
    await tester.pump();

    expect(find.text('onContentPressed called'), findsOneWidget);
    expect(find.text('onChanged called'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a Variants cell of a Figma variant names it and its node id, '
      'and one of another combination says Figma has none', (tester) async {
    await openStory<MenuItemRow>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );
    final captions = [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        if (text.data case final data? when data.contains(' · ')) data,
    ];
    final figma = captions.where((caption) => caption.startsWith('type='));

    expect(
      figma,
      containsAll([
        'type=ACTION, size=LARGE, state=NORMAL · 55834:83872',
        'type=TEXT_FIELD, size=SMALL, state=NORMAL · 55839:87692',
        'type=GROUP_HEADING, size=MEDIUM, state=NORMAL · 55839:86060',
        'type=SLOT, size=MEDIUM, state=DISABLED · 55838:88526',
        'type=TOGGLE, size=SMALL, state=LOADING · 4116:13455',
        'type=RADIO, size=MEDIUM, state=NORMAL · 55838:86533',
        'type=ACTION, size=LARGE, state=HOVERED · 55838:84072',
        'type=CHECKBOX, size=SMALL, state=PRESSED · 55839:85112',
      ]),
    );
    expect(
      {for (final caption in figma) caption.split(' · ')[1]},
      hasLength(96),
      reason:
          'nine kinds, six hovered, pressed, and disabled, and five loading, '
          'at three sizes',
    );
    expect(figma, everyElement(matches(RegExp(r' · \d+:\d+$'))));
    expect(captions, contains('small, more button · no Figma variant'));
    expect(
      captions,
      hasLength(tester.widgetList(find.byType(MenuItemRow)).length),
      reason: 'every cell has one of the two captions',
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a hovered and a pressed Variants cell draw their own look with '
      'no pointer, and a pressed control row draws on', (tester) async {
    await openStory<MenuItemRow>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );
    final rows = tester.widgetList<MenuItemRow>(find.byType(MenuItemRow));

    for (final state in const [
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ]) {
      // ignore: invalid_use_of_internal_member, the cell sets the forced state.
      final forced = rows.where((row) => row.forcedState == state);
      expect(forced, hasLength(18), reason: state.name);
      expect(
        {
          for (final row in forced)
            if (row.item
                case StratumMenuItemCheckbox(:final value) ||
                    StratumMenuItemRadio(:final value) ||
                    StratumMenuItemToggle(:final value))
              value,
        },
        {state == FullWidgetState.pressed},
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground reports the hover call of the row', (
    tester,
  ) async {
    await openStory<MenuItemRow>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(find.text('onHover called'), findsNothing);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(MenuItemRow)));
    await tester.pump();

    expect(find.text('onHover called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground reports a press on a row with a submenu', (
    tester,
  ) async {
    await openStory<MenuItemRow>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await pickKnob(tester, 'showSubmenu', 'true');

    await tester.tap(find.byType(MenuItemRow));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground reports both calls of a press on a checkbox, a '
      'radio, and a toggle row', (tester) async {
    await openStory<MenuItemRow>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    for (final kind in const [
      MenuRowKind.checkbox,
      MenuRowKind.radio,
      MenuRowKind.toggle,
    ]) {
      await pickKnob(tester, 'item', kind.name);
      await tester.tap(find.byType(MenuItemRow));
      await tester.pump();

      expect(find.text('onChanged called'), findsOneWidget, reason: kind.name);
      expect(find.text('onPressed called'), findsOneWidget, reason: kind.name);

      // A new list for the next kind, so an old report proves nothing.
      CallbackReport.report(
        tester.element(find.byType(MenuItemRow)),
        'next kind',
      );
      await tester.pump();
      expect(find.text('onChanged called'), findsNothing);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground reports a change of a text field by onChanged', (
    tester,
  ) async {
    await openStory<MenuItemRow>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await pickKnob(tester, 'item', MenuRowKind.textField.name);
    expect(find.text('onChanged called'), findsNothing);
    await tester.enterText(
      find.descendant(
        of: find.byType(MenuItemRow),
        matching: find.byType(EditableText),
      ),
      'a',
    );
    await tester.pump();
    expect(find.text('onChanged called'), findsOneWidget);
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

  testWidgets(
    'the Playground reports the keys of the row, and a press of it by '
    'its own name',
    (tester) async {
      await openStory<MenuItemRow>(
        tester,
        '${_page.fullPath}/${StoryNames.playground}',
        catalog: _catalog,
      );

      await pressShortcut(tester, LogicalKeyboardKey.keyC);
      expect(find.text('copy shortcut called'), findsOneWidget);
      expect(find.text('onPressed called'), findsNothing);

      await tester.tap(find.byType(MenuItemRow));
      await tester.pump();
      expect(find.text('onPressed called'), findsOneWidget);
      expect(find.text('copy shortcut called'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final (language, copied, pasted, paste) in const [
    ('en', 'Copied "Budget plan"', 'Pasted "Budget plan"', 'Paste'),
    ('th', 'คัดลอก "แผนงบประมาณ" แล้ว', 'วาง "แผนงบประมาณ" แล้ว', 'วาง'),
  ]) {
    testWidgets('the editor scene says what the keys and a press of a row did: '
        '$language', (tester) async {
      await openScenario<MenuItemRow>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        'Editor - editing commands with their shortcuts',
        toolbar: {
          'locale': {'name': language},
        },
        catalog: _catalog,
      );
      final row = find.text(paste);

      await pressShortcut(tester, LogicalKeyboardKey.keyC);
      expect(find.text(copied), findsOneWidget);

      await tester.tap(row);
      await tester.pump();
      expect(find.text(pasted), findsOneWidget);
      expect(find.text(copied), findsNothing);

      await pressShortcut(tester, LogicalKeyboardKey.keyC);
      expect(find.text(copied), findsOneWidget, reason: 'after a press');
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the usage code names what the shortcut does, and the live '
      'sample says it ran', (tester) async {
    await openCatalogPath(tester, '${_page.fullPath}/Docs', catalog: _catalog);

    final usage = tester.widget<UsageBox>(find.byType(UsageBox)).usage;
    expect(usage.code, contains('onInvoked: copySelection'));
    expect(usage.code, isNot(contains('_copyShortcut')));
    expect(find.text('copySelection called'), findsNothing);

    await pressShortcut(tester, LogicalKeyboardKey.keyC);

    expect(find.text('copySelection called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
