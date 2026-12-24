import 'dart:typed_data' show Uint8List;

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
typedef MediaViewerPageScroll = Widget Function({
  required int count,
  required double Function(int index) aspectRatioOf,
  required IndexedWidgetBuilder pageBuilder,
});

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
}
