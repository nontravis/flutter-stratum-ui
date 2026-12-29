import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_point_label.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_line_point.freezed.dart';

/// One value of a line series, placed by its [date] inside the chart's period.
@valueModel
class StratumLinePoint with _$StratumLinePoint {
  const new({required this.date, required this.value, this.pinnedLabel});

  final DateTime date;
  final num value;

  /// The words that stand by the point at all times, or null for none.
  final StratumChartPointLabel? pinnedLabel;
}
