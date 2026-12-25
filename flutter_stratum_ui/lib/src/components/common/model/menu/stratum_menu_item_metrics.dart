import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_menu_item_metrics.freezed.dart';

/// The lengths of one menu row step, in logical px.
///
/// [StratumMenuItemMetrics.of] gives the Figma step of a widget size. What
/// Figma binds to a theme token is not here: paddings, radius, and label size
/// follow the theme.
@valueModel
abstract class StratumMenuItemMetrics with _$StratumMenuItemMetrics {
  const factory({
    /// The side of the square that holds the lead icon or avatar.
    required double slotSide,

    /// The size step the lead's icon component is drawn at.
    required WidgetSize leadStep,

    /// The start inset of the row's text, set on the steps where Figma leaves
    /// it unbound to a spacing token; null follows the theme's `space.xs4`.
    double? contentStart,
  }) = _StratumMenuItemMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumMenuItemMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumMenuItemMetrics(
    slotSide: 16,
    leadStep: WidgetSize.tiny,
    contentStart: 4,
  );

  static const _medium = StratumMenuItemMetrics(
    slotSide: 24,
    leadStep: WidgetSize.medium,
    contentStart: 4,
  );

  static const _large = StratumMenuItemMetrics(
    slotSide: 24,
    leadStep: WidgetSize.medium,
  );
}
