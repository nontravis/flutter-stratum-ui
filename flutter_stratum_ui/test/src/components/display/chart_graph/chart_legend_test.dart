import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:skeletonizer/skeletonizer.dart';

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_painted_text.dart';

Finder get _subject => find.byType(StratumChartLegend);

/// The shape that stands where the swatch goes while loading.
Finder get _loadingSquare => find.byType(SkeletonShape).first;

Widget _legend({
  String label = 'Direct',
  String? value = '28%',
  ColorEnum color = ColorEnum.brand,
  bool loading = false,
  WidgetSize? size,
  WidgetStyle? customStyle,
}) => StratumChartLegend(
  label: label,
  value: value,
  color: color,
  loading: loading,
  size: size,
  customStyle: customStyle,
);

/// The mark the legend draws before its label.
final Finder _swatch = find.byKey(const ValueKey('chart-legend-swatch'));

/// A mobile-wide window, where the theme adds nothing to a text size.
void _useMobileWindow(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

double? _fontSize(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.fontSize;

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
      expect(find.byType(StratumTextSkeleton), findsOneWidget);
      expect(tester.getSize(_loadingSquare), const Size(8, 8));
      expect(tester.widget<SkeletonShape>(_loadingSquare).radius, 3);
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

    testWidgets('an entry with no size keeps its look', (tester) async {
      _useMobileWindow(tester);
      await tester.pumpWidget(themedHost(_legend()));

      expect(tester.getSize(_swatch), const Size(8, 8));
      expect(_fontSize(tester, 'Direct'), 12);
      expect(_fontSize(tester, '28%'), 12);
    });

    testWidgets('a medium entry draws a 12 px dot and 14 px text', (
      tester,
    ) async {
      _useMobileWindow(tester);
      await tester.pumpWidget(
        themedHost(
          _legend(size: WidgetSize.medium),
          theme: defaultThemeSet.light,
        ),
      );

      expect(tester.getSize(_swatch), const Size(12, 12));
      expect(_fontSize(tester, 'Direct'), 14);
      expect(_fontSize(tester, '28%'), 14);
      final legend = tester.getRect(_subject);
      final swatch = tester.getRect(_swatch);
      final label = tester.getRect(find.text('Direct'));
      final value = tester.getRect(find.text('28%'));
      expect(swatch.left - legend.left, 6);
      expect(label.left - swatch.right, 6);
      expect(value.left - label.right, 6);
      expect(legend.right - value.right, 6);
      expect(legend.height, 24);
      final box = tester.widget<DecoratedBox>(
        find.descendant(of: _swatch, matching: find.byType(DecoratedBox)),
      );
      expect(
        (box.decoration as StyleDecoration).borderRadius,
        BorderRadius.circular(4),
      );
    });

    testWidgets('a loading medium entry holds the medium line', (tester) async {
      _useMobileWindow(tester);
      await tester.pumpWidget(
        themedHost(
          _legend(loading: true, size: WidgetSize.medium),
          theme: defaultThemeSet.light,
        ),
      );

      expect(tester.getSize(_loadingSquare), const Size(12, 12));
      expect(tester.widget<SkeletonShape>(_loadingSquare).radius, 3);
      expect(tester.getSize(find.byType(StratumTextSkeleton)).width, 48);
      expect(tester.getSize(_subject).height, 24);
    });

    testWidgets('any other size takes the nearer of the two steps', (
      tester,
    ) async {
      for (final size in WidgetSize.values) {
        await tester.pumpWidget(themedHost(_legend(size: size)));

        final side = size.index < WidgetSize.medium.index ? 8.0 : 12.0;
        expect(tester.getSize(_swatch), Size(side, side), reason: size.name);
      }
    });

    testWidgets('a custom height picks the step, and a custom size sets the '
        'box', (tester) async {
      for (final (height, side) in [(16.0, 8.0), (23.0, 8.0), (30.0, 12.0)]) {
        await tester.pumpWidget(
          themedHost(
            StratumChartLegend(
              label: 'Direct',
              customWidth: 150,
              customHeight: height,
            ),
          ),
        );

        expect(tester.getSize(_subject), Size(150, height));
        expect(tester.getSize(_swatch), Size(side, side), reason: '$height');
        expect(tester.getCenter(_swatch).dy, tester.getCenter(_subject).dy);
      }
    });

    testWidgets("an entry with no size stays small whatever the theme's "
        'default size is', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _legend(),
          theme: fakeTheme.copyWith(
            defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.huge),
          ),
        ),
      );

      expect(tester.getSize(_swatch), const Size(8, 8));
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

    testWidgets('contrast in every theme: the value at rest misses its floor '
        'on the light theme alone', (tester) async {
      final misses = <String, String>{};
      for (final MapEntry(:key, :value) in themes.entries) {
        await tester.pumpWidget(_pageHost(_legend(), theme: value));
        final page = value.color.background.defaults.normal;
        for (final PaintedText(:text, :ratio) in lowContrastText(
          page,
          within: _subject,
        )) {
          misses['$key $text'] = ratio.toStringAsFixed(2);
        }
      }

      expect(misses, {'light 28%': '3.98'});
    });

    test('contrast in every theme: every dot color meets 3:1 against the '
        'page', () {
      final failures = [
        for (final MapEntry(:key, :value) in themes.entries)
          for (final color in ColorEnum.values)
            if (contrastRatio(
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

    testWidgets('text scale: a medium entry at twice the text size shows no '
        'overflow', (tester) async {
      _useMobileWindow(tester);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            SizedBox(
              width: 120,
              child: _legend(
                label: 'Organic search',
                value: '22%',
                size: WidgetSize.medium,
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).width, lessThanOrEqualTo(120));
      expect(_fontSize(tester, 'Organic search'), 14);
      expect(tester.getSize(_subject).height, greaterThan(24));
    });

    for (final (axis, width, height) in [
      ('width', 80.0, null),
      ('height', null, 16.0),
    ]) {
      testWidgets('text scale: at twice the text size an entry with a custom '
          '$axis cuts no text', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              StratumChartLegend(
                label: 'Direct',
                value: '28%',
                customWidth: width,
                customHeight: height,
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final legend = tester.getRect(_subject);
        if (width != null) expect(legend.width, width);
        for (final text in ['Direct', '28%']) {
          final box = tester.renderObject<RenderBox>(find.text(text));
          expect(
            box.size.height,
            box.getMaxIntrinsicHeight(box.size.width),
            reason: text,
          );
          final drawn = tester.getRect(find.text(text));
          expect(legend.expandToInclude(drawn), legend, reason: text);
        }
      });
    }

    testWidgets("custom style: the style's height wins over a custom height, "
        'and its least height does not', (tester) async {
      for (final (style, height) in [
        (const WidgetStyle(height: 20), 20.0),
        (const WidgetStyle(minHeight: 20), 40.0),
      ]) {
        await tester.pumpWidget(
          themedHost(
            StratumChartLegend(
              label: 'Direct',
              customHeight: 40,
              customStyle: style,
            ),
          ),
        );

        expect(tester.getSize(_subject).height, height);
      }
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
