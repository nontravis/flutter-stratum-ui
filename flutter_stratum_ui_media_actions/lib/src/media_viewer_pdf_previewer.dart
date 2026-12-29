import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui show Image;

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_page.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_pixels.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_source.dart';

/// Shows a PDF file inside the media viewer, one page under the other.
///
/// List it in the viewer's `previewers`. It draws the pages with PDFium and
/// runs nothing a file holds: no script, no form action, and no link. A file
/// that is locked with a password, broken, or without a page shows the
/// viewer's cannot-preview card.
class MediaViewerPdfPreviewer extends MediaViewerPreviewer {
  /// Creates the previewer.
  const new() : this.withSource(const PdfiumSource());

  /// Reads files from [source] and shares [pixels] between their pages.
  @visibleForTesting
  const new withSource(this.source, {this.pixels});

  /// Opens the files.
  @visibleForTesting
  final MediaViewerPdfSource source;

  /// The pixels the pages share; null for the app's one share.
  @visibleForTesting
  final MediaViewerPdfPixels? pixels;

  @override
  bool canPreview(MediaViewerPreviewKind kind) =>
      kind == MediaViewerPreviewKind.pdf;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      _PdfPreview(
        request: request,
        source: source,
        pixels: pixels ?? MediaViewerPdfPixels.shared,
      );
}

/// How many times as long as wide, or as wide as long, a page's small picture
/// may be, since a file may declare any size.
const double _thumbnailStretch = 100;

/// Draws the first page of [document] at the size that covers [box], and of it
/// only the middle that a thumbnail can show.
MediaViewerPdfDraw _drawCovering(MediaViewerPdfDocument document, Size box) {
  final ratio = document.aspectRatioOf(0);
  final shape = ratio.isNaN
      ? 1.0
      : clampDouble(ratio, 1 / _thumbnailStretch, _thumbnailStretch);
  final width = math.max(box.width, box.height * shape).ceilToDouble();
  final full = Size(width, (width / shape).ceilToDouble());
  // The narrowest thumbnail is half as wide as [box], so it shows no more of a
  // tall page than two boxes.
  final shown = Size(
    math.min(full.width, box.width.ceilToDouble()),
    math.min(full.height, (box.height * 2).ceilToDouble()),
  );
  final start = Offset(
    ((full.width - shown.width) / 2).floorToDouble(),
    ((full.height - shown.height) / 2).floorToDouble(),
  );
  return document.draw(0, full: full, part: start & shown);
}

/// The pages measured at once, and how near its end one counts as near.
const int _measureRun = 16;
const int _measureAhead = 4;

class _PdfPreview extends StatefulWidget {
  const new({
    required this.request,
    required this.source,
    required this.pixels,
  });

  final MediaViewerPreviewRequest request;
  final MediaViewerPdfSource source;
  final MediaViewerPdfPixels pixels;

  @override
  State<_PdfPreview> createState() => _PdfPreviewState();
}

class _PdfPreviewState extends State<_PdfPreview> {
  MediaViewerPdfOpening? _opening;
  MediaViewerPdfDocument? _document;
  Object? _error;
  MediaViewerPdfDraw? _thumbnail;

  /// Ends once the first page has drawn, or cannot.
  final _firstDrawn = Completer<void>();

  /// The runs of [_measureRun] pages asked for.
  final _measured = <int>{};

  @override
  void initState() {
    super.initState();
    _openInView();
  }

  @override
  void didUpdateWidget(_PdfPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    _openInView();
  }

  @override
  void dispose() {
    _opening?.cancel();
    _thumbnail?.cancel();
    _document?.close().ignore();
    super.dispose();
  }

  /// Opens the file while its item is in view, so a neighbor nobody looks at
  /// never keeps the PDF engine.
  void _openInView() {
    if (_document != null || _error != null) return;
    if (!widget.request.isInView) {
      _opening?.cancel();
      _opening = null;
    } else if (_opening == null) {
      final opening = _opening = widget.source.open(widget.request.bytes);
      unawaited(_show(opening));
    }
  }

  Future<void> _show(MediaViewerPdfOpening opening) async {
    bool isWanted() => mounted && identical(_opening, opening);
    try {
      final document = await opening.document;
      if (isWanted()) {
        setState(() => _document = document);
      } else {
        await document.close();
      }
    } on Object catch (error) {
      // An open that was stopped fails nobody.
      if (isWanted()) _fail(error);
    }
  }

  /// Draws the first page of the open file to cover [box]; null once the page
  /// has gone, whose file is closed.
  Future<ui.Image?> _drawThumbnail(Size box) async {
    await _document?.measure(const [0]);
    final document = _document;
    if (!mounted || document == null) return null;
    final draw = _thumbnail = _drawCovering(document, box);
    return draw.image;
  }

  void _endFirst() {
    if (!_firstDrawn.isCompleted) _firstDrawn.complete();
  }

  void _fail(Object error) {
    if (mounted) setState(() => _error = error);
  }

  /// Measures the pages around [index] before they reach the screen, so a page
  /// seldom changes size in sight.
  void _measureAround(MediaViewerPdfDocument document, int index) {
    for (final near in [index - _measureAhead, index + _measureAhead]) {
      final run = near.clamp(0, document.pageCount - 1) ~/ _measureRun;
      if (_measured.add(run)) unawaited(_measure(document, run));
    }
  }

  Future<void> _measure(MediaViewerPdfDocument document, int run) async {
    final first = run * _measureRun;
    await document.measure([
      for (
        var index = first;
        index < first + _measureRun && index < document.pageCount;
        index++
      )
        index,
    ]);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    if (_error case final error?) return request.cannotPreview(error);
    final document = _document;
    if (document == null) return request.loading();
    final count = document.pageCount;
    return request.pages(
      count: count,
      aspectRatioOf: document.aspectRatioOf,
      pageBuilder: (context, index) {
        _measureAround(document, index);
        return MediaViewerPdfPage(
          document: document,
          index: index,
          isInView: request.isInView,
          view: request.view,
          label: request.pageLabel(index + 1, count),
          pixels: widget.pixels,
          // Drawn first, the thumbnail would take the time limit that sends a
          // page the engine cannot finish to the card.
          onDrawn: () {
            if (index != 0) return;
            _endFirst();
            request.offerThumbnail(_drawThumbnail);
          },
          // A file whose first page does not draw has nothing to show.
          onFailed: () {
            if (index != 0) return;
            _endFirst();
            _fail(StateError('The first page does not draw.'));
          },
        );
      },
      ready: _firstDrawn.future,
    );
  }
}
