import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chart_metrics.freezed.dart';

/// The lengths of a line or bar chart frame, in logical px.
@valueModel
class StratumChartMetrics with _$StratumChartMetrics {
  const new({this.defaultHeight = 268});

  /// The height of a chart frame with no custom height: the Figma default.
  final double defaultHeight;
}
