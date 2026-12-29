import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_share.freezed.dart';

/// One main category of a share bar.
///
/// The [label] names the share in the bar's card, and to a screen reader. The
/// share takes the part of the bar that [value] holds of the sum of every
/// share, in [color].
@valueModel
class StratumShare with _$StratumShare {
  const new({
    required this.label,
    required this.value,
    required this.color,
    this.parts = const [],
  });

  final String label;
  final num value;
  final ColorEnum color;

  /// What the share is made of, up to two levels down, 1 to 6 in one parent.
  /// Each level draws in a row of its own.
  ///
  /// Their values add up to [value], within a millionth of it.
  final List<StratumChartPart> parts;
}
