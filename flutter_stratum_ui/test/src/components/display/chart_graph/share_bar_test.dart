import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_share.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar_plot.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_read_map.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_painted_text.dart';
import 'chart_reading_probe.dart';

const _rent = StratumShare(label: 'Rent', value: 50, color: ColorEnum.violet);
const _food = StratumShare(label: 'Food', value: 30, color: ColorEnum.orange);
const _travel = StratumShare(label: 'Travel', value: 20, color: ColorEnum.blue);
const List<StratumShare> _shares = [_rent, _food, _travel];

/// 24,000 in all.
const _spending = [
  StratumShare(label: 'Rent', value: 12000, color: ColorEnum.violet),
  StratumShare(label: 'Food', value: 4800, color: ColorEnum.orange),
  StratumShare(label: 'Travel', value: 7200, color: ColorEnum.blue),
];

Finder get _subject => find.byType(StratumShareBar);

Finder get _plot => find.descendant(
  of: find.byType(ShareBarPlot),
  matching: find.byType(CustomPaint),
);

/// [bar] on the page background of [theme], in a parent 300 px wide.
Widget _host(
  Widget bar, {
  StratumThemeData? theme,
  TextDirection direction = TextDirection.ltr,
}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(
      color: data.color.background.defaults.normal,
      child: SizedBox(width: 300, child: bar),
    ),
    theme: data,
    textDirection: direction,
  );
}

/// The parts the bar draws, each with its color.
List<(RRect, Color)> _parts(WidgetTester tester) {
  final parts = <(RRect, Color)>[];
  expect(
    tester.renderObject(_plot),
    paints..everything((method, arguments) {
      if (method == #drawRRect) {
        parts.add((arguments[0] as RRect, (arguments[1] as Paint).color));
      }
      return true;
    }),
  );
  return parts;
}

/// The left edge and the width of each part drawn, in the order drawn.
List<(double, double)> _spans(WidgetTester tester) => [
  for (final (part, _) in _parts(tester))
    (_rounded(part.left), _rounded(part.width)),
];

double _rounded(double value) => (value * 100).round() / 100;

