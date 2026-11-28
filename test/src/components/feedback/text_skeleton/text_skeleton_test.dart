import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';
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
}) => StratumTextSkeleton(
  fontSize: fontSize,
  length: length,
  align: align,
  themeMode: themeMode,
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

    for (final (size, row) in [
      (FontSize.s10, 16.0),
      (FontSize.s12, 16.0),
      (FontSize.s14, 24.0),
      (FontSize.s16, 24.0),
      (FontSize.s18, 28.0),
      (FontSize.s20, 34.0),
      (FontSize.s24, 48.0),
      (FontSize.s36, 48.0),
      (FontSize.s56, 72.0),
    ]) {
      testWidgets('${size.name}: the bar is ${size.value} tall in a row of '
          '$row px from the theme', (tester) async {
        _useMobileWindow(tester);
        await tester.pumpWidget(_host(_widget(fontSize: size)));
        expect(tester.getSize(_bone).height, size.value);
        expect(tester.getSize(_subject).height, row);
      });
    }

    testWidgets('takes the row height from the theme, so a theme that sets '
        'text-skeleton.row-height.s16 to 40 draws a 40 px row', (tester) async {
      _useMobileWindow(tester);
      final light = defaultThemeSet.light.copyWith(
        fontLadders: {
          'text-skeleton.row-height': {
            ...defaultThemeSet.light.fontLadders['text-skeleton.row-height']!,
            FontSize.s16: 40,
          },
        },
      );
      await tester.pumpWidget(
        _host(
          _widget(fontSize: FontSize.s16),
          themes: StratumThemeSet(light: light),
        ),
      );
      expect(tester.getSize(_subject).height, 40);
      expect(tester.getSize(_bone).height, 16);
    });

    testWidgets('a theme row height below the font size keeps the bar and '
        'draws no negative padding', (tester) async {
      _useMobileWindow(tester);
      final light = defaultThemeSet.light.copyWith(
        fontLadders: {
          'text-skeleton.row-height': {
            ...defaultThemeSet.light.fontLadders['text-skeleton.row-height']!,
            FontSize.s24: 10,
          },
        },
      );
      await tester.pumpWidget(
        _host(
          _widget(fontSize: FontSize.s24),
          themes: StratumThemeSet(light: light),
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
        isSameColorAs(colors.skelotonLoading2),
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
  });
}
