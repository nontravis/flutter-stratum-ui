import 'dart:io' show File, Platform;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_icon_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_style.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_part.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs_indicator.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:yaml/yaml.dart' show YamlMap, loadYaml;

import '../../common/fakes/fake_stratum_theme.dart';

const List<WidgetSize> _steps = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
];

Finder get _parts => find.byType(TabPart);

/// The rect of the box a tab paints, which the tap size's padding leaves alone.
Rect _paintedRect(WidgetTester tester, Finder part) => tester.getRect(
  find.descendant(of: part, matching: find.byType(TabPainted)),
);

/// A font family whose medium weight is wider than its regular one, which the
/// test font's is not.
const _weightedFamily = 'TabsRoboto';

/// Loads [_weightedFamily] from the Roboto files every Flutter SDK caches.
Future<void> _loadWeightedFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) fail('FLUTTER_ROOT is unset; run under flutter test.');
  final loader = FontLoader(_weightedFamily);
  for (final face in ['Regular', 'Medium']) {
    final file = File(
      '$root/bin/cache/artifacts/material_fonts/Roboto-$face.ttf',
    );
    loader.addFont(file.readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}

/// The fake theme with the body type drawn in [_weightedFamily].
StratumThemeData _weightedTheme() {
  const type = '{ weight: 400, sizes: { s12: { spaceHeight: 4 } } }';
  final document = loadYaml('''
typography:
  fonts:
    weighted: { family: $_weightedFamily }
  families:
    default:
      header: weighted
      paragraph: weighted
      body: weighted
      table: weighted
      number: weighted
      code: weighted
      mono: weighted
  types:
    header: $type
    paragraph: $type
    number: $type
    code: $type
    body: $type
''') as YamlMap;
  return fakeStratumTheme(
    typography: StratumTypography.fromYaml(document['typography'] as YamlMap),
  );
}

void main() {
  group('a tab keeps its size when it is selected', () {
    setUpAll(_loadWeightedFont);

    const labels = [
      'Overview',
      'Notification settings',
      'Billing and invoices',
    ];

    Widget bar(
      int selected, {
      StratumTabsStyle style = StratumTabsStyle.filled,
      StratumTabsDirection direction = StratumTabsDirection.horizontal,
      StratumTabIconPosition iconPosition = StratumTabIconPosition.start,
      WidgetSize size = WidgetSize.medium,
      double? width,
      bool icons = false,
      bool closable = false,
      Widget? badge,
      bool equalWidth = false,
      double textScale = 1,
      TextDirection textDirection = TextDirection.ltr,
    }) => themedHost(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: SizedBox(
          height: 600,
          child: Align(
            alignment: Alignment.topLeft,
            child: StratumTabs(
              items: [
                for (final label in labels)
                  StratumTabItem(
                    label: label,
                    closable: closable,
                    badge: badge,
                    icon: icons ? const Icon(PhosphorIconsRegular.x) : null,
                  ),
              ],
              selectedIndex: selected,
              style: style,
              size: size,
              direction: direction,
              iconPosition: iconPosition,
              customWidth: width,
              equalWidth: equalWidth,
            ),
          ),
        ),
      ),
      theme: _weightedTheme(),
      textDirection: textDirection,
    );

    int linesOf(String label, TextStyle style, double width, double scale) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.linear(scale),
      )..layout(maxWidth: width);
      final lines = painter.computeLineMetrics().length;
      painter.dispose();
      return lines;
    }

    /// The narrowest bar of [build] in which the medium text of an unselected
    /// label takes a line more than its regular text, and that label's index.
    Future<({double width, int label})> widthOfExtraLine(
      WidgetTester tester,
      Widget Function(double width) build, {
      required double textScale,
    }) async {
      for (var width = 90 * textScale; width <= 240 * textScale; width++) {
        await tester.pumpWidget(build(width));
        TextStyle styleOf(int i) =>
            tester.widget<Text>(find.text(labels[i])).style!;
        // The first tab is the selected one, so it alone draws medium text.
        for (var i = 1; i < labels.length; i++) {
          final room = tester
              .renderObject<RenderParagraph>(find.text(labels[i]))
              .constraints
              .maxWidth;
          if (linesOf(labels[i], styleOf(0), room, textScale) >
              linesOf(labels[i], styleOf(i), room, textScale)) {
            return (width: width, label: i);
          }
        }
      }
      fail('No width gives the medium text a line more.');
    }

    /// The painted box of each tab, from the first one's corner: the bar can
    /// scroll on a selection.
    List<Rect> tabRects(WidgetTester tester) {
      final rects = [
        for (var i = 0; i < labels.length; i++)
          _paintedRect(tester, _parts.at(i)),
      ];
      return [for (final rect in rects) rect.shift(-rects.first.topLeft)];
    }

    /// Where the letters of each label sit, from its tab's corner: the start
    /// edge and the middle, or the top center below an icon.
    List<Offset> anchors(
      WidgetTester tester, {
      required bool centered,
      required TextDirection textDirection,
    }) => [
      for (var i = 0; i < labels.length; i++)
        () {
          final text = tester.getRect(find.text(labels[i]));
          final anchor = centered
              ? text.topCenter
              : textDirection == TextDirection.ltr
              ? text.centerLeft
              : text.centerRight;
          return anchor - _paintedRect(tester, _parts.at(i)).topLeft;
        }(),
    ];

    Future<void> expectSameBar(
      WidgetTester tester,
      Widget Function(int selected) build, {
      bool centered = false,
      TextDirection textDirection = TextDirection.ltr,
      int to = 1,
      String? reason,
    }) async {
      await tester.pumpWidget(build(0));
      await tester.pumpAndSettle();
      final rects = tabRects(tester);
      final starts = anchors(
        tester,
        centered: centered,
        textDirection: textDirection,
      );

      await tester.pumpWidget(build(to));
      await tester.pumpAndSettle();

      expect(tabRects(tester), rects, reason: reason);
      final moved = anchors(
        tester,
        centered: centered,
        textDirection: textDirection,
      );
      for (var i = 0; i < labels.length; i++) {
        // Within the half pixel the weight itself takes on each side.
        expect(
          (moved[i] - starts[i]).distance,
          lessThan(centered ? 1 : 0.01),
          reason: '$reason label $i',
        );
      }
      expect(
        tester.getRect(find.byType(TabsIndicator)),
        _paintedRect(tester, _parts.at(to)),
        reason: reason,
      );
    }

    for (final style in StratumTabsStyle.values) {
      for (final size in _steps) {
        testWidgets('a horizontal ${style.name} ${size.name} bar', (
          tester,
        ) async {
          await expectSameBar(
            tester,
            (selected) => bar(selected, style: style, size: size),
          );
        });
      }
    }

    for (final (name, iconPosition, closable, badge) in [
      ('an icon before the label', StratumTabIconPosition.start, false, false),
      ('an icon above the label', StratumTabIconPosition.top, false, false),
      ('a badge and a close button', StratumTabIconPosition.start, true, true),
    ]) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('a horizontal bar with $name at text scale $textScale', (
          tester,
        ) async {
          await expectSameBar(
            tester,
            (selected) => bar(
              selected,
              icons: true,
              iconPosition: iconPosition,
              closable: closable,
              badge: badge ? const SizedBox(width: 12, height: 12) : null,
              textScale: textScale,
            ),
            centered: iconPosition == StratumTabIconPosition.top,
          );
        });

        testWidgets('a vertical bar with $name at text scale $textScale, where '
            'only the medium text wraps a line more and where neither '
            'does', (tester) async {
          Widget vertical(int selected, double width) => bar(
            selected,
            direction: StratumTabsDirection.vertical,
            width: width,
            icons: true,
            iconPosition: iconPosition,
            closable: closable,
            badge: badge ? const SizedBox(width: 12, height: 12) : null,
            textScale: textScale,
          );
          final wrap = await widthOfExtraLine(
            tester,
            (width) => vertical(0, width),
            textScale: textScale,
          );
          if (iconPosition == StratumTabIconPosition.start) {
            final icon = find.descendant(
              of: _parts.at(wrap.label),
              matching: find.byType(Icon),
            );
            expect(
              tester.getCenter(find.text(labels[wrap.label])).dy,
              closeTo(tester.getCenter(icon).dy, 0.01),
              reason: 'a resting label stays level with its icon',
            );
          }

          for (final width in [wrap.width, 240 * textScale]) {
            await expectSameBar(
              tester,
              (selected) => vertical(selected, width),
              to: wrap.label,
              centered: iconPosition == StratumTabIconPosition.top,
              reason: 'width $width',
            );
          }
        });
      }
    }

    testWidgets('a bar of equal tabs', (tester) async {
      await expectSameBar(
        tester,
        (selected) => bar(selected, equalWidth: true),
        centered: true,
      );
    });

    testWidgets('a text selection over the bar takes each label once', (
      tester,
    ) async {
      String? copied;
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: SelectionArea(
              onSelectionChanged: (content) => copied = content?.plainText,
              child: bar(0),
            ),
          ),
        ),
      );

      final mouse = await tester.startGesture(
        tester.getTopLeft(find.byType(StratumTabs)) + const Offset(1, 1),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await mouse.moveTo(tester.getBottomRight(find.byType(StratumTabs)));
      await mouse.up();
      await tester.pumpAndSettle();

      expect(copied, labels.join());
    });

    testWidgets('a right-to-left bar keeps the right edge of each label', (
      tester,
    ) async {
      await expectSameBar(
        tester,
        (selected) => bar(selected, textDirection: TextDirection.rtl),
        textDirection: TextDirection.rtl,
      );
    });
  });
}
