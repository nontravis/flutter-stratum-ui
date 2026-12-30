import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';

/// Keeps one controller playing at a time across the app.
@internal
abstract final class MediaPlaybackTurn {
  static final Set<MediaPlaybackController> _playing = Set.identity();

  /// Reads the value of [controller], and pauses the others when it has just
  /// been asked to play.
  static void update(MediaPlaybackController controller) {
    if (!_takesPart(controller)) return leave(controller);
    final hasJustStarted = _playing.add(controller);
    if (!hasJustStarted) return;
    for (final other in _playing.toList()) {
      if (!identical(other, controller)) unawaited(_pause(other));
    }
  }

  static void leave(MediaPlaybackController controller) {
    _playing.remove(controller);
  }

  /// Reports an error of the pause, since nobody awaits it, so that the
  /// starting controller goes on.
  static Future<void> _pause(MediaPlaybackController controller) async {
    try {
      await controller.pause();
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'flutter_stratum_ui',
          context: ErrorDescription(
            'while pausing a media player because another one started',
          ),
        ),
      );
    }
  }

  static bool _takesPart(MediaPlaybackController controller) {
    final value = controller.value;
    final isSilentVideo =
        controller is VideoPlaybackController && value.isMuted;
    return controller.pausesOthers && value.isPlaying && !isSilentVideo;
  }
}
