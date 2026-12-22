/// @docImport 'package:flutter_stratum_ui/src/themes/theme_application.dart';
library;

import 'package:flutter_stratum_ui/src/animations/page_transition.dart';
import 'package:flutter_stratum_ui/src/animations/theme_transitions.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/curve_convert.dart';
import 'package:flutter_stratum_ui/src/themes/config/window_size_yaml_name.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/content_transitions.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

part 'generated/animation.freezed.dart';

/// The seven duration levels of `animation.duration`.
enum StratumMotionLevel {
  micro,
  veryFast,
  fast,
  normal,
  slow,

  /// Sets the package default level for a page transition's push and pop.
  verySlow,

  /// Times the longest motion no tap starts, such as an onboarding scene.
  macro,
}

/// One animation style per [StratumMotionLevel].
@valueModel
class const StratumMotionLevels({
  required final AnimationStyle micro,
  required final AnimationStyle veryFast,
  required final AnimationStyle fast,
  required final AnimationStyle normal,
  required final AnimationStyle slow,
  required final AnimationStyle verySlow,
  required final AnimationStyle macro,
}) with _$StratumMotionLevels {
  AnimationStyle operator [](StratumMotionLevel level) => switch (level) {
    StratumMotionLevel.micro => micro,
    StratumMotionLevel.veryFast => veryFast,
    StratumMotionLevel.fast => fast,
    StratumMotionLevel.normal => normal,
    StratumMotionLevel.slow => slow,
    StratumMotionLevel.verySlow => verySlow,
    StratumMotionLevel.macro => macro,
  };
}

