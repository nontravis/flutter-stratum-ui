import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chart_metrics.freezed.dart';

/// The lengths of a line or bar chart frame, in logical px.
@valueModel
class StratumChartMetrics with _$StratumChartMetrics {
  const new({
    this.fullHeight = 268,
    this.fullMirroredHeight = 474,
    this.compactHeight = 150,
    this.compactMirroredHeight = 300,
  });

  /// The default frame height of the full layout over values at or above zero:
  /// the Figma height.
  final double fullHeight;

  /// The default frame height of the full layout over values below zero.
  final double fullMirroredHeight;

  /// The default frame height of the compact layout over values at or above
  /// zero.
  final double compactHeight;

  /// The default frame height of the compact layout over values below zero.
  final double compactMirroredHeight;

  /// The default frame height of [layout]; [isMirrored] picks the height for
  /// values below zero.
  double defaultHeightOf(
    StratumChartLayout layout, {
    required bool isMirrored,
  }) => switch (layout) {
    StratumChartLayout.full => isMirrored ? fullMirroredHeight : fullHeight,
    StratumChartLayout.compact =>
      isMirrored ? compactMirroredHeight : compactHeight,
  };
}
