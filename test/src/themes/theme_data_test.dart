import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../components/common/fakes/fake_stratum_theme.dart';

StratumThemeData _withApp() => fakeTheme.copyWith(
  appColors: const {
    'mango': Color(0xFFFFAA00),
    'brand-accent': Color(0xFF112233),
  },
  appPalettes: const {
    'mint': {'500': Color(0xFF00FF88), '600': Color(0xFF00CC66)},
  },
);

void main() {
  group('app colors', () {
    test('appColor and maybeAppColor read color.<set>.app', () {
      final data = _withApp();

      expect(data.appColor('mango'), const Color(0xFFFFAA00));
      expect(data.maybeAppColor('mango'), const Color(0xFFFFAA00));
      expect(data.maybeAppColor('promo-banner'), isNull);
    });

    test('an unknown app color throws, listing the names', () {
      const message =
          'no app color "promo-banner"; this theme has: brand-accent, mango';

      expect(
        () => _withApp().appColor('promo-banner'),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.message,
            'message',
            message,
          ),
        ),
      );
      expect(
        () => fakeTheme.appColor('x'),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.message,
            'message',
            'no app color "x"; this theme has: none',
          ),
        ),
      );
    });

    test('appPalette and shade read palette.app, and throw listing the '
        'names', () {
      final data = _withApp();

      expect(data.appPalette('mint').shade('500'), const Color(0xFF00FF88));
      expect(data.appPalette('mint').name, 'mint');
      expect(
        () => data.appPalette('kiwi'),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.message,
            'message',
            'no app palette "kiwi"; this theme has: mint',
          ),
        ),
      );
      expect(
        () => data.appPalette('mint').shade('950'),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.message,
            'message',
            'no shade "950" in app palette "mint"; it has: 500, 600',
          ),
        ),
      );
    });
  });

  group('component ladders', () {
    test("the default data's caret side ladder reads "
        '8, 10, 14, 16, 20, 24, 32', () {
      final caret = defaultThemeSet.light.component.caret;

      expect(
        [for (final size in WidgetSize.values) caret.side(size)],
        [8, 10, 14, 16, 20, 24, 32],
      );
    });

    test('data with no ladder at a path throws an ArgumentError naming that '
        'path', () {
      final data = defaultThemeSet.light.copyWith(ladders: const {});

      expect(
        () => data.component.caret.side(WidgetSize.medium),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.toString(),
            'message',
            contains('component.caret.side'),
          ),
        ),
      );
    });

    test('a ladder holding one step answers every widget size from it', () {
      final data = defaultThemeSet.light.copyWith(
        ladders: const {
          'caret.side': {WidgetSize.small: 14},
        },
      );

      for (final size in WidgetSize.values) {
        expect(data.component.caret.side(size), 14);
      }
    });

    test('a widget size the ladder lacks takes the nearest step, the smaller '
        'on a tie', () {
      final data = defaultThemeSet.light.copyWith(
        ladders: const {
          'spinner.side': {
            WidgetSize.small: 24,
            WidgetSize.large: 48,
            WidgetSize.extraHuge: 96,
          },
        },
      );
      final spinner = data.component.spinner;

      expect(spinner.side(WidgetSize.medium), 24);
      expect(spinner.side(WidgetSize.huge), 48);
      expect(spinner.side(WidgetSize.extraTiny), 24);
    });

    test('the default spinner ladder answers extraTiny and extraHuge from its '
        'own steps and huge from large', () {
      final spinner = defaultThemeSet.light.component.spinner;

      expect(spinner.side(WidgetSize.extraTiny), 8);
      expect(spinner.side(WidgetSize.huge), 48);
      expect(spinner.side(WidgetSize.extraHuge), 96);
    });

    test('the skeleton shimmer band reads from the theme and throws an '
        'ArgumentError when the data holds none', () {
      expect(defaultThemeSet.light.component.skeleton.shimmerBand, 0.8);
      final bare = defaultThemeSet.light.copyWith(componentFractions: const {});

      expect(
        () => bare.component.skeleton.shimmerBand,
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.message,
            'message',
            contains('no percent at this path'),
          ),
        ),
      );
    });

    test('the skeleton shimmer duration reads from the theme and throws an '
        'ArgumentError when the data holds none', () {
      expect(
        defaultThemeSet.light.component.skeleton.shimmerDuration,
        const Duration(milliseconds: 1250),
      );
      final bare = defaultThemeSet.light.copyWith(componentDurations: const {});

      expect(
        () => bare.component.skeleton.shimmerDuration,
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.message,
            'message',
            contains('no duration at this path'),
          ),
        ),
      );
    });

    test(
      'the default text-skeleton ladder answers each font size it holds '
      'and takes the nearest step for one it lacks, the smaller on a tie',
      () {
        final skeleton = defaultThemeSet.light.component.textSkeleton;

        expect(skeleton.rowHeight(FontSize.s20), 34);
        expect(skeleton.rowHeight(FontSize.s56), 72);
        expect(skeleton.rowHeight(FontSize.s48), 72);
        final data = defaultThemeSet.light.copyWith(
          fontLadders: const {
            'text-skeleton.row-height': {FontSize.s12: 16, FontSize.s24: 48},
          },
        );
        expect(data.component.textSkeleton.rowHeight(FontSize.s20), 48);
        expect(data.component.textSkeleton.rowHeight(FontSize.s18), 16);
      },
    );

    test('a one-step spinner ladder answers extraTiny and extraHuge from its '
        'one step', () {
      final data = defaultThemeSet.light.copyWith(
        ladders: const {
          'spinner.side': {WidgetSize.medium: 40},
        },
      );

      expect(data.component.spinner.side(WidgetSize.extraTiny), 40);
      expect(data.component.spinner.side(WidgetSize.extraHuge), 40);
    });

    test('the default progress-bar ladder answers each widget size from the '
        'nearest of small, medium, large', () {
      final bar = defaultThemeSet.light.component.progressBar;

      expect(bar.thickness(WidgetSize.extraTiny), 2);
      expect(bar.thickness(WidgetSize.tiny), 2);
      expect(bar.thickness(WidgetSize.huge), 24);
      expect(bar.thickness(WidgetSize.extraHuge), 24);
    });

    testWidgets("the theme data exposes each component's "
        'widget-size ladders as a typed set', (tester) async {
      late StratumTheme theme;
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: StratumThemeSet(light: defaultThemeSet.light),
          themeMode: ThemeMode.light,
          child: Builder(
            builder: (context) {
              theme = StratumTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      for (final size in WidgetSize.values) {
        expect(
          theme.component.caret.side(size),
          defaultThemeSet.light.component.caret.side(size),
        );
      }
    });
  });

  group('text shadow', () {
    test('the text level holds two layers with the same colors in the light '
        'and the dark theme data', () {
      final light = defaultThemeSet.light.shadow.text;
      final dark = defaultThemeSet.dark!.shadow.text;

      expect(light, hasLength(2));
      expect(
        [for (final layer in light) layer.color],
        [const Color(0x1F000000), const Color(0x26000000)],
      );
      expect(
        [for (final layer in dark) layer.color],
        [for (final layer in light) layer.color],
      );
    });
  });

  group('icon theme', () {
    test('toThemeData sets the primary icon color at 24 px '
        'with no text scaling', () {
      final theme = defaultThemeSet.light.toThemeData(
        locale: const Locale('en'),
        windowSize: null,
        textScaler: TextScaler.noScaling,
      );

      expect(
        theme.iconTheme.color,
        defaultThemeSet.light.color.icon.defaults.primary,
      );
      expect(theme.iconTheme.size, 24);
      expect(theme.iconTheme.applyTextScaling, isFalse);
    });
  });

  group('copyWith', () {
    test('with no argument keeps every field', () {
      final data = fakeTheme;
      final copy = data.copyWith();

      expect(copy.color, same(data.color));
      expect(copy.physics, same(data.physics));
      expect(copy.animation, same(data.animation));
      expect(copy.opacity, same(data.opacity));
      expect(copy.border, same(data.border));
      expect(copy.shadow, same(data.shadow));
      expect(copy.blur, same(data.blur));
    });

    test('covers every field, physics included', () {
      final base = defaultThemeSet.light;
      final other = defaultThemeSet.dark!;
      const typography = StratumTypography(
        fonts: {'geist': StratumFontData(family: 'Geist')},
        families: {},
        types: {},
      );
      final animation = motionTheme().animation;
      final opacity = StratumOpacityTokens.fromMap(const {
        'disabled': 0.3,
        'scrim': 0.5,
      });
      const transparent = StratumTransparentTokens.builtIn;
      // Wrapped so the generated getter's `_space is EqualUnmodifiableMapView`
      // check returns this exact view back unchanged, keeping the `same()`
      // pins below true: freezed wraps an unwrapped Map in a fresh view on
      // every read, which `same()` would never see as the one passed in.
      final space = EqualUnmodifiableMapView({
        'md': const StratumByWindowSize.all(StratumDimension.fixed(1)),
      });
      final radius = EqualUnmodifiableMapView({
        'md': const StratumByWindowSize.all(StratumDimension.fixed(2)),
      });
      final layouts = EqualUnmodifiableMapView({
        'max': const StratumByWindowSize.all(StratumDimension.fixed(3)),
      });
      final ladders = EqualUnmodifiableMapView({
        'caret.side': {WidgetSize.medium: 3.0},
      });
      final appColors = EqualUnmodifiableMapView({
        'x': const Color(0xFF000001),
      });
      final appPalettes = EqualUnmodifiableMapView({
        'y': {'500': const Color(0xFF000002)},
      });
      final extensions = EqualUnmodifiableMapView<String, Object?>({'z': 1});
      final border = StratumBorderTokens.fromMap(const {
        'sm': 2,
        'md': 3,
        'lg': 4,
      });
      final shadow = other.shadow;
      final blur = StratumBlurTokens.fromMap({
        for (final level in ['1', '2', '3', '4', '5', '6'])
          level: const ImageBlurFilter(sigmaX: 1, sigmaY: 1),
      });
      const systemStyle = SystemStyle(statusBarIcons: SystemBarIcons.dark);
      const scrollBehavior = ScrollBehavior();
      const physics = BouncingScrollPhysics();

      final copy = base.copyWith(
        themeMode: ThemeMode.dark,
        color: other.color,
        palette: other.palette,
        transparent: transparent,
        space: space,
        radius: radius,
        layouts: layouts,
        ladders: ladders,
        appColors: appColors,
        appPalettes: appPalettes,
        assets: other.assets,
        extensions: extensions,
        typography: typography,
        animation: animation,
        opacity: opacity,
        defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.huge),
        border: border,
        shadow: shadow,
        blur: blur,
        systemStyle: systemStyle,
        splashFactory: InkRipple.splashFactory,
        scrollBehavior: scrollBehavior,
        physics: physics,
      );

      expect(copy.themeMode, ThemeMode.dark);
      expect(copy.color, same(other.color));
      expect(copy.palette, same(other.palette));
      expect(copy.transparent, same(transparent));
      expect(copy.space, same(space));
      expect(copy.radius, same(radius));
      expect(copy.layouts, same(layouts));
      expect(copy.ladders, same(ladders));
      expect(copy.appColors, same(appColors));
      expect(copy.appPalettes, same(appPalettes));
      expect(copy.assets, same(other.assets));
      expect(copy.extensions, same(extensions));
      expect(copy.typography, same(typography));
      expect(copy.animation, same(animation));
      expect(copy.opacity, same(opacity));
      expect(
        copy.defaultWidgetSize,
        const StratumByWindowSize.all(WidgetSize.huge),
      );
      expect(copy.border, same(border));
      expect(copy.shadow, same(shadow));
      expect(copy.blur, same(blur));
      expect(copy.systemStyle, systemStyle);
      expect(copy.splashFactory, same(InkRipple.splashFactory));
      expect(copy.scrollBehavior, same(scrollBehavior));
      expect(copy.physics, same(physics));
    });
  });

  group('value equality', () {
    test('a copy with no change equals its source, with the same hash '
        'code', () {
      final data = fakeTheme;

      expect(data.copyWith(), data);
      expect(data.copyWith().hashCode, data.hashCode);
    });

    test('a copy that changes one field differs', () {
      final data = fakeTheme;

      expect(
        data.copyWith(physics: const BouncingScrollPhysics()),
        isNot(data),
      );
      expect(
        data.copyWith(
          defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.small),
        ),
        isNot(data),
      );
    });

    test('StratumAppPalette compares by name and shade content', () {
      StratumAppPalette make(String name) =>
          StratumAppPalette(name, {'500': const Color(0xFF00FF88)});

      expect(make('mint'), make('mint'));
      expect(make('mint').hashCode, make('mint').hashCode);
      expect(make('mint'), isNot(make('sea')));
      expect(make('mint').copyWith(name: 'sea'), make('sea'));
    });

    test("StratumThemeData takes freezed's toString", () {
      expect(fakeTheme.toString(), startsWith('StratumThemeData('));
    });
  });
}