/// A theme's motion: the `animation` group of its `theme.yaml`. Reduced
/// motion changes none of these values: each
/// animating widget applies its own reduced-motion rule.
@valueModel
class const StratumAnimation({
  required super.micro,
  required super.veryFast,
  required super.fast,
  required super.normal,
  required super.slow,
  required super.verySlow,
  required super.macro,

  /// For things that appear and leave, such as dialogs and popups.
  required final StratumMotionLevels appear,

  /// The level `duration.default` names.
  required final StratumMotionLevel defaultLevel,

  /// The level `duration.transition` names: the push and pop of a page
  /// transition that gets no duration from its caller. `verySlow` in the
  /// package default.
  final StratumMotionLevel transitionLevel = StratumMotionLevel.verySlow,

  /// The page transition type the theme names for each window size,
  /// `animation.transition`: `platform` for every
  /// window size in the package default.
  final StratumThemeTransitions transition = StratumThemeTransitions.platform,

  /// The transition of content that appears and leaves, `animation.presence`.
  final ShowTransition presence = ShowTransition.sizeAndFade,

  /// The transition of swapped content, `animation.swap`.
  final SwapTransition swap = SwapTransition.crossFade,

  /// `animation.curve.chat`, read through [chat].
  final StratumCurve chatCurve = const StratumCubicCurve(
    0.199,
    0.011,
    0.279,
    0.910,
  ),

  /// `animation.curve.emphasizedOut`, read through [emphasizedOut].
  final StratumCurve emphasizedOutCurve = const StratumNamedCurve(
    'easeOutQuint',
  ),

  /// `animation.curve.overshoot`, read through [overshoot].
  final StratumCurve overshootCurve = const StratumCubicCurve(
    0.34,
    1.56,
    0.64,
    1,
  ),

  /// `animation.curve.change`, read through [change].
  final StratumCurve changeCurve = const StratumNamedCurve('ease'),

  /// `animation.spring.swipeSnap`, read through [swipeSnap].
  final StratumSpringConfig swipeSnapSpring = const StratumSpringConfig(
    stiffness: 1500,
    dampingRatio: 1,
    mass: 1,
  ),

  /// `animation.spring.swipeFill`, read through [swipeFill].
  final StratumSpringConfig swipeFillSpring = const StratumSpringConfig(
    stiffness: 400,
    dampingRatio: 0.5,
    mass: 1,
  ),

  /// `animation.spring.pageSnap`, read through [pageSnap].
  final StratumSpringConfig pageSnapSpring = const StratumSpringConfig(
    stiffness: 900,
    dampingRatio: 1,
    mass: 1,
  ),
}) extends StratumMotionLevels with _$StratumAnimation {
  /// Each level: forward the level's duration, reverse that duration times
  /// `reverseRatio` rounded to whole microseconds, both on the `standard`
  /// curve. [appear]: the same durations, forward on `enter`, reverse on
  /// `exit`. Throws an [ArgumentError] when [config] lacks a level, a
  /// curve role, or a window size's transition, or names an unknown default
  /// or transition level, transition type, or content transition.
  factory fromConfig(StratumAnimationConfig config) {
    StratumCurve curveOf(String role) =>
        config.curves[role] ??
        (throw ArgumentError.value(
          role,
          'role',
          'no curve for this role in the animation config',
        ));
    Curve curve(String role) => curveOf(role).curve;
    StratumSpringConfig spring(String name) =>
        config.springs[name] ??
        (throw ArgumentError.value(
          name,
          'spring',
          'no spring of this name in the animation config',
        ));
    final standard = curve('standard');
    final enter = curve('enter');
    final exit = curve('exit');
    T named<T extends Enum>(String name, List<T> values, String what) =>
        values.asNameMap()[name] ??
        (throw ArgumentError.value(name, what, 'not a $what'));

    ScreenTransitionType transition(WindowSize size) {
      final name =
          config.transitions[size.yamlName] ??
          (throw ArgumentError.value(
            size.yamlName,
            'windowSize',
            'no transition for this window size in the animation config',
          ));
      return ScreenTransitionType.values.asNameMap()[name] ??
          (throw ArgumentError.value(
            name,
            'transition',
            'not a page transition type',
          ));
    }

    AnimationStyle style(StratumMotionLevel level, Curve forward, Curve back) {
      final duration =
          config.durations[level.name] ??
          (throw ArgumentError.value(
            level.name,
            'level',
            'no duration for this level in the animation config',
          ));
      return AnimationStyle(
        duration: duration,
        reverseDuration: Duration(
          microseconds: (duration.inMicroseconds * config.reverseRatio).round(),
        ),
        curve: forward,
        reverseCurve: back,
      );
    }

    StratumMotionLevels levels(Curve forward, Curve back) =>
        StratumMotionLevels(
          micro: style(StratumMotionLevel.micro, forward, back),
          veryFast: style(StratumMotionLevel.veryFast, forward, back),
          fast: style(StratumMotionLevel.fast, forward, back),
          normal: style(StratumMotionLevel.normal, forward, back),
          slow: style(StratumMotionLevel.slow, forward, back),
          verySlow: style(StratumMotionLevel.verySlow, forward, back),
          macro: style(StratumMotionLevel.macro, forward, back),
        );
    final main = levels(standard, standard);
    return StratumAnimation(
      micro: main.micro,
      veryFast: main.veryFast,
      fast: main.fast,
      normal: main.normal,
      slow: main.slow,
      verySlow: main.verySlow,
      macro: main.macro,
      appear: levels(enter, exit),
      defaultLevel:
          StratumMotionLevel.values.asNameMap()[config.defaultLevel] ??
          (throw ArgumentError.value(
            config.defaultLevel,
            'defaultLevel',
            'not a motion level',
          )),
      transitionLevel:
          StratumMotionLevel.values.asNameMap()[config.transitionLevel] ??
          (throw ArgumentError.value(
            config.transitionLevel,
            'transitionLevel',
            'not a motion level',
          )),
      transition: StratumThemeTransitions(
        watch: transition(WindowSize.watch),
        mobile: transition(WindowSize.mobile),
        tablet: transition(WindowSize.tablet),
        desktop: transition(WindowSize.desktop),
        bigDesktop: transition(WindowSize.bigDesktop),
      ),
      presence: named(
        config.presence,
        ShowTransition.values,
        'show transition',
      ),
      swap: named(config.swap, SwapTransition.values, 'swap transition'),
      chatCurve: curveOf('chat'),
      emphasizedOutCurve: curveOf('emphasizedOut'),
      overshootCurve: curveOf('overshoot'),
      changeCurve: curveOf('change'),
      swipeSnapSpring: spring('swipeSnap'),
      swipeFillSpring: spring('swipeFill'),
      pageSnapSpring: spring('pageSnap'),
    );
  }

  /// The package default yaml's `animation` group as constants, for a
  /// widget with no theme above it. A test keeps it equal to
  /// the yaml.
  static const packageDefault = StratumAnimation(
    micro: AnimationStyle(
      duration: Duration(milliseconds: 40),
      reverseDuration: Duration(microseconds: 25600),
      curve: Curves.easeInOutSine,
      reverseCurve: Curves.easeInOutSine,
    ),
    veryFast: AnimationStyle(
      duration: Duration(milliseconds: 75),
      reverseDuration: Duration(milliseconds: 48),
      curve: Curves.easeInOutSine,
      reverseCurve: Curves.easeInOutSine,
    ),
    fast: AnimationStyle(
      duration: Duration(milliseconds: 100),
      reverseDuration: Duration(milliseconds: 64),
      curve: Curves.easeInOutSine,
      reverseCurve: Curves.easeInOutSine,
    ),
    normal: AnimationStyle(
      duration: Duration(milliseconds: 200),
      reverseDuration: Duration(milliseconds: 128),
      curve: Curves.easeInOutSine,
      reverseCurve: Curves.easeInOutSine,
    ),
    slow: AnimationStyle(
      duration: Duration(milliseconds: 300),
      reverseDuration: Duration(milliseconds: 192),
      curve: Curves.easeInOutSine,
      reverseCurve: Curves.easeInOutSine,
    ),
    verySlow: AnimationStyle(
      duration: Duration(milliseconds: 400),
      reverseDuration: Duration(milliseconds: 256),
      curve: Curves.easeInOutSine,
      reverseCurve: Curves.easeInOutSine,
    ),
    macro: AnimationStyle(
      duration: Duration(milliseconds: 600),
      reverseDuration: Duration(milliseconds: 384),
      curve: Curves.easeInOutSine,
      reverseCurve: Curves.easeInOutSine,
    ),
    appear: StratumMotionLevels(
      micro: AnimationStyle(
        duration: Duration(milliseconds: 40),
        reverseDuration: Duration(microseconds: 25600),
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn,
      ),
      veryFast: AnimationStyle(
        duration: Duration(milliseconds: 75),
        reverseDuration: Duration(milliseconds: 48),
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn,
      ),
      fast: AnimationStyle(
        duration: Duration(milliseconds: 100),
        reverseDuration: Duration(milliseconds: 64),
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn,
      ),
      normal: AnimationStyle(
        duration: Duration(milliseconds: 200),
        reverseDuration: Duration(milliseconds: 128),
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn,
      ),
      slow: AnimationStyle(
        duration: Duration(milliseconds: 300),
        reverseDuration: Duration(milliseconds: 192),
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn,
      ),
      verySlow: AnimationStyle(
        duration: Duration(milliseconds: 400),
        reverseDuration: Duration(milliseconds: 256),
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn,
      ),
      macro: AnimationStyle(
        duration: Duration(milliseconds: 600),
        reverseDuration: Duration(milliseconds: 384),
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn,
      ),
    ),
    defaultLevel: StratumMotionLevel.fast,
    transitionLevel: StratumMotionLevel.verySlow,
    transition: StratumThemeTransitions.platform,
    presence: ShowTransition.sizeAndFade,
    swap: SwapTransition.crossFade,
  );

  /// `StratumTheme.of(context).animation`: the yaml values, unchanged
  /// under reduced motion too. Throws the [FlutterError] of
  /// [StratumThemeApplication.of] when no application is above [context].
  static StratumAnimation of(BuildContext context) =>
      StratumTheme.of(context).animation;

  /// The `default` level: `fast` in the package default.
  AnimationStyle get defaultStyle => this[defaultLevel];

  /// The `transition` level: `verySlow` in the package default.
  AnimationStyle get transitionStyle => this[transitionLevel];

  /// The `chat` curve of Chat and Comment motion.
  Curve get chat => chatCurve.curve;

  /// The `emphasizedOut` curve of chat motion.
  Curve get emphasizedOut => emphasizedOutCurve.curve;

  /// The `overshoot` curve of chat motion.
  Curve get overshoot => overshootCurve.curve;

  /// The `change` curve of chat motion.
  Curve get change => changeCurve.curve;

  /// The `swipeSnap` spring.
  SpringDescription get swipeSnap => _spring(swipeSnapSpring);

  /// The `swipeFill` spring.
  SpringDescription get swipeFill => _spring(swipeFillSpring);

  /// The `pageSnap` spring, the settle of a pager.
  SpringDescription get pageSnap => _spring(pageSnapSpring);

  static SpringDescription _spring(StratumSpringConfig spring) =>
      SpringDescription.withDampingRatio(
        mass: spring.mass,
        stiffness: spring.stiffness,
        ratio: spring.dampingRatio,
      );
}
