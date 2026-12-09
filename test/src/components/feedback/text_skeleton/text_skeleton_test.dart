import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_align.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_length.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_metrics.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton_lines.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:skeletonizer/skeletonizer.dart' hide ShimmerEffect;
import 'package:skeletonizer/skeletonizer.dart'
    as skeletonizer
    show ShimmerEffect;

import '../../common/fakes/fake_stratum_theme.dart';

const _frame = Duration(milliseconds: 500);
const _parentWidth = 200.0;

Finder get _subject => find.byType(StratumTextSkeleton);
Finder get _zones => find.byWidgetPredicate((widget) => widget is Skeletonizer);
Finder get _bone => find.byType(BoneRenderObjectWidget);

Widget _widget({
  FontSize fontSize = FontSize.s16,
  StratumTextSkeletonLength length = StratumTextSkeletonLength.full,
  StratumTextSkeletonAlign align = StratumTextSkeletonAlign.start,
  ThemeMode? themeMode,
  int lines = 1,
  int seed = 0,
  Duration? shimmerDuration,
  double? shimmerBand,
}) => StratumTextSkeleton(
  fontSize: fontSize,
  length: length,
  align: align,
  themeMode: themeMode,
  lines: lines,
  seed: seed,
  shimmerDuration: shimmerDuration,
  shimmerBand: shimmerBand,
);

/// [child] in a [_parentWidth] wide box under the package default theme set
/// in [mode].
Widget _host(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  TextDirection textDirection = TextDirection.ltr,
  StratumThemeSet? themes,
}) => StratumThemeApplication(
  themes: themes ?? defaultThemeSet,
  themeMode: mode,
  child: Directionality(
    textDirection: textDirection,
    child: Center(
      child: SizedBox(
        key: const ValueKey('parent'),
        width: _parentWidth,
        child: child,
      ),
    ),
  ),
);

StratumThemeData get _darkTheme =>
    defaultThemeSet.dark ?? fail('the default theme set holds a dark theme');

List<Rect> _barRects(WidgetTester tester) {
  final parent = tester.getTopLeft(find.byKey(const ValueKey('parent'))).dx;
  return [
    for (final element in tester.elementList(_bone))
      tester
          .getRect(find.byElementPredicate((e) => e == element))
          .shift(Offset(-parent, 0)),
  ];
}

PaintingEffect _effect(WidgetTester tester) =>
    Skeletonizer.of(tester.element(_bone)).config.effect;

/// The bar's start and end edges relative to the parent box's left edge.
(double, double) _barEdges(WidgetTester tester) {
  final parent = tester.getTopLeft(find.byKey(const ValueKey('parent'))).dx;
  final rect = tester.getRect(_bone);
  return (rect.left - parent, rect.right - parent);
}

skeletonizer.ShimmerEffect _shimmer(WidgetTester tester) =>
    _effect(tester) as skeletonizer.ShimmerEffect;

int _nodeCount(WidgetTester tester) {
  var count = 0;
  void visit(SemanticsNode node) {
    count++;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(tester.getSemantics(find.byType(Center)));
  return count;
}

/// Sizes the view to the mobile window size, where the theme adds nothing to
/// a font size.
void _useMobileWindow(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 800);
  addTearDown(tester.view.reset);
}

