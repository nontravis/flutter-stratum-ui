import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_shortcut_group_metrics.freezed.dart';

/// The lengths of one shortcut group step, in logical px.
///
/// [StratumShortcutGroupMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one group's `metrics` retunes that group alone.
@valueModel
abstract class StratumShortcutGroupMetrics with _$StratumShortcutGroupMetrics {
  const factory({
    /// The space between the caps of one shortcut.
    required double gap,
  }) = _StratumShortcutGroupMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumShortcutGroupMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumShortcutGroupMetrics(gap: 2);

  static const _medium = StratumShortcutGroupMetrics(gap: 3);

  static const _large = StratumShortcutGroupMetrics(gap: 4);
}
