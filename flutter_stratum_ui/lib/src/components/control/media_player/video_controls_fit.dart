/// Which controls a video player of one width draws.
library;

import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:meta/meta.dart';

/// The least drawn width of the floating style's scrubber, which sits between
/// the times in the row of the buttons. At the small step it is under the 24 px
/// that the track's hit area keeps all the same, into the free gap at each side
/// of it, so that the player at its drawn width keeps every button.
double _leastFloatScrubberWidth(WidgetSize step) =>
    step == WidgetSize.small ? 20 : 24;

/// A control of a video player's bar.
///
/// Internal: no barrel exports this file.
@internal
enum VideoControl { play, scrubber, volume, settings, duration, fullScreen }

/// The controls that leave, in this order, as the width shrinks.
const List<VideoControl> _dropped = [
  VideoControl.volume,
  VideoControl.settings,
  VideoControl.duration,
];

/// [wanted] without the controls a player [width] wide has no room for. The
/// volume button leaves first, then the settings button, then the duration;
/// the others, the full screen button with them, always stay.
///
/// [durationWidth] is the width one time draws, which the past time takes too,
/// and [separatorWidth] that of the mark between the two in the faded style.
/// [metrics] are the player's own; null takes those of [step]. [borderWidth]
/// is that of the floating bar's border.
@internal
Set<VideoControl> fittingControls({
  required double width,
  required WidgetSize step,
  required Set<VideoControl> wanted,
  required double durationWidth,
  double separatorWidth = 0,
  StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
  StratumVideoPlayerMetrics? metrics,
  double borderWidth = 0,
}) {
  final kept = {...wanted};
  for (final control in _dropped) {
    final needed = videoControlsWidth(
      step: step,
      controls: kept,
      durationWidth: durationWidth,
      separatorWidth: separatorWidth,
      style: style,
      metrics: metrics,
      borderWidth: borderWidth,
    );
    if (needed <= width) break;
    kept.remove(control);
  }
  return kept;
}

/// The width a player needs to draw [controls] with no past time, which is the
/// least its bar lays out in.
@internal
double leastVideoControlsWidth({
  required WidgetSize step,
  required Set<VideoControl> controls,
  StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
  StratumVideoPlayerMetrics? metrics,
  double borderWidth = 0,
}) {
  final drawn = metrics ?? StratumVideoPlayerMetrics.of(step);
  final width = videoControlsWidth(
    step: step,
    controls: {...controls}..remove(VideoControl.duration),
    durationWidth: 0,
    style: style,
    metrics: drawn,
    borderWidth: borderWidth,
  );
  // The gap that sets the past time off goes with it.
  return style == StratumVideoPlayerStyle.float
      ? width - drawn.timelineGap
      : width - drawn.leftControlsGap;
}

/// The width a player needs to draw [controls] and the past time.
@internal
double videoControlsWidth({
  required WidgetSize step,
  required Set<VideoControl> controls,
  required double durationWidth,
  double separatorWidth = 0,
  StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
  StratumVideoPlayerMetrics? metrics,
  double borderWidth = 0,
}) {
  final drawn = metrics ?? StratumVideoPlayerMetrics.of(step);
  final side = IconButtonFrame.threeStepMetricsOf(drawn.buttonSize).side;
  final count = [
    VideoControl.volume,
    VideoControl.settings,
    VideoControl.fullScreen,
  ].where(controls.contains).length;
  final right = count == 0
      ? 0.0
      : count * side + (count - 1) * drawn.rightControlsGap;
  final hasDuration = controls.contains(VideoControl.duration);
  if (style == StratumVideoPlayerStyle.float) {
    final timeline =
        2 * drawn.floatTimelineInset +
        durationWidth +
        drawn.timelineGap +
        _leastFloatScrubberWidth(step) +
        (hasDuration ? drawn.timelineGap + durationWidth : 0);
    return 2 * (drawn.floatBarMargin + drawn.floatBarPadding + borderWidth) +
        side +
        drawn.floatRowGap +
        timeline +
        (count == 0 ? 0 : drawn.floatRowGap + right);
  }
  final time =
      durationWidth +
      (hasDuration ? 2 * drawn.timeGap + separatorWidth + durationWidth : 0);
  return drawn.fadedBarPadding.horizontal +
      side +
      drawn.leftControlsGap +
      time +
      (count == 0 ? 0 : drawn.fadedRowGap + right);
}
