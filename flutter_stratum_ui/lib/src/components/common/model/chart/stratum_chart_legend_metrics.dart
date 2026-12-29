import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chart_legend_metrics.freezed.dart';

/// The lengths of one chart legend step, in logical px.
///
/// [StratumChartLegendMetrics.of] gives the Figma step of a widget size. What
/// Figma binds to a theme token is not here: the padding and gap follow the
/// theme's space tokens and the text size its type scale.
@valueModel
abstract class StratumChartLegendMetrics with _$StratumChartLegendMetrics {
  const factory({
    /// The least height of the entry, which a custom height is held against to
    /// pick the step.
    required double height,

    /// The side of the swatch, and of the square that stands for it while
    /// loading.
    required double dot,

    /// The corner radius of the swatch; null where Figma binds it to the
    /// theme's `radius.2xs`.
    double? dotRadius,

    /// The width of the bar that stands for the text while loading.
    required double loadingTextWidth,
  }) = _StratumChartLegendMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumChartLegendMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _medium,
    WidgetSize.huge => _medium,
    WidgetSize.extraHuge => _medium,
  };

  static const _small = StratumChartLegendMetrics(
    height: 16,
    dot: 8,
    dotRadius: 3,
    loadingTextWidth: 42,
  );

  static const _medium = StratumChartLegendMetrics(
    height: 24,
    dot: 12,
    loadingTextWidth: 48,
  );
}
