import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_pie_slice.freezed.dart';

/// One slice of a pie chart.
///
/// The [label] is not drawn; it leads the slice's semantics. The slice takes
/// the share [value] holds of the sum of every slice, and draws in [color].
@valueModel
class StratumPieSlice with _$StratumPieSlice {
  const new({required this.label, required this.value, required this.color});

  final String label;
  final num value;
  final ColorEnum color;
}
