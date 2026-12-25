import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_asserts.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The largest of [steps], given smallest first, whose thickness fits
/// [thickness], else the first; [orElse] with no finite thickness above zero.
@internal
WidgetSize sliderStepOf(
  double? thickness, {
  required double Function(WidgetSize step) thicknessOf,
  required List<WidgetSize> steps,
  required WidgetSize orElse,
}) {
  if (thickness == null || !thickness.isFinite || thickness <= 0) {
    return orElse;
  }
  return steps.lastWhere(
    (step) => thicknessOf(step) <= thickness,
    orElse: () => steps.first,
  );
}

/// What a slider form resolves before it draws: its scale, and the metrics it
/// draws, a custom thickness included.
///
/// Internal: no barrel exports this file.
@internal
typedef SliderSetup = ({SliderScale scale, StratumSliderMetrics metrics});

/// The scale and metrics a slider form along [axis] draws, once its debug
/// assertions for [owner] pass.
///
/// The custom size of [fit] across the [axis] is the thickness: it replaces
/// that of [metrics], or picks the step where [metrics] is null, with
/// [defaultSize] for no custom thickness.
@internal
SliderSetup sliderSetupOf({
  required String owner,
  required Axis axis,
  required double minimum,
  required double maximum,
  required double? step,
  required double? start,
  required double end,
  required String? semanticLabel,
  required StratumBoxSize fit,
  required StratumSliderMetrics? metrics,
  required WidgetSize defaultSize,
}) {
  final scale = SliderScale(min: minimum, max: maximum, step: step);
  assertSliderScale(owner: owner, scale: scale, values: [?start, end]);
  if (start != null) assertSliderRange(owner: owner, start: start, end: end);
  assertSliderNamed(owner: owner, semanticLabel: semanticLabel);
  final thickness = axis == Axis.horizontal ? fit.height : fit.width;
  final drawn =
      metrics ??
      StratumSliderMetrics.of(
        sliderStepOf(
          thickness,
          thicknessOf: StratumSliderMetrics.thicknessOf,
          steps: StratumSliderMetrics.steps,
          orElse: defaultSize,
        ),
      );
  return (
    scale: scale,
    metrics: drawn.copyWith(thickness: thickness ?? drawn.thickness),
  );
}
