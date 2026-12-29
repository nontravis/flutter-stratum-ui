import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chart_part.freezed.dart';

/// A part of a main category, or of another part, in a shade of the
/// category's color.
///
/// The values of [parts] add up to [value], within a millionth of it.
@valueModel
class StratumChartPart with _$StratumChartPart {
  const new({required this.label, required this.value, this.parts = const []});

  final String label;
  final num value;

  /// What this part is made of; a part on the last level takes none.
  final List<StratumChartPart> parts;
}
