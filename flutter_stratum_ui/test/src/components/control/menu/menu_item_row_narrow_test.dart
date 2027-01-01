import 'package:flutter/rendering.dart'
    show RenderBox, RenderObject, RenderParagraph;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_row_badge_line.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _long = 'Copy the whole selection to the clipboard';

/// The label of a row that shows whole in less than half a row.
const _short = 'Go';

const _badge = StratumMenuItemBadge.text('New');

/// A row width where the keys leave the long label under half of the row, with
/// or without a badge.
const double _narrow = 150;

final List<int> _runs = [];

final _shortcut = StratumKeyboardShortcut(
  id: 'copy',
  keys: const [
    StratumKey.control(),
    StratumKey.shift(),
    StratumKey.character('C'),
  ],
  onInvoked: () => _runs.add(1),
);

StratumMenuItem _action(String label, {StratumMenuItemBadge? badge}) =>
    StratumMenuItem.action(label: label, badge: badge, shortcut: _shortcut);

Widget _host(
  List<StratumMenuItem> items, {
  double? width,
  TextDirection textDirection = TextDirection.ltr,
}) {
  final rows = Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final item in items) MenuItemRow(item: item, size: WidgetSize.large),
    ],
  );
  return ShortcutSetup(
    overrides: const {},
    hintVisibility: StratumShortcutHintVisibility.always,
    child: StratumShortcutScope(
      shortcuts: [_shortcut],
      child: themedHost(
        textDirection: textDirection,
        // The shortcut scope gets the keys from the focus inside it.
        Focus(
          autofocus: true,
          child: width == null
              ? IntrinsicWidth(child: rows)
              : SizedBox(width: width, child: rows),
        ),
      ),
    ),
  );
}

Finder get _caps => find.byType(StratumShortcutGroup);

/// Whether the menu row line that holds [part] paints it; true for a part no
/// line holds.
bool _isPainted(WidgetTester tester, Finder part) {
  RenderObject? child = tester.renderObject(part);
  while (child != null && child.parent is! RenderMenuRowBadgeLine) {
    child = child.parent;
  }
  if (child == null) return true;
  return (child.parent! as RenderMenuRowBadgeLine).paintsChild(
    child as RenderBox,
  );
}

/// Whether the caps of the row at [index] are on screen: painted, and reached
/// by a pointer.
bool _showsCaps(WidgetTester tester, [int index = 0]) {
  final isPainted = _isPainted(tester, _caps.at(index));
  expect(tester.any(_caps.at(index).hitTestable()), isPainted);
  return isPainted;
}

double _lineWidth(WidgetTester tester) =>
    tester.getSize(find.byType(MenuRowBadgeLine)).width;

bool _isCut(WidgetTester tester, String label) => tester
    .renderObject<RenderParagraph>(
      find.descendant(of: find.text(label), matching: find.byType(RichText)),
    )
    .didExceedMaxLines;

/// The boxes of a row that draw the press fill.
final Finder _pressed = find.descendant(
  of: find.byType(MenuItemRow),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is ContainerLayout &&
        widget.style?.backgroundColor == fakeTheme.color.state.pressLight,
  ),
);

Future<void> _pressKeys(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump();
}

