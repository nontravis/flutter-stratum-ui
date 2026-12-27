import 'dart:typed_data' show Uint8List;
import 'dart:ui' as ui show Image;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';

/// Shows files of a kind the media viewer cannot preview itself, such as a PDF.
///
/// List it in the viewer's `previewers`. The viewer asks the first one that
/// can preview the kind, and none for an image, a text, a video, or an audio
/// file, which it handles alone. When [canPreview] or [build] throws, the
/// viewer reports the error through [FlutterError.reportError] and shows the
/// cannot-preview card.
abstract class MediaViewerPreviewer {
  /// Creates a previewer.
  const new();

  /// Whether this previewer shows files of [kind].
  bool canPreview(MediaViewerPreviewKind kind);

  /// Builds the preview of a loaded file, from the parts [request] offers.
  ///
  /// Runs again whenever the page changes, so keep the opened file in a state.
  Widget build(BuildContext context, MediaViewerPreviewRequest request);
}

/// Builds the viewer's own scroll of [count] pages, each named for a screen
/// reader, with the viewer's zoom, keys, scrollbar, and drag to close.
///
/// Only the pages near the screen build. [aspectRatioOf] gives a page's width
/// over its height, held between 1:5 and 20:1; [pageBuilder] fills that box.
///
/// [ready] ends when the first page has drawn, or cannot. Until then the pages
/// are laid out but never painted, under the item's `preview` and the loading
/// look, so do not end it from a painter. Null shows them at once, and so does
/// an error in it, reported once as silent.
typedef MediaViewerPageScroll = Widget Function({
  required int count,
  required double Function(int index) aspectRatioOf,
  required IndexedWidgetBuilder pageBuilder,
  Future<void>? ready,
});

/// Draws a small picture of a file for its thumbnail, large enough to cover
/// [box], which is in device pixels; null when there is none.
///
/// Return a picture of its own on each call, since the viewer disposes it. A
/// draw that throws leaves the thumbnail as it is, unreported.
typedef MediaViewerThumbnailDraw = Future<ui.Image?> Function(Size box);

/// The loaded file a [MediaViewerPreviewer] shows, and the viewer's parts it
/// builds with.
final class MediaViewerPreviewRequest {
  /// Creates the request the viewer hands a previewer.
  const new({
    required this.bytes,
    required this.file,
    required this.isInView,
    required this.view,
    required this.pageLabel,
    required this.pages,
    required this.loading,
    required this.cannotPreview,
    this.offerThumbnail = _offerNothing,
  });

  /// The file's bytes; do not change them.
  final Uint8List bytes;

  /// The file, with its name and type.
  final MediaViewerFile file;

  /// Whether the item is the one in view, not a neighbor kept ready beside it.
  final bool isInView;

  /// Notifies while the pages scroll, pan, or zoom.
  final Listenable view;

  /// Names a page from its one-based number and the page count.
  final String Function(int page, int count) pageLabel;

  /// Builds the scroll of pages.
  final MediaViewerPageScroll pages;

  /// Builds the viewer's loading look.
  final Widget Function() loading;

  /// Builds the cannot-preview card, which never shows the error.
  ///
  /// The viewer reports the error once for the file, as silent, through
  /// [FlutterError.reportError], so do not report it yourself.
  final Widget Function(Object error) cannotPreview;

  /// Offers the viewer a small picture for the file's thumbnail; optional.
  ///
  /// The viewer runs the draw later while the page is mounted, again if the
  /// screen needs a larger picture, and keeps the picture until it closes. With
  /// no offer the thumbnail keeps the item's `preview`, else its file mark.
  final ValueChanged<MediaViewerThumbnailDraw> offerThumbnail;

  static void _offerNothing(MediaViewerThumbnailDraw draw) {}
}
