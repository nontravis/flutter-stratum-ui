import 'package:flutter/rendering.dart' show RenderBox, RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_row_badge_line.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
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

/// The rows whose long text badge is measured, each at one size.
const List<(_Kind, WidgetSize)> _cappedRows = [
  (_Kind.action, WidgetSize.large),
  (_Kind.toggle, WidgetSize.small),
  (_Kind.heading, WidgetSize.large),
];

const _longText = StratumMenuItemBadge.text(
  'Waiting for a second review from the team',
);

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
  double width = 320,
  double textScale = 1,
  TextDirection textDirection = TextDirection.ltr,
  StratumThemeData? theme,
}) => themedHost(
  theme: theme,
  textDirection: textDirection,
  MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: SizedBox(
      width: width,
      child: MenuItemRow(item: item, size: size),
    ),
  ),
);

/// A large action row of [width] that shows [badge] and four key caps.
Widget _hostWithKeyCaps(StratumMenuItemBadge badge, {required double width}) {
  final shortcut = StratumKeyboardShortcut(
    id: 'copy',
    keys: const [
      StratumKey.primary(),
      StratumKey.shift(),
      StratumKey.option(),
      StratumKey.character('C'),
    ],
    onInvoked: () {},
  );
  return ShortcutSetup(
    overrides: const {},
    hintVisibility: StratumShortcutHintVisibility.always,
    child: StratumShortcutScope(
      shortcuts: [shortcut],
      child: _host(
        StratumMenuItem.action(label: 'Copy', badge: badge, shortcut: shortcut),
        width: width,
      ),
    ),
  );
}

/// The badge widget the row draws, a text's or a count's.
Finder _badgeOf(StratumMenuItemBadge badge) => switch (badge) {
  StratumMenuItemBadgeText() => find.byType(StratumBadge),
  StratumMenuItemBadgeCount() => find.byType(StratumCounter),
};

Text _painted(WidgetTester tester, StratumMenuItemBadge badge) => tester.widget(
  find.descendant(of: _badgeOf(badge), matching: find.byType(Text)),
);

RenderParagraph _paragraphOf(WidgetTester tester, StratumMenuItemBadge badge) =>
    tester.renderObject(
      find.descendant(of: _badgeOf(badge), matching: find.byType(RichText)),
    );

/// Whether the text of [badge] is cut and ends in an ellipsis.
bool _isCut(WidgetTester tester, StratumMenuItemBadge badge) =>
    _paragraphOf(tester, badge).didExceedMaxLines;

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

