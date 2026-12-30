import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_caption_text.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_overlay.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_drag_scope.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_extents.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_clip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_clip_keys.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_side_buttons.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_swipe.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The room the bar's track and buttons take above its foot at the large step,
/// in logical px: a side button that reaches into it moves them inward.
const double _barReach = 88;

/// The control bar of the video in view, over the caption and the strip, and
/// its captions over the bar.
///
/// It hides with the viewer's chrome, which goes by the player's own rule while
/// the clip plays; the captions stay, and move down to its foot. In a window so
/// low that a side button would lie on the bar, the bar's controls keep clear
/// of it.
@internal
class MediaViewerClipControls extends StatelessWidget {
  const new({
    super.key,
    required this.session,
    required this.chrome,
    required this.extents,
    required this.barExtents,
    required this.hasSideButtons,
    required this.partBuilder,
    this.labels,
  });

  // MARK: - Properties

  /// The playback of a video that shows its bar.
  final MediaViewerClipSession session;

  final MediaViewerChromeVisibility chrome;

  /// How far the viewer's bands reach in.
  final MediaViewerChromeExtents extents;

  /// Takes the bar's own height, as its bottom.
  final MediaViewerChromeExtents barExtents;

  final bool hasSideButtons;

  /// Makes the bar a part of the chrome. It wraps the bar alone, whose place on
  /// the screen puts it after the clip for a screen reader.
  final Widget Function(Widget bar) partBuilder;

  /// Replace words of the player.
  final MediaPlayerLabels? labels;

  // MARK: - Public Methods

  /// How far above the bottom edge the bar's foot lies: over the [bands], and
  /// never under the bottom [inset].
  static double footOf(EdgeInsets bands, double inset) =>
      math.max(bands.bottom, inset);

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewPaddingOf(context);
    return TrackDragScope(
      onDrag: MediaViewerSwipeArea.of(context)?.holdFor,
      child: ValueListenableBuilder<EdgeInsets>(
        valueListenable: extents,
        builder: (context, bands, _) => LayoutBuilder(
          builder: (context, constraints) {
            final foot = footOf(bands, insets.bottom);
            return Padding(
              padding: EdgeInsets.only(top: bands.top, bottom: foot),
              child: _buildOverlay(
                context,
                _sidesOf(
                  context,
                  insets,
                  height: constraints.maxHeight,
                  foot: foot,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOverlay(BuildContext context, EdgeInsets sides) {
    final controller = session.controller;
    final metrics = StratumVideoPlayerMetrics.of(WidgetSize.large);
    return VideoControlsOverlay(
      controller: controller,
      visibility: session.barVisibility!,
      caption: Padding(
        padding: sides,
        child: VideoCaptionText(controller: controller),
      ),
      shownWith: chrome,
      arrives: true,
      child: partBuilder(
        MediaViewerChromeExtent(
          extents: barExtents,
          isTop: false,
          child: VideoPlayerControls(
            controller: controller,
            labels: labels,
            playNode: session.playNode,
            style: StratumVideoPlayerStyle.faded,
            metrics: metrics.copyWith(
              fadedBarPadding: metrics.fadedBarPadding + sides,
            ),
            visibility: session.barVisibility,
            captionTracks: session.item.captionTracks,
            speeds: StratumVideoPlayer.defaultSpeeds,
            onFullScreen: MediaViewerFullScreen.maybeOf(context)?.onOpen,
          ),
        ),
      ),
    );
  }

  // MARK: - Private Methods

  /// The room the controls leave at each side, on a bar that keeps its width.
  EdgeInsets _sidesOf(
    BuildContext context,
    EdgeInsets insets, {
    required double height,
    required double foot,
  }) {
    final sides = EdgeInsets.only(left: insets.left, right: insets.right);
    // The side buttons sit at the middle of the room above the bottom inset.
    final buttonFoot =
        (height - insets.bottom) / 2 + MediaViewerSideButtons.targetSize / 2;
    final isClear = height - foot - _barReach >= buttonFoot;
    if (!hasSideButtons || isClear) return sides;
    return sides +
        EdgeInsets.symmetric(
          horizontal: MediaViewerSideButtons.reachOf(context),
        );
  }
}