void main() {
  setUp(_runs.clear);

  group('a menu row too narrow for its shortcut keys, when they run', () {
    testWidgets('shortcut press: shows its pressed fill until the keys fit', (
      tester,
    ) async {
      await tester.pumpWidget(_host([_action(_long)], width: _narrow));
      await tester.pump();
      expect(_showsCaps(tester), isFalse);

      await _pressKeys(tester);
      expect(_runs, hasLength(1));
      expect(_pressed, findsOneWidget);

      await tester.pump(const Duration(milliseconds: 100));
      expect(_pressed, findsNothing);

      await tester.pumpWidget(_host([_action(_long)], width: 600));
      await tester.pump();
      expect(_showsCaps(tester), isTrue);

      await _pressKeys(tester);
      expect(_runs, hasLength(2));
      expect(_pressed, findsNothing);
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('shortcut press: a split row answers on its control side', (
      tester,
    ) async {
      final item = StratumMenuItem.checkbox(
        label: _long,
        value: false,
        onChanged: (_) {},
        onContentPressed: () {},
        shortcut: _shortcut,
      );
      await tester.pumpWidget(_host([item], width: _narrow));
      await tester.pump();
      expect(_showsCaps(tester), isFalse);

      await _pressKeys(tester);

      expect(_pressed, findsOneWidget);
      expect(
        find.descendant(of: _pressed, matching: find.byType(StratumCheckbox)),
        findsOneWidget,
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(_pressed, findsNothing);
    });
  });

  group('a menu row too narrow for its label and its shortcut keys', () {
    testWidgets(
      'hides the keys, and the label takes at least half of the line',
      (tester) async {
        await tester.pumpWidget(
          _host([_action(_long, badge: _badge)], width: 200),
        );

        expect(tester.takeException(), isNull);
        expect(_showsCaps(tester), isFalse);
        expect(
          tester.getSize(find.text(_long)).width,
          greaterThanOrEqualTo(_lineWidth(tester) / 2),
        );
      },
    );

    testWidgets('keeps the keys while the label has half of the row, and hides '
        'them just under it', (tester) async {
      await tester.pumpWidget(_host([_action(_long)], width: 600));
      final around = 600 - _lineWidth(tester);
      final keys = tester.getSize(_caps).width;
      final gap = tester
          .widget<MenuRowBadgeLine>(find.byType(MenuRowBadgeLine))
          .gap;
      final atHalf = 2 * (around + gap + keys);

      await tester.pumpWidget(_host([_action(_long)], width: atHalf + 1));

      expect(_showsCaps(tester), isTrue);
      expect(_isCut(tester, _long), isTrue);

      await tester.pumpWidget(_host([_action(_long)], width: atHalf - 1));

      expect(_showsCaps(tester), isFalse);
    });

    testWidgets('keeps the keys beside a label that shows whole in less than '
        'half of the row', (tester) async {
      await tester.pumpWidget(_host([_action(_short)], width: 150));

      expect(_showsCaps(tester), isTrue);
      expect(_isCut(tester, _short), isFalse);
      expect(tester.getSize(find.text(_short)).width, lessThan(75));
    });

    testWidgets('shows the keys again when the row grows', (tester) async {
      await tester.pumpWidget(_host([_action(_long)], width: _narrow));
      expect(_showsCaps(tester), isFalse);

      await tester.pumpWidget(_host([_action(_long)], width: 600));

      expect(_showsCaps(tester), isTrue);
    });

    testWidgets('decides for each row of a menu apart', (tester) async {
      await tester.pumpWidget(
        _host([_action(_long), _action(_short)], width: _narrow),
      );

      expect(_showsCaps(tester), isFalse);
      expect(_showsCaps(tester, 1), isTrue);
    });

    testWidgets('gives a count its width once the keys are hidden', (
      tester,
    ) async {
      const count = StratumMenuItemBadge.count(120, max: 999);
      await tester.pumpWidget(
        _host([_action(_long, badge: count)], width: 600),
      );
      final alone = tester.getSize(find.byType(StratumCounter));

      await tester.pumpWidget(
        _host([_action(_long, badge: count)], width: 200),
      );

      expect(_showsCaps(tester), isFalse);
      expect(tester.getSize(find.byType(StratumCounter)), alone);
    });

    testWidgets('hides the keys of a split row as an unsplit one does', (
      tester,
    ) async {
      final item = StratumMenuItem.checkbox(
        label: _long,
        shortcut: _shortcut,
        value: false,
        onChanged: (_) {},
        onContentPressed: () {},
      );
      await tester.pumpWidget(_host([item], width: 200));

      expect(tester.takeException(), isNull);
      expect(_showsCaps(tester), isFalse);

      await tester.pumpWidget(_host([item], width: 600));

      expect(_showsCaps(tester), isTrue);
    });

    testWidgets('rtl: hides the keys and lays the label over their room', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          [_action(_long)],
          width: _narrow,
          textDirection: TextDirection.rtl,
        ),
      );

      expect(_showsCaps(tester), isFalse);
      expect(
        tester.getRect(find.text(_long)),
        predicate<Rect>(
          (label) =>
              label.width ==
              tester.getRect(find.byType(MenuRowBadgeLine)).width,
        ),
      );
    });

    testWidgets(
      'screen reader: the name keeps the keys, and the shortcut runs, '
      'while they are hidden',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host([_action(_long)], width: 600));
        final name = tester
            .getSemantics(find.bySemanticsLabel(RegExp('^Copy')))
            .label;
        expect(name, isNot(_long));

        await tester.pumpWidget(_host([_action(_long)], width: _narrow));

        expect(_showsCaps(tester), isFalse);
        expect(
          tester.getSemantics(find.bySemanticsLabel(RegExp('^Copy'))).label,
          name,
        );
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        expect(_runs, hasLength(1));
        handle.dispose();
      },
    );

    testWidgets('a menu that hugs its rows still makes room for the keys', (
      tester,
    ) async {
      const label = 'Copy the selection';
      await tester.pumpWidget(_host([_action(label, badge: _badge)]));

      expect(_showsCaps(tester), isTrue);
      expect(_isCut(tester, label), isFalse);
    });

    testWidgets('never hides the right content of a heading', (tester) async {
      await tester.pumpWidget(
        _host(const [
          StratumMenuItem.groupHeading(
            _long,
            right: SizedBox(key: Key('right'), width: 120, height: 16),
          ),
        ], width: 200),
      );

      expect(_isPainted(tester, find.byKey(const Key('right'))), isTrue);
    });

    testWidgets('dry layout and intrinsic sizes drop the hidden part, and the '
        'intrinsic width keeps it', (tester) async {
      Widget lineOf(double width) => themedHost(
        SizedBox(
          width: width,
          child: const MenuRowWidth(
            child: MenuRowBadgeLine(
              label: Text(_long, maxLines: 1, overflow: TextOverflow.ellipsis),
              end: SizedBox(width: 90, height: 60),
              hidesEnd: true,
              capsBadge: false,
              gap: 8,
            ),
          ),
        ),
      );
      RenderBox line() => tester.renderObject(find.byType(MenuRowBadgeLine));
      await tester.pumpWidget(lineOf(600));
      final natural = line().getMaxIntrinsicWidth(double.infinity);

      expect(line().size.height, 60);

      await tester.pumpWidget(lineOf(150));

      expect(line().size.height, lessThan(60));
      expect(line().getDryLayout(line().constraints), line().size);
      expect(line().getMaxIntrinsicHeight(150), line().size.height);
      expect(line().getMinIntrinsicHeight(150), line().size.height);
      expect(line().getMaxIntrinsicWidth(double.infinity), natural);
    });
  });
}
