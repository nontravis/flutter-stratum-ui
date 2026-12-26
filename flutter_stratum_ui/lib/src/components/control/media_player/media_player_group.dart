import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_announcer.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:meta/meta.dart';

/// A media player as a screen reader reads it: one group named
/// [semanticLabel], which tells the load and a failure once each.
///
/// Internal: no barrel exports this file.
@internal
class MediaPlayerGroup extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.semanticLabel,
    required this.labels,
    required this.child,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;
  final String semanticLabel;
  final MediaPlayerLabels? labels;
  final Widget child;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticLabel,
    child: Stack(
      fit: StackFit.passthrough,
      children: [
        // Under the player, so a touch reader still reaches its controls.
        Positioned.fill(
          child: MediaValuePart<MediaPlaybackPhase>(
            controller: controller,
            select: (value) => value.phase,
            builder: _buildAnnouncement,
          ),
        ),
        child,
      ],
    ),
  );

  /// One announcer for each phase that is told, so a rebuild repeats none and
  /// a new try tells the load again.
  Widget _buildAnnouncement(BuildContext context, MediaPlaybackPhase phase) {
    final words = MediaPlayerWords.of(context, labels);
    final isFailed = phase == MediaPlaybackPhase.failed;
    final message = switch (phase) {
      MediaPlaybackPhase.loading => words.loading,
      MediaPlaybackPhase.failed =>
        controller is VideoPlaybackController
            ? words.videoUnavailable
            : words.audioUnavailable,
      MediaPlaybackPhase.idle || MediaPlaybackPhase.ready => null,
    };
    if (message == null) return const SizedBox.shrink();
    // Android hears a live region; the other platforms an announcement.
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return MessageAnnouncer(
      key: ValueKey((controller, phase)),
      message: message,
      kind: isFailed ? FeedbackState.negative : FeedbackState.info,
      announce: true,
      builder: (context, {required liveRegion}) => isAndroid
          ? Semantics(
              container: true,
              liveRegion: liveRegion,
              label: message,
              child: const SizedBox.expand(),
            )
          : const SizedBox.shrink(),
    );
  }
}
