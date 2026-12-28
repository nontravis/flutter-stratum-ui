import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/rendering.dart'
    show CustomSemanticsAction, OrdinalSortKey, SemanticsProperties;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_room.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_announcer.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:meta/meta.dart';

/// A media player as a screen reader reads it: one group named
/// [semanticLabel], which tells the load and a failure once each.
///
/// Internal: no barrel exports this file.
@internal
class MediaPlayerGroup extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.semanticLabel,
    required this.labels,
    required this.child,
    this.isCopy = false,
    this.clip,
    this.customActions,
    this.customActionsChanged,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;
  final String semanticLabel;
  final MediaPlayerLabels? labels;
  final Widget child;

  /// True over a player whose own group stays mounted behind this one, as in
  /// full screen. That group still announces, so this one tells only what it
  /// cannot: a change of phase on Android, whose live region is out of reach
  /// behind a route.
  final bool isCopy;

  /// What plays, where more than one controller plays it in turn, so that a
  /// load which goes on under the next one is told once; null for a player
  /// whose controller stands for its clip.
  final Object? clip;

  /// Reads the screen-reader actions of the group, by name; null offers none.
  final ValueGetter<Map<CustomSemanticsAction, VoidCallback>>? customActions;

  /// Tells that [customActions] now reads other actions, which rebuilds the
  /// group's node alone.
  final Listenable? customActionsChanged;

  @override
  State<MediaPlayerGroup> createState() => _MediaPlayerGroupState();
}

class _MediaPlayerGroupState extends State<MediaPlayerGroup> {
  // MARK: - Properties

  late final MediaPlaybackPhase _phaseAtMount = widget.controller.value.phase;
  bool _hasChanged = false;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    // A group that holds a whole player speaks for that player's own group.
    final outer = context.findAncestorStateOfType<_MediaPlayerGroupState>();
    if (outer?.widget.controller == widget.controller) return widget.child;
    return ListenableBuilder(
      listenable: widget.customActionsChanged ?? Listenable.merge(const []),
      // A small player's targets reach past its box.
      builder: (context, child) => TapTargetRoom(
        explicitChildNodes: true,
        properties: SemanticsProperties(
          label: widget.semanticLabel,
          customSemanticsActions: widget.customActions?.call(),
        ),
        child: child,
      ),
      child: _buildContent(),
    );
  }

  Widget _buildContent() => Stack(
    fit: StackFit.passthrough,
    children: [
      // Under the player, so a touch reader still reaches its controls.
      Positioned.fill(
        child: MediaValuePart<MediaPlaybackPhase>(
          controller: widget.controller,
          select: (value) => value.phase,
          builder: _buildAnnouncement,
        ),
      ),
      // Explicit, since a target that reaches past its box would else
      // move the player before what is told of it.
      TapTargetRoom(
        explicitChildNodes: true,
        properties: const SemanticsProperties(sortKey: OrdinalSortKey(1)),
        child: widget.child,
      ),
    ],
  );

  /// One announcer for each phase that is told, so a rebuild repeats none and
  /// a new try tells the load again.
  Widget _buildAnnouncement(BuildContext context, MediaPlaybackPhase phase) {
    final words = MediaPlayerWords.of(context, widget.labels);
    final isFailed = phase == MediaPlaybackPhase.failed;
    final message = switch (phase) {
      MediaPlaybackPhase.loading => words.loading,
      MediaPlaybackPhase.failed =>
        widget.controller is VideoPlaybackController
            ? words.videoUnavailable
            : words.audioUnavailable,
      MediaPlaybackPhase.idle || MediaPlaybackPhase.ready => null,
    };
    // Android hears a live region; the other platforms an announcement.
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    _hasChanged = _hasChanged || phase != _phaseAtMount;
    if (message == null || widget.isCopy && !(isAndroid && _hasChanged)) {
      return const SizedBox.shrink();
    }
    return MessageAnnouncer(
      key: ValueKey((widget.clip ?? widget.controller, phase)),
      message: message,
      kind: isFailed ? FeedbackState.negative : FeedbackState.info,
      announce: true,
      builder: (context, {required liveRegion}) => isAndroid
          ? Semantics(
              container: true,
              sortKey: const OrdinalSortKey(0),
              liveRegion: liveRegion,
              label: message,
              child: const SizedBox.expand(),
            )
          : const SizedBox.shrink(),
    );
  }
}
