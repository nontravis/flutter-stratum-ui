import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/sparkline.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/trend_text.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';

Finder get _subject => find.byType(StratumSparkline);
Finder get _plot =>
    find.descendant(of: _subject, matching: find.byType(CustomPaint));

StratumThemeData get _light => defaultThemeSet.light;

/// Half the line's width: the room between the line's points and the box.
const _inset = 0.75;

const _medium = Size(32, 12);

/// [child] on the page background of [theme], else the light theme.
Widget _pageHost(
  Widget child, {
  StratumThemeData? theme,
  TextDirection direction = TextDirection.ltr,
}) {
  final data = theme ?? _light;
  return themedHost(
    Directionality(
      textDirection: direction,
      child: ColoredBox(
        color: data.color.background.defaults.normal,
        child: child,
      ),
    ),
    theme: data,
  );
}

/// The lines the sparkline draws, each with its paint.
List<(Path, Paint)> _lines(WidgetTester tester) {
  final lines = <(Path, Paint)>[];
  if (_plot.evaluate().isEmpty) return lines;
  expect(
    tester.renderObject(_plot),
    paints..everything((called, arguments) {
      if (called == #drawPath) {
        lines.add((arguments[0] as Path, arguments[1] as Paint));
      }
      return true;
    }),
  );
  return lines;
}

/// The one line runs straight from each of [points] to the next.
void _expectLine(WidgetTester tester, List<Offset> points) {
  final metric = _lines(tester).single.$1.computeMetrics().single;
  var walked = 0.0;
  for (var i = 0; i < points.length; i++) {
    if (i > 0) walked += (points[i] - points[i - 1]).distance;
    final drawn = metric.getTangentForOffset(walked)!.position;
    expect(drawn.dx, moreOrLessEquals(points[i].dx, epsilon: 0.01));
    expect(drawn.dy, moreOrLessEquals(points[i].dy, epsilon: 0.01));
  }
  expect(metric.length, moreOrLessEquals(walked, epsilon: 0.01));
}

const double _left = _inset;
const double _right = 32 - _inset;
const double _top = _inset;
const double _bottom = 12 - _inset;
const _middle = 6.0;
const _center = 16.0;

double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

Color _colorOf(StratumThemeData theme, StratumTrendColor trend) =>
    switch (trend) {
      StratumTrendColor.positive => theme.color.icon.color.positive,
      StratumTrendColor.negative => theme.color.icon.color.negative,
      StratumTrendColor.neutral => theme.color.icon.defaults.secondary,
    };

