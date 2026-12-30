import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_factory.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_clip_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_viewer_item.freezed.dart';

/// One picture, clip, or file the media viewer shows.
///
/// A widget on the opener's screen wrapped in a `SharedElement` with the same
/// [tag] is the one the viewer enlarges from. [pictureSize] is the real
/// picture's size in logical px, which lets that flight aim at the picture's
/// rect from its first frame.
///
/// A video or audio clip plays from [source], else from [file], with
/// [captionTracks]; an image item has none of these.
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
    MediaSource? source,
    @Default(<MediaCaptionTrack>[]) List<MediaCaptionTrack> captionTracks,
    MediaCaptionTrack? initialCaptionTrack,
  }) = _MediaViewerVideo;

  /// A file item; its [cover] is the picture, and with none it has no picture.
  ///
  /// Only a video or audio file uses [source], [captionTracks], and
  /// [initialCaptionTrack]; any other kind ignores them.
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
    MediaSource? source,
    @Default(<MediaCaptionTrack>[]) List<MediaCaptionTrack> captionTracks,
    MediaCaptionTrack? initialCaptionTrack,
  }) = _MediaViewerFileItem;

  const new _();

  /// Whether the item is a video.
  @internal
  bool get isVideo => switch (this) {
    _MediaViewerImage() => false,
    _MediaViewerVideo() => true,
    _MediaViewerFileItem() => false,
  };

  /// What the item plays as; null for one that is no clip.
  @internal
  MediaClipKind? get clipKind {
    if (isVideo) return MediaClipKind.video;
    if (!isFile) return null;
    return switch (previewKindOf(file!)) {
      MediaViewerPreviewKind.video => MediaClipKind.video,
      MediaViewerPreviewKind.audio => MediaClipKind.audio,
      _ => null,
    };
  }

  /// Whether the item is a clip with something to play, and [factory] is there
  /// to play it.
  @internal
  bool canPlayWith(MediaPlaybackFactory? factory) =>
      factory != null && clipKind != null && (source != null || file != null);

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
  MediaViewerFile? get file => switch (this) {
    _MediaViewerImage(:final file) => file,
    _MediaViewerVideo(:final file) => file,
    _MediaViewerFileItem(:final file) => file,
  };

  /// Where the clip plays from; null plays [file], and an image item has none.
  ///
  /// With both, [file] still serves the actions, such as a download.
  MediaSource? get source => switch (this) {
    _MediaViewerImage() => null,
    _MediaViewerVideo(:final source) => source,
    _MediaViewerFileItem(:final source) => source,
  };

  /// The captions a clip offers; empty offers none, as on an image item.
  List<MediaCaptionTrack> get captionTracks => switch (this) {
    _MediaViewerImage() => const [],
    _MediaViewerVideo(:final captionTracks) => captionTracks,
    _MediaViewerFileItem(:final captionTracks) => captionTracks,
  };

  /// The caption track a clip starts with; null starts it with captions off.
  MediaCaptionTrack? get initialCaptionTrack => switch (this) {
    _MediaViewerImage() => null,
    _MediaViewerVideo(:final initialCaptionTrack) => initialCaptionTrack,
    _MediaViewerFileItem(:final initialCaptionTrack) => initialCaptionTrack,
  };
}
