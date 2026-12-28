import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_keys.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_clip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_waiting_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The media keys of the clip in view, over the whole viewer, and the full
/// screen of a video, which the parts below read from [MediaViewerFullScreen].
///
/// Left and Right stay the viewer's, but on the scrubber. With no clip in view
/// the keys do nothing and go on.
@internal
class MediaViewerClipKeys extends StatefulWidget {
  const new({
    super.key,
    required this.clip,
    required this.nameOf,
    this.labels,
    required this.child,
  });

  // MARK: - Properties

  /// The playback of the clip in view; null for an item that plays nothing.
  final ValueListenable<MediaViewerClipSession?> clip;

  /// Reads what a screen reader reads the clip in view as.
  final ValueGetter<String> nameOf;

  /// Replace words of the player.
  final MediaPlayerLabels? labels;

  final Widget child;

  @override
  State<MediaViewerClipKeys> createState() => _MediaViewerClipKeysState();
}

class _MediaViewerClipKeysState extends State<MediaViewerClipKeys> {
  // MARK: - Properties

  /// Stands for a video while none is in view, so the tree keeps its shape.
  final _idle = MediaViewerWaitingController();

  // MARK: - Lifecycle

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<MediaViewerClipSession?>(
        valueListenable: widget.clip,
        builder: (context, session, _) => ListenableBuilder(
          listenable: session ?? const AlwaysStoppedAnimation(null),
          builder: (context, _) => _buildHost(context, session),
        ),
      );

  Widget _buildHost(BuildContext context, MediaViewerClipSession? session) {
    final controller = session?.controller ?? _idle;
    final isOn = session != null && !session.isTooLarge && !session.isLeaving;
    final name = session == null ? '' : widget.nameOf();
    final poster = session?.item.picture;
    final tracks = session?.item.captionTracks ?? const [];
    final player = StratumVideoPlayer(
      controller: controller is VideoPlaybackController ? controller : _idle,
      // The player takes no empty name.
      semanticLabel: name.isEmpty ? ' ' : name,
      poster: poster == null ? null : mediaViewerGuardedImage(context, poster),
      captionTracks: tracks,
      labels: widget.labels,
      themeMode: ThemeMode.dark,
    );
    final hasCaptions = controller == player.controller && tracks.isNotEmpty;
    return player.hostFullScreen(
      metrics: StratumVideoPlayerMetrics.of(WidgetSize.large),
      canOpen: isOn && session.hasStarted && controller == player.controller,
      builder: (context, isFullScreen, onOpen) => MediaViewerFullScreen(
        isFullScreen: isFullScreen,
        onOpen: onOpen,
        child: MediaPlayerKeys(
          controller: controller,
          seeksOnArrows: false,
          isEnabled: isOn,
          onFullScreen: onOpen,
          onCaptions: hasCaptions ? () => player.toggleCaptions(context) : null,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Tells the parts of the viewer about the full screen of the video in view.
@internal
class MediaViewerFullScreen extends InheritedWidget {
  const new({
    super.key,
    required this.isFullScreen,
    required super.child,
    required this.onOpen,
  });

  // MARK: - Properties

  /// Whether full screen holds the video's view, which only one place may draw.
  final bool isFullScreen;

  /// Opens full screen; null while no video can.
  final VoidCallback? onOpen;

  // MARK: - Public Methods

  /// The nearest one; null outside a viewer.
  static MediaViewerFullScreen? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MediaViewerFullScreen>();

  @override
  bool updateShouldNotify(MediaViewerFullScreen oldWidget) =>
      isFullScreen != oldWidget.isFullScreen || onOpen != oldWidget.onOpen;
}
