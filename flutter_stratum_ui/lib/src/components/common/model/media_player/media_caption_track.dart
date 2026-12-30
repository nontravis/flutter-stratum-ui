import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_cue.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_caption_track.freezed.dart';

/// The captions of a clip in one language, under the [label] a person picks
/// them by.
@valueModel
abstract class MediaCaptionTrack with _$MediaCaptionTrack {
  const factory({
    required String label,
    required Locale language,
    required List<MediaCaptionCue> cues,
  }) = _MediaCaptionTrack;

  const new _();

  /// The text at [position], or null between two cues.
  ///
  /// Where cues overlap, the one that starts later wins, and of two that
  /// start together, the later one in [cues].
  String? textAt(Duration position) {
    MediaCaptionCue? current;
    for (final cue in cues) {
      final isShown = cue.start <= position && position < cue.end;
      if (!isShown) continue;
      if (current == null || cue.start >= current.start) current = cue;
    }
    return current?.text;
  }
}
