import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/animations/page_transition.dart';
import 'package:flutter_stratum_ui/src/animations/theme_transitions.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/config/transition_names.dart';
import 'package:flutter_stratum_ui/src/themes/config/window_size_yaml_name.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/content_transitions.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:yaml/yaml.dart';

import '../components/common/fakes/fake_stratum_theme.dart';

/// The package default theme, parsed from disk.
StratumThemeConfig _defaultConfig() => StratumThemeConfig.parse(
  base: StratumThemeSource(
    id: 'stratum-default',
    folder: 'packages/flutter_stratum_ui/assets/themes/default',
    yaml: File('assets/themes/default/theme.yaml').readAsStringSync(),
  ),
);

/// The package default's seven forward durations.
const _durations = {
  'micro': Duration(milliseconds: 40),
  'veryFast': Duration(milliseconds: 75),
  'fast': Duration(milliseconds: 100),
  'normal': Duration(milliseconds: 200),
  'slow': Duration(milliseconds: 300),
  'verySlow': Duration(milliseconds: 400),
  'macro': Duration(milliseconds: 600),
};

/// An animation config with the package default's values, [defaultLevel],
/// and [standard] as the standard curve.
StratumAnimationConfig _config({
  String defaultLevel = 'fast',
  String transitionLevel = 'verySlow',
  StratumCurve standard = const StratumNamedCurve('easeInOutSine'),
  Map<String, Duration>? durations,
}) => StratumAnimationConfig(
  durations: durations ?? _durations,
  defaultLevel: defaultLevel,
  transitionLevel: transitionLevel,
  reverseRatio: 0.64,
  curves: {
    'standard': standard,
    'enter': const StratumNamedCurve('easeOut'),
    'exit': const StratumNamedCurve('easeIn'),
    ..._chatCurves,
  },
);

/// The package default's four chat curves.
const _chatCurves = <String, StratumCurve>{
  'chat': StratumCubicCurve(0.199, 0.011, 0.279, 0.910),
  'emphasizedOut': StratumNamedCurve('easeOutQuint'),
  'overshoot': StratumCubicCurve(0.34, 1.56, 0.64, 1),
  'change': StratumNamedCurve('ease'),
};

/// The control points of [curve], which Flutter's `Cubic` compares by
/// identity.
(double, double, double, double) _points(Curve curve) {
  final cubic = curve as Cubic;
  return (cubic.a, cubic.b, cubic.c, cubic.d);
}

/// The mass, stiffness, and damping of [spring].
(double, double, double) _physics(SpringDescription spring) =>
    (spring.mass, spring.stiffness, spring.damping);

/// What the default damping ratio [ratio] gives for [mass] and [stiffness].
double _damping(double ratio, double mass, double stiffness) =>
    ratio * 2 * math.sqrt(mass * stiffness);

/// The package default's four chat curves and two swipe springs, read from
/// [animation].
void _expectChatMotion(StratumAnimation animation) {
  expect(_points(animation.chat), (0.199, 0.011, 0.279, 0.910));
  expect(animation.emphasizedOut, Curves.easeOutQuint);
  expect(_points(animation.overshoot), (0.34, 1.56, 0.64, 1.0));
  expect(animation.change, Curves.ease);
  expect(_physics(animation.swipeSnap), (1, 1500, _damping(1, 1, 1500)));
  expect(_physics(animation.swipeFill), (1, 400, _damping(0.5, 1, 400)));
}

