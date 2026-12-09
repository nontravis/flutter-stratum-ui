import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:skeletonizer/skeletonizer.dart' hide ShimmerEffect;
import 'package:skeletonizer/skeletonizer.dart'
    as skeletonizer
    show ShimmerEffect;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';

const _frame = Duration(milliseconds: 500);

Finder get _subject => find.byType(StratumSquareSkeleton);
Finder get _zones => find.byWidgetPredicate((widget) => widget is Skeletonizer);
Finder get _bone => find.byType(BoneRenderObjectWidget);

Widget _widget({
  double? dimension,
  ThemeMode? themeMode,
  Duration? shimmerDuration,
  double? shimmerBand,
}) => StratumSquareSkeleton(
  dimension: dimension,
  themeMode: themeMode,
  shimmerDuration: shimmerDuration,
  shimmerBand: shimmerBand,
);

/// [child] centered under the package default theme set in [mode].
Widget _host(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  Size? parent,
  TextDirection textDirection = TextDirection.ltr,
}) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: mode,
  child: Directionality(
    textDirection: textDirection,
    child: Center(
      child: parent == null
          ? child
          : SizedBox.fromSize(size: parent, child: child),
    ),
  ),
);

StratumThemeData get _darkTheme =>
    defaultThemeSet.dark ?? fail('the default theme set holds a dark theme');

PaintingEffect _effect(WidgetTester tester) =>
    Skeletonizer.of(tester.element(_bone)).config.effect;

skeletonizer.ShimmerEffect _shimmer(WidgetTester tester) =>
    _effect(tester) as skeletonizer.ShimmerEffect;

BorderRadiusGeometry? _radius(WidgetTester tester) =>
    tester.widget<BoneRenderObjectWidget>(_bone).decoration.borderRadius;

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

