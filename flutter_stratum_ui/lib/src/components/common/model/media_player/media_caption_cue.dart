import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_caption_cue.freezed.dart';

/// One timed text of a caption track, shown from [start] until just before
/// [end].
@valueModel
abstract class MediaCaptionCue with _$MediaCaptionCue {
  const factory({
    required Duration start,
    required Duration end,
    required String text,
  }) = _MediaCaptionCue;
}
