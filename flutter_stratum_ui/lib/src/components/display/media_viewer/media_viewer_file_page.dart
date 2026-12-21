import 'dart:typed_data' show Uint8List;

import 'package:flutter/foundation.dart' show ValueChanged, ValueListenable;
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_type.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_svg_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The page of a file item: a centered spinner while its file loads, then the
/// file's preview.
///
/// Asks [files] for the file once the page shows, never while the strip
/// scrubs past it, and reads the same cached file on every later view. A file
/// that fails to load shows the cannot-preview card with the failure and a
/// Retry button. A ready image or SVG draws inside the zoom; the spinner and
/// the load-failure card stay fixed at 1x, while the card of a file that
/// loaded but does not draw sits in the zoom. An image draws through
/// [imageBuilder], an SVG as a static picture, and every other kind shows the
/// card for now.
class MediaViewerFilePage extends StatefulWidget {
  const new({
    super.key,
    required this.item,
    required this.files,
    required this.imageBuilder,
    this.isScrubbing = false,
    this.zoom,
    this.handOff,
    this.onDoubleTap,
    this.onWheelStep,
    this.cannotPreviewLabel,
    this.retryLabel,
  });

  /// The file item to draw.
  final MediaViewerItem item;

  /// The viewer's cache of loaded files.
  final MediaViewerFileCache files;

  /// Whether the strip is being scrubbed past this page, which loads nothing
  /// until the strip rests.
  final bool isScrubbing;

  /// Draws a ready image file from its bytes, in the box the page fills;
  /// calls `onFailed` for the card when the bytes do not decode.
  final Widget Function(
    BuildContext context,
    Uint8List bytes,
    WidgetBuilder onFailed,
  )
  imageBuilder;

  /// Zooms and pans a ready picture; null holds it at 1x.
  final MediaViewerZoomController? zoom;

  /// The pager a horizontal drag goes to at 1x.
  final MediaViewerHandOff? handOff;

  /// Runs when a double tap on a ready picture zooms it.
  final VoidCallback? onDoubleTap;

  /// Runs once per wheel burst at 1x, with 1 for the next item and -1 for the
  /// previous one.
  final ValueChanged<int>? onWheelStep;

  /// The card's line; null reads the built-in text.
  final String? cannotPreviewLabel;

  /// The Retry button's text; null reads the built-in text.
  final String? retryLabel;

  @override
  State<MediaViewerFilePage> createState() => _MediaViewerFilePageState();
}

class _MediaViewerFilePageState extends State<MediaViewerFilePage> {
  late ValueListenable<MediaViewerFileState> _state = widget.files.stateOf(
    widget.item,
  );

  @override
  void initState() {
    super.initState();
    _loadUnlessScrubbing();
  }

  @override
  void didUpdateWidget(MediaViewerFilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isNew =
        !identical(oldWidget.item, widget.item) ||
        !identical(oldWidget.files, widget.files);
    if (isNew) _state = widget.files.stateOf(widget.item);
    if (isNew || oldWidget.isScrubbing) _loadUnlessScrubbing();
  }

  void _loadUnlessScrubbing() {
    if (!widget.isScrubbing) widget.files.bytesOf(widget.item).ignore();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _state,
    builder: (context, state, _) => switch (state) {
      MediaViewerFileIdle() => _fixed(const SizedBox.shrink()),
      MediaViewerFileLoading(:final progress) => _fixed(
        Center(
          child: StratumSpinner(
            type: progress == null
                ? StratumSpinnerType.indeterminate
                : StratumSpinnerType.progress,
            value: progress,
            themeMode: ThemeMode.dark,
          ),
        ),
      ),
      MediaViewerFileReady(:final bytes) => _preview(bytes),
      MediaViewerFileFailed(:final error) => _fixed(
        _card(error: error, onRetry: () => widget.files.retry(widget.item)),
      ),
    },
  );

  /// Holds [child] at 1x with the paging gestures of a picture.
  Widget _fixed(Widget child) => MediaViewerZoom(
    controller: null,
    handOff: widget.handOff,
    onWheelStep: widget.onWheelStep,
    child: child,
  );

  Widget _zoomed(Widget child) => MediaViewerZoom(
    controller: widget.zoom,
    handOff: widget.handOff,
    onDoubleTap: widget.onDoubleTap,
    onWheelStep: widget.onWheelStep,
    child: SizedBox.expand(child: child),
  );

  Widget _preview(Uint8List bytes) {
    final file = widget.item.file;
    if (file == null) return _fixed(const SizedBox.shrink());
    return switch (previewKindOf(file)) {
      MediaViewerPreviewKind.image => _zoomed(
        widget.imageBuilder(context, bytes, (_) => _card()),
      ),
      MediaViewerPreviewKind.svg => _zoomed(
        MediaViewerSvgPage(
          bytes: bytes,
          file: file,
          cannotPreviewLabel: widget.cannotPreviewLabel,
          retryLabel: widget.retryLabel,
        ),
      ),
      _ => _fixed(_card()),
    };
  }

  Widget _card({Object? error, VoidCallback? onRetry}) {
    final file = widget.item.file;
    if (file == null) return const SizedBox.shrink();
    return MediaViewerCannotPreview(
      file: file,
      error: error,
      onRetry: onRetry,
      cannotPreviewLabel: widget.cannotPreviewLabel,
      retryLabel: widget.retryLabel,
    );
  }
}
