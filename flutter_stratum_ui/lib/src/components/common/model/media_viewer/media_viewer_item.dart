import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_viewer_item.freezed.dart';

/// One picture, clip, or file the media viewer shows.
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
    MediaViewerFile? file,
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
    MediaViewerFile? file,
  }) = _MediaViewerVideo;

  /// A file item; its [cover] is the picture, and with none it has no picture.
  const factory file(
    MediaViewerFile file, {
    ImageProvider? cover,
    ImageProvider? preview,
    String? caption,
    String? title,
    String? subtitle,
    String? semanticLabel,
    Object? tag,
    Size? pictureSize,
  }) = _MediaViewerFileItem;

  const new _();

  /// Whether the item is a video.
  @internal
  bool get isVideo => switch (this) {
    _MediaViewerImage() => false,
    _MediaViewerVideo() => true,
    _MediaViewerFileItem() => false,
  };

  /// Whether the item is a file item.
  @internal
  bool get isFile => switch (this) {
    _MediaViewerImage() => false,
    _MediaViewerVideo() => false,
    _MediaViewerFileItem() => true,
  };

  /// The image, the video's poster, or a file item's cover; null for a file
  /// item with no cover.
  @internal
  ImageProvider? get picture => switch (this) {
    _MediaViewerImage(:final image) => image,
    _MediaViewerVideo(:final poster) => poster,
    _MediaViewerFileItem(:final cover) => cover,
  };

  /// The file the item carries; null for an image or a video with none.
  @override
  @internal
  MediaViewerFile? get file => switch (this) {
    _MediaViewerImage(:final file) => file,
    _MediaViewerVideo(:final file) => file,
    _MediaViewerFileItem(:final file) => file,
  };
}
