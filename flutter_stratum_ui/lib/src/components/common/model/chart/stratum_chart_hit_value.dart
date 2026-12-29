/// @docImport 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
library;

import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chart_hit_value.freezed.dart';

/// One value of a [StratumChartHit].
@valueModel
class StratumChartHitValue with _$StratumChartHitValue {
  const new({
    required this.seriesIndex,
    required this.index,
    required this.value,
    required this.color,
    this.seriesLabel,
    this.change,
    this.share,
  });

  /// The line's index; on a bar chart 0 for a bar's value and 1 for its down
  /// value; else 0.
  final int seriesIndex;
  final String? seriesLabel;

  /// The value's index in its series, or among its parent's parts, in the
  /// order the app gave.
  final int index;
  final num value;

  /// The color the app gave; a part has its category's, not the shade it draws
  /// in.
  final ColorEnum color;

  /// The change from the start in percent units, such as 33.3, or null when
  /// the chart gives none.
  final double? change;

  /// The part of the whole from 0 to 1, or null on a chart with no whole.
  final double? share;
}
