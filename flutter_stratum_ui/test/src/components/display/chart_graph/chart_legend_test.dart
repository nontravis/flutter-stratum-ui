import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:skeletonizer/skeletonizer.dart';

import '../../common/fakes/fake_stratum_theme.dart';

Finder get _subject => find.byType(StratumChartLegend);

Widget _legend({
  String label = 'Direct',
  String? value = '28%',
  ColorEnum color = ColorEnum.brand,
  bool loading = false,
  WidgetStyle? customStyle,
}) => StratumChartLegend(
  label: label,
  value: value,
  color: color,
  loading: loading,
  customStyle: customStyle,
);

/// The 8 px mark the legend draws before its label.
final Finder _swatch = find.byKey(const ValueKey('chart-legend-swatch'));

/// The fill of the dot inside the legend.
Color? _dotFill(WidgetTester tester) {
  final box = find
      .descendant(of: _swatch, matching: find.byType(DecoratedBox))
      .first;
  return (tester.widget<DecoratedBox>(box).decoration as StyleDecoration).color;
}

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

/// The contrast ratio of two opaque colors.
double _ratio(Color a, Color b) {
  final lighter = math.max(a.computeLuminance(), b.computeLuminance());
  final darker = math.min(a.computeLuminance(), b.computeLuminance());
  return (lighter + 0.05) / (darker + 0.05);
}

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

