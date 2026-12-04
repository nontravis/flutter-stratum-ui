import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_large_shortcut_metrics.freezed.dart';

/// The lengths of the large key cap, in logical px.
///
/// The cap draws one step, so [StratumLargeShortcutMetrics.of] answers every
/// widget size with it; a `copyWith` of it passed as one cap's `metrics`, or
/// a group's `largeShortcutMetrics`, retunes that cap alone. The cap's corner
/// radius is not here: it follows the theme's radius tokens.
@valueModel
abstract class StratumLargeShortcutMetrics with _$StratumLargeShortcutMetrics {
  const factory({
    /// How far a cap sinks when pressed.
    required double depth,

    /// The cap's minimum face height, without its depth.
    required double height,

    /// The font size of a character cap's character.
    required double characterSize,

    /// The shift cap's minimum width; text scale widens it.
    required double shiftMinWidth,

    /// The control cap's minimum width.
    required double controlMinWidth,

    /// The option cap's minimum width.
    required double optionMinWidth,

    /// The command cap's minimum width.
    required double commandMinWidth,
  }) = _StratumLargeShortcutMetrics;

  const new _();

  /// The one step, for every [size].
  static StratumLargeShortcutMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _step,
    WidgetSize.tiny => _step,
    WidgetSize.small => _step,
    WidgetSize.medium => _step,
    WidgetSize.large => _step,
    WidgetSize.huge => _step,
    WidgetSize.extraHuge => _step,
  };

  static const _step = StratumLargeShortcutMetrics(
    depth: 4,
    height: 48,
    characterSize: 24,
    shiftMinWidth: 104,
    controlMinWidth: 58,
    optionMinWidth: 58,
    commandMinWidth: 80,
  );
}
