import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';

/// Makes the controllers that play clips, for a widget that takes its
/// playback from the app, such as the media viewer.
///
/// Each call returns a new controller for [MediaSource]; the widget that asked
/// disposes of it. Implement it to bring an engine of your own.
abstract interface class MediaPlaybackFactory {
  /// A controller for the video clip at [source].
  VideoPlaybackController createVideo(MediaSource source);

  /// A controller for the audio clip at [source].
  MediaPlaybackController createAudio(MediaSource source);
}
