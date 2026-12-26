import 'package:flutter_stratum_ui/src/components/common/model/image_blur_filter.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/font_data.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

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

  group('component timing values', () {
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
        'media-plate': 0.9,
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
      expect(copy.appColors, same(appColors));
      expect(copy.appPalettes, same(appPalettes));
      expect(copy.assets, same(other.assets));
      expect(copy.extensions, same(extensions));
      expect(copy.typography, same(typography));
      expect(copy.animation, same(animation));
      expect(copy.opacity, same(opacity));
      expect(copy.opacity.mediaPlate, 0.9);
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
