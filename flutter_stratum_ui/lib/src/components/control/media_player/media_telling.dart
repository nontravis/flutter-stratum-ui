import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:meta/meta.dart';

/// Which phase a screen reader has been told of each clip, kept for all its
/// players and past their mounts. It holds no controller and no clip alive.
///
/// Internal: no barrel exports this file.
@internal
final class MediaTelling {
  new _();

  static final _tellings = Expando<MediaTelling>('MediaTelling');

  /// The record of [clip], which [controller] plays for now. Where the phase
  /// of [controller] moves on, also with no player mounted, a later telling of
  /// the old phase is news again.
  static MediaTelling of(Object clip, MediaPlaybackController controller) =>
      (_tellings[clip] ??= MediaTelling._()).._follow(controller);

  final _followed = Expando<bool>('MediaTelling._followed');

  MediaPlaybackPhase? _told;

  /// Whether no player has told [phase] yet; it then counts as told.
  bool claim(MediaPlaybackPhase phase) {
    if (phase == _told) return false;
    _told = phase;
    return true;
  }

  /// Forgets what was told once the clip is in another [phase].
  void see(MediaPlaybackPhase phase) {
    if (phase != _told) _told = null;
  }

  void _follow(MediaPlaybackController controller) {
    if (controller.isDisposed || _followed[controller] != null) return;
    _followed[controller] = true;
    controller.addListener(() => see(controller.value.phase));
  }
}
