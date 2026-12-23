import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show Uint8List, VoidCallback, kIsWeb;
import 'package:flutter/painting.dart' show Rect, Size;
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_check_stub.dart'
    if (dart.library.io) 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_check.dart';
import 'package:pdfrx/pdfrx.dart';

/// Opens PDF files; a seam for tests.
abstract interface class MediaViewerPdfSource {
  /// Opens [bytes], failing with a [MediaViewerRefusal] when the file is the
  /// cause.
  Future<MediaViewerPdfDocument> open(Uint8List bytes);
}

/// An open PDF file, whose pages count from zero.
abstract interface class MediaViewerPdfDocument {
  /// How many pages the file says it holds, at least one.
  int get pageCount;

  /// The page's width over its height: a guess until [isMeasured], and any
  /// number a file may declare.
  double aspectRatioOf(int index);

  /// Whether [aspectRatioOf] is the page's own.
  bool isMeasured(int index);

  /// Reads the real sizes of the pages at [indices]; never fails.
  Future<void> measure(List<int> indices);

  /// Draws [part] of the page scaled to [full], both in whole pixels.
  MediaViewerPdfDraw draw(int index, {required Size full, required Rect part});

  /// Closes the file, after any draw still running.
  Future<void> close();
}

/// One draw of a page.
class MediaViewerPdfDraw {
  /// Follows a draw that ends in [image] and that [cancel] stops.
  new({required this.image, required this.cancel});

  /// The picture, which the caller disposes; null when the page does not draw
  /// or the draw was cancelled. Never fails.
  final Future<ui.Image?> image;

  /// Stops the draw as soon as the engine can.
  final VoidCallback cancel;
}

/// How long the engine may take over one file or one page.
const Duration kMediaViewerPdfTimeLimit = Duration(seconds: 15);

/// The most pages a file may say it holds. The count alone costs memory and
/// time for each page, and a file of 300 bytes may claim a million.
const int kMediaViewerPdfMaxPages = 200000;

/// Opens files with PDFium, through `pdfrx`.
///
/// PDFium runs off the UI thread, one call at a time for the whole app, and no
/// call can be stopped. A file built to keep it busy would leave every later
/// file waiting, so a call past [kMediaViewerPdfTimeLimit] is given up, and
/// until PDFium is done with it each new call fails at once.
class PdfiumSource implements MediaViewerPdfSource {
  /// Opens files with the app's one PDFium.
  const new();

  static int _opened = 0;

  @override
  Future<MediaViewerPdfDocument> open(Uint8List bytes) async {
    if (kIsWeb) {
      await pdfrxFlutterInitialize();
    } else {
      await PdfrxEntryFunctions.instance.init();
    }
    await checkPdfParts(bytes);
    final PdfDocument document;
    try {
      document = await _engine.run(
        () => PdfDocument.openData(
          bytes,
          // Named, or pdfrx hashes the whole file on the UI thread.
          sourceName: 'media viewer ${_opened++}',
          // Reads the first page only; with no password, a locked file fails.
          useProgressiveLoading: true,
          // Read in one copy: PDFium else asks the UI thread for each piece.
          maxSizeToCacheOnMemory: bytes.length,
        ),
        onLate: (document) => document.dispose().ignore(),
      );
    } on Object catch (error) {
      // An exception or, on the web, an error; the file caused either.
      throw MediaViewerRefusal('the PDF does not open: $error');
    }
    final count = document.pages.length;
    if (count == 0 || count > kMediaViewerPdfMaxPages) {
      document.dispose().ignore();
      throw MediaViewerRefusal('the PDF says it holds $count pages');
    }
    return _PdfiumDocument(document);
  }
}

final _engine = MediaViewerPdfEngine(kMediaViewerPdfTimeLimit);

/// Runs calls into an engine that nothing can stop, and gives up on a late one.
class MediaViewerPdfEngine {
  /// Gives each call [limit].
  new(this.limit);

  /// How long a call may take.
  final Duration limit;

  int _late = 0;
  Future<void> _last = Future.value();

  /// Runs [call] after the calls before it; fails with a [MediaViewerRefusal]
  /// past [limit], and at once while a call given up on still runs. [onLate]
  /// cleans up after a call that ends when nobody waits for it.
  Future<T> run<T>(
    Future<T> Function() call, {
    void Function(T value)? onLate,
  }) async {
    final turn = _last;
    final ended = Completer<void>();
    _last = ended.future;
    await turn;
    try {
      if (_late > 0) {
        throw const MediaViewerRefusal('PDFium is busy with an earlier file');
      }
      return await _limited(call(), onLate);
    } finally {
      ended.complete();
    }
  }

  Future<T> _limited<T>(Future<T> running, void Function(T value)? onLate) =>
      running.timeout(
        limit,
        onTimeout: () {
          _late++;
          running
              .then((value) => onLate?.call(value))
              .whenComplete(() => _late--)
              .ignore();
          throw const MediaViewerRefusal('PDFium took too long');
        },
      );
}

class _PdfiumDocument implements MediaViewerPdfDocument {
  new(this._document);

  final PdfDocument _document;

  /// The pages whose measure failed, which keep the guess.
  final _unmeasurable = <int>{};

  @override
  int get pageCount => _document.pages.length;

  @override
  double aspectRatioOf(int index) {
    final page = _document.pages[index];
    return page.width / page.height;
  }

  @override
  bool isMeasured(int index) =>
      _document.pages[index].isLoaded || _unmeasurable.contains(index);

  @override
  Future<void> measure(List<int> indices) async {
    try {
      await _engine.run(
        () => _document.loadPageMetadata(
          pageNumbers: [for (final index in indices) index + 1],
        ),
      );
    } on Object {
      _unmeasurable.addAll(indices);
    }
  }

  @override
  MediaViewerPdfDraw draw(int index, {required Size full, required Rect part}) {
    final page = _document.pages[index];
    final token = page.createCancellationToken();
    return MediaViewerPdfDraw(
      image: _image(page, token, full, part),
      cancel: token.cancel,
    );
  }

  static Future<ui.Image?> _image(
    PdfPage page,
    PdfPageRenderCancellationToken token,
    Size full,
    Rect part,
  ) async {
    try {
      return await _engine.run(
        () => page.renderForDisplay(
          x: part.left.toInt(),
          y: part.top.toInt(),
          width: part.width.toInt(),
          height: part.height.toInt(),
          fullWidth: full.width,
          fullHeight: full.height,
          cancellationToken: token,
        ),
        onLate: (image) => image?.dispose(),
      );
    } on Object {
      token.cancel();
      return null;
    }
  }

  @override
  Future<void> close() => _document.dispose();
}