void main() {
  testWidgets('it draws the values first to last, the lowest at the bottom '
      'and the highest at the top', (tester) async {
    await tester.pumpWidget(
      _pageHost(const StratumSparkline(values: [10, 30, 20])),
    );
    _expectLine(tester, const [
      Offset(_left, _bottom),
      Offset(_center, _top),
      Offset(_right, _middle),
    ]);
    final paint = _lines(tester).single.$2;
    expect(paint.strokeWidth, 1.5);
    expect(paint.style, PaintingStyle.stroke);
    expect(paint.strokeCap, StrokeCap.round);
    expect(paint.strokeJoin, StrokeJoin.round);
  });

  testWidgets('equal values, and one value, draw a flat line in the middle', (
    tester,
  ) async {
    for (final values in [
      <num>[7, 7, 7],
      <num>[7],
    ]) {
      await tester.pumpWidget(_pageHost(StratumSparkline(values: values)));
      _expectLine(tester, const [
        Offset(_left, _middle),
        Offset(_right, _middle),
      ]);
    }
  });

  testWidgets('a value that is not finite is left out', (tester) async {
    await tester.pumpWidget(
      _pageHost(
        const StratumSparkline(
          values: [
            10,
            double.nan,
            30,
            double.infinity,
            20,
            double.negativeInfinity,
          ],
        ),
      ),
    );
    _expectLine(tester, const [
      Offset(_left, _bottom),
      Offset(_center, _top),
      Offset(_right, _middle),
    ]);
  });

  testWidgets('no value draws nothing and keeps its place', (tester) async {
    for (final values in [
      <num>[],
      <num>[double.nan],
    ]) {
      await tester.pumpWidget(_pageHost(StratumSparkline(values: values)));
      expect(_lines(tester), isEmpty);
      expect(tester.getSize(_subject), _medium);
    }
  });

  testWidgets('the two sizes, and a custom width with the same height and a '
      '1.5 px stroke', (tester) async {
    Widget line({WidgetSize? size, double? customWidth}) => _pageHost(
      StratumSparkline(
        values: const [1, 2],
        size: size,
        customWidth: customWidth,
      ),
    );

    await tester.pumpWidget(line());
    expect(tester.getSize(_subject), _medium);
    await tester.pumpWidget(line(size: WidgetSize.small));
    expect(tester.getSize(_subject), const Size(24, 9));
    await tester.pumpWidget(line(size: WidgetSize.small, customWidth: 100));
    expect(tester.getSize(_subject), const Size(100, 9));
    await tester.pumpWidget(line(customWidth: 100));
    expect(tester.getSize(_subject), const Size(100, 12));
    _expectLine(tester, const [
      Offset(_left, _bottom),
      Offset(100 - _inset, _top),
    ]);
    expect(_lines(tester).single.$2.strokeWidth, 1.5);
  });

  testWidgets('the color follows trendColor and never the values', (
    tester,
  ) async {
    for (final trend in StratumTrendColor.values) {
      for (final values in [
        <num>[1, 2],
        <num>[2, 1],
      ]) {
        await tester.pumpWidget(
          _pageHost(StratumSparkline(values: values, trendColor: trend)),
        );
        await tester.pumpAndSettle();
        expect(
          _lines(tester).single.$2.color,
          isSameColorAs(_colorOf(_light, trend)),
          reason: '${trend.name} $values',
        );
      }
    }
    await tester.pumpWidget(_pageHost(const StratumSparkline(values: [2, 1])));
    expect(
      _lines(tester).single.$2.color,
      isSameColorAs(_colorOf(_light, StratumTrendColor.neutral)),
    );
  });

  testWidgets('right to left runs from the right', (tester) async {
    await tester.pumpWidget(
      _pageHost(
        const StratumSparkline(values: [10, 30, 20]),
        direction: TextDirection.rtl,
      ),
    );
    _expectLine(tester, const [
      Offset(_right, _bottom),
      Offset(_center, _top),
      Offset(_left, _middle),
    ]);
  });

  testWidgets('screen reader: it is silent unless the app gives a label, then '
      'it is one image with that label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_pageHost(const StratumSparkline(values: [1, 2])));
    expect(tester.semantics.simulatedAccessibilityTraversal(), isEmpty);

    await tester.pumpWidget(
      _pageHost(
        const StratumSparkline(values: [1, 2], semanticsLabel: 'Sales, rising'),
      ),
    );
    expect(find.bySemanticsLabel(RegExp('.')), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Sales, rising')),
      matchesSemantics(label: 'Sales, rising', isImage: true),
    );
    handle.dispose();
  });

  testWidgets('an empty label stops a debug build', (tester) async {
    expect(
      () => StratumSparkline(values: const [1], semanticsLabel: ''),
      throwsAssertionNaming('StratumSparkline.semanticsLabel'),
    );
  });

  testWidgets('text scale: the line keeps its size', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: _pageHost(const StratumSparkline(values: [1, 2])),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(_subject), _medium);
  });

  testWidgets('contrast in every theme: the three colors hold 3 to 1 on the '
      'page and on a surface, but where the design draws them paler', (
    tester,
  ) async {
    final themes = {
      'light': defaultThemeSet.light,
      'dark': defaultThemeSet.dark!,
      'high-contrast light': defaultThemeSet.highContrastLight!,
      'high-contrast dark': defaultThemeSet.highContrastDark!,
    };
    final under = <String, String>{};
    for (final MapEntry(key: name, value: theme) in themes.entries) {
      final background = theme.color.background.defaults;
      for (final trend in StratumTrendColor.values) {
        await tester.pumpWidget(
          _pageHost(
            StratumSparkline(values: const [1, 2], trendColor: trend),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        final color = _lines(tester).single.$2.color;
        expect(color, isSameColorAs(_colorOf(theme, trend)));
        for (final (ground, fill) in [
          ('page', background.normal),
          ('surface', background.surface),
        ]) {
          final ratio = _contrast(Color.alphaBlend(color, fill), fill);
          if (ratio < 3) {
            under['$name ${trend.name} on $ground'] = ratio.toStringAsFixed(2);
          }
        }
      }
    }
    expect(under, {
      'light positive on surface': '2.97',
      'high-contrast light positive on surface': '2.97',
    });
  });

  testWidgets('color-only meaning: under high contrast the shape draws the '
      'direction and the label names it', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        highContrast: StratumHighContrastMode.on,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: StratumSparkline(
              values: [10, 30],
              trendColor: StratumTrendColor.negative,
              semanticsLabel: 'Costs, rising',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    _expectLine(tester, const [Offset(_left, _bottom), Offset(_right, _top)]);
    expect(find.bySemanticsLabel('Costs, rising'), findsOneWidget);
    handle.dispose();
  });

  testWidgets("theme look: the color follows the theme, and the line's own "
      'theme mode', (tester) async {
    Future<Color> drawn(ThemeMode app, [ThemeMode? own]) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: app,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: StratumSparkline(values: const [1, 2], themeMode: own),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return _lines(tester).single.$2.color;
    }

    final light = _light.color.icon.defaults.secondary;
    final dark = defaultThemeSet.dark!.color.icon.defaults.secondary;
    expect(light, isNot(isSameColorAs(dark)));
    expect(await drawn(ThemeMode.light), isSameColorAs(light));
    expect(await drawn(ThemeMode.dark), isSameColorAs(dark));
    expect(await drawn(ThemeMode.light, ThemeMode.dark), isSameColorAs(dark));
  });

  for (final (where, shown)
      in <(String, Widget Function(StratumTrendColor trend))>[
        (
          'alone',
          (trend) => StratumSparkline(values: const [1, 1], trendColor: trend),
        ),
        (
          'with a color of its own',
          (trend) => StratumSparkline(
            values: const [1, 1],
            trendColor: trend,
            customStyle: const WidgetStyle(foregroundColor: Color(0xFFFF00FF)),
          ),
        ),
        (
          'in a trend text',
          (trend) => StratumTrendText(
            number: const StratumNumberText(8, suffix: '%'),
            values: const [1, 1],
            trendColor: trend,
          ),
        ),
      ]) {
    testWidgets('a line $where leaves the rest of its box clear', (
      tester,
    ) async {
      for (final trend in StratumTrendColor.values) {
        final pixels = await renderPixels(
          tester,
          themedHost(shown(trend)),
          after: const Duration(seconds: 1),
        );
        final box = tester.getRect(_subject).deflate(1);
        int alphaAt(Offset point) => pixels
            .rgba[(point.dy.floor() * pixels.width + point.dx.floor()) * 4 + 3];
        expect(alphaAt(box.center), greaterThan(0), reason: trend.name);
        for (final point in [
          box.topLeft,
          box.topRight,
          box.topCenter,
          box.bottomLeft,
          box.bottomRight,
        ]) {
          expect(alphaAt(point), 0, reason: '${trend.name} at $point');
        }
      }
    });
  }

  testWidgets('custom style: a foreground color shows and the size keeps the '
      'theme default', (tester) async {
    const magenta = Color(0xFFFF00FF);
    await tester.pumpWidget(
      _pageHost(
        const StratumSparkline(
          values: [1, 2],
          customStyle: WidgetStyle(foregroundColor: magenta),
        ),
      ),
    );
    expect(_lines(tester).single.$2.color, isSameColorAs(magenta));
    expect(tester.getSize(_subject), _medium);
  });
}
