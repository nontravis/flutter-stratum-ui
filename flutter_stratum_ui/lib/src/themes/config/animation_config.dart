import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/animation_config.freezed.dart';

/// The merged `animation` group of a theme.
@valueModel
abstract class StratumAnimationConfig with _$StratumAnimationConfig {
  const factory({
    /// Level name to forward duration: the levels of `animation.duration`
    /// other than `default` and `transition`.
    required Map<String, Duration> durations,

    /// `animation.duration.default`, a key of [durations].
    required String defaultLevel,

    /// `animation.duration.transition`, a key of [durations]: the level a
    /// page transition takes when its caller sets no duration.
    @Default('verySlow') String transitionLevel,

    /// `animation.reverseDuration` as a ratio: 0.64 for `64%`.
    required double reverseRatio,

    /// `animation.curve`: `standard`, `enter`, `exit`, and the chat roles
    /// `chat`, `emphasizedOut`, `overshoot`, and `change`.
    required Map<String, StratumCurve> curves,

    /// `animation.spring`: `swipeSnap`, `swipeFill`, and `pageSnap`. A config
    /// built by hand that sets none holds the package default's three springs.
    @Default(<String, StratumSpringConfig>{
      'swipeSnap': StratumSpringConfig(
        stiffness: 1500,
        dampingRatio: 1,
        mass: 1,
      ),
      'swipeFill': StratumSpringConfig(
        stiffness: 400,
        dampingRatio: 0.5,
        mass: 1,
      ),
      'pageSnap': StratumSpringConfig(stiffness: 900, dampingRatio: 1, mass: 1),
    })
    Map<String, StratumSpringConfig> springs,

    /// `animation.transition`: window size name to page transition type
    /// name, one for each of `watch`, `mobile`, `tablet`, `desktop`, and
    /// `big-desktop`. A config built by hand that sets none names
    /// `platform` for all five, as the package default does.
    @Default(<String, String>{
      'watch': 'platform',
      'mobile': 'platform',
      'tablet': 'platform',
      'desktop': 'platform',
      'big-desktop': 'platform',
    })
    Map<String, String> transitions,

    /// `animation.presence`: a name of `ShowTransition`.
    @Default('sizeAndFade') String presence,

    /// `animation.swap`: a name of `SwapTransition`.
    @Default('crossFade') String swap,
  }) = _StratumAnimationConfig;
}

/// One `animation.spring.<name>` token: a spring as `theme.yaml` writes it,
/// each value above 0. `StratumAnimation` builds the `SpringDescription`.
@valueModel
final class StratumSpringConfig with _$StratumSpringConfig {
  const new({
    required this.stiffness,
    required this.dampingRatio,
    required this.mass,
  });

  final double stiffness;

  /// Unitless: 1 settles without a bounce, under 1 overshoots.
  final double dampingRatio;
  final double mass;
}

/// A curve as `theme.yaml` writes it: a `Curves` name or
/// `cubic(a, b, c, d)`. `StratumCurveConvert` gives its Flutter
/// `Curve`.
@immutable
sealed class StratumCurve {
  const new();

  /// A name of [StratumNamedCurve.names], or `cubic(a, b, c, d)` with a
  /// and c within 0 and 1 and b and d within -1 and 2; null for anything
  /// else.
  static StratumCurve? tryParse(String value) {
    if (StratumNamedCurve.names.contains(value)) {
      return StratumNamedCurve(value);
    }
    final match = StratumCubicCurve.pattern.firstMatch(value);
    if (match == null) return null;
    final [a, b, c, d] = [
      for (var group = 1; group <= 4; group++) double.parse(match[group]!),
    ];
    if (StratumCubicCurve.refusalOf(a, b, c, d) != null) return null;
    return StratumCubicCurve(a, b, c, d);
  }
}

/// One of the 43 `static const` curves of Flutter's `Curves` class.
@valueModel
final class StratumNamedCurve extends StratumCurve with _$StratumNamedCurve {
  const new(this.name);

  /// The curve names `theme.yaml` accepts, case-sensitive,
  /// in the order of `animation/curves.dart`. A test pins them to the keys of
  /// `StratumCurveConvert.byName`.
  static const names = <String>{
    'linear',
    'decelerate',
    'fastLinearToSlowEaseIn',
    'fastEaseInToSlowEaseOut',
    'ease',
    'easeIn',
    'easeInToLinear',
    'easeInSine',
    'easeInQuad',
    'easeInCubic',
    'easeInQuart',
    'easeInQuint',
    'easeInExpo',
    'easeInCirc',
    'easeInBack',
    'easeOut',
    'linearToEaseOut',
    'easeOutSine',
    'easeOutQuad',
    'easeOutCubic',
    'easeOutQuart',
    'easeOutQuint',
    'easeOutExpo',
    'easeOutCirc',
    'easeOutBack',
    'easeInOut',
    'easeInOutSine',
    'easeInOutQuad',
    'easeInOutCubic',
    'easeInOutCubicEmphasized',
    'easeInOutQuart',
    'easeInOutQuint',
    'easeInOutExpo',
    'easeInOutCirc',
    'easeInOutBack',
    'fastOutSlowIn',
    'slowMiddle',
    'bounceIn',
    'bounceOut',
    'bounceInOut',
    'elasticIn',
    'elasticOut',
    'elasticInOut',
  };

  /// A member of [names].
  final String name;

  @override
  String toString() => 'StratumNamedCurve($name)';
}

/// `cubic(a, b, c, d)`, as Figma and CSS `cubic-bezier` write it.
@valueModel
final class StratumCubicCurve extends StratumCurve with _$StratumCubicCurve {
  const new(this.a, this.b, this.c, this.d);

  /// `cubic(a, b, c, d)` with each value a decimal number such as `0.37`,
  /// `-0.28`, or `.5`, spaces allowed around each.
  static final pattern = RegExp(
    r'^cubic\(\s*(-?(?:\d+(?:\.\d+)?|\.\d+))\s*,'
    r'\s*(-?(?:\d+(?:\.\d+)?|\.\d+))\s*,'
    r'\s*(-?(?:\d+(?:\.\d+)?|\.\d+))\s*,'
    r'\s*(-?(?:\d+(?:\.\d+)?|\.\d+))\s*\)$',
  );

  /// Why `cubic(a, b, c, d)` is refused, as the start of an error message,
  /// or null when it is valid: every value finite, a and c within 0 and 1,
  /// which keeps Flutter's `Cubic` search finite, and b and d within -1 and
  /// 2, wide enough for `Curves.easeInOutBack` and a bounce, narrow enough
  /// that no value overflows a tween.
  @internal
  static String? refusalOf(double a, double b, double c, double d) {
    if (![a, b, c, d].every((value) => value.isFinite)) {
      return 'expected cubic values that are finite numbers';
    }
    if (a < 0 || a > 1 || c < 0 || c > 1) {
      return 'expected cubic x values a and c within 0 and 1';
    }
    if (b < -1 || b > 2 || d < -1 || d > 2) {
      return 'expected cubic y values b and d within -1 and 2';
    }
    return null;
  }

  final double a;
  final double b;
  final double c;
  final double d;

  @override
  String toString() => 'StratumCubicCurve($a, $b, $c, $d)';
}
