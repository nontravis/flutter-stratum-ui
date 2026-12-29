import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chart_point_label.freezed.dart';

/// Words pinned to a point of a line, always in view.
///
/// The [text] names what happened there in a few words, such as
/// "+$1,000 auto top-up"; a screen reader reads it after the point's value.
@valueModel
class StratumChartPointLabel with _$StratumChartPointLabel {
  const new({required this.text, this.color = StratumTrendColor.neutral})
    : assert(
        text != '',
        'StratumChartPointLabel.text must not be empty; pass no pinnedLabel '
        'for a point with no words.',
      );

  final String text;
  final StratumTrendColor color;
}
