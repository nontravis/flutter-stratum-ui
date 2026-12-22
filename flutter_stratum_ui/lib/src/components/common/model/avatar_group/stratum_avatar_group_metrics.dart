import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_avatar_group_metrics.freezed.dart';

/// The lengths of one avatar group step, in logical px.
///
/// [StratumAvatarGroupMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one group's `metrics` retunes that group alone.
/// The avatar and overflow button sides are not here: they follow their own
/// steps. The ring color is not either: it is the theme's white border color.
@valueModel
abstract class StratumAvatarGroupMetrics with _$StratumAvatarGroupMetrics {
  @Assert(
    'gap < 0',
    'gap must be negative, so each box overlaps the one before',
  )
  @Assert('ringWidth >= 0', 'ringWidth must be at least 0')
  const factory({
    /// The width of the ring around each avatar and the overflow button, which
    /// parts them where they overlap.
    required double ringWidth,

    /// The space between two ringed boxes; negative, so each overlaps the one
    /// before it.
    required double gap,
  }) = _StratumAvatarGroupMetrics;

  const new _();

  /// The step of [size]; the undrawn extra tiny size takes the tiny step.
  static StratumAvatarGroupMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _tiny,
    WidgetSize.tiny => _tiny,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _huge,
    WidgetSize.extraHuge => _extraHuge,
  };

  static const _tiny = StratumAvatarGroupMetrics(ringWidth: 2, gap: -6);

  static const _small = StratumAvatarGroupMetrics(ringWidth: 2, gap: -8);

  static const _medium = StratumAvatarGroupMetrics(ringWidth: 2, gap: -10);

  static const _large = StratumAvatarGroupMetrics(ringWidth: 2, gap: -14);

  static const _huge = StratumAvatarGroupMetrics(ringWidth: 3, gap: -18);

  static const _extraHuge = StratumAvatarGroupMetrics(ringWidth: 3, gap: -26);
}
