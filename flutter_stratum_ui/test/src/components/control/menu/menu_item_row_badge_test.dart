import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart'
    show contrastRatio;
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/item_icon_probes.dart';

/// The contrast of the filled red count in the light themes, under 4.5: the
/// design draws that color, so it is kept and pinned.
const _lightCountRatio = 3.81;

/// The kinds of row that take a badge.
enum _Kind { action, checkbox, radio, toggle, heading }

/// The kinds that take a press, so can be disabled or loading.
const List<_Kind> _pressable = [
  _Kind.action,
  _Kind.checkbox,
  _Kind.radio,
  _Kind.toggle,
];

const List<StratumMenuItemBadge> _badges = [
  StratumMenuItemBadge.text('New'),
  StratumMenuItemBadge.count(3),
];

StratumMenuItem _item(
  _Kind kind,
  StratumMenuItemBadge badge, {
  bool disabled = false,
  bool loading = false,
  bool isDestructive = false,
}) => switch (kind) {
  _Kind.action => StratumMenuItem.action(
    label: 'Copy',
    badge: badge,
    disabled: disabled,
    loading: loading,
    isDestructive: isDestructive,
    onPressed: () {},
  ),
  _Kind.checkbox => StratumMenuItem.checkbox(
    label: 'Copy',
    badge: badge,
    value: false,
    disabled: disabled,
    loading: loading,
    onChanged: (_) {},
  ),
  _Kind.radio => StratumMenuItem.radio(
    label: 'Copy',
    badge: badge,
    value: false,
    disabled: disabled,
    loading: loading,
    onChanged: (_) {},
  ),
  _Kind.toggle => StratumMenuItem.toggle(
    label: 'Copy',
    badge: badge,
    value: false,
    disabled: disabled,
    loading: loading,
    onChanged: (_) {},
  ),
  _Kind.heading => StratumMenuItem.groupHeading('Copy', badge: badge),
};

Widget _host(
  StratumMenuItem item, {
  WidgetSize size = WidgetSize.large,
  StratumThemeData? theme,
}) => themedHost(
  theme: theme,
  SizedBox(
    width: 320,
    child: MenuItemRow(item: item, size: size),
  ),
);

/// The badge widget the row draws, a text's or a count's.
Finder _badgeOf(StratumMenuItemBadge badge) => switch (badge) {
  StratumMenuItemBadgeText() => find.byType(StratumBadge),
  StratumMenuItemBadgeCount() => find.byType(StratumCounter),
};

Text _painted(WidgetTester tester, StratumMenuItemBadge badge) => tester.widget(
  find.descendant(of: _badgeOf(badge), matching: find.byType(Text)),
);

/// The fill of the box [badge] paints.
Color _fillOf(WidgetTester tester, StratumMenuItemBadge badge) {
  final boxes = find.descendant(
    of: _badgeOf(badge),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is StyleDecoration &&
          (widget.decoration as StyleDecoration).color != null,
    ),
  );
  final decoration =
      tester.widget<DecoratedBox>(boxes.first).decoration as StyleDecoration;
  return decoration.color!;
}

/// The node the row or heading reads as, named by its label.
SemanticsNode _node(WidgetTester tester) =>
    tester.getSemantics(find.bySemanticsLabel('Copy'));