void main() {
  group('textSkeletonLineLengths', () {
    const steps = [
      StratumTextSkeletonLength.oneFifth,
      StratumTextSkeletonLength.twoFifths,
      StratumTextSkeletonLength.half,
      StratumTextSkeletonLength.threeFifths,
      StratumTextSkeletonLength.fourFifths,
      StratumTextSkeletonLength.full,
    ];
    List<int> walk(int lines, int seed) => textSkeletonLineLengths(
      lines: lines,
      length: StratumTextSkeletonLength.random,
      seed: seed,
    ).map(steps.indexOf).toList();

    for (final length in steps) {
      test('one line with a fixed length is that length: ${length.name}', () {
        expect(textSkeletonLineLengths(lines: 1, length: length, seed: 0), [
          length,
        ]);
      });
    }

    for (final lines in [2, 5]) {
      test('several lines with a fixed length: every line full but the last, '
          'which takes the length: $lines lines', () {
        expect(
          textSkeletonLineLengths(
            lines: lines,
            length: StratumTextSkeletonLength.half,
            seed: 0,
          ),
          [
            ...List.filled(lines - 1, StratumTextSkeletonLength.full),
            StratumTextSkeletonLength.half,
          ],
        );
      });
    }

    test('random on one line picks one of the six steps', () {
      final seen = <int>{};
      for (var seed = 0; seed < 200; seed++) {
        final picked = walk(1, seed);
        expect(picked, hasLength(1));
        expect(picked.single, inInclusiveRange(0, 5));
        seen.add(picked.single);
      }
      expect(seen, {0, 1, 2, 3, 4, 5});
    });

    test('random on several lines walks a paragraph', () {
      for (var seed = 0; seed < 200; seed++) {
        for (var lines = 2; lines <= 8; lines++) {
          final picked = walk(lines, seed);
          expect(picked, hasLength(lines));
          expect(picked.first, greaterThanOrEqualTo(3));
          for (var line = 1; line < lines - 1; line++) {
            expect(picked[line], inInclusiveRange(3, 5));
            expect(
              (picked[line] - picked[line - 1]).abs(),
              inInclusiveRange(1, 2),
            );
          }
          final last = lines - 1;
          expect(picked[last - 1] - picked[last], inInclusiveRange(1, 2));
        }
      }
    });

    test('same seed, same lines, same length: same steps', () {
      expect(walk(6, 17), walk(6, 17));
    });

    for (final seed in [-1, -2147483647, 1099511627776]) {
      test('negative and large seeds stay on the six steps: $seed', () {
        for (final lines in [1, 4]) {
          expect(walk(lines, seed), hasLength(lines));
          for (final step in walk(lines, seed)) {
            expect(step, inInclusiveRange(0, 5));
          }
        }
      });
    }

    test('neighbouring seeds do not walk the six steps in order', () {
      final picked = [
        for (var seed = 0; seed <= 5; seed++) walk(1, seed).single,
      ];
      final inOrder = [
        for (var i = 1; i < picked.length; i++)
          picked[i] == (picked[i - 1] + 1) % 6,
      ].every((step) => step);
      expect(inOrder, isFalse);
    });

    test('same widths on every platform', () {
      const t = StratumTextSkeletonLength.twoFifths;
      const h = StratumTextSkeletonLength.half;
      const th = StratumTextSkeletonLength.threeFifths;
      const fo = StratumTextSkeletonLength.fourFifths;
      const fu = StratumTextSkeletonLength.full;
      final table = <(int, int, List<StratumTextSkeletonLength>)>[
        (0, 1, [t]),
        (0, 3, [fo, fu, fo]),
        (0, 6, [fo, fu, fo, fu, th, t]),
        (1, 1, [t]),
        (1, 3, [fo, fu, fo]),
        (1, 6, [fo, fu, fo, th, fo, th]),
        (42, 1, [t]),
        (42, 3, [fo, th, h]),
        (42, 6, [fo, th, fu, th, fo, th]),
        (-1, 1, [fu]),
        (-1, 3, [fu, th, t]),
        (-1, 6, [fu, th, fo, th, fu, fo]),
        (1099511627776, 1, [fo]),
        (1099511627776, 3, [fo, fu, th]),
        (1099511627776, 6, [fo, fu, th, fo, th, t]),
      ];
      for (final (seed, lines, expected) in table) {
        expect(
          textSkeletonLineLengths(
            lines: lines,
            length: StratumTextSkeletonLength.random,
            seed: seed,
          ),
          expected,
          reason: 'seed $seed, $lines lines',
        );
      }
    });

    test('fewer than one line fails an assertion', () {
      expect(
        () => textSkeletonLineLengths(
          lines: 0,
          length: StratumTextSkeletonLength.random,
          seed: 0,
        ),
        throwsAssertionError,
      );
    });
  });

  group('StratumTextSkeleton', () {
    testWidgets('draws a bar one line of the font size tall, three fifths '
        'wide, on the end side', (tester) async {
      _useMobileWindow(tester);
      await tester.pumpWidget(
        _host(
          _widget(
            length: StratumTextSkeletonLength.threeFifths,
            align: StratumTextSkeletonAlign.end,
          ),
        ),
      );
      expect(tester.getSize(_bone), const Size(0.6 * _parentWidth, 16));
      expect(_barEdges(tester), (0.4 * _parentWidth, _parentWidth));
    });

    for (final (length, share) in [
      (StratumTextSkeletonLength.oneFifth, 0.2),
      (StratumTextSkeletonLength.twoFifths, 0.4),
      (StratumTextSkeletonLength.half, 0.5),
      (StratumTextSkeletonLength.threeFifths, 0.6),
      (StratumTextSkeletonLength.fourFifths, 0.8),
      (StratumTextSkeletonLength.full, 1.0),
    ]) {
      testWidgets('takes ${length.name} of the width it is given', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(length: length)));
        expect(
          tester.getSize(_bone).width,
          closeTo(share * _parentWidth, 0.01),
        );
      });
    }

    for (final (align, textDirection, left) in [
      (StratumTextSkeletonAlign.start, TextDirection.ltr, 0.0),
      (StratumTextSkeletonAlign.center, TextDirection.ltr, 0.25),
      (StratumTextSkeletonAlign.end, TextDirection.ltr, 0.5),
      (StratumTextSkeletonAlign.start, TextDirection.rtl, 0.5),
      (StratumTextSkeletonAlign.center, TextDirection.rtl, 0.25),
      (StratumTextSkeletonAlign.end, TextDirection.rtl, 0.0),
    ]) {
      testWidgets('places the ${align.name} bar at ${left * _parentWidth} px '
          'from the left in ${textDirection.name} text', (tester) async {
        await tester.pumpWidget(
          _host(
            _widget(length: StratumTextSkeletonLength.half, align: align),
            textDirection: textDirection,
          ),
        );
        expect(_barEdges(tester).$1, closeTo(left * _parentWidth, 0.01));
      });
    }

    for (final MapEntry(key: size, value: row) in {
      FontSize.s10: 16.0,
      FontSize.s12: 16.0,
      FontSize.s14: 24.0,
      FontSize.s16: 24.0,
      FontSize.s18: 28.0,
      FontSize.s20: 34.0,
      FontSize.s24: 48.0,
      FontSize.s36: 48.0,
      FontSize.s48: 72.0,
      FontSize.s56: 72.0,
    }.entries) {
      testWidgets('${size.name}: the bar is ${size.value} tall in a row of '
          '$row px', (tester) async {
        _useMobileWindow(tester);
        await tester.pumpWidget(_host(_widget(fontSize: size)));
        expect(tester.getSize(_bone).height, size.value);
        expect(tester.getSize(_subject).height, row);
      });
    }

    testWidgets('metrics: a skeleton given a 30 px row draws 30 px rows while '
        'a sibling with none keeps the constant', (tester) async {
      _useMobileWindow(tester);
      await tester.pumpWidget(
        _host(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              StratumTextSkeleton(
                fontSize: FontSize.s16,
                metrics: StratumTextSkeletonMetrics.of(FontSize.s16)
                    .copyWith(rowHeight: 30),
              ),
              const StratumTextSkeleton(fontSize: FontSize.s16),
            ],
          ),
        ),
      );
      expect(tester.getSize(_subject.first).height, 30);
      expect(tester.getSize(_subject.last).height, 24);
      expect(tester.getSize(_bone.first).height, 16);
    });

    testWidgets('a metrics row height below the font size keeps the bar and '
        'draws no negative padding', (tester) async {
      _useMobileWindow(tester);
      await tester.pumpWidget(
        _host(
          StratumTextSkeleton(
            fontSize: FontSize.s24,
            metrics: StratumTextSkeletonMetrics.of(FontSize.s24)
                .copyWith(rowHeight: 10),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).height, 24);
      expect(tester.getSize(_bone).height, 24);
    });

    testWidgets('text scale: twice the text size grows the bar with the font '
        'size and the row with it', (tester) async {
      _useMobileWindow(tester);
      const scaled = MediaQueryData(textScaler: TextScaler.linear(2));
      await tester.pumpWidget(
        MediaQuery(data: scaled, child: _host(_widget())),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_bone).height, 32);
      expect(tester.getSize(_subject).height, 48);
    });

    testWidgets('rounds its ends by the theme extra small radius', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_widget()));
      expect(
        tester.widget<BoneRenderObjectWidget>(_bone).decoration.borderRadius,
        BorderRadius.circular(StratumTheme.of(tester.element(_bone)).radius.xs),
      );
    });

    testWidgets('runs its own shimmer when no skeleton mode surrounds it', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_widget()));
      final colors = defaultThemeSet.light.color.background.control;
      expect(
        _shimmer(tester).colors.first,
        isSameColorAs(colors.skeletonLoading1),
      );
      expect(
        _shimmer(tester).colors[1],
        isSameColorAs(colors.skeletonLoading2),
      );
      expect(_zones, findsOneWidget);
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets(
      'sweeps over the theme skeleton shimmer duration at constant speed',
      (tester) async {
        await tester.pumpWidget(_host(_widget()));
        final effect = _shimmer(tester);
        expect(
          effect.duration,
          StratumTheme.of(tester.element(_bone))
              .component
              .skeleton
              .shimmerDuration,
        );
      },
    );

    testWidgets('adds no shimmer of its own inside a skeleton mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(SkeletonModeScope(child: Skeletonizer(child: _widget()))),
      );
      expect(_zones, findsOneWidget);
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion the shimmer '
          'stops on the base color', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              disableAnimations: app,
              reduceMotion: platform,
            ),
            child: _host(_widget()),
          ),
        );
        final effect = _effect(tester);
        expect(effect, isA<SolidColorEffect>());
        expect(
          (effect as SolidColorEffect).color,
          isSameColorAs(
            defaultThemeSet.light.color.background.control.skeletonLoading1,
          ),
        );
        await tester.pump(_frame);
        expect(tester.hasRunningAnimations, isFalse);
      });
    }

    testWidgets('reduced motion: turned on mid-shimmer it stops every '
        'running animation', (tester) async {
      Widget host({required bool reduced}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: _host(_widget()),
      );
      await tester.pumpWidget(host(reduced: false));
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpWidget(host(reduced: true));
      await tester.pump(_frame);
      expect(_effect(tester), isA<SolidColorEffect>());
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('reduced motion: turned off again the shimmer runs on', (
      tester,
    ) async {
      Widget host({required bool reduced}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: _host(_widget()),
      );
      await tester.pumpWidget(host(reduced: true));
      await tester.pumpWidget(host(reduced: false));
      await tester.pump(_frame);
      expect(_effect(tester), isA<skeletonizer.ShimmerEffect>());
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('an offstage row with muted tickers runs no shimmer', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(TickerMode(enabled: false, child: _widget())),
      );
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('screen reader: adds no node to the semantics tree', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const SizedBox(width: 100, height: 16)));
      final without = _nodeCount(tester);
      await tester.pumpWidget(_host(_widget()));
      expect(_nodeCount(tester), without);
      handle.dispose();
    });

    testWidgets('theme look: the shimmer colors differ between the light and '
        'dark themes', (tester) async {
      await tester.pumpWidget(_host(_widget()));
      final light = _shimmer(tester).colors.first;
      await tester.pumpWidget(_host(_widget(), mode: ThemeMode.dark));
      expect(_shimmer(tester).colors.first, isNot(isSameColorAs(light)));
    });

    testWidgets('follows the themeMode it is given', (tester) async {
      await tester.pumpWidget(_host(_widget(themeMode: ThemeMode.dark)));
      expect(
        _shimmer(tester).colors.first,
        isSameColorAs(_darkTheme.color.background.control.skeletonLoading1),
      );
    });

    testWidgets('three lines at s16 stack three rows from the theme', (
      tester,
    ) async {
      _useMobileWindow(tester);
      await tester.pumpWidget(_host(_widget(lines: 3)));
      expect(tester.getSize(_subject).height, 3 * 24);
      expect(tester.elementList(_bone), hasLength(3));
      for (final rect in _barRects(tester)) {
        expect(rect.height, 16);
      }
    });

    for (final textDirection in TextDirection.values) {
      testWidgets('three lines at half length with the end alignment mirror '
          'in ${textDirection.name} text', (tester) async {
        await tester.pumpWidget(
          _host(
            _widget(
              lines: 3,
              length: StratumTextSkeletonLength.half,
              align: StratumTextSkeletonAlign.end,
            ),
            textDirection: textDirection,
          ),
        );
        final rects = _barRects(tester);
        for (final full in rects.take(2)) {
          expect(full.left, closeTo(0, 0.01));
          expect(full.right, closeTo(_parentWidth, 0.01));
        }
        expect(
          rects.last.left,
          closeTo(
            textDirection == TextDirection.ltr ? 0.5 * _parentWidth : 0,
            0.01,
          ),
        );
      });

      testWidgets('random lines with the end alignment mirror in '
          '${textDirection.name} text', (tester) async {
        await tester.pumpWidget(
          _host(
            _widget(
              lines: 4,
              length: StratumTextSkeletonLength.random,
              seed: 3,
              align: StratumTextSkeletonAlign.end,
            ),
            textDirection: textDirection,
          ),
        );
        for (final rect in _barRects(tester)) {
          expect(
            textDirection == TextDirection.rtl ? rect.left : rect.right,
            closeTo(
              textDirection == TextDirection.rtl ? 0 : _parentWidth,
              0.01,
            ),
          );
        }
      });
    }

    testWidgets('seed defaults to 0', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumTextSkeleton(
            fontSize: FontSize.s16,
            lines: 4,
            length: StratumTextSkeletonLength.random,
          ),
        ),
      );
      final defaulted = _barRects(tester).map((rect) => rect.width).toList();
      await tester.pumpWidget(
        _host(_widget(lines: 4, length: StratumTextSkeletonLength.random)),
      );
      expect(_barRects(tester).map((rect) => rect.width), defaulted);
    });

    testWidgets('text scale: three lines at twice the text size grow by the '
        'scaled row', (tester) async {
      _useMobileWindow(tester);
      const scaled = MediaQueryData(textScaler: TextScaler.linear(2));
      await tester.pumpWidget(
        MediaQuery(data: scaled, child: _host(_widget(lines: 3))),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).height, 3 * 48);
      for (final rect in _barRects(tester)) {
        expect(rect.height, 32);
      }
    });

    testWidgets('random lines take the widths of their seed', (tester) async {
      List<double> widths() =>
          _barRects(tester).map((rect) => rect.width).toList();
      List<double> expected(int seed) => [
        for (final step in textSkeletonLineLengths(
          lines: 5,
          length: StratumTextSkeletonLength.random,
          seed: seed,
        ))
          step.share! * _parentWidth,
      ];
      Widget host(int seed) => _host(
        _widget(lines: 5, length: StratumTextSkeletonLength.random, seed: seed),
      );
      await tester.pumpWidget(host(7));
      final first = widths();
      expect(
        first,
        pairwiseCompare<double, double>(
          expected(7),
          (a, b) => (a - b).abs() < 0.01,
          'matches',
        ),
      );
      await tester.pumpWidget(host(8));
      expect(
        widths(),
        pairwiseCompare<double, double>(
          expected(8),
          (a, b) => (a - b).abs() < 0.01,
          'matches',
        ),
      );
      await tester.pumpWidget(host(7));
      expect(widths(), first);
    });

    testWidgets('several lines alone run one shimmer', (tester) async {
      await tester.pumpWidget(_host(_widget(lines: 3)));
      expect(_zones, findsOneWidget);
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('several lines inside a skeleton mode add no shimmer of their '
        'own', (tester) async {
      await tester.pumpWidget(
        _host(SkeletonModeScope(child: Skeletonizer(child: _widget(lines: 3)))),
      );
      expect(_zones, findsOneWidget);
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: several lines stop on the base color with '
          '$source reduced motion', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              disableAnimations: app,
              reduceMotion: platform,
            ),
            child: _host(_widget(lines: 3)),
          ),
        );
        for (final element in tester.elementList(_bone)) {
          final effect = Skeletonizer.of(element).config.effect;
          expect(effect, isA<SolidColorEffect>());
          expect(
            (effect as SolidColorEffect).color,
            isSameColorAs(
              defaultThemeSet.light.color.background.control.skeletonLoading1,
            ),
          );
        }
        await tester.pump(_frame);
        expect(tester.hasRunningAnimations, isFalse);
      });
    }

    testWidgets('screen reader: several lines add no node to the semantics '
        'tree', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const SizedBox(width: 100, height: 16)));
      final without = _nodeCount(tester);
      await tester.pumpWidget(_host(_widget(lines: 3)));
      expect(_nodeCount(tester), without);
      handle.dispose();
    });

    test('fewer than one line fails an assertion', () {
      expect(() => StratumTextSkeleton(lines: 0), throwsAssertionError);
    });

    group('shimmer params', () {
      const ownDuration = Duration(milliseconds: 700);
      final themed = defaultThemeSet.light.copyWith(
        componentDurations: const {
          'skeleton.shimmer-duration': Duration(milliseconds: 900),
        },
        componentFractions: const {'skeleton.shimmer-band': 0.5},
      );

      testWidgets('sweeps in its own duration and band while the theme sets '
          'others, and a sibling with neither keeps the theme values', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _widget(shimmerDuration: ownDuration, shimmerBand: 0.4),
                _widget(),
              ],
            ),
            themes: StratumThemeSet(light: themed),
          ),
        );
        final own =
            Skeletonizer.of(tester.element(_bone.first)).config.effect
                as skeletonizer.ShimmerEffect;
        expect(own.duration, ownDuration);
        expect(own.stops, [0, 0.4 * 2 / 3, 0.4]);
        expect(own.lowerBound, -0.4);
        final sibling =
            Skeletonizer.of(tester.element(_bone.last)).config.effect
                as skeletonizer.ShimmerEffect;
        expect(sibling.duration, const Duration(milliseconds: 900));
        expect(sibling.stops, [0, 0.5 * 2 / 3, 0.5]);
      });

      testWidgets('a band of 0.05 and a duration of 200 ms sweep as given, '
          'below the theme lower bound', (tester) async {
        await tester.pumpWidget(
          _host(
            _widget(
              shimmerDuration: const Duration(milliseconds: 200),
              shimmerBand: 0.05,
            ),
          ),
        );
        final effect = _shimmer(tester);
        expect(effect.duration, const Duration(milliseconds: 200));
        expect(effect.stops, [0, 0.05 * 2 / 3, 0.05]);
      });

      testWidgets('inside an enabled skeleton mode its own values give way to '
          'the mode shimmer', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumSkeleton(
              child: _widget(shimmerDuration: ownDuration, shimmerBand: 0.4),
            ),
          ),
        );
        final effect = _shimmer(tester);
        expect(
          effect.duration,
          defaultThemeSet.light.component.skeleton.shimmerDuration,
        );
        expect(
          effect.stops!.last,
          defaultThemeSet.light.component.skeleton.shimmerBand,
        );
      });

      testWidgets('a band above 1 stops a debug build', (tester) async {
        await tester.pumpWidget(_host(_widget(shimmerBand: 1.5)));
        expect(tester.takeException(), isA<AssertionError>());
      });

      testWidgets('a negative duration stops a debug build', (tester) async {
        await tester.pumpWidget(
          _host(_widget(shimmerDuration: const Duration(milliseconds: -1))),
        );
        expect(tester.takeException(), isA<AssertionError>());
      });
    });
  });
}
