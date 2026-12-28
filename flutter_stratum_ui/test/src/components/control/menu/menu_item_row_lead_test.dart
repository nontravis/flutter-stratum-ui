import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/components/feedback/oval_skeleton/oval_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/item_icon_probes.dart';

/// The four kinds of pressable row.
enum _Kind { action, checkbox, radio, toggle }

const _glyph = StratumIconContent.icon(
  PhosphorIconsRegular.copy,
  filled: PhosphorIconsFill.copy,
);

const _emoji = StratumIconContent.emoji('🎉');

const _leads = <String, StratumIconContent>{
  'glyph': _glyph,
  'emoji': _emoji,
  'square avatar': StratumIconContent.squareAvatar(initials: 'TH'),
  'circle avatar': StratumIconContent.circleAvatar(initials: 'JC'),
};

StratumMenuItem _item(
  _Kind kind, {
  StratumIconContent? lead,
  StratumIconStyle leadStyle = StratumIconStyle.ghost,
  bool disabled = false,
  bool loading = false,
  bool isDestructive = false,
}) => switch (kind) {
  _Kind.action => StratumMenuItem.action(
    label: 'Copy',
    lead: lead,
    leadStyle: leadStyle,
    disabled: disabled,
    loading: loading,
    isDestructive: isDestructive,
    onPressed: () {},
  ),
  _Kind.checkbox => StratumMenuItem.checkbox(
    label: 'Copy',
    lead: lead,
    leadStyle: leadStyle,
    value: true,
    disabled: disabled,
    loading: loading,
    onChanged: (_) {},
  ),
  _Kind.radio => StratumMenuItem.radio(
    label: 'Copy',
    lead: lead,
    leadStyle: leadStyle,
    value: true,
    disabled: disabled,
    loading: loading,
    onChanged: (_) {},
  ),
  _Kind.toggle => StratumMenuItem.toggle(
    label: 'Copy',
    lead: lead,
    leadStyle: leadStyle,
    value: true,
    disabled: disabled,
    loading: loading,
    onChanged: (_) {},
  ),
};

Widget _host(
  StratumMenuItem item, {
  WidgetSize size = WidgetSize.large,
  double textScale = 1,
  TextDirection textDirection = TextDirection.ltr,
  StratumThemeData? theme,
}) => themedHost(
  theme: theme,
  textDirection: textDirection,
  MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: SizedBox(
      width: 320,
      child: MenuItemRow(item: item, size: size),
    ),
  ),
);

final Finder _icon = find.byType(StratumIcon);

final Finder _row = find.byType(MenuItemRow);

/// Expects [parts] to follow one another from the start edge of [direction].
void _expectInOrder(
  WidgetTester tester,
  TextDirection direction,
  List<Finder> parts, {
  required String reason,
}) {
  final rects = [for (final part in parts) tester.getRect(part)];
  for (var i = 1; i < rects.length; i++) {
    final gap = direction == TextDirection.ltr
        ? rects[i].left - rects[i - 1].right
        : rects[i - 1].left - rects[i].right;
    expect(gap, greaterThanOrEqualTo(0), reason: '$reason, part $i');
  }
}

/// The oval skeleton of [side] px.
Finder _ovalOfSide(double side) => find.byElementPredicate(
  (element) =>
      element.widget is StratumOvalSkeleton &&
      element.size == Size.square(side),
);

/// The glyph, emoji, or initials text the lead paints.
RichText _painted(WidgetTester tester) => tester.widget<RichText>(
  find.descendant(of: _icon, matching: find.byType(RichText)),
);

/// The colors the lead paints: its content, then every box behind it.
List<Object?> _paints(WidgetTester tester) => [
  _painted(tester).text.style?.color,
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _icon, matching: find.byType(DecoratedBox)),
  ))
    box.decoration,
];

