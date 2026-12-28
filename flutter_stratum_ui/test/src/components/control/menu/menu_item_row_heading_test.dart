import 'package:flutter/rendering.dart' show RenderBox, RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_row_badge_line.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/item_icon_probes.dart';

const _slotKey = Key('right-slot');

const _slot = SizedBox(key: _slotKey, width: 40, height: 24);

/// The space the right slot keeps above and below its content.
const _slotInset = 8.0;

Widget _host(
  StratumMenuItem item, {
  WidgetSize size = WidgetSize.large,
  double textScale = 1,
  double width = 320,
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  textDirection: textDirection,
  MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: SizedBox(
      width: width,
      child: MenuItemRow(item: item, size: size),
    ),
  ),
);

/// A button with its own [node], for a right slot that must take nothing.
Widget _button({
  required FocusNode node,
  required VoidCallback onTap,
  String? label,
}) => StratumInkWell(
  focusNode: node,
  onTap: onTap,
  semantics: label == null ? null : SemanticsProperties(label: label),
  child: const SizedBox.square(key: _slotKey, dimension: 24),
);

final Finder _row = find.byType(MenuItemRow);

final Finder _line = find.byType(MenuRowBadgeLine);

/// Slot contents wider than a 200 px heading leaves them.
const _wideSlots = <String, Widget>{
  '160 px box': SizedBox(key: _slotKey, width: 160, height: 24),
  '400 px box': SizedBox(key: _slotKey, width: 400, height: 24),
  'one-line text': Text('Edit the whole favorites group now', key: _slotKey),
};

/// The part of the slot a heading of [shown] px of slot paints, in the
/// coordinates of its line.
Rect _cut(WidgetTester tester, TextDirection direction, double shown) {
  final line = tester.getRect(_line);
  final slot = tester.getRect(find.byKey(_slotKey));
  return Rect.fromLTWH(
    direction == TextDirection.ltr ? line.width - shown : 0,
    slot.top - _slotInset - line.top,
    shown,
    slot.height + 2 * _slotInset,
  );
}

/// A paint log that holds a clip to [cut], whatever else it clips.
PaintPattern _clips(Rect cut) => paints
  ..something(
    (method, arguments) => method == #clipRect && arguments.first == cut,
  );

/// Whether the label [text] is cut and ends in an ellipsis.
bool _isLabelCut(WidgetTester tester, String text) => tester
    .renderObject<RenderParagraph>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .didExceedMaxLines;

/// How far the slot's start edge sits from the heading's end edge.
double _startFromEnd(WidgetTester tester, TextDirection direction) {
  final row = tester.getRect(_row);
  final slot = tester.getRect(find.byKey(_slotKey));
  return direction == TextDirection.ltr
      ? row.right - slot.left
      : slot.right - row.left;
}

