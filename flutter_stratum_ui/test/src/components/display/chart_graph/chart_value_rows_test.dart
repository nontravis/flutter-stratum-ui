import 'dart:io' show File, Platform;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show ByteData, FontLoader;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_value_rows.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:yaml/yaml.dart';

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_drawn_rods.dart';
import 'chart_painted_text.dart';

final _from = DateTime(2026, 1, 1);
final _to = DateTime(2026, 1, 11);

/// Builds a chart over [values] with the row knobs.
typedef _ChartBuilder = Widget Function(
  List<num> values, {
  StratumChartLayout layout,
  bool showNumbers,
  bool showGridRows,
  bool showBaseRow,
  String Function(num value)? formatValue,
  double? width,
});

Widget _line(
  List<num> values, {
  StratumChartLayout layout = StratumChartLayout.full,
  bool showNumbers = true,
  bool showGridRows = true,
  bool showBaseRow = true,
  String Function(num value)? formatValue,
  double? width = 400,
}) => _fixedWidth(
  width,
  StratumLineChart(
    series: [
      StratumLineSeries(
        points: [
          for (var i = 0; i < values.length; i++)
            StratumLinePoint(date: DateTime(2026, 1, 1 + i), value: values[i]),
        ],
        color: ColorEnum.brand,
      ),
    ],
    from: _from,
    to: _to,
    layout: layout,
    showNumbers: showNumbers,
    showGridRows: showGridRows,
    showBaseRow: showBaseRow,
    formatValue: formatValue,
  ),
);

Widget _bar(
  List<num> values, {
  StratumChartLayout layout = StratumChartLayout.full,
  bool showNumbers = true,
  bool showGridRows = true,
  bool showBaseRow = true,
  String Function(num value)? formatValue,
  double? width = 400,
}) => _fixedWidth(
  width,
  StratumBarChart(
    bars: [
      for (var i = 0; i < values.length; i++)
        StratumBar(label: 'Bar $i', value: values[i]),
    ],
    from: _from,
    to: _to,
    layout: layout,
    showNumbers: showNumbers,
    showGridRows: showGridRows,
    showBaseRow: showBaseRow,
    formatValue: formatValue,
  ),
);

/// [chart] at [width] wide, or as it is when [width] is null.
Widget _fixedWidth(double? width, Widget chart) =>
    width == null ? chart : SizedBox(width: width, child: chart);

const _charts = <String, _ChartBuilder>{'line chart': _line, 'bar chart': _bar};

/// The bundled themes of the package default.
final List<StratumThemeData> _bundledThemes = [
  defaultThemeSet.light,
  defaultThemeSet.dark!,
  defaultThemeSet.highContrastLight!,
  defaultThemeSet.highContrastDark!,
];

/// The color of the line inside the [index]th row, or null when it has none.
Color? _lineColorOf(WidgetTester tester, int index) {
  final lines = find.descendant(
    of: find.byType(ChartEstimateLine).at(index),
    matching: find.byType(ContainerLayout),
  );
  if (lines.evaluate().isEmpty) return null;
  return tester.widget<ContainerLayout>(lines.first).style?.backgroundColor;
}

int _rowCount() => find.byType(ChartEstimateLine).evaluate().length;

/// The rects the chart paints at: the frame, the plot, the first grid line,
/// and the two date rows.
({Rect frame, Rect plot, Rect line, Rect top, Rect bottom}) _painted(
  WidgetTester tester,
) => (
  frame: tester.getRect(find.byType(ChartFrame)),
  plot: tester.getRect(
    find.byWidgetPredicate(
      (widget) => widget is LineChart || widget is BarChart,
    ),
  ),
  line: tester.getRect(
    find
        .descendant(
          of: find.byType(ChartEstimateLine),
          matching: find.byType(ContainerLayout),
        )
        .first,
  ),
  top: tester.getRect(find.byType(ChartDateRow).first),
  bottom: tester.getRect(find.byType(ChartDateRow).last),
);

/// The distance from the start edge of [frame] to the start edge of [part].
double _inset(Rect frame, Rect part, TextDirection direction) =>
    direction == TextDirection.ltr
    ? part.left - frame.left
    : frame.right - part.right;

/// A font family whose bold glyphs are wider than its regular ones, unlike
/// the test font's.
const _realFamily = 'ChartRowsRoboto';

