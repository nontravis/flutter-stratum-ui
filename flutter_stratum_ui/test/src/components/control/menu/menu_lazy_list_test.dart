import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/late_font_face.dart';

const _triggerKey = Key('trigger');

/// The narrowest a menu of large rows draws.
const _largeMinWidth = 200.0;

/// Rows with a badge, which the list does not measure, so it lays them
/// out one after another and reaches a far row over several frames.
List<StratumMenuItem> _rows(int count) => [
  for (var i = 0; i < count; i++)
    StratumMenuItem.action(
      label: 'Row $i',
      badge: const StratumMenuItemBadge.count(1),
      onPressed: () {},
    ),
];

Widget _app(List<StratumMenuItem> items) => themedHost(
  SizedBox(
    width: 300,
    child: StratumPopupMenu(
      triggerLabel: 'Menu',
      items: items,
      initialFocusIndex: 300,
      matchesTriggerWidth: true,
      child: const ColoredBox(
        key: _triggerKey,
        color: Color(0x00000000),
        child: SizedBox(width: 300, height: 40),
      ),
    ),
  ),
);

List<StratumMenuItem> _radios({bool loading = false}) => [
  for (var i = 0; i < 20; i++)
    StratumMenuItem.radio(
      label: 'Row $i',
      value: false,
      loading: loading && i == 7,
      onChanged: (_) {},
    ),
];

ListView get _list =>
    find
            .descendant(
              of: find.byType(MenuList),
              matching: find.byType(ListView),
            )
            .evaluate()
            .single
            .widget
        as ListView;

void main() {
  group('MenuList lazy list', () {
    testWidgets('a list that shrinks while it scrolls to its first row '
        'throws nothing and focuses a row', (tester) async {
      await tester.pumpWidget(_app(_rows(500)));
      await tester.tap(find.byKey(_triggerKey));
      await tester.pump();

      await tester.pumpWidget(_app(_rows(10)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(MenuItemRow), findsWidgets);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'MenuList row');
    });

    testWidgets('a row that starts loading drops the measured heights, and '
        'one that stops brings them back', (tester) async {
      await tester.pumpWidget(_app(_radios()));
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();
      expect(_list.itemExtentBuilder, isNotNull);

      await tester.pumpWidget(_app(_radios(loading: true)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(_list.itemExtentBuilder, isNull);

      await tester.pumpWidget(_app(_radios()));
      await tester.pumpAndSettle();
      expect(_list.itemExtentBuilder, isNotNull);
    });

    for (final (size, width) in const [
      (WidgetSize.large, 200.0),
      (WidgetSize.medium, 180.0),
      (WidgetSize.small, 160.0),
    ]) {
      testWidgets('a ${size.name} list that fits its widest row is at least '
          '${width.round()} px wide', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: StratumPopupMenu(
                triggerLabel: 'Menu',
                items: const [StratumMenuItem.action(label: 'A')],
                size: size,
                fitsWidestRow: true,
                child: const SizedBox(key: _triggerKey, width: 40, height: 40),
              ),
            ),
          ),
        );
        await tester.tap(find.byKey(_triggerKey));
        await tester.pumpAndSettle();

        expect(tester.getSize(find.byType(MenuList)).width, width);
      });
    }

    testWidgets('a list that fits its widest row is as wide as the same '
        'list laid out in full', (tester) async {
      final items = <StratumMenuItem>[
        StratumMenuItem.radio(
          label: 'A radio row with a rather long label to set the width',
          description: 'Short note',
          lead: const StratumIconContent.icon(IconData(0xe001)),
          value: false,
          onChanged: (_) {},
        ),
        StratumMenuItem.checkbox(
          label: 'Short',
          description:
              'A description that is longer than the label of the '
              'widest row of this list by quite a margin',
          value: true,
          onChanged: (_) {},
        ),
        StratumMenuItem.toggle(
          label: 'A toggle row',
          value: false,
          onChanged: (_) {},
        ),
      ];
      Widget app({required bool fits}) => themedHost(
        Align(
          alignment: Alignment.topLeft,
          child: StratumPopupMenu(
            triggerLabel: 'Menu',
            items: items,
            fitsWidestRow: fits,
            child: const SizedBox(key: _triggerKey, width: 40, height: 40),
          ),
        ),
      );

      await tester.pumpWidget(app(fits: false));
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();
      final full = tester.getSize(find.byType(MenuList)).width;
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await tester.pumpWidget(app(fits: true));
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();

      expect(full, greaterThan(_largeMinWidth));
      expect(tester.getSize(find.byType(MenuList)).width, closeTo(full, 0.5));
    });

    testWidgets('a list that fits its widest row keeps that row as wide when '
        'the app-wide scrollbar look grows the end padding while it is open', (
      tester,
    ) async {
      Widget app(StratumScrollbarLook look) => themedHost(
        Align(
          alignment: Alignment.topLeft,
          child: StratumComponentDefaults(
            styles: const {},
            parts: {StratumScrollbar: StratumScrollbarStyle(look: look)},
            child: StratumPopupMenu(
              triggerLabel: 'Menu',
              items: [
                StratumMenuItem.action(
                  label: 'The label of a row wider than the least menu',
                  onPressed: () {},
                ),
              ],
              fitsWidestRow: true,
              child: const SizedBox(key: _triggerKey, width: 40, height: 40),
            ),
          ),
        ),
      );
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(app(StratumScrollbarLook.custom));
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();
      final menu = tester.getSize(find.byType(MenuList)).width;
      final row = tester.getSize(find.byType(MenuItemRow)).width;
      expect(menu, greaterThan(_largeMinWidth));

      await tester.pumpWidget(app(StratumScrollbarLook.windows));
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(MenuItemRow)).width, row);
      expect(tester.getSize(find.byType(MenuList)).width, greaterThan(menu));
    });

    testWidgets('an open list that fits its widest row follows the width '
        'its text draws at once its Google face registers', (tester) async {
      fakeGoogleFaces();
      final theme = centeredGoogleTheme('Late Menu');
      Widget app() => themedHost(
        StratumPopupMenu(
          triggerLabel: 'Menu',
          items: [StratumMenuItem.action(label: 'i' * 40, onPressed: () {})],
          fitsWidestRow: true,
          child: const SizedBox(key: _triggerKey, width: 40, height: 40),
        ),
        theme: theme,
      );
      Future<double> openWidth() async {
        await tester.pumpWidget(app());
        await tester.tap(find.byKey(_triggerKey));
        await tester.pumpAndSettle();
        return tester.getSize(find.byType(MenuList)).width;
      }

      final before = await openWidth();
      await registerRealFace(tester, 'Late Menu patched');
      await tester.pumpAndSettle();
      final after = tester.getSize(find.byType(MenuList)).width;
      await tester.pumpWidget(const SizedBox());

      expect(after, lessThan(before));
      expect(after, await openWidth());
    });

    testWidgets('a menu closed while it scrolls to its first row throws '
        'nothing', (tester) async {
      await tester.pumpWidget(_app(_rows(500)));
      await tester.tap(find.byKey(_triggerKey));
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
