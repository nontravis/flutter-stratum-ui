import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_viewer_item.freezed.dart';

/// One picture or clip the media viewer shows.
///
/// A widget on the opener's screen wrapped in a `SharedElement` with the same
/// [tag] is the one the viewer enlarges from. [pictureSize] is the real
/// picture's size in logical px, which lets that flight aim at the picture's
/// rect from its first frame.
@valueModel
sealed class MediaViewerItem with _$MediaViewerItem {
  /// An image item; [image] is its picture.
  const factory image(
    ImageProvider image, {
    ImageProvider? preview,
    String? caption,
    String? title,
    String? subtitle,
    String? semanticLabel,
    Object? tag,
    Size? pictureSize,
  }) = _MediaViewerImage;

  /// A video item; the viewer shows its [poster].
  const factory video(
    ImageProvider poster, {
    ImageProvider? preview,
    String? caption,
    String? title,
    String? subtitle,
    String? semanticLabel,
    Object? tag,
    Size? pictureSize,
  }) = _MediaViewerVideo;

  const new _();

  /// Whether the item is a video.
  @internal
  bool get isVideo => switch (this) {
    _MediaViewerImage() => false,
    _MediaViewerVideo() => true,
  };

  /// The image, or the video's poster.
  @internal
  ImageProvider get picture => switch (this) {
    _MediaViewerImage(:final image) => image,
    _MediaViewerVideo(:final poster) => poster,
  };
}