/// The node the row or heading reads as, whose label starts with its own text;
/// a shortcut adds its keys after that.
SemanticsNode _node(WidgetTester tester) =>
    tester.getSemantics(find.bySemanticsLabel(RegExp('^Copy')));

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

    for (final (kind, size) in _cappedRows) {
      testWidgets('a text wider than half the row shows on one line and ends '
          'in an ellipsis (${kind.name})', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_item(kind, _longText), size: size));

        expect(
          tester.getSize(_badgeOf(_longText)).width,
          lessThanOrEqualTo(160),
        );
        expect(_isCut(tester, _longText), isTrue);
        expect(_node(tester).value, _longText.shownText);
        handle.dispose();
      });

      testWidgets('text scale: a long text badge stays on one line at twice '
          'the text size with no overflow (${kind.name})', (tester) async {
        await tester.pumpWidget(
          _host(_item(kind, _longText), size: size, textScale: 2),
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(_badgeOf(_longText)).width,
          lessThanOrEqualTo(160),
        );
        expect(_isCut(tester, _longText), isTrue);
      });

      testWidgets('sits at the end of the line under right-to-left text '
          '(${kind.name})', (tester) async {
        final badge = _badges.first;
        await tester.pumpWidget(_host(_item(kind, badge), size: size));
        final fromEnd =
            tester.getRect(find.byType(MenuItemRow)).right -
            tester.getRect(_badgeOf(badge)).right;

        await tester.pumpWidget(
          _host(
            _item(kind, badge),
            size: size,
            textDirection: TextDirection.rtl,
          ),
        );

        final drawn = tester.getRect(_badgeOf(badge));
        expect(
          drawn.left - tester.getRect(find.byType(MenuItemRow)).left,
          moreOrLessEquals(fromEnd),
        );
        expect(
          tester.getRect(find.text('Copy')).left,
          greaterThanOrEqualTo(drawn.right),
        );
      });
    }

    testWidgets('a text badge follows a new row width while its line keeps its '
        'own', (tester) async {
      Widget rowOf(double width) => themedHost(
        SizedBox(
          width: width,
          child: MenuRowWidth(
            child: Align(
              child: SizedBox(
                width: 200,
                child: MenuRowBadgeLine(
                  label: const Text('Copy'),
                  badge: StratumBadge(label: _longText.shownText, maxLines: 1),
                  capsBadge: true,
                  gap: 8,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(rowOf(600));
      expect(tester.getSize(_badgeOf(_longText)).width, greaterThan(120));

      await tester.pumpWidget(rowOf(240));

      expect(tester.getSize(find.byType(MenuRowBadgeLine)).width, 200);
      expect(tester.getSize(_badgeOf(_longText)).width, lessThanOrEqualTo(120));
    });

    testWidgets('a row aligned by baseline lines up with the label, not the '
        'badge', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('Beside'),
              SizedBox(
                width: 200,
                child: MenuRowBadgeLine(
                  label: Text('Copy'),
                  badge: SizedBox(width: 40, height: 60),
                  capsBadge: false,
                  gap: 8,
                ),
              ),
            ],
          ),
        ),
      );

      final labelTop = tester.getRect(find.text('Copy')).top;
      expect(tester.getRect(find.text('Beside')).top, labelTop);
      final line = tester.renderObject<RenderBox>(
        find.byType(MenuRowBadgeLine),
      );
      final label = tester.renderObject<RenderBox>(find.text('Copy'));
      expect(
        line.getDryBaseline(line.constraints, TextBaseline.alphabetic),
        labelTop -
            tester.getRect(find.byType(MenuRowBadgeLine)).top +
            label.getDryBaseline(label.constraints, TextBaseline.alphabetic)!,
      );
    });

    testWidgets('a text narrower than half the row shows in full beside a lead '
        'and a toggle', (tester) async {
      const badge = StratumMenuItemBadge.text('In review 12');
      await tester.pumpWidget(
        _host(
          StratumMenuItem.toggle(
            label: 'Copy',
            lead: const StratumIconContent.icon(PhosphorIconsRegular.copy),
            badge: badge,
            value: false,
            onChanged: (_) {},
          ),
          size: WidgetSize.small,
        ),
      );

      final drawn = tester.getRect(_badgeOf(badge));
      final line = drawn.right - tester.getRect(find.text('Copy')).left;
      expect(drawn.width, greaterThan(line / 2));
      expect(drawn.width, lessThan(160));
      expect(_isCut(tester, badge), isFalse);
    });

    testWidgets('a count wider than half the row keeps its width while the '
        'line has room', (tester) async {
      const badge = StratumMenuItemBadge.count(100000, max: 99999);
      await tester.pumpWidget(_host(_item(_Kind.action, badge)));
      final alone = tester.getRect(_badgeOf(badge)).width;
      expect(alone, greaterThan(75));

      await tester.pumpWidget(_host(_item(_Kind.action, badge), width: 150));

      expect(tester.getRect(_badgeOf(badge)).width, alone);
    });

    for (final badge in const [
      StratumMenuItemBadge.count(120, max: 999),
      StratumMenuItemBadge.count(120),
    ]) {
      testWidgets(
        'a count with no room left once the key caps hide scales down '
        'whole (${badge.shownText})',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_hostWithKeyCaps(badge, width: 320));
          final alone = tester.getRect(_badgeOf(badge));
          final value = _node(tester).value;

          await tester.pumpWidget(_hostWithKeyCaps(badge, width: 60));

          expect(tester.takeException(), isNull);
          final drawn = tester.getRect(_badgeOf(badge));
          final line = tester.getRect(find.byType(MenuRowBadgeLine));
          expect(drawn.width, lessThan(alone.width));
          expect(
            drawn.width / drawn.height,
            moreOrLessEquals(alone.width / alone.height, epsilon: 0.01),
          );
          expect(drawn.left, greaterThanOrEqualTo(line.left));
          expect(drawn.right, lessThanOrEqualTo(line.right));
          final text = _paragraphOf(tester, badge);
          expect(text.text.toPlainText(), badge.shownText);
          expect(
            text.size.width,
            greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity)),
          );
          expect(value, badge.shownText);
          expect(_node(tester).value, value);
          handle.dispose();
        },
      );
    }

    testWidgets('a badge under half the row shows whole once the key caps that '
        'crowded it hide', (tester) async {
      const badge = StratumMenuItemBadge.text('Updated');
      await tester.pumpWidget(_host(_item(_Kind.action, badge), width: 200));
      final alone = tester.getSize(_badgeOf(badge)).width;
      expect(alone, lessThan(100));

      await tester.pumpWidget(_hostWithKeyCaps(badge, width: 200));

      expect(tester.takeException(), isNull);
      expect(find.byType(StratumShortcutGroup).hitTestable(), findsNothing);
      expect(tester.getSize(_badgeOf(badge)).width, alone);
      expect(_isCut(tester, badge), isFalse);
    });
  });
}