void main() {
  for (final size in [WidgetSize.large, WidgetSize.medium, WidgetSize.small]) {
    testWidgets('draws its right slot after the badge at each size '
        '(${size.name})', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          _host(
            const StratumMenuItem.groupHeading(
              'Favorites',
              badge: StratumMenuItemBadge.count(3),
              right: _slot,
            ),
            size: size,
            textDirection: direction,
          ),
        );
        final space = StratumTheme.of(tester.element(_row)).space;
        final (side, top, bottom) = size == WidgetSize.large
            ? (space.md, space.md, space.xs3)
            : (space.sm, space.xs, space.xs3);
        final row = tester.getRect(_row);
        final slot = tester.getRect(find.byKey(_slotKey));
        final badge = tester.getRect(find.byType(StratumCounter));
        final isLtr = direction == TextDirection.ltr;
        final reason = direction.name;

        expect(
          isLtr ? row.right - slot.right : slot.left - row.left,
          side,
          reason: reason,
        );
        expect(
          isLtr ? slot.left - badge.right : badge.left - slot.right,
          space.xs2,
          reason: reason,
        );
        expect(slot.top - row.top, top + _slotInset, reason: reason);
        expect(row.bottom - slot.bottom, bottom + _slotInset, reason: reason);
        expect(badge.center.dy, slot.center.dy, reason: reason);
      }
    });
  }

  testWidgets('keyboard and focus: a button in the right slot takes no tap and '
      'no focus', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    var presses = 0;
    await tester.pumpWidget(
      _host(
        StratumMenuItem.groupHeading(
          'Favorites',
          right: _button(node: node, onTap: () => presses++),
        ),
      ),
    );

    await tester.tap(find.byKey(_slotKey), warnIfMissed: false);
    node.requestFocus();
    await tester.pumpAndSettle();

    expect(presses, 0);
    expect(node.hasFocus, isFalse);
  });

  testWidgets('screen reader: the right slot adds no node and no words', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final node = FocusNode();
    addTearDown(node.dispose);
    const badge = StratumMenuItemBadge.count(3);
    await tester.pumpWidget(
      _host(const StratumMenuItem.groupHeading('Favorites', badge: badge)),
    );
    final bare = semanticsNodeCount(tester);

    await tester.pumpWidget(
      _host(
        StratumMenuItem.groupHeading(
          'Favorites',
          badge: badge,
          right: _button(node: node, onTap: () {}, label: 'Edit'),
        ),
      ),
    );

    expect(find.byKey(_slotKey), findsOneWidget);
    expect(semanticsNodeCount(tester), bare);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Favorites')),
      matchesSemantics(label: 'Favorites', value: '3', isHeader: true),
    );
    expect(find.bySemanticsLabel('Edit'), findsNothing);
    handle.dispose();
  });

  testWidgets('a badge under half the heading shrinks to an ellipsis beside a '
      'right slot', (tester) async {
    const badge = StratumMenuItemBadge.text('Updated');
    final drawn = find.byType(StratumBadge);
    RenderParagraph paragraph() => tester.renderObject(
      find.descendant(of: drawn, matching: find.byType(RichText)),
    );
    await tester.pumpWidget(
      _host(const StratumMenuItem.groupHeading('Nuts', badge: badge)),
    );
    final alone = tester.getSize(drawn).width;
    expect(alone, lessThan(100));
    expect(paragraph().didExceedMaxLines, isFalse);

    await tester.pumpWidget(
      _host(
        const StratumMenuItem.groupHeading(
          'Nuts',
          badge: badge,
          right: SizedBox(width: 120, height: 24),
        ),
        width: 200,
      ),
    );
    final space = StratumTheme.of(tester.element(_row)).space;
    // The slot stops at half the heading, and a gap sits on each side of it.
    final room = tester.getSize(_line).width - 100 - 2 * space.xs2;

    expect(tester.takeException(), isNull);
    expect(room, lessThan(alone));
    expect(tester.getSize(drawn).width, lessThanOrEqualTo(room));
    expect(paragraph().didExceedMaxLines, isTrue);
  });

  testWidgets('text scale: a heading with a lead, a long badge, and a right '
      'slot overflows nothing at twice the text size', (tester) async {
    await tester.pumpWidget(
      _host(
        const StratumMenuItem.groupHeading(
          'Favorites',
          lead: StratumIconContent.emoji('🎉'),
          badge: StratumMenuItemBadge.text('Recently updated by your team'),
          right: Text('Edit'),
        ),
        width: 200,
        textScale: 2,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Edit'), findsOneWidget);
  });

  for (final MapEntry(key: name, value: content) in _wideSlots.entries) {
    testWidgets('a right slot of a $name stops at half the heading', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        for (final scale in [1.0, 2.0]) {
          await tester.pumpWidget(
            _host(
              StratumMenuItem.groupHeading(
                'Favorites',
                lead: const StratumIconContent.emoji('🎉'),
                badge: const StratumMenuItemBadge.text(
                  'Recently updated by your team',
                ),
                right: content,
              ),
              width: 200,
              textScale: scale,
              textDirection: direction,
            ),
          );
          final space = StratumTheme.of(tester.element(_row)).space;
          final reason = '${direction.name} at $scale';

          expect(tester.takeException(), isNull, reason: reason);
          expect(
            _startFromEnd(tester, direction),
            space.md + 100,
            reason: reason,
          );
          expect(
            tester.renderObject(_line),
            _clips(_cut(tester, direction, 100)),
            reason: reason,
          );
        }
      }
    });
  }

  testWidgets('a right slot stops at the room the lead and the gaps leave', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        _host(
          const StratumMenuItem.groupHeading(
            'Favorites',
            lead: StratumIconContent.emoji('🎉'),
            right: SizedBox(key: _slotKey, width: 160, height: 24),
          ),
          width: 128,
          textDirection: direction,
        ),
      );
      final space = StratumTheme.of(tester.element(_row)).space;
      // Less than half of the 128 px heading.
      final room = 128 - 2 * space.md - 24 - 2 * space.xs2;

      expect(room, lessThan(64));
      expect(tester.takeException(), isNull);
      expect(_startFromEnd(tester, direction), space.md + room);
      expect(tester.renderObject(_line), _clips(_cut(tester, direction, room)));
    }
  });

  testWidgets('a right slot under half the heading keeps its width and is not '
      'clipped', (tester) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        _host(
          const StratumMenuItem.groupHeading(
            'Favorites',
            badge: StratumMenuItemBadge.count(3),
            right: _slot,
          ),
          width: 200,
          textDirection: direction,
        ),
      );
      final space = StratumTheme.of(tester.element(_row)).space;

      expect(tester.getSize(find.byKey(_slotKey)).width, 40);
      expect(_startFromEnd(tester, direction), space.md + 40);
      expect(
        tester.renderObject(_line),
        isNot(_clips(_cut(tester, direction, 40))),
      );
    }
  });

  testWidgets(
    'the label gives way before the badge beside a capped right slot',
    (tester) async {
      const badge = StratumMenuItemBadge.text('New');
      await tester.pumpWidget(
        _host(const StratumMenuItem.groupHeading('Nuts', badge: badge)),
      );
      final alone = tester.getSize(find.byType(StratumBadge)).width;

      await tester.pumpWidget(
        _host(
          const StratumMenuItem.groupHeading(
            'Favorite people and teams',
            badge: badge,
            right: SizedBox(key: _slotKey, width: 400, height: 24),
          ),
        ),
      );

      expect(tester.getSize(find.byType(StratumBadge)).width, alone);
      expect(
        tester
            .renderObject<RenderParagraph>(
              find.descendant(
                of: find.text('Favorite people and teams'),
                matching: find.byType(RichText),
              ),
            )
            .didExceedMaxLines,
        isTrue,
      );
    },
  );

  testWidgets('measures a heading with a capped right slot as it lays it out', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const StratumMenuItem.groupHeading(
          'Favorites',
          badge: StratumMenuItemBadge.count(3),
          right: SizedBox(key: _slotKey, width: 400, height: 60),
        ),
        width: 200,
      ),
    );
    final line = tester.renderObject<RenderBox>(_line);
    final space = StratumTheme.of(tester.element(_row)).space;

    expect(line.getDryLayout(line.constraints), line.size);
    expect(line.getMaxIntrinsicHeight(line.size.width), line.size.height);
    expect(line.getMinIntrinsicHeight(line.size.width), line.size.height);
    // A menu that hugs its rows counts the slot at its own width.
    expect(
      line.getMaxIntrinsicWidth(double.infinity),
      greaterThan(400 + space.xs2),
    );
    final label = tester.renderObject<RenderBox>(
      find.descendant(
        of: find.text('Favorites'),
        matching: find.byType(RichText),
      ),
    );
    expect(
      line.getDryBaseline(line.constraints, TextBaseline.alphabetic),
      tester.getRect(find.text('Favorites')).top -
          tester.getRect(_line).top +
          label.getDryBaseline(label.constraints, TextBaseline.alphabetic)!,
    );
  });

  testWidgets('measures a small row with an overhanging count as it lays it '
      'out', (tester) async {
    await tester.pumpWidget(
      _host(
        StratumMenuItem.action(
          label: 'Copy',
          badge: const StratumMenuItemBadge.count(3),
          onPressed: () {},
        ),
        size: WidgetSize.small,
        textScale: 2,
      ),
    );
    final line = tester.renderObject<RenderBox>(_line);

    expect(line.getDryLayout(line.constraints), line.size);
    expect(line.getMaxIntrinsicHeight(line.size.width), line.size.height);
    expect(line.getMinIntrinsicHeight(line.size.width), line.size.height);
    // The count does overhang here, so the three heights leave it out.
    expect(
      tester.getSize(find.byType(StratumCounter)).height,
      greaterThan(line.size.height),
    );
  });

  testWidgets('a heading in a menu that hugs its rows shows a wide right slot '
      'whole', (tester) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        themedHost(
          textDirection: direction,
          const IntrinsicWidth(
            child: MenuItemRow(
              item: StratumMenuItem.groupHeading(
                'Fav',
                right: SizedBox(key: _slotKey, width: 200, height: 24),
              ),
              size: WidgetSize.large,
            ),
          ),
        ),
      );
      final space = StratumTheme.of(tester.element(_row)).space;

      expect(tester.takeException(), isNull);
      expect(_startFromEnd(tester, direction), space.md + 200);
      expect(_isLabelCut(tester, 'Fav'), isFalse);
    }
  });

  testWidgets('a right slot wider than half the heading shows whole while the '
      'label leaves it room', (tester) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        _host(
          const StratumMenuItem.groupHeading(
            'Fav',
            right: SizedBox(key: _slotKey, width: 250, height: 24),
          ),
          width: 400,
          textDirection: direction,
        ),
      );
      final space = StratumTheme.of(tester.element(_row)).space;

      expect(_startFromEnd(tester, direction), space.md + 250);
      expect(_isLabelCut(tester, 'Fav'), isFalse);
      expect(tester.renderObject(_line), isNot(paints..clipRect()));
    }
  });

  testWidgets('a right slot past the room of the label and the badge takes all '
      'that room when it is over half the heading', (tester) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        _host(
          const StratumMenuItem.groupHeading(
            'Fav',
            badge: StratumMenuItemBadge.text('New'),
            right: SizedBox(key: _slotKey, width: 380, height: 24),
          ),
          width: 400,
          textDirection: direction,
        ),
      );
      final space = StratumTheme.of(tester.element(_row)).space;
      final label = tester
          .renderObject<RenderBox>(find.text('Fav'))
          .getMaxIntrinsicWidth(double.infinity);
      final badge = tester.getSize(find.byType(StratumBadge)).width;
      final room = tester.getSize(_line).width - label - badge - 2 * space.xs2;

      expect(room, greaterThan(200));
      expect(_startFromEnd(tester, direction), space.md + room);
      expect(_isLabelCut(tester, 'Fav'), isFalse);
      expect(tester.renderObject(_line), _clips(_cut(tester, direction, room)));
    }
  });

  testWidgets('a right slot gives way below half the heading for a count', (
    tester,
  ) async {
    const badge = StratumMenuItemBadge.count(100);
    final counter = find.byType(StratumCounter);
    await tester.pumpWidget(
      _host(const StratumMenuItem.groupHeading('Favorites', badge: badge)),
    );
    final alone = tester.getRect(counter).width;

    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        _host(
          const StratumMenuItem.groupHeading(
            'Favorites',
            lead: StratumIconContent.emoji('🎉'),
            badge: badge,
            right: SizedBox(key: _slotKey, width: 160, height: 24),
          ),
          width: 200,
          textDirection: direction,
        ),
      );
      final space = StratumTheme.of(tester.element(_row)).space;
      final room = tester.getSize(_line).width - alone - 2 * space.xs2;

      expect(tester.takeException(), isNull);
      expect(tester.getRect(counter).width, moreOrLessEquals(alone));
      expect(room, lessThan(100));
      expect(
        _startFromEnd(tester, direction),
        moreOrLessEquals(space.md + room),
      );
    }
  });

  testWidgets('a count with room for itself alone keeps its width beside a '
      'right slot', (tester) async {
    const badge = StratumMenuItemBadge.count(100);
    final counter = find.byType(StratumCounter);
    await tester.pumpWidget(
      _host(const StratumMenuItem.groupHeading('Favorites', badge: badge)),
    );
    final alone = tester.getRect(counter).width;
    final space = StratumTheme.of(tester.element(_row)).space;
    // A line with room for the count and one gap, but not for two.
    final width = alone + 1.5 * space.xs2 + 2 * space.md;

    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        _host(
          const StratumMenuItem.groupHeading(
            'Favorites',
            badge: badge,
            right: _slot,
          ),
          width: width,
          textDirection: direction,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getRect(counter).width, moreOrLessEquals(alone));
    }
  });

  testWidgets('a right slot with no room beside a count adds no height', (
    tester,
  ) async {
    const badge = StratumMenuItemBadge.count(100);
    await tester.pumpWidget(
      _host(const StratumMenuItem.groupHeading('Favorites', badge: badge)),
    );
    final alone = tester.getRect(find.byType(StratumCounter)).width;
    final space = StratumTheme.of(tester.element(_row)).space;

    await tester.pumpWidget(
      _host(
        const StratumMenuItem.groupHeading(
          'Favorites',
          badge: badge,
          right: _slot,
        ),
        // A line with room for the count and one gap, but not for two.
        width: alone + 1.5 * space.xs2 + 2 * space.md,
      ),
    );

    expect(tester.getSize(_row).height, 46);
    for (final box in [_row, _line].map(tester.renderObject<RenderBox>)) {
      expect(box.getDryLayout(box.constraints), box.size);
      expect(box.getMinIntrinsicHeight(box.size.width), box.size.height);
      expect(box.getMaxIntrinsicHeight(box.size.width), box.size.height);
    }
    final line = tester.renderObject<RenderBox>(_line);
    final label = tester.renderObject<RenderBox>(
      find.descendant(
        of: find.text('Favorites'),
        matching: find.byType(RichText),
      ),
    );
    expect(
      line.getDryBaseline(line.constraints, TextBaseline.alphabetic),
      tester.getRect(find.text('Favorites')).top -
          tester.getRect(_line).top +
          label.getDryBaseline(label.constraints, TextBaseline.alphabetic)!,
    );
  });
}