void main() {
  group('StratumSquareSkeleton', () {
    testWidgets('draws a square of the dimension it is given', (tester) async {
      await tester.pumpWidget(_host(_widget(dimension: 48)));
      expect(tester.getSize(_bone), const Size(48, 48));
    });

    testWidgets('keeps its dimension inside a parent that fixes another size', (
      tester,
    ) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: SizedBox.fromSize(
              size: const Size(120, 80),
              child: Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints.tight(const Size(120, 80)),
                  child: _widget(dimension: 48),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(_bone), const Size(48, 48));
    });

    testWidgets('fills the space its parent gives when it has no dimension', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_widget(), parent: const Size(120, 80)));
      expect(tester.getSize(_bone), const Size(120, 80));
    });

    testWidgets('rounds its corners by the theme small radius', (tester) async {
      await tester.pumpWidget(_host(_widget(dimension: 48)));
      expect(
        _radius(tester),
        BorderRadius.circular(StratumTheme.of(tester.element(_bone)).radius.sm),
      );
    });

    testWidgets('runs its own shimmer when no skeleton mode surrounds it', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_widget(dimension: 48)));
      final colors = defaultThemeSet.light.color.background.control;
      expect(_effect(tester), isA<skeletonizer.ShimmerEffect>());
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
        await tester.pumpWidget(_host(_widget(dimension: 48)));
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

    testWidgets('takes the sweep length from the theme skeleton shimmer '
        'duration', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(dimension: 48),
          theme: defaultThemeSet.light.copyWith(
            componentDurations: const {
              'skeleton.shimmer-duration': Duration(milliseconds: 900),
            },
          ),
        ),
      );
      expect(_shimmer(tester).duration, const Duration(milliseconds: 900));
    });

    testWidgets('takes the dark band width from the theme skeleton shimmer '
        'band, wider than the 0.3 of skeletonizer by default', (tester) async {
      await tester.pumpWidget(themedHost(_widget(dimension: 48)));
      final base = _shimmer(tester);
      expect(base.stops, [0, 0.8 * 2 / 3, 0.8]);
      expect(base.stops!.last - base.stops!.first, greaterThan(0.3));
      // The band starts and ends fully off the shape at both ends of the
      // sweep.
      expect(base.lowerBound, -0.8);
      expect(base.upperBound, 1);
      // A level gradient: a tilted one would leave the band's corner on the
      // shape at the sweep's ends.
      expect(base.begin.resolve(TextDirection.ltr).y, 0);
      expect(base.end.resolve(TextDirection.ltr).y, 0);

      await tester.pumpWidget(
        themedHost(
          _widget(dimension: 48),
          theme: defaultThemeSet.light.copyWith(
            componentFractions: const {'skeleton.shimmer-band': 0.5},
          ),
        ),
      );
      final wide = _shimmer(tester);
      expect(wide.stops, [0, 0.5 * 2 / 3, 0.5]);
      expect(wide.lowerBound, -0.5);
      expect(wide.upperBound, 1);
    });

    testWidgets('shows the plain base color when the theme duration is zero', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(dimension: 48),
          theme: defaultThemeSet.light.copyWith(
            componentDurations: const {
              'skeleton.shimmer-duration': Duration.zero,
            },
          ),
        ),
      );
      expect(_effect(tester), isA<SolidColorEffect>());
    });

    testWidgets('adds no shimmer of its own inside a skeleton mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(StratumSkeleton(child: _widget(dimension: 48))),
      );
      expect(_zones, findsOneWidget);
      expect(SkeletonModeScope.isActive(tester.element(_subject)), isTrue);
      expect(Skeletonizer.of(tester.element(_bone)).isZone, isFalse);
      expect(_effect(tester), isA<skeletonizer.ShimmerEffect>());
    });

    testWidgets('reports no skeleton mode when none surrounds it', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_widget(dimension: 48)));
      expect(SkeletonModeScope.isActive(tester.element(_subject)), isFalse);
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
            child: _host(_widget(dimension: 48)),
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

    testWidgets('right-to-left: its shimmer sweeps from the right, the mirror '
        'of its left-to-right sweep', (tester) async {
      final quarter =
          defaultThemeSet.light.component.skeleton.shimmerDuration ~/ 4;
      Future<RenderedPixels> shown(TextDirection direction) async {
        await unmountAll(tester);
        return renderPixels(
          tester,
          _host(_widget(dimension: 200), textDirection: direction),
          after: quarter,
        );
      }

      final ltr = await shown(TextDirection.ltr);
      final rtl = await shown(TextDirection.rtl);
      expect(rtl.isMirrorOf(ltr), isTrue);
      expect(ltr.isMirrorOf(ltr), isFalse);
    });

    testWidgets('reduced motion: turned on mid-shimmer it stops every '
        'running animation', (tester) async {
      Widget host({required bool reduced}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: _host(_widget(dimension: 48)),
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
        child: _host(_widget(dimension: 48)),
      );
      await tester.pumpWidget(host(reduced: true));
      await tester.pumpWidget(host(reduced: false));
      await tester.pump(_frame);
      expect(_effect(tester), isA<skeletonizer.ShimmerEffect>());
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('reduced motion: a muted ticker subtree runs no shimmer', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(TickerMode(enabled: false, child: _widget(dimension: 48))),
      );
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('screen reader: adds no node to the semantics tree', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const SizedBox(width: 48, height: 48)));
      final without = _nodeCount(tester);
      await tester.pumpWidget(_host(_widget(dimension: 48)));
      expect(_nodeCount(tester), without);
      handle.dispose();
    });

    test('rejects a negative dimension with a message', () {
      const negative = -4.0;
      expect(
        () => StratumSquareSkeleton(dimension: negative),
        throwsA(
          isA<AssertionError>().having(
            (error) => error.message,
            'message',
            contains('cannot be negative'),
          ),
        ),
      );
    });

    testWidgets('text scale: twice the text size keeps the set dimension', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(_widget(dimension: 48)),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_bone), const Size(48, 48));
    });

    testWidgets('theme look: the shimmer colors differ between the light and '
        'dark themes', (tester) async {
      await tester.pumpWidget(_host(_widget(dimension: 48)));
      final light = _shimmer(tester).colors.first;
      await tester.pumpWidget(
        _host(_widget(dimension: 48), mode: ThemeMode.dark),
      );
      expect(_shimmer(tester).colors.first, isNot(isSameColorAs(light)));
    });

    testWidgets('follows the themeMode it is given', (tester) async {
      await tester.pumpWidget(
        _host(_widget(dimension: 48, themeMode: ThemeMode.dark)),
      );
      expect(
        _shimmer(tester).colors.first,
        isSameColorAs(_darkTheme.color.background.control.skeletonLoading1),
      );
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
          themedHost(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _widget(
                  dimension: 48,
                  shimmerDuration: ownDuration,
                  shimmerBand: 0.4,
                ),
                _widget(dimension: 48),
              ],
            ),
            theme: themed,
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
              dimension: 48,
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
              child: _widget(
                dimension: 48,
                shimmerDuration: ownDuration,
                shimmerBand: 0.4,
              ),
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
        await tester.pumpWidget(
          _host(_widget(dimension: 48, shimmerBand: 1.5)),
        );
        expect(tester.takeException(), isA<AssertionError>());
      });

      testWidgets('a negative duration stops a debug build', (tester) async {
        await tester.pumpWidget(
          _host(
            _widget(
              dimension: 48,
              shimmerDuration: const Duration(milliseconds: -1),
            ),
          ),
        );
        expect(tester.takeException(), isA<AssertionError>());
      });
    });
  });
}