void main() {
  group('StratumAnimation.fromConfig', () {
    test('gives the seven levels, each reversing at 64% on '
        'standard', () {
      final animation = StratumAnimation.fromConfig(_config());

      expect(
        {
          for (final level in StratumMotionLevel.values)
            level: (
              animation[level].duration,
              animation[level].reverseDuration,
            ),
        },
        {
          StratumMotionLevel.micro: (
            const Duration(milliseconds: 40),
            const Duration(microseconds: 25600),
          ),
          StratumMotionLevel.veryFast: (
            const Duration(milliseconds: 75),
            const Duration(milliseconds: 48),
          ),
          StratumMotionLevel.fast: (
            const Duration(milliseconds: 100),
            const Duration(milliseconds: 64),
          ),
          StratumMotionLevel.normal: (
            const Duration(milliseconds: 200),
            const Duration(milliseconds: 128),
          ),
          StratumMotionLevel.slow: (
            const Duration(milliseconds: 300),
            const Duration(milliseconds: 192),
          ),
          StratumMotionLevel.verySlow: (
            const Duration(milliseconds: 400),
            const Duration(milliseconds: 256),
          ),
          StratumMotionLevel.macro: (
            const Duration(milliseconds: 600),
            const Duration(milliseconds: 384),
          ),
        },
      );
      expect(animation.micro.curve, Curves.easeInOutSine);
      expect(animation.micro.reverseCurve, Curves.easeInOutSine);
      expect(animation.fast.curve, Curves.easeInOutSine);
      expect(animation.fast.reverseCurve, Curves.easeInOutSine);
    });

    test('appear runs forward on enter and back on exit', () {
      final animation = StratumAnimation.fromConfig(_config());

      expect(animation.appear.fast.duration, animation.fast.duration);
      expect(animation.appear.fast.curve, Curves.easeOut);
      expect(animation.appear.fast.reverseCurve, Curves.easeIn);
    });

    test('defaultStyle follows duration.default', () {
      expect(
        StratumAnimation.fromConfig(_config()).defaultStyle,
        StratumAnimation.fromConfig(_config()).fast,
      );
      final normal = StratumAnimation.fromConfig(
        _config(defaultLevel: 'normal'),
      );
      expect(normal.defaultLevel, StratumMotionLevel.normal);
      expect(normal.defaultStyle, normal.normal);
    });

    test('fromConfig maps the transition level and transitionStyle reads '
        'it', () {
      final byDefault = StratumAnimation.fromConfig(_config());
      final macro = StratumAnimation.fromConfig(
        _config(transitionLevel: 'macro'),
      );

      expect(byDefault.transitionLevel, StratumMotionLevel.verySlow);
      expect(byDefault.transitionStyle, byDefault.verySlow);
      expect(macro.transitionLevel, StratumMotionLevel.macro);
      expect(macro.transitionStyle, macro.macro);
      expect(
        () => StratumAnimation.fromConfig(_config(transitionLevel: 'quick')),
        throwsArgumentError,
      );
    });

    test('defaultStyle follows a micro default', () {
      final micro = StratumAnimation.fromConfig(_config(defaultLevel: 'micro'));

      expect(micro.defaultLevel, StratumMotionLevel.micro);
      expect(micro.defaultStyle, micro.micro);
      expect(micro.defaultStyle.duration, const Duration(milliseconds: 40));
    });

    test('two animations that differ only in micro '
        'are not equal', () {
      const base = StratumAnimation.packageDefault;
      StratumAnimation withMicro(AnimationStyle micro) => StratumAnimation(
        micro: micro,
        veryFast: base.veryFast,
        fast: base.fast,
        normal: base.normal,
        slow: base.slow,
        verySlow: base.verySlow,
        macro: base.macro,
        appear: base.appear,
        defaultLevel: base.defaultLevel,
        transition: base.transition,
      );
      final other = withMicro(
        const AnimationStyle(duration: Duration(milliseconds: 31)),
      );

      expect(withMicro(base.micro), base);
      expect(withMicro(base.micro).hashCode, base.hashCode);
      expect(other, isNot(base));
      expect(other.hashCode, isNot(base.hashCode));
      expect(other[StratumMotionLevel.micro], same(other.micro));
    });

    test('a reverse duration rounds to whole microseconds', () {
      final animation = StratumAnimation.fromConfig(
        _config(
          durations: {
            ..._durations,
            'veryFast': const Duration(microseconds: 1),
          },
        ),
      );

      expect(
        animation.veryFast.reverseDuration,
        const Duration(microseconds: 1),
      );
    });

    test('a cubic curve gives the same Cubic on every read', () {
      final config = _config(
        standard: const StratumCubicCurve(0.37, 0, 0.63, 1),
      );

      expect(
        StratumAnimation.fromConfig(config),
        StratumAnimation.fromConfig(config),
      );
      expect(StratumAnimation.fromConfig(config).fast.curve, isA<Cubic>());
    });

    test('a config without a level throws an ArgumentError', () {
      expect(
        () => StratumAnimation.fromConfig(_config(durations: const {})),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.invalidValue,
            'invalidValue',
            'micro',
          ),
        ),
      );
    });
  });

  group('StratumAnimation chat motion', () {
    test('fromConfig carries the four chat curves and the two swipe '
        'springs', () {
      _expectChatMotion(StratumAnimation.fromConfig(_config()));
    });

    test('fromConfig carries a pageSnap the config sets', () {
      final animation = StratumAnimation.fromConfig(
        _config().copyWith(
          springs: {
            ..._config().springs,
            'pageSnap': const StratumSpringConfig(
              stiffness: 700,
              dampingRatio: 0.9,
              mass: 1.5,
            ),
          },
        ),
      );

      expect(_physics(animation.pageSnap), (1.5, 700, _damping(0.9, 1.5, 700)));
    });

    test('the package default carries the pageSnap spring', () {
      expect(_physics(StratumAnimation.packageDefault.pageSnap), (
        1,
        900,
        _damping(1, 1, 900),
      ));
      expect(_physics(StratumAnimation.fromConfig(_config()).pageSnap), (
        1,
        900,
        _damping(1, 1, 900),
      ));
    });

    test('fromConfig takes the springs the config names', () {
      final animation = StratumAnimation.fromConfig(
        _config().copyWith(
          springs: const {
            'swipeSnap': StratumSpringConfig(
              stiffness: 900,
              dampingRatio: 0.8,
              mass: 2,
            ),
            'swipeFill': StratumSpringConfig(
              stiffness: 200,
              dampingRatio: 0.3,
              mass: 0.5,
            ),
            'pageSnap': StratumSpringConfig(
              stiffness: 900,
              dampingRatio: 1,
              mass: 1,
            ),
          },
        ),
      );

      expect(_physics(animation.swipeSnap), (2, 900, _damping(0.8, 2, 900)));
      expect(_physics(animation.swipeFill), (
        0.5,
        200,
        _damping(0.3, 0.5, 200),
      ));
    });

    for (final role in _chatCurves.keys) {
      test('a config without the $role curve throws an ArgumentError', () {
        final curves = {..._config().curves}..remove(role);

        expect(
          () => StratumAnimation.fromConfig(_config().copyWith(curves: curves)),
          throwsArgumentError,
        );
      });
    }

    for (final name in const ['swipeSnap', 'swipeFill', 'pageSnap']) {
      test('a config without the $name spring throws an ArgumentError', () {
        final springs = {..._config().springs}..remove(name);

        expect(
          () =>
              StratumAnimation.fromConfig(_config().copyWith(springs: springs)),
          throwsArgumentError,
        );
      });
    }

    test('packageDefault carries the four chat curves and the two swipe '
        'springs', () {
      _expectChatMotion(StratumAnimation.packageDefault);
    });

    test('the default theme file gives the same chat motion as '
        'packageDefault', () {
      _expectChatMotion(
        StratumAnimation.fromConfig(_defaultConfig().animation),
      );
    });

    test('a hand-built animation takes the default chat motion', () {
      const style = AnimationStyle(duration: Duration(milliseconds: 100));
      const levels = StratumMotionLevels(
        micro: style,
        veryFast: style,
        fast: style,
        normal: style,
        slow: style,
        verySlow: style,
        macro: style,
      );
      const animation = StratumAnimation(
        micro: style,
        veryFast: style,
        fast: style,
        normal: style,
        slow: style,
        verySlow: style,
        macro: style,
        appear: levels,
        defaultLevel: StratumMotionLevel.fast,
      );

      _expectChatMotion(animation);
    });

    test('two animations that differ only in a swipe spring are not '
        'equal', () {
      final base = StratumAnimation.fromConfig(_config());
      final other = StratumAnimation.fromConfig(
        _config().copyWith(
          springs: {
            ..._config().springs,
            'swipeFill': const StratumSpringConfig(
              stiffness: 401,
              dampingRatio: 0.5,
              mass: 1,
            ),
          },
        ),
      );

      expect(other, isNot(base));
      expect(StratumAnimation.fromConfig(_config()), base);
    });
  });

  group('animation.transition window size keys', () {
    StratumThemeConfig parse(String key) => StratumThemeConfig.parse(
      base: StratumThemeSource(
        id: 'stratum-default',
        folder: 'packages/flutter_stratum_ui/assets/themes/default',
        yaml: File('assets/themes/default/theme.yaml').readAsStringSync(),
      ),
      layers: [
        StratumThemeSource(
          id: 'app',
          folder: 'themes/app',
          yaml:
              r'$schema: stratum-theme/v2.0.0'
              '\n'
              'animation:\n  transition:\n    $key: fade\n',
        ),
      ],
    );

    test('animation.transition.big-desktop sets the big '
        'desktop transition', () {
      final animation = StratumAnimation.fromConfig(
        parse('big-desktop').animation,
      );

      expect(animation.transition.bigDesktop, ScreenTransitionType.fade);
      expect(animation.transition.desktop, ScreenTransitionType.platform);
    });

    test('animation.transition.bigDesktop is '
        'unknown_key', () {
      expect(
        () => parse('bigDesktop'),
        throwsA(
          isA<StratumThemeFormatException>().having(
            (e) => [for (final error in e.errors) error.code],
            'codes',
            [StratumThemeErrorCode.unknownKey],
          ),
        ),
      );
    });
  });

  group('StratumAnimation presence and swap', () {
    final cases = <(String, String, ShowTransition, SwapTransition)>[
      ('fade', 'crossFade', ShowTransition.fade, SwapTransition.crossFade),
      ('size', 'fadeThrough', ShowTransition.size, SwapTransition.fadeThrough),
      (
        'sizeAndFade',
        'sharedAxisHorizontal',
        ShowTransition.sizeAndFade,
        SwapTransition.sharedAxisHorizontal,
      ),
      (
        'slide',
        'sharedAxisVertical',
        ShowTransition.slide,
        SwapTransition.sharedAxisVertical,
      ),
      (
        'scale',
        'sharedAxisScaled',
        ShowTransition.scale,
        SwapTransition.sharedAxisScaled,
      ),
      ('scale', 'scale', ShowTransition.scale, SwapTransition.scale),
    ];
    for (final (presence, swap, show, swapped) in cases) {
      test('fromConfig maps presence $presence and swap '
          '$swap', () {
        final animation = StratumAnimation.fromConfig(
          _config().copyWith(presence: presence, swap: swap),
        );

        expect(animation.presence, show);
        expect(animation.swap, swapped);
      });
    }

    test('fromConfig throws on a name no enum holds', () {
      expect(
        () => StratumAnimation.fromConfig(_config().copyWith(presence: 'x')),
        throwsArgumentError,
      );
      expect(
        () => StratumAnimation.fromConfig(_config().copyWith(swap: 'x')),
        throwsArgumentError,
      );
    });

    test("packageDefault holds the default yaml's presence "
        'and swap', () {
      final config = _defaultConfig().animation;

      expect(config.presence, 'sizeAndFade');
      expect(config.swap, 'crossFade');
      expect(
        StratumAnimation.packageDefault.presence,
        ShowTransition.sizeAndFade,
      );
      expect(StratumAnimation.packageDefault.swap, SwapTransition.crossFade);
    });
  });

  group('StratumAnimation.packageDefault', () {
    test('equals fromConfig of the package default yaml', () {
      expect(
        StratumAnimation.packageDefault,
        StratumAnimation.fromConfig(_defaultConfig().animation),
      );
    });

    test("the default yaml's level keys equal StratumMotionLevel", () {
      final document = loadYaml(
        File('assets/themes/default/theme.yaml').readAsStringSync(),
      ) as YamlMap;
      final animation = document['animation'] as YamlMap;
      final duration = animation['duration'] as YamlMap;

      expect(
        [
          for (final key in duration.keys)
            if (key != 'default' && key != 'transition') '$key',
        ],
        [for (final level in StratumMotionLevel.values) level.name],
      );
    });

    test('packageDefault names the verySlow level for page transitions', () {
      expect(
        StratumAnimation.packageDefault.transitionLevel,
        StratumMotionLevel.verySlow,
      );
      expect(_defaultConfig().animation.transitionLevel, 'verySlow');
    });

    test('a change that animates forward runs on the default level, fast, '
        'on the sine curve', () {
      const fast = StratumAnimation.packageDefault;

      expect(fast.defaultLevel, StratumMotionLevel.fast);
      expect(fast.defaultStyle.duration, const Duration(milliseconds: 100));
      expect(fast.defaultStyle.curve, Curves.easeInOutSine);
    });

    test('carries the seven levels shortest first, macro the longest', () {
      const motion = StratumAnimation.packageDefault;

      expect(
        [for (final level in StratumMotionLevel.values) motion[level].duration],
        const [
          Duration(milliseconds: 40),
          Duration(milliseconds: 75),
          Duration(milliseconds: 100),
          Duration(milliseconds: 200),
          Duration(milliseconds: 300),
          Duration(milliseconds: 400),
          Duration(milliseconds: 600),
        ],
      );
      expect(StratumMotionLevel.values.last, StratumMotionLevel.macro);
      expect(motion.appear.macro.duration, const Duration(milliseconds: 600));
    });

    test('a change that animates back runs the default level reverse on '
        'the sine curve', () {
      const fast = StratumAnimation.packageDefault;

      expect(
        fast.defaultStyle.reverseDuration,
        const Duration(milliseconds: 64),
      );
      expect(fast.defaultStyle.reverseCurve, Curves.easeInOutSine);
    });

    test('macro reverses at 64% in the main and appear levels', () {
      const motion = StratumAnimation.packageDefault;

      expect(motion.macro.reverseDuration, const Duration(milliseconds: 384));
      expect(
        motion.appear.macro.reverseDuration,
        const Duration(milliseconds: 384),
      );
    });

    test('carries micro at 40 and 25.6 ms and veryFast at 75 '
        'and 48 ms', () {
      const motion = StratumAnimation.packageDefault;

      expect(motion.micro.duration, const Duration(milliseconds: 40));
      expect(motion.micro.reverseDuration, const Duration(microseconds: 25600));
      expect(motion.micro.curve, Curves.easeInOutSine);
      expect(motion.micro.reverseCurve, Curves.easeInOutSine);
      expect(motion.appear.micro.duration, const Duration(milliseconds: 40));
      expect(
        motion.appear.micro.reverseDuration,
        const Duration(microseconds: 25600),
      );
      expect(motion.appear.micro.curve, Curves.easeOut);
      expect(motion.appear.micro.reverseCurve, Curves.easeIn);
      expect(motion.veryFast.duration, const Duration(milliseconds: 75));
      expect(motion.veryFast.reverseDuration, const Duration(milliseconds: 48));
      expect(motion[StratumMotionLevel.micro], same(motion.micro));
      expect(motion.defaultLevel, StratumMotionLevel.fast);
    });
  });

  group('reduced motion keeps the yaml durations', () {
    Future<(StratumAnimation, StratumAnimation?)> read(
      WidgetTester tester, {
      required bool disableAnimations,
    }) async {
      late StratumAnimation view;
      StratumAnimation? data;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: disableAnimations),
          child: StratumThemeApplication(
            themes: StratumThemeSet(light: motionTheme()),
            themeMode: ThemeMode.light,
            child: Builder(
              builder: (context) {
                view = StratumAnimation.of(context);
                data = StratumThemeApplication.maybeOf(context)?.animation;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return (view, data);
    }

    testWidgets('with disableAnimations both readers give 77 ms', (
      tester,
    ) async {
      final (view, data) = await read(tester, disableAnimations: true);

      expect(view.fast.duration, const Duration(milliseconds: 77));
      expect(data, same(view));
    });

    testWidgets('with disableAnimations StratumAnimation.of '
        'gives the yaml micro level', (tester) async {
      final (view, _) = await read(tester, disableAnimations: true);

      expect(view.micro.duration, const Duration(milliseconds: 40));
      expect(view.micro.reverseDuration, const Duration(microseconds: 25600));
    });

    testWidgets("with the platform's reduceMotion both readers give "
        '77 ms', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      final (view, data) = await read(tester, disableAnimations: false);

      expect(view.fast.duration, const Duration(milliseconds: 77));
      expect(data?.fast.duration, const Duration(milliseconds: 77));
    });

    testWidgets('StratumAnimation.of throws with no application', (
      tester,
    ) async {
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            StratumAnimation.of(context);
            return const SizedBox();
          },
        ),
      );

      expect(tester.takeException(), isA<FlutterError>());
    });
  });

  group('StratumAnimation.fromConfig transition', () {
    test('maps each window size name to its type', () {
      final animation = StratumAnimation.fromConfig(
        _config().copyWith(
          transitions: transitionsOf(
            ScreenTransitionType.fade,
            sizes: {WindowSize.desktop: ScreenTransitionType.rightToLeft},
          ),
        ),
      );

      expect(
        animation.transition[WindowSize.mobile],
        ScreenTransitionType.fade,
      );
      expect(
        animation.transition[WindowSize.desktop],
        ScreenTransitionType.rightToLeft,
      );
    });

    test('a config with no type for a window size throws an '
        'ArgumentError', () {
      expect(
        () => StratumAnimation.fromConfig(
          _config().copyWith(transitions: const {}),
        ),
        throwsArgumentError,
      );
    });

    test('a config that names no type throws an ArgumentError', () {
      expect(
        () => StratumAnimation.fromConfig(
          _config().copyWith(
            transitions: transitionsOf(ScreenTransitionType.fade)
              ..['mobile'] = 'slideUp',
          ),
        ),
        throwsArgumentError,
      );
    });

    test('two animations that differ only in transition are not equal', () {
      expect(
        StratumAnimation.fromConfig(_config()),
        isNot(
          StratumAnimation.fromConfig(
            _config().copyWith(
              transitions: transitionsOf(ScreenTransitionType.fade),
            ),
          ),
        ),
      );
    });

    test('a hand-built animation names platform for every window size', () {
      expect(
        StratumAnimation.fromConfig(_config()).transition,
        StratumThemeTransitions.platform,
      );
      expect(
        StratumAnimation.packageDefault.transition,
        StratumThemeTransitions.platform,
      );
    });
  });

  test('transitionTypeNames is ScreenTransitionType.values by name, in '
      'order', () {
    expect(transitionTypeNames, [
      for (final type in ScreenTransitionType.values) type.name,
    ]);
  });

  test("the default yaml's transition keys equal WindowSize "
      'and each names platform', () {
    final document = loadYaml(
      File('assets/themes/default/theme.yaml').readAsStringSync(),
    ) as YamlMap;
    final transition =
        (document['animation'] as YamlMap)['transition'] as YamlMap;

    expect(transition.keys.toList(), [
      for (final size in WindowSize.values) size.yamlName,
    ]);
    expect(transition.values.toSet(), {'platform'});
  });

  group('freezed value', () {
    // Built at run time from a parameter, so no const canonicalization
    // makes two values one instance and the checks read `==`.
    AnimationStyle style(int ms) => AnimationStyle(
      duration: Duration(milliseconds: ms),
      curve: Curves.easeInOutSine,
    );
    StratumMotionLevels levels(int ms) => StratumMotionLevels(
      micro: style(ms),
      veryFast: style(ms),
      fast: style(ms),
      normal: style(ms),
      slow: style(ms),
      verySlow: style(ms),
      macro: style(ms),
    );
    StratumAnimation animation(int ms) => StratumAnimation(
      micro: style(ms),
      veryFast: style(ms),
      fast: style(ms),
      normal: style(ms),
      slow: style(ms),
      verySlow: style(ms),
      macro: style(ms),
      appear: levels(ms),
      defaultLevel: StratumMotionLevel.fast,
    );

    test('== and hashCode cover the seven levels StratumAnimation '
        'inherits', () {
      final base = animation(100);

      expect(animation(100), base);
      expect(animation(100).hashCode, base.hashCode);
      expect(base.copyWith(micro: style(1)), isNot(base));
      expect(base.copyWith(veryFast: style(1)), isNot(base));
      expect(base.copyWith(fast: style(1)), isNot(base));
      expect(base.copyWith(normal: style(1)), isNot(base));
      expect(base.copyWith(slow: style(1)), isNot(base));
      expect(base.copyWith(verySlow: style(1)), isNot(base));
      expect(base.copyWith(macro: style(1)), isNot(base));
    });

    test('copyWith replaces one level and keeps every other field', () {
      final copy = animation(100)
          .copyWith(fast: style(250), defaultLevel: StratumMotionLevel.slow);

      expect(copy.fast, style(250));
      expect(copy.normal, style(100));
      expect(copy.appear, levels(100));
      expect(copy.defaultLevel, StratumMotionLevel.slow);
      expect(copy.transition, StratumThemeTransitions.platform);
      expect(copy, isA<StratumMotionLevels>());
    });

    test('StratumMotionLevels compares by value and copies', () {
      expect(levels(100), levels(100));
      expect(levels(100).hashCode, levels(100).hashCode);
      expect(levels(100).copyWith(slow: style(9)).slow, style(9));
      expect(levels(100).copyWith(slow: style(9)), isNot(levels(100)));
    });

    test("both take freezed's toString", () {
      expect(animation(100).toString(), startsWith('StratumAnimation('));
      expect(levels(100).toString(), startsWith('StratumMotionLevels('));
    });
  });
}
