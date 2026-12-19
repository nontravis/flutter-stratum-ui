import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_avatar_metrics.freezed.dart';

/// The lengths of one avatar step, in logical px.
///
/// [StratumAvatarMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one avatar's `metrics` retunes that avatar
/// alone. The corner radius, the squared status ring's radius, and the
/// initials' text style are not here: they follow the theme's radius and
/// typography tokens.
@valueModel
abstract class StratumAvatarMetrics with _$StratumAvatarMetrics {
  const factory({
    /// The side of the square box.
    required double side,

    /// The side of the person glyph drawn with no picture and no name.
    required double icon,

    /// The side of the status dot, and of the count's dot below `large`.
    required double statusDot,

    /// The width of the white ring that parts the dot or the count from the
    /// box.
    required double cutOut,

    /// The space between the box and the status ring.
    required double ringGap,

    /// The stroke width of the status ring.
    required double ringWidth,

    /// How far in from the bottom end corner a circle's status dot sits, so
    /// it rests on the circle at 45 degrees; a squared box's dot sits on the
    /// corner.
    required double circleDotInset,

    /// How far in from the top end corner a circle's count sits, likewise; a
    /// squared box's count sits on the corner.
    required double circleBadgeInset,
  }) = _StratumAvatarMetrics;

  const new _();

  /// The step of [size]; the undrawn extra tiny size takes the tiny step.
  static StratumAvatarMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _tiny,
    WidgetSize.tiny => _tiny,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _huge,
    WidgetSize.extraHuge => _extraHuge,
  };

  static const _tiny = StratumAvatarMetrics(
    side: 16,
    icon: 10,
    statusDot: 4,
    cutOut: 2,
    ringGap: 1,
    ringWidth: 1,
    circleDotInset: 0,
    circleBadgeInset: 0,
  );

  static const _small = StratumAvatarMetrics(
    side: 24,
    icon: 12,
    statusDot: 6,
    cutOut: 2,
    ringGap: 1,
    ringWidth: 1,
    circleDotInset: 1,
    circleBadgeInset: 1,
  );

  static const _medium = StratumAvatarMetrics(
    side: 32,
    icon: 16,
    statusDot: 8,
    cutOut: 2,
    ringGap: 2,
    ringWidth: 1,
    circleDotInset: 1,
    circleBadgeInset: 1,
  );

  static const _large = StratumAvatarMetrics(
    side: 48,
    icon: 24,
    statusDot: 12,
    cutOut: 2,
    ringGap: 2,
    ringWidth: 2,
    circleDotInset: 1,
    circleBadgeInset: -1,
  );

  static const _huge = StratumAvatarMetrics(
    side: 64,
    icon: 32,
    statusDot: 12,
    cutOut: 2,
    ringGap: 2,
    ringWidth: 2,
    circleDotInset: 3,
    circleBadgeInset: 1,
  );

  static const _extraHuge = StratumAvatarMetrics(
    side: 96,
    icon: 48,
    statusDot: 12,
    cutOut: 2,
    ringGap: 2,
    ringWidth: 2,
    circleDotInset: 8,
    circleBadgeInset: 6,
  );
}
