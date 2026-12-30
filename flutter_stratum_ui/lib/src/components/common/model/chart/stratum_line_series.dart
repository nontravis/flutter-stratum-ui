import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_line_series.freezed.dart';

/// One line of a line chart: its [points] drawn in [color], with the area
/// under it filled when [showArea] is true.
///
/// The [label] names the line in the card of a date, and to a screen reader
/// when the chart has two or more; null shows the value alone and reads
/// "Series 1", "Series 2", and so on by place.
@valueModel
class StratumLineSeries with _$StratumLineSeries {
  const new({
    required this.points,
    required this.color,
    this.showArea = false,
    this.label,
  }) : assert(label != '', 'StratumLineSeries.label must not be empty.');

  final List<StratumLinePoint> points;
  final ColorEnum color;
  final bool showArea;
  final String? label;
}