void main() {
  for (final (size, side, step) in [
    (WidgetSize.large, 24.0, WidgetSize.medium),
    (WidgetSize.medium, 24.0, WidgetSize.medium),
    (WidgetSize.small, 16.0, WidgetSize.tiny),
  ]) {
    testWidgets('draws each lead content at the side of the row size '
        '(${size.name})', (tester) async {
      for (final kind in _Kind.values) {
        for (final MapEntry(key: name, value: lead) in _leads.entries) {
          await tester.pumpWidget(_host(_item(kind, lead: lead), size: size));

          final reason = '${kind.name} row, $name lead';
          expect(tester.getSize(_icon), Size.square(side), reason: reason);
          expect(tester.widget<StratumIcon>(_icon).size, step, reason: reason);
        }
      }
      await tester.pumpWidget(
        _host(_item(_Kind.action, lead: _emoji), size: size),
      );
      expect(
        _painted(tester).text.style?.fontSize,
        StratumIconMetrics.of(step).ghostEmoji,
      );
    });
  }

  testWidgets('draws a ghost lead by default and the given style', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const StratumMenuItem.action(label: 'Copy', lead: _glyph)),
    );

    expect(tester.widget<StratumIcon>(_icon).style, StratumIconStyle.ghost);
    expect(
      tester.widget<Icon>(find.byType(Icon)).icon,
      PhosphorIconsRegular.copy,
    );

    for (final (style, drawn) in [
      (StratumIconStyle.subtle, PhosphorIconsFill.copy),
      (StratumIconStyle.filled, PhosphorIconsFill.copy),
    ]) {
      for (final kind in _Kind.values) {
        await tester.pumpWidget(
          _host(_item(kind, lead: _glyph, leadStyle: style)),
        );

        expect(tester.widget<StratumIcon>(_icon).style, style);
        expect(tester.widget<Icon>(find.byType(Icon)).icon, drawn);
      }
    }
  });

  testWidgets('only a ghost glyph turns negative on a destructive row', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(_item(_Kind.action, lead: _glyph, isDestructive: true)),
    );

    expect(
      tester.widget<Icon>(find.byType(Icon)).color,
      fakeTheme.color.icon.color.negative,
    );

    final others = [
      for (final MapEntry(:key, :value) in _leads.entries)
        if (key != 'glyph') (key, value, StratumIconStyle.ghost),
      ('subtle glyph', _glyph, StratumIconStyle.subtle),
      ('filled glyph', _glyph, StratumIconStyle.filled),
    ];
    for (final (name, lead, style) in others) {
      await tester.pumpWidget(
        _host(_item(_Kind.action, lead: lead, leadStyle: style)),
      );
      await tester.pumpAndSettle();
      final plain = _paints(tester);

      await tester.pumpWidget(
        _host(
          _item(
            _Kind.action,
            lead: lead,
            leadStyle: style,
            isDestructive: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_paints(tester), plain, reason: name);
    }
  });

  testWidgets('dims every lead kind of a disabled row to half', (tester) async {
    for (final kind in _Kind.values) {
      for (final MapEntry(key: name, value: lead) in _leads.entries) {
        await tester.pumpWidget(_host(_item(kind, lead: lead, disabled: true)));

        expect(
          paintedOpacity(tester, _icon),
          0.5,
          reason: '${kind.name} row, $name lead',
        );
      }
    }
  });

  testWidgets('an emoji and a tile give way to a skeleton while loading', (
    tester,
  ) async {
    for (final (lead, style) in [
      (_emoji, StratumIconStyle.ghost),
      (_glyph, StratumIconStyle.filled),
    ]) {
      await tester.pumpWidget(
        _host(_item(_Kind.action, lead: lead, leadStyle: style, loading: true)),
      );

      expect(find.byType(StratumOvalSkeleton), findsOneWidget);
      expect(_icon, findsNothing);
    }
  });

  testWidgets('screen reader: the lead adds no node and no words', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final kind in _Kind.values) {
      await tester.pumpWidget(_host(_item(kind)));
      final bare = semanticsNodeCount(tester);

      for (final (lead, words) in [
        (_emoji, '🎉'),
        (_leads['circle avatar']!, 'JC'),
      ]) {
        await tester.pumpWidget(_host(_item(kind, lead: lead)));

        expect(semanticsNodeCount(tester), bare);
        final node = tester.getSemantics(find.bySemanticsLabel('Copy'));
        expect(node.label, 'Copy');
        expect(node.value, isEmpty);
        expect(find.bySemanticsLabel(RegExp(words)), findsNothing);
      }
    }
    handle.dispose();
  });

  testWidgets('sits at the right of the label under right-to-left text', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        _item(_Kind.action, lead: _glyph),
        textDirection: TextDirection.rtl,
      ),
    );

    expect(
      tester.getRect(_icon).left,
      greaterThan(tester.getRect(find.text('Copy')).right),
    );
  });

  for (final size in [WidgetSize.large, WidgetSize.medium, WidgetSize.small]) {
    for (final direction in TextDirection.values) {
      final where = '(${size.name}, ${direction.name})';

      testWidgets('draws the control, then the lead, then the label $where', (
        tester,
      ) async {
        for (final (kind, control) in [
          (_Kind.checkbox, find.byType(StratumCheckbox)),
          (_Kind.radio, find.byType(StratumRadio<bool>)),
        ]) {
          await tester.pumpWidget(
            _host(
              _item(kind, lead: _glyph),
              size: size,
              textDirection: direction,
            ),
          );

          _expectInOrder(tester, direction, [
            control,
            _icon,
            find.text('Copy'),
          ], reason: kind.name);
        }
      });

      testWidgets('draws the skeletons of a loading row in the same order '
          '$where', (tester) async {
        final leadSide = StratumMenuItemMetrics.of(size).slotSide;
        for (final (kind, control) in [
          (_Kind.checkbox, find.byType(StratumSquareSkeleton)),
          (_Kind.radio, _ovalOfSide(StratumRadioMetrics.of(size).side)),
        ]) {
          await tester.pumpWidget(
            _host(
              _item(kind, lead: _glyph, loading: true),
              size: size,
              textDirection: direction,
            ),
          );

          _expectInOrder(tester, direction, [
            control,
            _ovalOfSide(leadSide),
            find.byType(StratumTextSkeleton),
          ], reason: kind.name);
        }
      });

      testWidgets('keeps the lead of a toggle row first and the toggle last '
          '$where', (tester) async {
        await tester.pumpWidget(
          _host(
            _item(_Kind.toggle, lead: _glyph),
            size: size,
            textDirection: direction,
          ),
        );

        _expectInOrder(tester, direction, [
          _icon,
          find.text('Copy'),
          find.byType(StratumToggle),
        ], reason: 'toggle');
      });
    }
  }

  testWidgets('text scale: the lead keeps its side at twice the text size', (
    tester,
  ) async {
    for (final lead in _leads.values) {
      await tester.pumpWidget(
        _host(_item(_Kind.action, lead: lead), textScale: 2),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_icon), const Size.square(24));
    }
  });

  testWidgets(
    'text scale: centres the lead of an action row on the first line',
    (tester) async {
      for (final size in [
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.small,
      ]) {
        await tester.pumpWidget(
          _host(_item(_Kind.action, lead: _glyph), size: size, textScale: 2),
        );
        await tester.pumpAndSettle();

        expect(
          tester.getRect(_icon).center.dy,
          closeTo(tester.getRect(find.text('Copy')).center.dy, 0.5),
          reason: size.name,
        );
      }
    },
  );

  testWidgets('theme look: the row follows the theme', (tester) async {
    final labels = <Color?>[];
    final glyphs = <Color?>[];
    for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
      await tester.pumpWidget(
        _host(_item(_Kind.action, lead: _glyph), theme: theme),
      );
      await tester.pumpAndSettle();
      final label = tester.widget<Text>(find.text('Copy')).style?.color;
      final glyph = tester.widget<Icon>(find.byType(Icon)).color;

      expect(label, theme.color.text.defaults.primary);
      expect(glyph, theme.color.icon.defaults.primary);
      labels.add(label);
      glyphs.add(glyph);
    }

    expect(labels.first, isNot(labels.last));
    expect(glyphs.first, isNot(glyphs.last));
  });

  testWidgets('the heading lead keeps one side across the row sizes and leads '
      'the label', (tester) async {
    for (final (size, height) in [
      (WidgetSize.large, 46.0),
      (WidgetSize.medium, 40.0),
      (WidgetSize.small, 40.0),
    ]) {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          _host(
            const StratumMenuItem.groupHeading('Favorites', lead: _glyph),
            size: size,
            textDirection: direction,
          ),
        );
        final reason = '${size.name}, ${direction.name}';
        final gap = StratumTheme.of(tester.element(_row)).space.xs2;
        final icon = tester.getRect(_icon);
        final label = tester.getRect(find.text('Favorites'));

        expect(icon.size, const Size.square(24), reason: reason);
        expect(
          tester.widget<StratumIcon>(_icon).size,
          WidgetSize.medium,
          reason: reason,
        );
        expect(
          direction == TextDirection.ltr
              ? label.left - icon.right
              : icon.left - label.right,
          gap,
          reason: reason,
        );
        expect(tester.getSize(_row).height, height, reason: reason);
      }
    }
  });

  testWidgets('a heading draws each lead content and style', (tester) async {
    for (final MapEntry(key: name, value: lead) in _leads.entries) {
      await tester.pumpWidget(
        _host(StratumMenuItem.groupHeading('Favorites', lead: lead)),
      );

      expect(tester.widget<StratumIcon>(_icon).content, lead, reason: name);
      expect(tester.getSize(_icon), const Size.square(24), reason: name);
    }

    for (final (style, drawn) in [
      (StratumIconStyle.ghost, PhosphorIconsRegular.copy),
      (StratumIconStyle.subtle, PhosphorIconsFill.copy),
      (StratumIconStyle.filled, PhosphorIconsFill.copy),
    ]) {
      await tester.pumpWidget(
        _host(
          StratumMenuItem.groupHeading(
            'Favorites',
            lead: _glyph,
            leadStyle: style,
          ),
        ),
      );

      expect(tester.widget<StratumIcon>(_icon).style, style);
      expect(tester.widget<Icon>(find.byType(Icon)).icon, drawn);
    }
  });

  testWidgets('a lead leaves a heading with no submenu inert, with no caret', (
    tester,
  ) async {
    const heading = StratumMenuItem.groupHeading('Favorites', lead: _glyph);
    await tester.pumpWidget(_host(heading));

    expect(_icon, findsOneWidget);
    expect(find.byType(StratumCaret), findsNothing);
    expect(MenuItemRow.takesFocus(heading, tester.element(_row)), isFalse);
    expect(
      find.descendant(
        of: _row,
        matching: find.byWidgetPredicate(
          (widget) =>
              (widget is Focus &&
                  widget.canRequestFocus &&
                  !widget.skipTraversal) ||
              (widget is ContainerLayout && widget.interaction != null),
        ),
      ),
      findsNothing,
    );
  });

  testWidgets(
    'screen reader: a heading with a lead and a badge reads its label '
    'and the badge value alone',
    (tester) async {
      final handle = tester.ensureSemantics();
      const badge = StratumMenuItemBadge.text('New');
      await tester.pumpWidget(
        _host(const StratumMenuItem.groupHeading('Favorites', badge: badge)),
      );
      final bare = semanticsNodeCount(tester);

      await tester.pumpWidget(
        _host(
          const StratumMenuItem.groupHeading(
            'Favorites',
            badge: badge,
            lead: _emoji,
          ),
        ),
      );

      expect(_icon, findsOneWidget);
      expect(semanticsNodeCount(tester), bare);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Favorites')),
        matchesSemantics(label: 'Favorites', value: 'New', isHeader: true),
      );
      expect(find.bySemanticsLabel(RegExp('🎉')), findsNothing);
      handle.dispose();
    },
  );
}
