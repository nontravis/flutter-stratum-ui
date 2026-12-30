import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_share_bar_metrics.freezed.dart';

/// The lengths of one share bar step, in logical px.
///
/// [StratumShareBarMetrics.of] gives the Figma step of a widget size. The
/// corner radius of a part is not here: it follows the theme's radius tokens.
@valueModel
class StratumShareBarMetrics with _$StratumShareBarMetrics {
  const new({required this.rowHeight});

  /// The height of each row of parts.
  final double rowHeight;

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumShareBarMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => _large,
  };

  static const _small = StratumShareBarMetrics(rowHeight: 8);
  static const _medium = StratumShareBarMetrics(rowHeight: 16);
  static const _large = StratumShareBarMetrics(rowHeight: 32);
}
