import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_point_label.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/chart_pin.freezed.dart';

/// A [label] pinned to the point at index [point] of the line at index [line].
///
/// Internal: no barrel exports this file.
@valueModel
class ChartPin with _$ChartPin {
  const new({required this.line, required this.point, required this.label});

  final int line;
  final int point;
  final StratumChartPointLabel label;
}
