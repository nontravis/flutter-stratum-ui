import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_bar.freezed.dart';

/// One bar of a bar chart.
///
/// The [label] is not drawn; it leads the bar's semantics. A null [color]
/// takes the chart's color.
@valueModel
class StratumBar with _$StratumBar {
  const new({required this.label, required this.value, this.color});

  final String label;
  final num value;
  final ColorEnum? color;
}
