import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_turn.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_volume.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';

/// Plays one [source] for every media player built on it.
///
/// Extend it over an engine of your own, and set [value] as that reports.
/// Open the engine at the first [load] or [play]. Release it in [dispose], and
/// when an `await` ends after that. A command does nothing after [dispose],
/// and its future always ends without a throw: a failure goes into [value].
/// Set [canSetVolume] before the value that reports the clip ready, or call
/// [notifyListeners] when it changes later.
abstract class MediaPlaybackController extends ChangeNotifier
    implements ValueListenable<MediaPlaybackValue> {
  /// Captions start on [captionTrack], or off with none. A [source] marked live
  /// gives a value that reads so from the start.
  new(
    this.source, {
    this.pausesOthers = true,
    MediaCaptionTrack? captionTrack,
    this.onCaptionChanged,
  }) : _value = MediaPlaybackValue(
         captionTrack: captionTrack,
         isLive: _isLiveSource(source),
       ),
       _lastCaptionTrack = captionTrack;

  // MARK: - Properties

  final MediaSource source;

  /// Whether a start pauses every other playing controller, and another start
  /// pauses this one. A muted video takes no part either way.
  final bool pausesOthers;

  /// Runs on each change of the caption choice, with null for captions off.
  final ValueChanged<MediaCaptionTrack?>? onCaptionChanged;

  MediaPlaybackValue _value;
  bool _isDisposed = false;
  bool _wasPlayAsked = false;
  bool _hasPlayed = false;
  MediaCaptionTrack? _lastCaptionTrack;
  bool _isTellingLater = false;

  @override
  MediaPlaybackValue get value => _value;

  /// Tells the listeners when [next] differs. It keeps the caption choice,
  /// which only [setCaption] changes, and the live mark of [source]; a live
  /// value holds no length. It drops a value set after [dispose].
  ///
  /// A value set during a build, as by a `play` in `initState`, holds at once,
  /// and the listeners hear it at the end of the frame, since they may not
  /// rebuild before.
  @protected
  set value(MediaPlaybackValue next) {
    if (_isDisposed) return;
    assert(
      !next.isPlaying ||
          !(next.isEnded || next.phase == MediaPlaybackPhase.failed),
      'A clip that failed or ended is not playing. When it stops, set '
      'isPlaying to false; when it plays again, clear isEnded and leave the '
      'failed phase in the same value.',
    );
    final isLive = next.isLive || _isLiveSource(source);
    _change(
      next.copyWith(
        captionTrack: _value.captionTrack,
        isLive: isLive,
        duration: isLive ? null : next.duration,
      ),
    );
  }

  /// Whether the platform lets [setVolume] change the volume. A change tells no
  /// listener by itself, so one that comes after the clip reads ready calls
  /// [notifyListeners].
  bool get canSetVolume;

  /// True from the call of [dispose] on.
  bool get isDisposed => _isDisposed;

  /// Whether a play was ever asked, also one that was refused or paused
  /// since; a caption shows only from then on.
  @internal
  bool get wasPlayAsked => _wasPlayAsked;

  /// Whether the clip has moved past its start or ended, kept through a load
  /// and a retry; a play that was refused or cancelled there does not count.
  @internal
  bool get hasPlayed => _hasPlayed;

  /// The caption track that was on last, or null when none ever was.
  @internal
  MediaCaptionTrack? get lastCaptionTrack => _lastCaptionTrack;

  // MARK: - Commands

  /// Opens the engine and loads the clip; after a failure, tries again.
  Future<void> load();

  /// Starts playback, from the beginning after the end, and loads the clip
  /// first when none is loaded.
  ///
  /// Set the value to playing at once, before the load; in that same value,
  /// clear `isEnded`, and leave the failed phase for the loading one. When the
  /// platform refuses, set it back to not playing.
  Future<void> play();

  /// Pauses playback, and cancels a [play] that still waits for its load.
  ///
  /// Set the value to not playing at once, and ignore what the engine still
  /// reports of playing, or this controller takes the turn back from the one
  /// that paused it.
  Future<void> pause();

  /// Moves to [position]; after the end, the clip stays paused there. It does
  /// nothing on a live clip.
  ///
  /// Set the value to the new position at once, and ignore the older positions
  /// the engine still reports.
  ///
  /// Keep a seek, a volume, a mute, or a speed sent before the load, and
  /// apply it once the engine opens and before it plays.
  Future<void> seek(Duration position);

  /// Sets the volume, from 0 to 1.
  ///
  /// Set the value to the new volume at once, as [seek] does; a volume the
  /// engine reports later can become the one that unmuting brings back.
  Future<void> setVolume(double volume);

  Future<void> setMuted(bool isMuted);

  /// Sets the playback rate, where 1 is the normal speed.
  Future<void> setSpeed(double speed);

  /// Turns [track] on, or captions off with null.
  void setCaption(MediaCaptionTrack? track) {
    if (_isDisposed || track == _value.captionTrack) return;
    _lastCaptionTrack = track ?? _lastCaptionTrack;
    _change(_value.copyWith(captionTrack: track));
    onCaptionChanged?.call(track);
  }

  /// Undoes a replay: stops the clip, and leaves it ended again. A [seek]
  /// clears the end, which this then sets back.
  @internal
  void returnToEnd() {
    final duration = value.duration;
    unawaited(pause());
    if (duration != null) unawaited(seek(duration));
    if (_isDisposed) return;
    value = value.copyWith(
      isPlaying: false,
      isEnded: true,
      position: duration ?? value.position,
    );
  }

  // MARK: - Lifecycle

  /// Tells the listeners once more, with [isDisposed] true, then ends; a
  /// second call does nothing.
  ///
  /// Override it to release the engine, and return first when [isDisposed],
  /// or a second call releases the engine twice.
  ///
  /// During a build, the listeners hear it at the end of the frame, since
  /// they may not rebuild before.
  @override
  void dispose() {
    if (_isDisposed) return;
    void end() {
      notifyListeners();
      super.dispose();
    }

    _isDisposed = true;
    _value = _value.copyWith(isPlaying: false, isBuffering: false);
    MediaPlaybackTurn.leave(this);
    if (_isFrameBuilding) {
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => end(),
        debugLabel: 'MediaPlaybackController.dispose',
      );
    } else {
      end();
    }
  }

  // MARK: - Private Methods

  void _change(MediaPlaybackValue next) {
    _wasPlayAsked = _wasPlayAsked || next.isPlaying;
    _hasPlayed = _hasPlayed || next.isEnded || next.position > Duration.zero;
    if (next == _value) return;
    _value = next;
    MediaVolume.note(this);
    MediaPlaybackTurn.update(this);
    // A listener of the controller this one paused may have disposed it.
    if (_isDisposed) return;
    _tell();
  }

  void _tell() {
    if (!_isFrameBuilding) return notifyListeners();
    if (_isTellingLater) return;
    _isTellingLater = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _isTellingLater = false;
      // A dispose tells them itself.
      if (!_isDisposed) notifyListeners();
    }, debugLabel: 'MediaPlaybackController.value');
  }

  static bool _isLiveSource(MediaSource source) =>
      source is MediaNetworkSource && source.isLive;

  static bool get _isFrameBuilding {
    try {
      return SchedulerBinding.instance.schedulerPhase ==
          SchedulerPhase.persistentCallbacks;
    } on Object {
      // The getter throws with no binding, where no frame can be building,
      // and Flutter has no release-mode check for one.
      return false;
    }
  }
}
