import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold_color.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chart_threshold.freezed.dart';

/// A dashed line at a value that matters, such as a limit or a goal.
///
/// The [label] names the line beside it and to a screen reader, such as
/// "Auto top-up at $250"; null draws the line alone. A [value] that is not
/// finite draws nothing.
@valueModel
class StratumChartThreshold with _$StratumChartThreshold {
  const new({
    required this.value,
    this.label,
    this.color = StratumChartThresholdColor.warning,
  }) : assert(
         label != '',
         'StratumChartThreshold.label must not be empty; pass null for no '
         'label.',
       );

  final num value;
  final String? label;
  final StratumChartThresholdColor color;
}
