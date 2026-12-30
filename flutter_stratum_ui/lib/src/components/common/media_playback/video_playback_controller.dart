import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';

/// A [MediaPlaybackController] that also has a picture.
abstract class VideoPlaybackController extends MediaPlaybackController {
  new(
    super.source, {
    super.pausesOthers,
    super.captionTrack,
    super.onCaptionChanged,
  });

  /// The picture's size in its own pixels; null until it is known. Set it
  /// before the value that reports the clip ready, since it tells no listener.
  Size? get pictureSize;

  /// Builds the moving picture, which fills the box it is given. The view gets
  /// no pointer: the player takes every press on the picture.
  Widget buildView(BuildContext context);
}