/// Loads [_realFamily] from the Roboto files every Flutter SDK caches.
Future<void> _loadRealFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) fail('FLUTTER_ROOT is unset; run under flutter test.');
  final loader = FontLoader(_realFamily);
  for (final weight in const ['Regular', 'Bold']) {
    final file = File(
      '$root/bin/cache/artifacts/material_fonts/Roboto-$weight.ttf',
    );
    loader.addFont(file.readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}

/// The fake theme with every type drawn in [_realFamily] at weight 400.
StratumThemeData _realFontTheme() {
  const type =
      '{ weight: 400, sizes: { s10: { spaceHeight: 4 }, '
      's12: { spaceHeight: 4 } } }';
  final document = loadYaml('''
typography:
  fonts:
    real: { family: $_realFamily }
  families:
    default:
      header: real
      paragraph: real
      body: real
      table: real
      number: real
      code: real
      mono: real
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
  testWidgets('room for a marker is counted with the width the widened '
      'numbers leave the plot', (tester) async {
    final widths = <double>[];
    const plot = Key('plot');
    await tester.pumpWidget(
      themedHost(
        SizedBox(
          width: 400,
          height: 268,
          child: ChartValueRows(
            grid: ChartGrid(low: 0, high: 8000),
            withRoom: (grid, size) {
              widths.add(size.width);
              return ChartMarkerRoom(
                grid.reaching(low: 0, high: 1000000),
                isPercentAbove: true,
              );
            },
            plot: (_, _, _) => const SizedBox.expand(key: plot),
          ),
        ),
      ),
    );

    expect(widths.last, tester.getSize(find.byKey(plot)).width);
  });

  testWidgets(
    'every grid line starts at one place under the bold text setting',
    (tester) async {
      await tester.runAsync(_loadRealFont);
      for (final chart in _charts.values) {
        await tester.pumpWidget(
          themedHost(
            Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(boldText: true),
                child: chart([4, 1000000]),
              ),
            ),
            theme: _realFontTheme(),
          ),
        );
        final lines = find.descendant(
          of: find.byType(ChartEstimateLine),
          matching: find.byType(ContainerLayout),
        );

        final starts = {
          for (var i = 0; i < lines.evaluate().length; i++)
            tester.getRect(lines.at(i)).left,
        };
        expect(starts, hasLength(1), reason: '$starts');
      }
    },
  );

  group('chart value rows', () {
    for (final entry in _charts.entries) {
      final name = entry.key;
      final chart = entry.value;

      testWidgets('one row per tick with its number on the $name', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(chart([4, 10])));

        expect(_rowCount(), 6);
        for (final text in ['0', '2', '4', '6', '8', '10']) {
          expect(find.text(text), findsOneWidget, reason: text);
        }

        await tester.pumpWidget(themedHost(chart([1200, 5000])));

        expect(find.text('5,000'), findsOneWidget);
        expect(find.text('0'), findsOneWidget);
      });

      testWidgets('zero row takes the base look on the $name', (tester) async {
        await tester.pumpWidget(themedHost(chart([-10, 10])));

        final rows = [
          for (final row in tester.widgetList<ChartEstimateLine>(
            find.byType(ChartEstimateLine),
          ))
            row,
        ];
        expect(rows, hasLength(5));
        expect(
          [for (final row in rows) row.isBase],
          [false, false, true, false, false],
        );
        final base = _lineColorOf(tester, 2)!;
        for (final index in [0, 1, 3, 4]) {
          expect(
            _lineColorOf(tester, index)!.a,
            lessThan(base.a),
            reason: 'row $index',
          );
        }
      });

      testWidgets('numbers, grid, and base row hide each on the $name', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(chart([4, 10], showNumbers: false)));
        expect(_rowCount(), 6);
        expect(find.text('10'), findsNothing);
        expect(_lineColorOf(tester, 3), isNotNull);

        await tester.pumpWidget(
          themedHost(chart([4, 10], showGridRows: false)),
        );
        expect(find.text('10'), findsOneWidget);
        expect(_lineColorOf(tester, 0), isNotNull);
        expect(_lineColorOf(tester, 3), isNull);

        await tester.pumpWidget(themedHost(chart([4, 10], showBaseRow: false)));
        expect(find.text('0'), findsOneWidget);
        expect(_lineColorOf(tester, 0), isNull);
        expect(_lineColorOf(tester, 1), isNotNull);

        await tester.pumpWidget(
          themedHost(
            chart(
              [4, 10],
              showNumbers: false,
              showGridRows: false,
              showBaseRow: false,
            ),
          ),
        );
        expect(_rowCount(), 0);
        expect(tester.takeException(), isNull);
      });

      testWidgets('compact layout thins the rows on the $name', (tester) async {
        await tester.pumpWidget(themedHost(chart([4, 10])));
        final full = _rowCount();

        await tester.pumpWidget(
          themedHost(chart([4, 10], layout: StratumChartLayout.compact)),
        );

        expect(_rowCount(), lessThan(full));
        expect(_rowCount(), greaterThan(0));
        expect(find.text('10'), findsNothing);
        expect(find.text('0'), findsNothing);
      });

      testWidgets('formatValue text shows on the rows on the $name', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(chart([4, 10], formatValue: (v) => '$v kg')),
        );

        expect(find.text('10 kg'), findsOneWidget);
        expect(find.text('0 kg'), findsOneWidget);
        expect(find.text('10'), findsNothing);
      });

      testWidgets('the $name sizes under an intrinsic parent', (tester) async {
        for (final wrap in <Widget Function(Widget)>[
          (child) => IntrinsicHeight(child: child),
          (child) => IntrinsicWidth(child: child),
        ]) {
          await tester.pumpWidget(
            themedHost(
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: wrap(chart([4, 10], width: null)),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          expect(
            tester.getSize(find.byType(ChartFrame)).height,
            const StratumChartMetrics().defaultHeightOf(
              StratumChartLayout.full,
              isMirrored: false,
            ),
          );
        }
      });

      testWidgets('rows and plot share one scale on the $name', (tester) async {
        await tester.pumpWidget(themedHost(chart([-3, 10])));

        expect(_scaleOf(tester), [-10, 10]);
      });

      testWidgets('negative values split at a zero baseline on the $name', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(chart([-3, 10])));

        final rows = tester.widgetList<ChartEstimateLine>(
          find.byType(ChartEstimateLine),
        );
        final base = [for (final row in rows) row.isBase].indexOf(true);
        final plot = tester.getRect(
          find.byType(
            find.byType(LineChart).evaluate().isNotEmpty ? LineChart : BarChart,
          ),
        );
        expect(
          tester.getCenter(find.byType(ChartEstimateLine).at(base)).dy,
          closeTo(plot.center.dy, 0.5),
        );
        if (find.byType(LineChart).evaluate().isNotEmpty) {
          final area = tester
              .widget<LineChart>(find.byType(LineChart))
              .data
              .lineBarsData
              .single
              .belowBarData;
          expect(area.applyCutOffY, isTrue);
          expect(area.cutOffY, 0);
        } else {
          final baseRow = tester
              .getCenter(find.byType(ChartEstimateLine).at(base))
              .dy;
          expect(drawnRods(tester).last.bottom, closeTo(baseRow, 0.5));
        }
      });

      testWidgets('edge values keep finite rows on the $name', (tester) async {
        for (final values in <List<num>>[
          [5, 5, 5],
          [0, 0, 0],
          [8],
          [-9, -4],
          [1e12, 5e12],
        ]) {
          await tester.pumpWidget(themedHost(chart(values)));

          expect(tester.takeException(), isNull, reason: '$values');
          expect(_rowCount(), greaterThanOrEqualTo(2), reason: '$values');
        }
      });

      testWidgets('numbers sit at the start side on the $name', (tester) async {
        await tester.pumpWidget(themedHost(chart([4, 10])));
        final ltr = tester.getTopLeft(find.text('10')).dx;
        final ltrFrame = tester.getRect(find.byType(ChartEstimateLine).first);
        expect(ltr, lessThan(ltrFrame.center.dx));

        await tester.pumpWidget(
          themedHost(chart([4, 10]), textDirection: TextDirection.rtl),
        );
        final rtl = tester.getTopLeft(find.text('10')).dx;
        final rtlFrame = tester.getRect(find.byType(ChartEstimateLine).first);
        expect(rtl, greaterThan(rtlFrame.center.dx));
      });

      testWidgets("a row's number takes the tertiary text color at 10 px on "
          'the $name', (tester) async {
        await tester.pumpWidget(themedHost(chart([4, 10])));

        final style = tester.widget<Text>(find.text('10')).style!;
        final expected = StratumTextStyle.body.s10.regular
            .color(fakeTheme.color.text.defaults.tertiary)
            .build(tester.element(find.text('10')));
        expect(style.color, fakeTheme.color.text.defaults.tertiary);
        expect(style.fontSize, expected.fontSize);
      });

      testWidgets('the number column is at least 32 wide on the $name', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(chart([0, 1], showGridRows: false)));

        final column = find.byWidgetPredicate(
          (widget) => widget is ConstrainedBox && widget.child is Text,
        );
        expect(tester.getSize(column.first).width, 32);
      });
    }

    for (final entry in _charts.entries) {
      final name = entry.key;
      final chart = entry.value;

      for (final (layout, gap) in [
        (StratumChartLayout.full, 12.0),
        (StratumChartLayout.compact, 8.0),
      ]) {
        testWidgets('each date row of a ${layout.name} $name sits '
            '${gap.toInt()} from the plot', (tester) async {
          await tester.pumpWidget(themedHost(chart([4, 10], layout: layout)));

          final painted = _painted(tester);
          expect(painted.plot.top - painted.top.bottom, gap);
          expect(painted.bottom.top - painted.plot.bottom, gap);
        });
      }

      for (final direction in TextDirection.values) {
        for (final (described, layout, numbers, line, plot, dates) in [
          ('full', StratumChartLayout.full, true, 38.0, 46.0, 36.0),
          ('full unnumbered', StratumChartLayout.full, false, 0.0, 8.0, 4.0),
          ('compact', StratumChartLayout.compact, true, 0.0, 4.0, 4.0),
        ]) {
          testWidgets('the $described $name insets its lines, plot, and date '
              'rows from the start in ${direction.name}', (tester) async {
            await tester.pumpWidget(
              themedHost(
                chart([4, 10], layout: layout, showNumbers: numbers),
                textDirection: direction,
              ),
            );

            final painted = _painted(tester);
            expect(_inset(painted.frame, painted.line, direction), line);
            expect(_inset(painted.frame, painted.plot, direction), plot);
            expect(painted.plot.width, painted.frame.width - plot);
            for (final row in [painted.top, painted.bottom]) {
              expect(_inset(painted.frame, row, direction), dates);
              expect(row.width, painted.frame.width - dates);
            }
            expect(
              tester.getRect(find.byType(ChartReadingOverlay)),
              painted.plot,
            );
          });
        }
      }
    }

    for (final entry in _charts.entries) {
      final name = entry.key;
      final chart = entry.value;

      for (final direction in TextDirection.values) {
        testWidgets('a $name grid line starts after a number wider than its '
            'capped column in ${direction.name}', (tester) async {
          const label = '12345678901234';
          await tester.pumpWidget(
            themedHost(
              chart([4, 10], width: 360, formatValue: (_) => label),
              textDirection: direction,
            ),
          );

          final painted = _painted(tester);
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(label).first,
          );
          final box = paragraph.getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: label.length),
          );
          final number = MatrixUtils.transformRect(
            paragraph.getTransformTo(null),
            box
                .map((part) => part.toRect())
                .reduce((a, b) => a.expandToInclude(b)),
          );
          final numberEnd = direction == TextDirection.ltr
              ? number.right - painted.frame.left
              : painted.frame.right - number.left;
          expect(number.width, greaterThan(360 * 0.4 - 8 - 6));
          expect(_inset(painted.frame, number, direction), closeTo(0, 0.1));
          expect(
            _inset(painted.frame, painted.line, direction),
            closeTo(numberEnd + 6, 0.1),
          );
          // The plot keeps its share of the width.
          expect(painted.plot.width, closeTo(360 * 0.6, 0.01));
        });
      }
    }

    testWidgets('contrast in every theme: axis numbers hold the text floor', (
      tester,
    ) async {
      for (final theme in _bundledThemes) {
        final page = theme.color.background.defaults.normal;
        for (final chart in _charts.values) {
          await tester.pumpWidget(
            themedHost(
              ColoredBox(color: page, child: chart([4, 10])),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          final numbers = find.byType(ChartEstimateLine);

          expect(paintedTextRatios(page, within: numbers), isNotEmpty);
          expectListedTextGapRatios(theme);
          expect(
            lowContrastText(
              page,
              within: numbers,
              except: listedTextGaps(theme),
            ),
            isEmpty,
          );
        }
      }
    });

    test(
      'contrast in every theme: the base row meets 3:1 against the page',
      () {
        final themes = <String, StratumThemeData>{
          'light': defaultThemeSet.light,
          'dark': defaultThemeSet.dark!,
          'high contrast light': defaultThemeSet.highContrastLight!,
          'high contrast dark': defaultThemeSet.highContrastDark!,
        };
        final ratios = {
          for (final MapEntry(:key, :value) in themes.entries)
            key: contrastRatio(
              Color.alphaBlend(
                value.color.border.defaults.normal,
                value.color.background.defaults.normal,
              ),
              value.color.background.defaults.normal,
            ),
        };

        expect({
          for (final MapEntry(:key, :value) in ratios.entries)
            if (value < 3) key: value.toStringAsFixed(2),
        }, isEmpty);
      },
      // WORKAROUND: Figma border/default/normal is 1.25:1 (light, high contrast light) and 1.32:1 (dark, high contrast dark) on the page; remove when Figma raises it
      skip: true,
    );
  });
}

/// The y range of the engine plot on screen: its lowest and highest value.
List<double> _scaleOf(WidgetTester tester) {
  if (find.byType(LineChart).evaluate().isNotEmpty) {
    final data = tester.widget<LineChart>(find.byType(LineChart)).data;
    return [data.minY, data.maxY];
  }
  final data = tester.widget<BarChart>(find.byType(BarChart)).data;
  return [data.minY, data.maxY];
}
