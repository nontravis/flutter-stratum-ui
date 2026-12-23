import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_diff.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_compare_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_percent.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_painted_text.dart';

Finder get _subject => find.byType(StratumChartArrowDiff);

/// The painted arrow under the subject: none when no arrow draws.
Finder get _arrow =>
    find.descendant(of: _subject, matching: find.byType(CustomPaint));

Widget _diff(
  double percent, {
  String? upLabel,
  String? downLabel,
  String? noChangeLabel,
  WidgetStyle? customStyle,
}) => StratumChartArrowDiff(
  percent: percent,
  upLabel: upLabel,
  downLabel: downLabel,
  noChangeLabel: noChangeLabel,
  customStyle: customStyle,
);

/// The text the diff shows.
String _shownText(WidgetTester tester) => tester
    .widget<Text>(find.descendant(of: _subject, matching: find.byType(Text)))
    .data!;

/// The color of the shown text.
Color? _textColor(WidgetTester tester) => tester
    .widget<Text>(find.descendant(of: _subject, matching: find.byType(Text)))
    .style
    ?.color;

/// [child] on the page background of [theme], else [fakeTheme], so contrast
/// reads real colors.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

Widget _inLocale(String language, Widget child) => Localizations(
  locale: Locale(language),
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: child,
);

/// How many semantics nodes the tree holds under the test host.
int _semanticsNodeCount(WidgetTester tester) {
  var count = 0;
  void visit(SemanticsNode node) {
    count++;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
  final root = owner.rootSemanticsNode;
  if (root != null) visit(root);
  return count;
}

/// The innermost semantics node under the root: the diff's own, since it
/// adds no node below it.
SemanticsNode _diffNode(WidgetTester tester) {
  var node = tester
      .binding
      .renderViews
      .first
      .owner!
      .semanticsOwner!
      .rootSemanticsNode!;
  while (node.childrenCount > 0) {
    final children = <SemanticsNode>[];
    node.visitChildren((child) {
      children.add(child);
      return true;
    });
    node = children.single;
  }
  return node;
}

void main() {
  group('StratumChartArrowDiff', () {
    testWidgets('rise and fall draw their arrow, color, and sign', (
      tester,
    ) async {
      final theme = fakeTheme.color;

      await tester.pumpWidget(themedHost(_diff(1.54)));
      expect(_shownText(tester), '+1.54%');
      expect(_textColor(tester), theme.text.color.positive);
      expect(
        tester.renderObject(_arrow),
        paints
          ..line(color: theme.border.color.positive)
          // The head at the top, so the arrow rises.
          ..path(
            color: theme.icon.color.positive,
            includes: const [Offset(3, 1)],
            excludes: const [Offset(3, 52)],
          )
          ..rect(color: theme.icon.color.positive),
      );

      await tester.pumpWidget(themedHost(_diff(-1.54)));
      expect(_shownText(tester), '−1.54%');
      expect(_textColor(tester), theme.text.color.negative);
      expect(
        tester.renderObject(_arrow),
        paints
          ..line(color: theme.border.color.negative)
          // The head at the bottom, so the arrow falls.
          ..path(
            color: theme.icon.color.negative,
            includes: const [Offset(3, 52)],
            excludes: const [Offset(3, 1)],
          )
          ..rect(color: theme.icon.color.negative),
      );
    });

    testWidgets('the rise shows its text above the arrow and the fall below', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_diff(1.54)));
      expect(
        tester.getBottomLeft(find.byType(Text)).dy,
        lessThanOrEqualTo(tester.getTopLeft(_arrow).dy),
      );

      await tester.pumpWidget(themedHost(_diff(-1.54)));
      expect(
        tester.getTopLeft(find.byType(Text)).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(_arrow).dy),
      );
    });

    for (final direction in TextDirection.values) {
      testWidgets('the percent stays on one line, centered on the arrow, in a '
          'narrower slot in ${direction.name}', (tester) async {
        final text = find.descendant(of: _subject, matching: find.byType(Text));
        await tester.pumpWidget(
          themedHost(_diff(123456.78), textDirection: direction),
        );
        final line = tester.getSize(text);

        await tester.pumpWidget(
          themedHost(
            SizedBox(width: 6, child: _diff(123456.78)),
            textDirection: direction,
          ),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(text), line);
        expect(
          tester.getCenter(text).dx,
          closeTo(tester.getCenter(_arrow).dx, 0.01),
        );
        expect(
          tester.getSize(_subject),
          Size(6, line.height + StratumChartArrowDiff.arrowHeight),
        );
      });
    }

    testWidgets(
      'the percent text takes the number style at its smallest size',
      (tester) async {
        late TextStyle expected;
        await tester.pumpWidget(
          themedHost(
            Builder(
              builder: (context) {
                expected = StratumTextStyle.number.s10.build(context);
                return _diff(1.54);
              },
            ),
          ),
        );

        final style = tester
            .widget<Text>(
              find.descendant(of: _subject, matching: find.byType(Text)),
            )
            .style!;
        expect(style.fontSize, expected.fontSize);
        expect(style.fontFamily, expected.fontFamily);
        expect(style.fontWeight, expected.fontWeight);
      },
    );

    for (final (language, percent, shown) in [
      ('en', 1.54, '+1.54%'),
      ('de', 1.54, '+1,54%'),
      ('th', 1.54, '+1.54%'),
      ('en', 1234.5, '+1,234.50%'),
      ('de', -1234.5, '−1.234,50%'),
      ('en', 0.1, '+0.10%'),
      ('en', 2.5, '+2.50%'),
      ('en', 0.005, '+0.01%'),
      ('en', -0.005, '\u22120.01%'),
    ]) {
      testWidgets('percent formats by locale: $percent in $language shows '
          '$shown', (tester) async {
        await tester.pumpWidget(
          themedHost(_inLocale(language, _diff(percent))),
        );

        expect(_shownText(tester), shown);
      });
    }

    testWidgets('zero change draws no arrow and a neutral 0.00%', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_diff(0)));

      expect(_arrow, findsNothing);
      expect(_shownText(tester), '0.00%');
      expect(_textColor(tester), fakeTheme.color.text.defaults.primary);
    });

    testWidgets('a change that rounds to zero reads as zero, never a signed '
        '0.00%', (tester) async {
      for (final percent in [0.004, 0.0049, -0.0049, -0.0]) {
        await tester.pumpWidget(themedHost(_diff(percent)));

        expect(_arrow, findsNothing, reason: '$percent');
        expect(_shownText(tester), '0.00%', reason: '$percent');
      }
    });

    test('a percent that is not finite rounds to no change, so a release '
        'build never throws', () {
      expect(roundedChartPercent(double.nan), 0);
      expect(roundedChartPercent(double.infinity), 0);
      expect(roundedChartPercent(double.negativeInfinity), 0);
      expect(roundedChartPercent(-1.236), 1.24);
      expect(roundedChartPercent(0.0049), 0);
      expect(roundedChartPercent(0.005), 0.01);
    });

    testWidgets('a percent that is not finite asserts', (tester) async {
      expect(
        () => StratumChartArrowDiff(percent: double.nan),
        throwsAssertionError,
      );
      expect(
        () => StratumChartArrowDiff(percent: double.infinity),
        throwsAssertionError,
      );
      expect(
        () => StratumChartArrowDiff(percent: double.negativeInfinity),
        throwsAssertionError,
      );
    });
  });

  group('StratumChartArrowDiff accessibility gate', () {
    for (final (language, percent, expected) in [
      ('en', 1.54, 'Up 1.54 percent'),
      ('en', -3.2, 'Down 3.20 percent'),
      ('en', 0.0, 'No change'),
      ('th', 1.54, 'เพิ่มขึ้น 1.54 เปอร์เซ็นต์'),
      ('th', -3.2, 'ลดลง 3.20 เปอร์เซ็นต์'),
      ('th', 0.0, 'ไม่เปลี่ยนแปลง'),
    ]) {
      testWidgets('arrow reads its direction and percent: in $language '
          '$percent reads $expected', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(_inLocale(language, _diff(percent))),
        );
        await tester.pump();

        expect(_diffNode(tester), matchesSemantics(label: expected));
        handle.dispose();
      });
    }

    testWidgets('arrow reads its direction and percent: a German locale '
        'reads the decimal mark', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_inLocale('de', _diff(1.54))));
      await tester.pump();

      // German has no built-in table, so English words read with the
      // locale's digits.
      expect(_diffNode(tester), matchesSemantics(label: 'Up 1,54 percent'));
      handle.dispose();
    });

    testWidgets('screen reader: each label prop replaces its phrase', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      const up = 'Up from last month';
      const down = 'Down from last month';
      const none = 'Same as last month';

      await tester.pumpWidget(
        themedHost(
          _diff(1.54, upLabel: up, downLabel: down, noChangeLabel: none),
        ),
      );
      expect(_diffNode(tester), matchesSemantics(label: up));

      await tester.pumpWidget(
        themedHost(
          _diff(-1.54, upLabel: up, downLabel: down, noChangeLabel: none),
        ),
      );
      expect(_diffNode(tester), matchesSemantics(label: down));

      await tester.pumpWidget(
        themedHost(_diff(0, upLabel: up, downLabel: down, noChangeLabel: none)),
      );
      expect(_diffNode(tester), matchesSemantics(label: none));
      handle.dispose();
    });

    testWidgets('screen reader: the diff adds one node and the arrow and '
        'text add none', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_diff(1.54)));
      final withDiff = _semanticsNodeCount(tester);
      await tester.pumpWidget(themedHost(const SizedBox.shrink()));

      expect(withDiff, _semanticsNodeCount(tester) + 1);
      handle.dispose();
    });

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      for (final percent in [1.54, -1.54, 0.0]) {
        await tester.pumpWidget(_pageHost(_diff(percent)));
        await expectLater(
          tester,
          meetsGuideline(textContrastGuideline),
          reason: '$percent',
        );
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });

    final themes = <String, StratumThemeData>{
      'light': defaultThemeSet.light,
      'dark': defaultThemeSet.dark!,
      'high contrast light': defaultThemeSet.highContrastLight!,
      'high contrast dark': defaultThemeSet.highContrastDark!,
    };
    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final MapEntry(:key, :value) in themes.entries) {
        for (final percent in [1.54, -1.54, 0.0]) {
          await tester.pumpWidget(_pageHost(_diff(percent), theme: value));
          await expectLater(
            tester,
            meetsGuideline(textContrastGuideline),
            reason: '$key $percent',
          );
        }
      }
      handle.dispose();
    });

    testWidgets('contrast in every theme: the percent text holds the text '
        'floor', (tester) async {
      for (final theme in themes.values) {
        final page = theme.color.background.defaults.normal;
        for (final percent in [1.54, -1.54]) {
          await tester.pumpWidget(_pageHost(_diff(percent), theme: theme));
          await tester.pumpAndSettle();

          expect(
            paintedTextRatios(page, within: _subject),
            isNotEmpty,
            reason: '$percent',
          );
          expectListedTextGapRatios(theme);
          expect(
            lowContrastText(
              page,
              within: _subject,
              except: listedTextGaps(theme),
            ),
            isEmpty,
            reason: '$percent',
          );
        }
      }
    });

    test('contrast in every theme: the arrow shaft, head, and base meet 3:1 '
        'against the page', () {
      final failures = [
        for (final MapEntry(:key, :value) in themes.entries)
          for (final (name, color) in [
            ('positive', value.color.icon.color.positive),
            ('negative', value.color.icon.color.negative),
            ('positive shaft', value.color.border.color.positive),
            ('negative shaft', value.color.border.color.negative),
          ])
            if (contrastRatio(color, value.color.background.defaults.normal) <
                3)
              '$key $name',
      ];

      expect(failures, isEmpty);
    });

    testWidgets('text scale: twice the text size grows the text and shows '
        'no overflow', (tester) async {
      await tester.pumpWidget(
        themedHost(SizedBox(width: 120, child: _diff(1.54))),
      );
      final normal = tester.getSize(find.byType(Text));

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(SizedBox(width: 120, child: _diff(1.54))),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(Text)).height,
        greaterThan(normal.height),
      );
      expect(tester.getSize(_subject).width, lessThanOrEqualTo(120));
    });

    // The arrow and the text are colored, so the arrow's shape and the sign
    // carry the direction.
    testWidgets('color-only meaning: under high contrast the sign and the '
        'words carry the direction, so color is never the only cue', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_highContrastHost(_diff(-1.54)));

      expect(_shownText(tester), startsWith('−'));
      expect(_arrow, findsOneWidget);
      expect(_diffNode(tester), matchesSemantics(label: 'Down 1.54 percent'));
      handle.dispose();
    });

    testWidgets('theme look: the arrow and the text follow the theme', (
      tester,
    ) async {
      final light = defaultThemeSet.light;
      final dark = defaultThemeSet.dark!;
      await tester.pumpWidget(themedHost(_diff(1.54), theme: light));
      expect(_textColor(tester), light.color.text.color.positive);
      expect(
        tester.renderObject(_arrow),
        paints..path(color: light.color.icon.color.positive),
      );

      await tester.pumpWidget(themedHost(_diff(1.54), theme: dark));
      expect(_textColor(tester), dark.color.text.color.positive);
      expect(
        tester.renderObject(_arrow),
        paints..path(color: dark.color.icon.color.positive),
      );
      expect(
        light.color.text.color.positive,
        isNot(dark.color.text.color.positive),
      );
    });

    testWidgets('custom style: a passed field shows and the rest keep the '
        'theme', (tester) async {
      const custom = Color(0xFFFF0000);
      await tester.pumpWidget(
        themedHost(
          _diff(1.54, customStyle: const WidgetStyle(backgroundColor: custom)),
        ),
      );

      final root = find
          .descendant(of: _subject, matching: find.byType(DecoratedBox))
          .first;
      expect(
        (tester.widget<DecoratedBox>(root).decoration as StyleDecoration).color,
        custom,
      );
      expect(_shownText(tester), '+1.54%');
      expect(_textColor(tester), fakeTheme.color.text.color.positive);
    });

    testWidgets(
      'the compare marker measures to the height its diff lays out at',
      (tester) async {
        for (final scale in [1.0, 2.0]) {
          for (final percent in [1.54, -1.54, 0.0]) {
            late double expected;
            await tester.pumpWidget(
              themedHost(
                MediaQuery(
                  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                  child: Builder(
                    builder: (context) {
                      expected = ChartCompareMarker.heightAt(context, percent);
                      return Align(
                        alignment: Alignment.topLeft,
                        child: _diff(percent),
                      );
                    },
                  ),
                ),
              ),
            );

            expect(
              expected,
              closeTo(tester.getSize(_subject).height, 0.01),
              reason: '$scale $percent',
            );
          }
        }
      },
    );
  });
}
