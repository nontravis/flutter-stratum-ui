import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_drawn_rods.dart';
import 'chart_reading_probe.dart';

const _slices = [
  StratumPieSlice(label: 'Direct', value: 28, color: ColorEnum.red),
  StratumPieSlice(label: 'Organic', value: 22, color: ColorEnum.green),
  StratumPieSlice(label: 'Referral', value: 50, color: ColorEnum.blue),
];

Widget _chart(
  List<StratumPieSlice> slices, {
  double? customSize,
  bool loading = false,
  String? loadingLabel,
  String? noDataLabel,
  String? chartTypeLabel,
  String? semanticsLabel,
  WidgetStyle? customStyle,
}) => Center(
  child: StratumPieChart(
    chartTypeLabel: chartTypeLabel,
    semanticsLabel: semanticsLabel,
    customStyle: customStyle,
    slices: slices,
    customSize: customSize,
    loading: loading,
    loadingLabel: loadingLabel,
    noDataLabel: noDataLabel,
  ),
);

Future<PieChartData> _data(
  WidgetTester tester,
  List<StratumPieSlice> slices,
) async {
  await tester.pumpWidget(themedHost(_chart(slices)));
  return tester.widget<PieChart>(find.byType(PieChart)).data;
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

double _ratio(Color a, Color b) {
  final lighter = math.max(a.computeLuminance(), b.computeLuminance());
  final darker = math.min(a.computeLuminance(), b.computeLuminance());
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('StratumPieChart', () {
    testWidgets('slices share the ring in their colors', (tester) async {
      final data = await _data(tester, _slices);
      final context = tester.element(find.byType(PieChart));

      expect([for (final s in data.sections) s.value], [28, 22, 50]);
      expect(
        [for (final s in data.sections) s.color],
        [
          chartColorOf(context, ColorEnum.red),
          chartColorOf(context, ColorEnum.green),
          chartColorOf(context, ColorEnum.blue),
        ],
      );
      expect(data.sectionsSpace, greaterThan(0));
      expect(data.sections.first.cornerRadius, greaterThan(0));
      expect(data.centerSpaceRadius, closeTo(250 / 2 * 0.8, 0.001));
    });

    testWidgets('no positive slice draws the empty ring', (tester) async {
      for (final slices in [
        <StratumPieSlice>[],
        const [
          StratumPieSlice(label: 'a', value: 0, color: ColorEnum.red),
          StratumPieSlice(label: 'b', value: -3, color: ColorEnum.green),
          StratumPieSlice(label: 'c', value: double.nan, color: ColorEnum.blue),
        ],
      ]) {
        final data = await _data(tester, slices);
        final theme = tester.element(find.byType(PieChart)).theme;

        expect(data.sections, hasLength(1));
        expect(
          data.sections.single.color,
          theme.color.background.control.progress,
        );
        expect(data.sections.single.value.isFinite, isTrue);
        expect(data.sectionsSpace, 0);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('one slice draws a whole ring with no gap', (tester) async {
      final data = await _data(tester, const [
        StratumPieSlice(label: 'a', value: 9, color: ColorEnum.red),
      ]);

      expect(data.sections, hasLength(1));
      expect(data.sectionsSpace, 0);
      expect(data.sections.single.cornerRadius, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a slice with no share leaves no gap sliver', (tester) async {
      final data = await _data(tester, const [
        StratumPieSlice(label: 'a', value: 5, color: ColorEnum.red),
        StratumPieSlice(label: 'b', value: 0, color: ColorEnum.green),
        StratumPieSlice(label: 'c', value: 5, color: ColorEnum.blue),
        StratumPieSlice(
          label: 'd',
          value: double.infinity,
          color: ColorEnum.amber,
        ),
      ]);

      expect([for (final s in data.sections) s.value], [5, 5]);
    });

    testWidgets('a tiny slice keeps a visible share of the ring', (
      tester,
    ) async {
      final data = await _data(tester, const [
        StratumPieSlice(label: 'a', value: 99.95, color: ColorEnum.red),
        StratumPieSlice(label: 'b', value: 0.05, color: ColorEnum.green),
      ]);
      final sum = data.sections.fold<double>(0, (sum, s) => sum + s.value);

      expect(data.sections, hasLength(2));
      expect(data.sections.last.value / sum, greaterThanOrEqualTo(0.02));
    });

    testWidgets('values whose sum overflows draw the empty ring', (
      tester,
    ) async {
      final data = await _data(tester, const [
        StratumPieSlice(label: 'a', value: 1e308, color: ColorEnum.red),
        StratumPieSlice(label: 'b', value: 1e308, color: ColorEnum.green),
      ]);

      expect(data.sections, hasLength(1));
      expect(data.sections.single.value, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('pie takes one size for both sides', (tester) async {
      await tester.pumpWidget(themedHost(_chart(_slices, customSize: 120)));

      expect(
        tester.getSize(find.byType(StratumPieChart)),
        const Size(120, 120),
      );
      final chart = tester.widget<StratumPieChart>(
        find.byType(StratumPieChart),
      );
      expect(chart.customWidth, 120);
      expect(chart.customHeight, 120);
    });

    testWidgets('pie keeps the design size by default', (tester) async {
      await tester.pumpWidget(themedHost(_chart(_slices)));

      expect(
        tester.getSize(find.byType(StratumPieChart)),
        const Size(250, 250),
      );
    });

    testWidgets('loading draws the shimmer ring and reads the loading word', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_chart(_slices, loading: true)));
      final context = tester.element(find.byType(StratumPieChart));

      expect(find.byType(PieChart), findsNothing);
      expect(find.byType(SkeletonShape), findsOneWidget);
      expect(chartReadingLabel(tester), builtInLabelsOf(context).loadingLabel);
      handle.dispose();
    });

    testWidgets('loading label prop replaces the loading word', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_chart(_slices, loading: true, loadingLabel: 'Wait')),
      );

      expect(chartReadingLabel(tester), 'Wait');
      handle.dispose();
    });

    testWidgets('empty ring reads no data and its label prop replaces the '
        'word', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_chart(const [])));
      final context = tester.element(find.byType(StratumPieChart));
      expect(chartReadingLabel(tester), builtInLabelsOf(context).chartNoData);

      await tester.pumpWidget(
        themedHost(_chart(const [], noDataLabel: 'Nothing here')),
      );
      expect(chartReadingLabel(tester), 'Nothing here');
      handle.dispose();
    });

    test('an empty loading or no-data label asserts', () {
      expect(
        () => StratumPieChart(slices: const [], loadingLabel: ''),
        throwsAssertionError,
      );
      expect(
        () => StratumPieChart(slices: const [], noDataLabel: ''),
        throwsAssertionError,
      );
    });

    testWidgets('reduced motion: the engine takes no duration', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: themedHost(_chart(_slices)),
        ),
      );

      expect(
        tester.widget<PieChart>(find.byType(PieChart)).duration,
        Duration.zero,
      );
    });

    testWidgets('right-to-left text mirrors the ring', (tester) async {
      Finder flipped() => find.byWidgetPredicate(
        (widget) => widget is Transform && widget.transform.entry(0, 0) < 0,
      );
      final chart = _chart(_slices);

      await tester.pumpWidget(themedHost(chart));
      expect(flipped(), findsNothing);

      await tester.pumpWidget(
        themedHost(
          Directionality(textDirection: TextDirection.rtl, child: chart),
        ),
      );
      expect(flipped(), findsOneWidget);
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion a data change '
          'paints the end value after one frame', (tester) async {
        await expectChangeJumpsToEnd(
          tester,
          app: app,
          platform: platform,
          host: (version, {required app, required platform}) => MediaQuery(
            data: MediaQueryData(
              disableAnimations: app,
              reduceMotion: platform,
            ),
            child: themedHost(
              _chart([
                StratumPieSlice(
                  label: 'a',
                  value: version == 0 ? 1 : 3,
                  color: ColorEnum.red,
                ),
                const StratumPieSlice(
                  label: 'b',
                  value: 1,
                  color: ColorEnum.blue,
                ),
              ]),
              theme: motionTheme(normal: const Duration(milliseconds: 400)),
            ),
          ),
        );
      });
    }

    testWidgets('text scale: twice the text size at a custom size shows no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_chart(_slices, customSize: 120)),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(StratumPieChart)),
        const Size(120, 120),
      );
    });

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_chart(_slices)),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    test('contrast in every theme: every chart color slice meets 3:1 against '
        'the page', () {
      final themes = <String, StratumThemeData>{
        'light': defaultThemeSet.light,
        'dark': defaultThemeSet.dark!,
        'high contrast light': defaultThemeSet.highContrastLight!,
        'high contrast dark': defaultThemeSet.highContrastDark!,
      };
      final failures = <String>[];
      for (final MapEntry(:key, :value) in themes.entries) {
        final page = value.color.background.defaults.normal;
        for (final color in ColorEnum.values) {
          final slice = value.color.icon.color[color]!;
          if (_ratio(slice, page) < 3) failures.add('$key ${color.name}');
        }
      }

      expect(failures, isEmpty);
    });
  });

  group('semantics', () {
    const shares = ['Direct, 28%', 'Organic, 22%', 'Referral, 50%'];

    for (final (language, summary) in [
      ('en', 'Pie chart'),
      ('th', 'แผนภูมิวงกลม'),
    ]) {
      testWidgets('chart reads a summary and its points: in $language the '
          'pie chart reads $summary', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(chartInLocale(language, _chart(_slices))),
        );
        await tester.pump();

        expect(chartReadingLabel(tester), summary);
        expect(chartReadingPoints(tester), shares);
        handle.dispose();
      });

      testWidgets('chart label prop replaces the summary: in $language the '
          'prop wins and the points stay', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            chartInLocale(language, _chart(_slices, semanticsLabel: 'Traffic')),
          ),
        );
        await tester.pump();

        expect(chartReadingLabel(tester), 'Traffic');
        expect(chartReadingPoints(tester), shares);
        handle.dispose();
      });

      testWidgets('chart type label prop replaces the type word: in '
          '$language the word changes', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            chartInLocale(language, _chart(_slices, chartTypeLabel: 'Donut')),
          ),
        );
        await tester.pump();

        expect(chartReadingLabel(tester), 'Donut');
        handle.dispose();
      });
    }

    testWidgets('chart reads a summary and its points: a slice with no share '
        'reads no node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart(const [
            StratumPieSlice(label: 'a', value: 5, color: ColorEnum.red),
            StratumPieSlice(label: 'b', value: 0, color: ColorEnum.blue),
          ]),
        ),
      );

      expect(chartReadingPoints(tester), ['a, 100%']);
      handle.dispose();
    });

    List<StratumPieSlice> many(int count, {Set<int> empty = const {}}) => [
      for (var i = 0; i < count; i++)
        StratumPieSlice(
          label: 's$i',
          value: empty.contains(i) ? 0 : 1,
          color: ColorEnum.red,
        ),
    ];

    testWidgets('chart reads a summary and its points: 32 drawn slices read '
        'one node each', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_chart(many(32))));

      final points = chartReadingPoints(tester);
      expect(points, hasLength(32));
      expect(points.first, 's0, 3%');
      expect(points.last, 's31, 3%');
      handle.dispose();
    });

    testWidgets('chart reads a summary and its points: 33 drawn slices read '
        '32 runs in drawn order', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_chart(many(33))));

      final points = chartReadingPoints(tester);
      expect(points, hasLength(32));
      expect(points, contains('s0, 3%'));
      expect(points, contains('s31, 3%, s32, 3%'));
      // The run holds the last two sectors; the last one ends at three
      // o'clock, so the run's box reaches the ring's right edge.
      final ring = tester.getRect(find.byType(StratumPieChart));
      final run = chartReadingRect(tester, 's31, 3%, s32, 3%');
      expect(run.right, closeTo(ring.right, 1));
      expect(run.top, lessThan(ring.center.dy));
      expect(run.bottom, closeTo(ring.center.dy, 1));
      final read = points.join(', ');
      for (var i = 0; i < 33; i++) {
        expect('s$i, '.allMatches(read), hasLength(1), reason: 's$i');
      }
      handle.dispose();
    });

    testWidgets('chart reads a summary and its points: a slice with no share '
        'joins no run', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_chart(many(35, empty: {3, 20}))));

      final points = chartReadingPoints(tester);
      expect(points, hasLength(32));
      final read = points.join(', ');
      expect(read, isNot(contains('s3,')));
      expect(read, isNot(contains('s20,')));
      for (var i = 0; i < 35; i++) {
        if (i == 3 || i == 20) continue;
        expect('s$i, '.allMatches(read), hasLength(1), reason: 's$i');
      }
      handle.dispose();
    });

    testWidgets('chart reads a summary and its points: each slice node sits '
        'over the box of its sector', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart(const [
            StratumPieSlice(label: 'a', value: 25, color: ColorEnum.red),
            StratumPieSlice(label: 'b', value: 25, color: ColorEnum.green),
            StratumPieSlice(label: 'c', value: 50, color: ColorEnum.blue),
          ]),
        ),
      );
      final ring = tester.getRect(find.byType(StratumPieChart));

      // The first sector runs from three o'clock to six o'clock.
      final first = chartReadingRect(tester, 'a, 25%');
      expect(first.left, closeTo(ring.center.dx, 1));
      expect(first.top, closeTo(ring.center.dy, 1));
      expect(first.right, closeTo(ring.right, 1));
      expect(first.bottom, closeTo(ring.bottom, 1));
      // The half ring reads over the left half.
      final half = chartReadingRect(tester, 'c, 50%');
      expect(half.left, closeTo(ring.left, 1));
      expect(half.right, closeTo(ring.right, 1));
      handle.dispose();
    });

    testWidgets('a slice the ring lifts to a sliver reads under 1%', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart(const [
            StratumPieSlice(label: 'a', value: 1000, color: ColorEnum.red),
            StratumPieSlice(label: 'b', value: 1, color: ColorEnum.blue),
          ]),
        ),
      );

      expect(chartReadingPoints(tester), ['a, 100%', 'b, <1%']);
      handle.dispose();
    });

    testWidgets('chart reads a summary and its points: each node sits over '
        'the ring of a box narrower than it is tall', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 100,
              child: StratumPieChart(
                customSize: 200,
                slices: [
                  StratumPieSlice(label: 'a', value: 25, color: ColorEnum.red),
                  StratumPieSlice(label: 'b', value: 75, color: ColorEnum.blue),
                ],
              ),
            ),
          ),
        ),
      );

      final box = tester.getRect(find.byType(StratumPieChart));
      final first = chartReadingRect(tester, 'a, 25%');
      expect(first.left, closeTo(box.center.dx, 1));
      expect(first.top, closeTo(box.center.dy, 1));
      expect(first.right, closeTo(box.center.dx + 50, 1));
      expect(first.bottom, closeTo(box.center.dy + 50, 1));
      handle.dispose();
    });

    test('an empty chart label or type label asserts', () {
      expect(
        () => StratumPieChart(slices: const [], semanticsLabel: ''),
        throwsAssertionError,
      );
      expect(
        () => StratumPieChart(slices: const [], chartTypeLabel: ''),
        throwsAssertionError,
      );
    });
  });

  group('StratumPieChart accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_chart(_slices)));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('screen reader: one image node reads the summary over its '
        'slices', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_chart(_slices)));

      expect(
        chartReadingNode(tester),
        matchesSemantics(isImage: true, label: 'Pie chart'),
      );
      expect(chartReadingPoints(tester), [
        'Direct, 28%',
        'Organic, 22%',
        'Referral, 50%',
      ]);
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        await tester.pumpWidget(_pageHost(_chart(_slices), theme: theme));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: under high contrast each slice shows '
        'its name in a legend beside its color and reads its share', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _highContrastHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _chart(_slices),
              const StratumChartLegend(label: 'Direct', value: '28%'),
              const StratumChartLegend(label: 'Organic', value: '22%'),
              const StratumChartLegend(label: 'Referral', value: '50%'),
            ],
          ),
        ),
      );

      for (final name in ['Direct', 'Organic', 'Referral']) {
        expect(find.text(name), findsOneWidget);
      }
      expect(chartReadingPoints(tester), [
        'Direct, 28%',
        'Organic, 22%',
        'Referral, 50%',
      ]);
      handle.dispose();
    });

    testWidgets('theme look: the slice color follows the theme', (
      tester,
    ) async {
      Future<Color?> slice(StratumThemeData theme) async {
        await tester.pumpWidget(themedHost(_chart(_slices), theme: theme));
        return tester
            .widget<PieChart>(find.byType(PieChart))
            .data
            .sections
            .first
            .color;
      }

      final light = await slice(defaultThemeSet.light);
      final dark = await slice(defaultThemeSet.dark!);

      expect(light, isNot(dark));
    });

    testWidgets('custom style: a passed field shows and the rest keep the '
        'theme', (tester) async {
      const custom = Color(0xFFFF0000);
      await tester.pumpWidget(
        themedHost(
          _chart(
            _slices,
            customStyle: const WidgetStyle(backgroundColor: custom),
          ),
        ),
      );

      final root = find
          .descendant(
            of: find.byType(StratumPieChart),
            matching: find.byType(DecoratedBox),
          )
          .first;
      expect(
        (tester.widget<DecoratedBox>(root).decoration as StyleDecoration).color,
        custom,
      );
      expect(
        tester.getSize(find.byType(StratumPieChart)),
        const Size(250, 250),
      );
    });
  });

  group('data motion', () {
    final theme = motionTheme(normal: const Duration(milliseconds: 400));
    const other = [
      StratumPieSlice(label: 'Direct', value: 70, color: ColorEnum.red),
      StratumPieSlice(label: 'Organic', value: 10, color: ColorEnum.green),
      StratumPieSlice(label: 'Referral', value: 20, color: ColorEnum.blue),
    ];

    Widget host(List<StratumPieSlice> slices, {bool reduced = false}) =>
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: themedHost(_chart(slices), theme: theme),
        );

    testWidgets('data change animates on the normal level', (tester) async {
      await tester.pumpWidget(host(_slices));
      await tester.pumpWidget(host(other));

      final engine = tester.widget<PieChart>(find.byType(PieChart));
      expect(engine.duration, const Duration(milliseconds: 400));
      expect(engine.curve, Curves.easeInOutSine);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(milliseconds: 201));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('first build draws at once', (tester) async {
      await tester.pumpWidget(host(_slices));

      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('data change jumps with reduced motion', (tester) async {
      await tester.pumpWidget(host(_slices, reduced: true));
      await tester.pumpWidget(host(other, reduced: true));

      expect(
        tester.widget<PieChart>(find.byType(PieChart)).duration,
        Duration.zero,
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('data change takes the curve of the theme', (tester) async {
      final themed = motionTheme(
        normal: const Duration(milliseconds: 400),
        standard: const StratumNamedCurve('easeOutCubic'),
      );
      await tester.pumpWidget(themedHost(_chart(_slices), theme: themed));

      expect(
        tester.widget<PieChart>(find.byType(PieChart)).curve,
        Curves.easeOutCubic,
      );
    });
  });
}
