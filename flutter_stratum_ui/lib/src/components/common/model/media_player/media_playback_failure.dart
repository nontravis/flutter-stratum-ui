import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_playback_failure.freezed.dart';

/// Why a playback controller failed, as far as a player needs to know.
@valueModel
abstract class MediaPlaybackFailure with _$MediaPlaybackFailure {
  const factory({
    /// Whether another load can help; a player offers Retry only then.
    required bool canRetry,
  }) = _MediaPlaybackFailure;
}
