import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_sparkline_metrics.freezed.dart';

/// The lengths of one sparkline step, in logical px.
///
/// [StratumSparklineMetrics.of] gives the Figma step of a widget size.
@valueModel
class StratumSparklineMetrics with _$StratumSparklineMetrics {
  const new({required this.width, required this.height});

  final double width;
  final double height;

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumSparklineMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => _small,
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => _medium,
  };

  static const _small = StratumSparklineMetrics(width: 24, height: 9);
  static const _medium = StratumSparklineMetrics(width: 32, height: 12);
}
