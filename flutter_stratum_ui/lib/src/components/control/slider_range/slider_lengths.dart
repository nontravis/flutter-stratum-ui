import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_track_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_min_max_position.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_frame.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The drawn lengths of a track, in logical px: the rail's thickness, default
/// length, and corners, a one-value handle's side, corners, and ring, and a
/// range handle's extent along the axis, ring, and outer corners.
///
/// Internal: no barrel exports this file.
@internal
typedef SliderTrackLengths = ({
  double thickness,
  double length,
  double handle,
  double handleRadius,
  double rangeHandle,
  double ringWidth,
  double rangeRingWidth,
  double railRadius,
  double rangeCornerRadius,
});

/// The track lengths of [metrics]; the track picks the ring of its form.
@internal
SliderTrackLengths sliderTrackLengths(StratumSliderMetrics metrics) => (
  thickness: metrics.thickness,
  length: metrics.trackLength,
  handle: metrics.handle,
  handleRadius: metrics.handleRadius,
  rangeHandle: metrics.rangeHandle,
  ringWidth: metrics.ringWidth,
  rangeRingWidth: metrics.rangeRingWidth,
  railRadius: metrics.railRadius,
  rangeCornerRadius: metrics.rangeCornerRadius,
);

/// The spaces of a horizontal frame for [metrics], with [gap] the theme's space
/// between its rows and [position] where the boundary labels stand.
@internal
SliderFrameLengths sliderFrameLengths(
  StratumSliderMetrics metrics, {
  required double gap,
  required StratumSliderMinMaxPosition position,
}) => (
  gap: gap,
  marksGap: metrics.marksGap,
  marksInset: metrics.marksInset,
  sideTrackBottomInset: metrics.sideTrackBottomInset,
  boundaryGap: position == StratumSliderMinMaxPosition.leftRight
      ? metrics.sideLabelGap
      : metrics.rowLabelGap,
  helperInset: position == StratumSliderMinMaxPosition.bottom
      ? 0
      : metrics.helperInset,
);

/// The colors of a track: the theme's, with each color given here laid over
/// it. A custom [handle] color covers its hover and press looks too.
@internal
SliderTrackLook sliderTrackLook(
  StratumColorTokens colors, {
  required bool colored,
  Color? rail,
  Color? fill,
  Color? handle,
  Color? handleRing,
}) {
  final themed = SliderTrackLook.of(colors, colored: colored);
  return themed.copyWith(
    rail: rail ?? themed.rail,
    fill: fill ?? themed.fill,
    handle: handle ?? themed.handle,
    handleHovered: handle ?? themed.handleHovered,
    handlePressed: handle ?? themed.handlePressed,
    ring: handleRing ?? themed.ring,
  );
}
