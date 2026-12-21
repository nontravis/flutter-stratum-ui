import 'dart:typed_data' show Uint8List;

import 'package:flutter/foundation.dart' show ValueListenable;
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
/// Retry button. An image draws decoded no larger than the zoom range needs,
/// an SVG draws as a static picture, and every other kind shows the card for
/// now.
class MediaViewerFilePage extends StatefulWidget {
  const new({
    super.key,
    required this.item,
    required this.files,
    this.isScrubbing = false,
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
      MediaViewerFileIdle() => const SizedBox.shrink(),
      MediaViewerFileLoading(:final progress) => Center(
        child: StratumSpinner(
          type: progress == null
              ? StratumSpinnerType.indeterminate
              : StratumSpinnerType.progress,
          value: progress,
          themeMode: ThemeMode.dark,
        ),
      ),
      MediaViewerFileReady(:final bytes) => _preview(bytes),
      MediaViewerFileFailed(:final error) => _card(
        error: error,
        onRetry: () => widget.files.retry(widget.item),
      ),
    },
  );

  Widget _preview(Uint8List bytes) {
    final file = widget.item.file;
    if (file == null) return const SizedBox.shrink();
    return switch (previewKindOf(file)) {
      MediaViewerPreviewKind.image => SizedBox.expand(
        child: Image(
          image: mediaViewerDetailImage(context, MemoryImage(bytes)),
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => _card(),
        ),
      ),
      MediaViewerPreviewKind.svg => SizedBox.expand(
        child: MediaViewerSvgPage(
          bytes: bytes,
          file: file,
          cannotPreviewLabel: widget.cannotPreviewLabel,
          retryLabel: widget.retryLabel,
        ),
      ),
      _ => _card(),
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
