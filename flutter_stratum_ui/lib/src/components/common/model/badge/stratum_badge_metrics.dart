import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_badge_metrics.freezed.dart';

/// The lengths of one badge step, in logical px.
///
/// [StratumBadgeMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one badge's `metrics` retunes that badge alone.
/// What Figma binds to a theme token is not here: the corner radius follows
/// the theme's radius tokens, the padding and gap its space tokens, and the
/// label size its type scale.
@valueModel
abstract class StratumBadgeMetrics with _$StratumBadgeMetrics {
  const factory({
    /// The height of the box at the text scale of 1.
    required double height,

    /// The space on each side of the label, inside its frame.
    required double labelPadding,

    /// The space after the icon of a ghost badge, which draws no gap.
    required double ghostIconSpace,

    /// The side of the icon.
    required double icon,
  }) = _StratumBadgeMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumBadgeMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _huge,
    WidgetSize.extraHuge => _huge,
  };

  static const _small = StratumBadgeMetrics(
    height: 16,
    labelPadding: 2,
    ghostIconSpace: 2,
    icon: 16,
  );

  static const _medium = StratumBadgeMetrics(
    height: 20,
    labelPadding: 4,
    ghostIconSpace: 4,
    icon: 16,
  );

  static const _large = StratumBadgeMetrics(
    height: 24,
    labelPadding: 4,
    ghostIconSpace: 4,
    icon: 20,
  );

  static const _huge = StratumBadgeMetrics(
    height: 28,
    labelPadding: 4,
    ghostIconSpace: 4,
    icon: 20,
  );
}
