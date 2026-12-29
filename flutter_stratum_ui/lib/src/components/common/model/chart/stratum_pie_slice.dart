import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_pie_slice.freezed.dart';

/// One slice of a pie chart.
///
/// The [label] names the slice in the ring's center or the chart's card, and to
/// a screen reader. The slice takes the share [value] holds of the sum of
/// every slice, and draws in [color].
@valueModel
class StratumPieSlice with _$StratumPieSlice {
  const new({
    required this.label,
    required this.value,
    required this.color,
    this.icon,
    this.parts = const [],
  });

  final String label;
  final num value;
  final ColorEnum color;

  /// Stands over the label in the ring's center, in [color] unless it has a
  /// color of its own; null draws none. For a part it takes the part's shade.
  final Widget? icon;

  /// What the slice is made of, up to two levels down, drawn as rings inside it
  /// in shades of [color].
  ///
  /// Their values add up to [value], within a millionth of it.
  final List<StratumChartPart> parts;
}