/// The innermost semantics node under the root: the legend's own, since it
/// adds no node below it.
SemanticsNode _legendNode(WidgetTester tester) {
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
  group('StratumChartLegend', () {
    testWidgets('legend shows dot, label, and value', (tester) async {
      await tester.pumpWidget(themedHost(_legend()));

      expect(_swatch, findsOneWidget);
      expect(find.text('Direct'), findsOneWidget);
      expect(find.text('28%'), findsOneWidget);
      expect(tester.getSize(_swatch), const Size(8, 8));
      expect(
        tester.getTopLeft(_swatch).dx,
        lessThan(tester.getTopLeft(find.text('Direct')).dx),
        reason: 'the dot comes first',
      );
      expect(
        tester.getTopLeft(find.text('Direct')).dx,
        lessThan(tester.getTopLeft(find.text('28%')).dx),
        reason: 'the value follows the label',
      );

      await tester.pumpWidget(themedHost(_legend(value: null)));
      expect(find.text('Direct'), findsOneWidget);
      expect(find.text('28%'), findsNothing);
    });

    testWidgets(
      'legend dot matches the series color for every color, red, green, and '
      'amber included',
      (tester) async {
        for (final color in ColorEnum.values) {
          late Color expected;
          await tester.pumpWidget(
            themedHost(
              Builder(
                builder: (context) {
                  expected = chartColorOf(context, color);
                  return _legend(color: color);
                },
              ),
            ),
          );

          expect(_dotFill(tester), expected, reason: color.name);
        }
      },
    );

    testWidgets('a null color draws the brand color', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumChartLegend(label: 'Direct', color: null)),
      );

      expect(_dotFill(tester), fakeTheme.color.icon.color[ColorEnum.brand]);
    });

    testWidgets('swatch is a rounded square, not a full circle', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_legend()));

      final box = tester.widget<DecoratedBox>(
        find.descendant(of: _swatch, matching: find.byType(DecoratedBox)),
      );
      final radius = (box.decoration as StyleDecoration).borderRadius;
      expect(radius, BorderRadius.circular(3));
    });

    testWidgets('legend loading form', (tester) async {
      await tester.pumpWidget(themedHost(_legend(loading: true)));

      expect(find.text('Direct'), findsNothing);
      expect(find.text('28%'), findsNothing);
      expect(_swatch, findsNothing);
      expect(find.byType(StratumSquareSkeleton), findsOneWidget);
      expect(find.byType(StratumTextSkeleton), findsOneWidget);
      expect(
        tester.getSize(find.byType(StratumSquareSkeleton)),
        const Size(8, 8),
      );
      expect(tester.getSize(find.byType(StratumTextSkeleton)).width, 42);
    });

    testWidgets('a blank value draws and reads as no value', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_legend(value: '')));
      final blankWidth = tester.getSize(_subject).width;
      expect(find.byType(Text), findsOneWidget);
      expect(_legendNode(tester), matchesSemantics(label: 'Direct'));

      await tester.pumpWidget(themedHost(_legend(value: '  ')));
      expect(find.byType(Text), findsOneWidget);

      await tester.pumpWidget(themedHost(_legend(value: null)));
      expect(tester.getSize(_subject).width, blankWidth);
      handle.dispose();
    });

    testWidgets('legend takes no focus and no tap', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_legend()));

      final focuses = tester.widgetList<Focus>(
        find.descendant(of: _subject, matching: find.byType(Focus)),
      );
      expect(
        [for (final focus in focuses) focus.canRequestFocus],
        everyElement(isFalse),
        reason: 'any Focus under the legend must refuse focus',
      );
      expect(
        find.descendant(of: _subject, matching: find.byType(InkWell)),
        findsNothing,
      );
      expect(
        find.descendant(of: _subject, matching: find.byType(GestureDetector)),
        findsNothing,
      );
      final legend = _legendNode(tester);
      // matchesSemantics fails on any flag or action it is not given, so a
      // focusable or tappable node would not match.
      expect(legend, matchesSemantics(label: 'Direct', value: '28%'));
      final node = legend.getSemanticsData();
      expect(node.hasAction(SemanticsAction.tap), isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus?.context, isNull);
      handle.dispose();
    });

    testWidgets('a legend with no text asserts', (tester) async {
      expect(() => StratumChartLegend(label: ''), throwsAssertionError);
    });
  });

  group('StratumChartLegend accessibility gate', () {
    for (final (language, label, value, loading) in [
      ('en', 'Direct', '28%', 'Loading'),
      ('th', 'ทางตรง', '28%', 'กำลังโหลด'),
    ]) {
      testWidgets('legend reads label and value: in $language one node reads '
          'the label then the value', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(_inLocale(language, _legend(label: label, value: value))),
        );
        await tester.pump();

        expect(
          _legendNode(tester),
          matchesSemantics(label: label, value: value),
        );
        handle.dispose();
      });

      testWidgets('screen reader: in $language a loading legend reads '
          '$loading with no value', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            _inLocale(
              language,
              _legend(label: label, value: value, loading: true),
            ),
          ),
        );
        await tester.pump();

        expect(_legendNode(tester), matchesSemantics(label: loading));
        handle.dispose();
      });
    }

    testWidgets(
      'screen reader: the legend adds one node and the dot adds none',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_legend()));
        final withLegend = _semanticsNodeCount(tester);
        await tester.pumpWidget(themedHost(const SizedBox.shrink()));

        expect(withLegend, _semanticsNodeCount(tester) + 1);
        handle.dispose();
      },
    );

    testWidgets('screen reader: a legend with no value reads its label only', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_legend(value: null)));

      expect(_legendNode(tester), matchesSemantics(label: 'Direct'));
      handle.dispose();
    });

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_legend()));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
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
        await tester.pumpWidget(_pageHost(_legend(), theme: value));
        await expectLater(
          tester,
          meetsGuideline(textContrastGuideline),
          reason: key,
        );
      }
      handle.dispose();
    });

    test('contrast in every theme: every dot color meets 3:1 against the '
        'page', () {
      final failures = [
        for (final MapEntry(:key, :value) in themes.entries)
          for (final color in ColorEnum.values)
            if (_ratio(
                  value.color.icon.color[color]!,
                  value.color.background.defaults.normal,
                ) <
                3)
              '$key ${color.name}',
      ];

      expect(failures, isEmpty);
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets(
        'reduced motion: with $source reduced motion the loading shimmer '
        '${reduced ? 'stops' : 'runs'}',
        (tester) async {
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                disableAnimations: app,
                reduceMotion: platform,
              ),
              child: themedHost(_legend(loading: true)),
            ),
          );
          await tester.pump(const Duration(milliseconds: 500));

          expect(tester.hasRunningAnimations, !reduced);
          if (reduced) {
            final effect = Skeletonizer.of(
              tester.element(find.byType(BoneRenderObjectWidget).first),
            ).config.effect;
            expect(effect, isA<SolidColorEffect>());
          }
        },
      );
    }

    testWidgets('text scale: twice the text size wraps the text and shows no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            SizedBox(
              width: 120,
              child: _legend(label: 'Organic search', value: '22%'),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).width, lessThanOrEqualTo(120));
      expect(
        tester.getSize(_subject).height,
        greaterThan(16),
        reason: 'the legend grows with the text',
      );
    });

    // The dot is color alone, so the label and the value carry the meaning.
    testWidgets('color-only meaning: under high contrast the label and the '
        'value read as text, so the dot is never the only cue', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_highContrastHost(_legend(color: ColorEnum.red)));

      expect(find.text('Direct'), findsOneWidget);
      expect(find.text('28%'), findsOneWidget);
      expect(
        _legendNode(tester),
        matchesSemantics(label: 'Direct', value: '28%'),
      );
      handle.dispose();
    });

    testWidgets('theme look: the dot and the text follow the theme', (
      tester,
    ) async {
      final light = defaultThemeSet.light;
      final dark = defaultThemeSet.dark!;
      await tester.pumpWidget(themedHost(_legend(), theme: light));
      expect(_dotFill(tester), light.color.icon.color[ColorEnum.brand]);
      final lightText = tester.widget<Text>(find.text('Direct')).style?.color;
      expect(lightText, light.color.text.defaults.primary);

      await tester.pumpWidget(themedHost(_legend(), theme: dark));
      expect(_dotFill(tester), dark.color.icon.color[ColorEnum.brand]);
      final darkText = tester.widget<Text>(find.text('Direct')).style?.color;
      expect(darkText, dark.color.text.defaults.primary);
      expect(lightText, isNot(darkText));
    });

    testWidgets('custom style: a passed field shows and the rest keep the '
        'theme', (tester) async {
      const custom = Color(0xFFFF0000);
      await tester.pumpWidget(
        themedHost(
          _legend(customStyle: const WidgetStyle(backgroundColor: custom)),
        ),
      );

      final root = find
          .descendant(of: _subject, matching: find.byType(DecoratedBox))
          .first;
      expect(
        (tester.widget<DecoratedBox>(root).decoration as StyleDecoration).color,
        custom,
      );
      expect(find.text('Direct'), findsOneWidget);
      expect(tester.getSize(_swatch), const Size(8, 8));
    });

    testWidgets('custom style: a passed field reaches the loading look', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _legend(
            loading: true,
            customStyle: const WidgetStyle(backgroundColor: Color(0xFFFF0000)),
          ),
        ),
      );

      final root = find
          .descendant(of: _subject, matching: find.byType(DecoratedBox))
          .first;
      expect(
        (tester.widget<DecoratedBox>(root).decoration as StyleDecoration).color,
        const Color(0xFFFF0000),
      );
    });
  });
}
