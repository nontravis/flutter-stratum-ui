import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/src/audio_file_controller.dart';
import 'package:flutter_stratum_ui_media/src/video_file_controller.dart';

/// Makes this package's controllers for a widget that takes its playback from
/// the app, such as the media viewer: `MediaFilePlaybackFactory()`.
class MediaFilePlaybackFactory implements MediaPlaybackFactory {
  const new();

  @override
  VideoPlaybackController createVideo(MediaSource source) =>
      VideoFileController(source);

  @override
  MediaPlaybackController createAudio(MediaSource source) =>
      AudioFileController(source);
}
