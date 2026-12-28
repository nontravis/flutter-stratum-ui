import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_bar.freezed.dart';

/// One bar of a bar chart.
///
/// The [label] heads the bar's card and leads its semantics; the chart draws it
/// nowhere else. A null [color] takes the chart's color.
///
/// A [downValue] hangs a second bar from the zero line in the same place, in
/// [downColor], else the chart's down color. Give both amounts at or above
/// zero, such as an income and an expense.
@valueModel
class StratumBar with _$StratumBar {
  const new({
    required this.label,
    required this.value,
    this.color,
    this.downValue,
    this.downColor,
  }) : assert(
         downValue == null || !(downValue < 0),
         'StratumBar.downValue must be an amount at or above zero.',
       ),
       assert(
         downValue == null || !(value < 0),
         'StratumBar.value must be at or above zero beside a downValue.',
       );

  final String label;
  final num value;
  final ColorEnum? color;
  final num? downValue;
  final ColorEnum? downColor;
}
