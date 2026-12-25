import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_player_labels.freezed.dart';

/// Replaces words of the media players; a null word reads the built-in one.
///
/// The built-in words are in English or Thai by the locale. An empty word
/// fails a debug assertion.
@valueModel
abstract class MediaPlayerLabels with _$MediaPlayerLabels {
  const factory({
    String? play,
    String? pause,
    String? replay,
    String? mute,
    String? unmute,
    String? volume,
    String? playbackPosition,

    /// What a screen reader reads as the scrubber's value, from the time
    /// played and the length of the clip.
    String Function(Duration position, Duration duration)? seekReading,
    String? settings,
    String? speed,
    String? normalSpeed,
    String? captions,
    String? captionsOff,
    String? fullScreen,
    String? exitFullScreen,
    String? loading,
    String? retry,
    String? close,
    String? previous,
    String? next,
    String? videoUnavailable,
    String? audioUnavailable,
  }) = _MediaPlayerLabels;
}
