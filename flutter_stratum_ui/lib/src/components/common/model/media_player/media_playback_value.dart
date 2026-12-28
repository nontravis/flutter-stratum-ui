import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_playback_value.freezed.dart';

/// The state of a playback controller, which every player built on it reads.
@valueModel
abstract class MediaPlaybackValue with _$MediaPlaybackValue {
  const factory({
    @Default(MediaPlaybackPhase.idle) MediaPlaybackPhase phase,

    /// Whether the clip was asked to play: true from the call of `play` on,
    /// also while it loads or buffers, and false at a pause, a refused play,
    /// an end, and a failure.
    @Default(false) bool isPlaying,

    /// Whether playback waits for more of the clip.
    @Default(false) bool isBuffering,

    /// Whether the clip played to its end; [position] may be back at zero.
    @Default(false) bool isEnded,
    @Default(Duration.zero) Duration position,

    /// The length of the clip; null while it is not known, and always while
    /// [isLive].
    Duration? duration,

    /// Whether the clip is a live stream, which takes no seek and ends only
    /// where the engine says so.
    @Default(false) bool isLive,

    /// From 0 to 1, kept while [isMuted].
    @Default(1) double volume,
    @Default(false) bool isMuted,

    /// The playback rate, where 1 is the normal speed.
    @Default(1) double speed,

    /// The captions that are on; null when they are off.
    MediaCaptionTrack? captionTrack,

    /// Set while [phase] is [MediaPlaybackPhase.failed], else null.
    MediaPlaybackFailure? failure,
  }) = _MediaPlaybackValue;

  const new _();

  /// The caption text at [position]; null when none shows.
  String? get caption => captionTrack?.textAt(position);
}
