import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chart_hit.freezed.dart';

/// One item of a chart with its values.
@valueModel
class StratumChartHit with _$StratumChartHit {
  const new({required this.place, required this.values, this.date, this.label});

  final StratumChartPlace place;

  /// The date of an item of a line chart, else null.
  final DateTime? date;

  /// The item's own label, null for a date and for a line with no label.
  final String? label;

  /// One value for each series that has one here; for a whole line, one for
  /// each of its points, earliest first.
  final List<StratumChartHitValue> values;
}