void main() {
  group('the menu row badge', () {
    for (final kind in _Kind.values) {
      testWidgets('draws a text in a badge and a number in a counter '
          '(${kind.name})', (tester) async {
        const text = StratumMenuItemBadge.text('New');
        await tester.pumpWidget(_host(_item(kind, text)));

        expect(find.byType(StratumBadge), findsOneWidget);
        expect(find.byType(StratumCounter), findsNothing);
        expect(_painted(tester, text).data, text.shownText);
        expect(
          tester.widget<StratumBadge>(find.byType(StratumBadge)).maxLines,
          1,
        );

        for (final count in const [
          StratumMenuItemBadge.count(3),
          StratumMenuItemBadge.count(100),
          StratumMenuItemBadge.count(10, max: 9),
        ]) {
          await tester.pumpWidget(_host(_item(kind, count)));

          expect(find.byType(StratumCounter), findsOneWidget);
          expect(find.byType(StratumBadge), findsNothing);
          expect(_painted(tester, count).data, count.shownText);
        }
      });
    }

    for (final (size, pressable, heading) in const [
      (WidgetSize.large, 20.0, 20.0),
      (WidgetSize.medium, 16.0, 20.0),
      (WidgetSize.small, 16.0, 16.0),
    ]) {
      testWidgets('draws the badge in its look at the height of the row size '
          '(${size.name})', (tester) async {
        for (final kind in _Kind.values) {
          for (final badge in _badges) {
            await tester.pumpWidget(_host(_item(kind, badge), size: size));

            expect(
              tester.getSize(_badgeOf(badge)).height,
              kind == _Kind.heading ? heading : pressable,
              reason: '$kind $badge',
            );
            final widget = tester.widget(_badgeOf(badge));
            if (widget is StratumBadge) {
              expect(widget.variant, StratumBadgeVariant.subtle);
              expect(widget.badgeColor, StratumBadgeColor.black);
            } else {
              widget as StratumCounter;
              expect(widget.variant, StratumCounterVariant.filled);
              expect(widget.badgeColor, StratumBadgeColor.red);
            }
          }
        }
      });
    }

    testWidgets('draws the badge of a destructive action red, a text subtle '
        'and a count filled', (tester) async {
      await tester.pumpWidget(
        _host(_item(_Kind.action, _badges.first, isDestructive: true)),
      );

      final text = tester.widget<StratumBadge>(find.byType(StratumBadge));
      expect(text.variant, StratumBadgeVariant.subtle);
      expect(text.badgeColor, StratumBadgeColor.red);

      await tester.pumpWidget(
        _host(_item(_Kind.action, _badges.last, isDestructive: true)),
      );

      final count = tester.widget<StratumCounter>(find.byType(StratumCounter));
      expect(count.variant, StratumCounterVariant.filled);
      expect(count.badgeColor, StratumBadgeColor.red);
    });

    for (final kind in _Kind.values) {
      testWidgets(
        'screen reader: a row and a heading announce the badge as the node '
        'value and nowhere else (${kind.name})',
        (tester) async {
          final handle = tester.ensureSemantics();
          for (final badge in const [
            StratumMenuItemBadge.text('New'),
            StratumMenuItemBadge.count(100),
          ]) {
            await tester.pumpWidget(_host(_item(kind, badge)));

            expect(_node(tester).value, badge.shownText);
            expect(_node(tester).label, 'Copy');
            expect(find.bySemanticsLabel(badge.shownText), findsNothing);
          }
          handle.dispose();
        },
      );

      testWidgets(
        'a badge that changes on screen draws and reads its new value '
        '(${kind.name})',
        (tester) async {
          final handle = tester.ensureSemantics();
          for (final badge in const [
            StratumMenuItemBadge.count(3),
            StratumMenuItemBadge.count(100),
            StratumMenuItemBadge.text('New'),
          ]) {
            await tester.pumpWidget(_host(_item(kind, badge)));

            expect(_painted(tester, badge).data, badge.shownText);
            expect(_node(tester).value, badge.shownText);
          }
          handle.dispose();
        },
      );
    }

    for (final kind in _pressable) {
      testWidgets(
        'a loading row draws no badge and reads no value (${kind.name})',
        (tester) async {
          final handle = tester.ensureSemantics();
          for (final badge in _badges) {
            await tester.pumpWidget(_host(_item(kind, badge, loading: true)));

            expect(find.byType(StratumBadge), findsNothing);
            expect(find.byType(StratumCounter), findsNothing);
            expect(_node(tester).value, isEmpty);
            var children = 0;
            _node(tester).visitChildren((_) {
              children++;
              return true;
            });
            expect(children, 0);
          }
          handle.dispose();
        },
      );

      testWidgets('dims the badge of a disabled row to half (${kind.name})', (
        tester,
      ) async {
        for (final badge in _badges) {
          await tester.pumpWidget(_host(_item(kind, badge, disabled: true)));

          expect(paintedOpacity(tester, _badgeOf(badge)), 0.5);

          await tester.pumpWidget(_host(_item(kind, badge)));

          expect(paintedOpacity(tester, _badgeOf(badge)), 1);
        }
      });
    }

    testWidgets('contrast in every theme: the badge text over its fill', (
      tester,
    ) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      expect(themes, hasLength(4));
      for (final (index, theme) in themes.indexed) {
        // A count draws the same on a plain and a destructive row, so it is
        // measured once.
        for (final (badge, destructive) in [
          (_badges.first, false),
          (_badges.first, true),
          (_badges.last, false),
        ]) {
          await tester.pumpWidget(
            _host(
              _item(_Kind.action, badge, isDestructive: destructive),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          final popover = StratumTheme.of(
            tester.element(find.byType(MenuItemRow)),
          ).color.background.control.popover;
          final fill = Color.alphaBlend(_fillOf(tester, badge), popover);
          final text = Color.alphaBlend(
            _painted(tester, badge).style!.color!,
            fill,
          );

          final isLight =
              theme == defaultThemeSet.light ||
              theme == defaultThemeSet.highContrastLight;
          expect(
            contrastRatio(text, fill),
            badge is StratumMenuItemBadgeCount && isLight
                ? closeTo(_lightCountRatio, 0.01)
                : greaterThanOrEqualTo(4.5),
            reason:
                'theme $index, ${destructive ? 'destructive' : 'plain'}, '
                '${badge.shownText}',
          );
        }
      }
    });

    for (final badge in _badges) {
      final isText = badge is StratumMenuItemBadgeText;
      testWidgets(
        isText
            ? 'theme look: a text badge fill and text each follow the theme'
            : 'theme look: a count badge fill follows the theme, its text '
                  'does not',
        (tester) async {
          final fills = <Color>[];
          final texts = <Color>[];
          for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
            await tester.pumpWidget(
              _host(_item(_Kind.action, badge), theme: theme),
            );
            await tester.pumpAndSettle();
            fills.add(_fillOf(tester, badge));
            texts.add(_painted(tester, badge).style!.color!);
          }

          expect(fills.first, isNot(fills.last));
          expect(texts.first, isText ? isNot(texts.last) : equals(texts.last));
        },
      );
    }
  });
}