/// The one box under the bar that has a fill of its own.
StyleDecoration _filledBox(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<StyleDecoration>()
    .singleWhere((decoration) => decoration.color != null);

void main() {
  final themes = <String, StratumThemeData>{
    'light': defaultThemeSet.light,
    'dark': defaultThemeSet.dark!,
    'high-contrast light': defaultThemeSet.highContrastLight!,
    'high-contrast dark': defaultThemeSet.highContrastDark!,
  };

  group('parts', () {
    testWidgets("the parts keep the app's order from the start side, each in "
        'its color', (tester) async {
      final icon = fakeTheme.color.icon.color;

      await tester.pumpWidget(_host(const StratumShareBar(shares: _shares)));
      expect(_spans(tester), [(0, 146), (150, 87.6), (241.6, 58.4)]);
      expect(
        [for (final (_, color) in _parts(tester)) color],
        [
          isSameColorAs(icon.violet),
          isSameColorAs(icon.orange),
          isSameColorAs(icon.blue),
        ],
      );

      await tester.pumpWidget(
        _host(
          const StratumShareBar(shares: _shares),
          direction: TextDirection.rtl,
        ),
      );
      expect(_spans(tester), [(154, 146), (62.4, 87.6), (0, 58.4)]);
    });

    testWidgets('a part at zero, below zero, or not finite takes no place and '
        'no gap', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumShareBar(
            shares: [
              StratumShare(label: 'Zero', value: 0, color: ColorEnum.red),
              _rent,
              StratumShare(label: 'Below', value: -5, color: ColorEnum.red),
              _food,
              StratumShare(
                label: 'None',
                value: double.nan,
                color: ColorEnum.red,
              ),
              _travel,
            ],
          ),
        ),
      );
      expect(_spans(tester), [(0, 146), (150, 87.6), (241.6, 58.4)]);

      await tester.pumpWidget(
        _host(
          const StratumShareBar(
            shares: [
              StratumShare(label: 'Zero', value: 0, color: ColorEnum.red),
              _rent,
            ],
          ),
        ),
      );
      expect(_spans(tester), [(0, 300)]);
    });

    testWidgets('no part left, an empty list, or a sum that is not finite is '
        'the empty bar', (tester) async {
      for (final shares in [
        <StratumShare>[],
        const [StratumShare(label: 'Zero', value: 0, color: ColorEnum.red)],
        const [
          StratumShare(label: 'A', value: 1e308, color: ColorEnum.red),
          StratumShare(label: 'B', value: 1e308, color: ColorEnum.blue),
        ],
      ]) {
        await tester.pumpWidget(_host(StratumShareBar(shares: shares)));

        expect(find.byType(ShareBarPlot), findsNothing);
        final row = _filledBox(tester);
        expect(
          row.color,
          isSameColorAs(fakeTheme.color.background.control.progress),
        );
        expect(row.borderRadius, BorderRadius.circular(6));
        expect(tester.getSize(_subject), const Size(300, 16));
      }
    });

    testWidgets('more than six shares stop a debug build with a message about '
        'Other, and a release build draws them all', (tester) async {
      List<StratumShare> many(int count) => [
        for (var i = 0; i < count; i++)
          StratumShare(label: '$i', value: 1, color: ColorEnum.blue),
      ];

      await tester.pumpWidget(_host(StratumShareBar(shares: many(6))));
      expect(_parts(tester), hasLength(6));

      await tester.pumpWidget(_host(StratumShareBar(shares: many(7))));
      expect(tester.takeException(), isAssertionNaming('"Other"'));

      // The plot holds no assert, so it draws what a release build does.
      final reader = ChartReader();
      addTearDown(reader.dispose);
      await tester.pumpWidget(
        _host(
          SizedBox(
            height: 16,
            child: Builder(
              builder: (context) => ShareBarPlot(
                map: ShareReadMap(
                  ChartLevels.of([
                    for (final share in many(7))
                      ChartCategory(
                        label: share.label,
                        value: share.value,
                        color: share.color,
                      ),
                  ]),
                ),
                reader: reader,
                format: ChartReadFormat.of(context),
                radius: 6,
                motion: ChartMotion.none,
              ),
            ),
          ),
        ),
      );
      expect(_parts(tester), hasLength(7));
    });

    testWidgets('a share with parts stops a debug build', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumShareBar(
            shares: [
              StratumShare(
                label: 'Food',
                value: 5,
                color: ColorEnum.blue,
                parts: [StratumChartPart(label: 'Coffee', value: 5)],
              ),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isAssertionNaming('StratumShare.parts'));
    });
  });

  group('size', () {
    testWidgets('the three heights and corners', (tester) async {
      for (final (size, height, radius) in [
        (null, 16.0, 6.0),
        (WidgetSize.small, 8.0, 4.0),
        (WidgetSize.medium, 16.0, 6.0),
        (WidgetSize.large, 32.0, 8.0),
      ]) {
        await tester.pumpWidget(
          _host(StratumShareBar(shares: _shares, size: size)),
        );

        expect(tester.getSize(_subject), Size(300, height));
        final (part, _) = _parts(tester).first;
        expect(part.height, height);
        expect(part.tlRadius, Radius.circular(radius));
      }
    });

    testWidgets('a custom height takes the corner of the largest size that '
        'fits it', (tester) async {
      for (final (height, radius) in [
        (5.0, 4.0),
        (15.0, 4.0),
        (31.0, 6.0),
        (40.0, 8.0),
      ]) {
        await tester.pumpWidget(
          _host(StratumShareBar(shares: _shares, customHeight: height)),
        );

        final (part, _) = _parts(tester).first;
        expect(part.height, height);
        expect(part.tlRadius, Radius.circular(radius), reason: '$height');
      }
    });

    testWidgets('a custom width sets the length, in a parent with no bound '
        'too', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const UnconstrainedBox(
            child: StratumShareBar(shares: _shares, customWidth: 208),
          ),
        ),
      );

      expect(tester.getSize(_subject), const Size(208, 16));
      expect(_spans(tester).first, (0, 100));
    });

    testWidgets('an unbounded width fails one clear assert', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const UnconstrainedBox(child: StratumShareBar(shares: _shares)),
        ),
      );

      expect(tester.takeException(), isAssertionNaming('a bounded width'));
    });

    testWidgets('a parent that measures its children gets the bar height', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const IntrinsicWidth(
            child: IntrinsicHeight(child: StratumShareBar(shares: _shares)),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject), const Size(300, 16));
    });
  });

  group('motion', () {
    final theme = motionTheme(normal: const Duration(milliseconds: 400));
    const before = [
      StratumShare(label: 'A', value: 50, color: ColorEnum.red),
      StratumShare(label: 'B', value: 50, color: ColorEnum.blue),
    ];
    const after = [
      StratumShare(label: 'A', value: 70, color: ColorEnum.red),
      StratumShare(label: 'B', value: 30, color: ColorEnum.blue),
    ];
    // Two parts share the 300 px that a bar of 304 leaves beside one gap.
    Widget host(
      List<StratumShare> shares, {
      double width = 304,
      bool app = false,
      bool platform = false,
    }) => MediaQuery(
      data: MediaQueryData(disableAnimations: app, reduceMotion: platform),
      child: themedHost(
        SizedBox(
          width: width,
          child: StratumShareBar(shares: List.of(shares)),
        ),
        theme: theme,
      ),
    );

    testWidgets('new data moves the parts on the normal motion, the first '
        'build at once', (tester) async {
      await tester.pumpWidget(host(before));
      expect(_spans(tester), [(0, 150), (154, 150)]);
      expect(tester.hasRunningAnimations, isFalse);

      await tester.pumpWidget(host(after));
      expect(_spans(tester), [(0, 150), (154, 150)]);
      await tester.pump(const Duration(milliseconds: 200));
      final moved = 60 * Curves.easeInOutSine.transform(0.5);
      expect(_spans(tester), [
        (0, _rounded(150 + moved)),
        (_rounded(154 + moved), _rounded(150 - moved)),
      ]);
      await tester.pump(const Duration(milliseconds: 201));
      expect(_spans(tester), [(0, 210), (214, 90)]);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a rebuild with equal data does not start a running move '
        'over', (tester) async {
      await tester.pumpWidget(host(before));
      await tester.pumpWidget(host(after));
      await tester.pump(const Duration(milliseconds: 200));

      await tester.pumpWidget(host(after));
      await tester.pump(const Duration(milliseconds: 200));

      expect(_spans(tester), [(0, 210), (214, 90)]);
    });

    testWidgets('a new width of the parent shows at once', (tester) async {
      await tester.pumpWidget(host(before));
      await tester.pumpWidget(host(before, width: 104));

      expect(_spans(tester), [(0, 50), (54, 50)]);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('another number of parts shows at once', (tester) async {
      await tester.pumpWidget(host(before));
      await tester.pumpWidget(host(const [_rent]));

      expect(_spans(tester), [(0, 304)]);
      expect(tester.hasRunningAnimations, isFalse);
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion new data shows '
          'after one frame', (tester) async {
        await tester.pumpWidget(host(before, app: app, platform: platform));
        await tester.pumpWidget(host(after, app: app, platform: platform));
        await tester.pump();

        expect(_spans(tester), [(0, 210), (214, 90)]);
      });
    }
  });

  group('loading and empty', () {
    testWidgets('loading is one shimmer over the whole row, however many '
        'shares are given, reading Loading', (tester) async {
      final handle = tester.ensureSemantics();
      for (final shares in [const <StratumShare>[], _shares]) {
        await tester.pumpWidget(
          _host(
            StratumShareBar(
              shares: shares,
              size: WidgetSize.large,
              loading: true,
            ),
          ),
        );

        final shimmer = find.byType(SkeletonShape);
        expect(tester.getSize(shimmer), const Size(300, 32));
        expect(tester.widget<SkeletonShape>(shimmer).radius, 8);
        expect(find.byType(ShareBarPlot), findsNothing);
        expect(chartReadingLabel(tester), 'Loading');
        expect(chartReadingPoints(tester), isEmpty);
      }
      handle.dispose();
    });

    testWidgets('empty reads No data and no part', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const StratumShareBar(shares: [])));

      expect(
        chartReadingNode(tester),
        matchesSemantics(isImage: true, label: 'No data'),
      );
      expect(chartReadingPoints(tester), isEmpty);
      handle.dispose();
    });

    testWidgets('each label prop replaces its word', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (bar, label) in const [
        (
          StratumShareBar(shares: _shares, loading: true, loadingLabel: 'Wait'),
          'Wait',
        ),
        (StratumShareBar(shares: [], noDataLabel: 'Nothing'), 'Nothing'),
        (StratumShareBar(shares: _shares, chartTypeLabel: 'Split'), 'Split'),
        (
          StratumShareBar(
            shares: _shares,
            chartTypeLabel: 'Split',
            semanticsLabel: 'Spending in March',
          ),
          'Spending in March',
        ),
      ]) {
        await tester.pumpWidget(_host(bar));
        expect(chartReadingLabel(tester), label);
      }
      expect(chartReadingPoints(tester), hasLength(3));
      handle.dispose();
    });

    test('an empty text stops a debug build', () {
      for (final (prop, build) in [
        (
          'periodLabel',
          () => StratumShareBar(shares: const [], periodLabel: ''),
        ),
        (
          'loadingLabel',
          () => StratumShareBar(shares: const [], loadingLabel: ''),
        ),
        (
          'noDataLabel',
          () => StratumShareBar(shares: const [], noDataLabel: ''),
        ),
        (
          'chartTypeLabel',
          () => StratumShareBar(shares: const [], chartTypeLabel: ''),
        ),
        (
          'semanticsLabel',
          () => StratumShareBar(shares: const [], semanticsLabel: ''),
        ),
        (
          'readerLabel',
          () => StratumShareBar(shares: const [], readerLabel: ''),
        ),
      ]) {
        expect(build, throwsAssertionNaming('StratumShareBar.$prop'));
      }
    });
  });

  group('screen reader', () {
    testWidgets('screen reader: Share bar, then the name, value, and share of '
        'each part in order', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (language, summary) in [
        ('en', 'Share bar'),
        ('th', 'แถบสัดส่วน'),
      ]) {
        await tester.pumpWidget(
          _host(
            chartInLocale(language, const StratumShareBar(shares: _spending)),
          ),
        );
        await tester.pump();

        expect(
          chartReadingNode(tester),
          matchesSemantics(isImage: true, label: summary),
        );
        expect(chartReadingPoints(tester), [
          'Rent, 12,000, 50%',
          'Food, 4,800, 20%',
          'Travel, 7,200, 30%',
        ]);
      }
      handle.dispose();
    });

    testWidgets('screen reader: each node lies over its part, from the right '
        'in right-to-left text', (tester) async {
      final handle = tester.ensureSemantics();
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          _host(const StratumShareBar(shares: _shares), direction: direction),
        );

        final bar = tester.getRect(_subject);
        for (final (index, label) in [
          'Rent, 50, 50%',
          'Food, 30, 30%',
          'Travel, 20, 20%',
        ].indexed) {
          final part = _parts(tester)[index].$1.outerRect;
          expect(
            chartReadingRect(tester, label),
            rectMoreOrLessEquals(part.shift(bar.topLeft), epsilon: 0.01),
          );
        }
      }
      handle.dispose();
    });

    testWidgets('screen reader: a share that rounds to 0 reads <1%, and '
        'formatValue words the value', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          StratumShareBar(
            shares: const [
              StratumShare(label: 'Rent', value: 1000, color: ColorEnum.red),
              StratumShare(label: 'Gum', value: 1, color: ColorEnum.blue),
            ],
            formatValue: (value) => '฿$value',
          ),
        ),
      );

      expect(chartReadingPoints(tester), ['Rent, ฿1000, 100%', 'Gum, ฿1, <1%']);
      handle.dispose();
    });
  });

  group('accessibility and theme', () {
    testWidgets('contrast in every theme: each color holds 3 to 1 on the page, '
        'and the empty bar keeps the look of the design', (tester) async {
      // The track color of the design, which sits under 3 to 1 by intent.
      const emptyRatios = {
        'light': 1.14,
        'dark': 1.32,
        'high-contrast light': 1.14,
        'high-contrast dark': 1.32,
      };
      for (final MapEntry(key: name, value: theme) in themes.entries) {
        final page = theme.color.background.defaults.normal;
        for (final color in ColorEnum.values) {
          await tester.pumpWidget(
            _host(
              StratumShareBar(
                shares: [StratumShare(label: 'A', value: 1, color: color)],
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            contrastRatio(_parts(tester).single.$2, page),
            greaterThanOrEqualTo(3),
            reason: '$name ${color.name}',
          );
        }

        await tester.pumpWidget(
          _host(const StratumShareBar(shares: []), theme: theme),
        );
        await tester.pumpAndSettle();
        expect(
          contrastRatio(
            Color.alphaBlend(_filledBox(tester).color!, page),
            page,
          ),
          closeTo(emptyRatios[name]!, 0.01),
          reason: '$name empty',
        );
      }
    });

    testWidgets('color-only meaning: under high contrast a gap parts the '
        'neighbors and a legend names each', (tester) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          highContrast: StratumHighContrastMode.on,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: SizedBox(
                width: 300,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const StratumShareBar(shares: _shares),
                    for (final share in _shares)
                      StratumChartLegend(
                        label: share.label,
                        color: share.color,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final parts = _parts(tester);
      for (final index in [1, 2]) {
        final gap = parts[index].$1.left - parts[index - 1].$1.right;
        expect(gap, moreOrLessEquals(4));
      }
      for (final share in _shares) {
        expect(find.text(share.label), findsOneWidget);
      }
    });

    testWidgets('text scale: the bar keeps its size', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(const StratumShareBar(shares: _shares)),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject), const Size(300, 16));
    });

    testWidgets("theme look: the colors follow the theme, and the bar's own "
        'theme mode', (tester) async {
      Future<Color> first(ThemeMode app, [ThemeMode? own]) async {
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: app,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: StratumShareBar(shares: _shares, themeMode: own),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return _parts(tester).first.$2;
      }

      final light = defaultThemeSet.light.color.icon.color.violet;
      final dark = defaultThemeSet.dark!.color.icon.color.violet;
      expect(light, isNot(isSameColorAs(dark)));
      expect(await first(ThemeMode.light), isSameColorAs(light));
      expect(await first(ThemeMode.dark), isSameColorAs(dark));
      expect(await first(ThemeMode.light, ThemeMode.dark), isSameColorAs(dark));
    });

    testWidgets('custom style: a background shows behind the parts and the '
        'size keeps the theme default', (tester) async {
      const magenta = Color(0xFFFF00FF);
      await tester.pumpWidget(
        _host(
          const StratumShareBar(
            shares: _shares,
            customStyle: WidgetStyle(backgroundColor: magenta),
          ),
        ),
      );

      expect(_filledBox(tester).color, isSameColorAs(magenta));
      expect(tester.getSize(_subject), const Size(300, 16));
      expect(_parts(tester), hasLength(3));
    });
  });
}
