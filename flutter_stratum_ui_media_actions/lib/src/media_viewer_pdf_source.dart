import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show Uint8List, VoidCallback, kIsWeb, visibleForTesting;
import 'package:flutter/painting.dart' show Rect, Size;
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_check_stub.dart'
    if (dart.library.io) 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_check.dart';
import 'package:pdfrx/pdfrx.dart';

/// Opens PDF files; a seam for tests.
abstract interface class MediaViewerPdfSource {
  /// Opens [bytes].
  MediaViewerPdfOpening open(Uint8List bytes);
}

/// One open of a file.
class MediaViewerPdfOpening {
  /// Follows an open that ends in [document] and that [cancel] stops.
  new({required this.document, required this.cancel});

  /// The open file, which the caller closes, even after [cancel]. Fails with a
  /// [MediaViewerRefusal] when the file is the cause or the open was stopped.
  final Future<MediaViewerPdfDocument> document;

  /// Stops the open as soon as the engine can.
  final VoidCallback cancel;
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

  /// Draws [part] of the page scaled to [full], both in whole pixels, once the
  /// engine is free.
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

/// How long the check and the engine may take over one file, and the engine
/// over one page.
const Duration kMediaViewerPdfTimeLimit = Duration(seconds: 15);

/// The most pages a file may say it holds. The count alone costs memory and
/// time for each page, and a file of 300 bytes may claim a million.
const int kMediaViewerPdfMaxPages = 200000;

/// Opens files with PDFium, through `pdfrx`.
///
/// PDFium runs off the UI thread, one call at a time for the whole app, and no
/// call can be stopped. A file built to keep it busy would leave every later
/// file waiting, so a call past [kMediaViewerPdfTimeLimit] is given up, and
/// until PDFium is done with it each new file fails at once and each page of an
/// open one waits.
class PdfiumSource implements MediaViewerPdfSource {
  /// Opens files with the app's one PDFium.
  const new() : this.withParts();

  /// Runs its calls through [engine] and looks at each file with [check].
  @visibleForTesting
  const new withParts({this.engine, this.check = checkPdfParts});

  /// Runs the calls into PDFium; null for the app's one.
  @visibleForTesting
  final MediaViewerPdfEngine? engine;

  /// Refuses a file before PDFium reads it, until `stopped` completes.
  @visibleForTesting
  final Future<void> Function(Uint8List bytes, {required Future<void> stopped})
  check;

  static int _opened = 0;

  @override
  MediaViewerPdfOpening open(Uint8List bytes) {
    final stop = Completer<void>();
    return MediaViewerPdfOpening(
      document: _open(bytes, stop),
      cancel: () => _complete(stop),
    );
  }

  Future<MediaViewerPdfDocument> _open(
    Uint8List bytes,
    Completer<void> stop,
  ) async {
    if (kIsWeb) {
      await pdfrxFlutterInitialize();
    } else {
      await PdfrxEntryFunctions.instance.init();
    }
    final engine = this.engine ?? _engine;
    final PdfDocument document;
    try {
      // The check takes the engine's turn, so two never run side by side.
      document = await engine.run(
        () => _read(bytes, stop),
        onLate: (document) => document.dispose().ignore(),
      );
    } on Object catch (error) {
      _complete(stop);
      // An exception or, on the web, an error; the file caused either.
      throw MediaViewerRefusal('the PDF does not open: $error');
    }
    final count = document.pages.length;
    if (count == 0 || count > kMediaViewerPdfMaxPages) {
      document.dispose().ignore();
      throw MediaViewerRefusal('the PDF says it holds $count pages');
    }
    return _PdfiumDocument(document, engine);
  }

  Future<PdfDocument> _read(Uint8List bytes, Completer<void> stop) async {
    if (!stop.isCompleted) await check(bytes, stopped: stop.future);
    if (stop.isCompleted) {
      throw const MediaViewerRefusal('the open was stopped');
    }
    return PdfDocument.openData(
      bytes,
      // Named, or pdfrx hashes the whole file on the UI thread.
      sourceName: 'media viewer ${_opened++}',
      // Reads the first page only; with no password, a locked file fails.
      useProgressiveLoading: true,
      // Read in one copy: PDFium else asks the UI thread for each piece.
      maxSizeToCacheOnMemory: bytes.length,
    );
  }
}

void _complete(Completer<void> completer) {
  if (!completer.isCompleted) completer.complete();
}

final _engine = MediaViewerPdfEngine(kMediaViewerPdfTimeLimit);

/// The engine still runs a call given up on, so it took no new one.
class MediaViewerPdfBusy implements Exception {
  /// Creates the failure of a call that did not start.
  const new();

  @override
  String toString() => 'PDFium is busy with an earlier file';
}

/// Runs calls into an engine that nothing can stop, and gives up on a late one.
class MediaViewerPdfEngine {
  /// Gives each call [limit].
  new(this.limit);

  /// How long a call may take.
  final Duration limit;

  /// Completes when the call given up on ends; null when none runs.
  Completer<void>? _busy;

  /// Completes when the calls queued so far end; null when none waits or runs.
  /// A finished one is dropped: a later wait on it would run in the zone that
  /// made it, which may have ended, as a test's fake time does.
  Future<void>? _last;

  /// Runs [call] after the calls before it; fails with a [MediaViewerRefusal]
  /// past [limit], and at once with a [MediaViewerPdfBusy] while a call given
  /// up on still runs. [onLate] cleans up after a call that ends when nobody
  /// waits for it.
  Future<T> run<T>(
    Future<T> Function() call, {
    void Function(T value)? onLate,
  }) async {
    final turn = _last;
    final ended = Completer<void>();
    _last = ended.future;
    if (turn != null) await turn;
    try {
      if (_busy != null) throw const MediaViewerPdfBusy();
      return await _limited(call(), onLate);
    } finally {
      if (identical(_last, ended.future)) _last = null;
      ended.complete();
    }
  }

  /// Runs [call] as [run] does, but waits while the engine is busy; returns
  /// null when [cancelled] completes before the engine is free.
  Future<T?> runOnceFree<T>(
    Future<T?> Function() call, {
    required Future<void> cancelled,
    void Function(T? value)? onLate,
  }) async {
    var isCancelled = false;
    cancelled.then((_) => isCancelled = true).ignore();
    while (true) {
      if (_busy case final busy?) await Future.any([busy.future, cancelled]);
      if (isCancelled) return null;
      try {
        return await run(call, onLate: onLate);
      } on MediaViewerPdfBusy {
        // An earlier call ran late while this one waited its turn.
      }
    }
  }

  Future<T> _limited<T>(Future<T> running, void Function(T value)? onLate) =>
      running.timeout(
        limit,
        onTimeout: () {
          final busy = _busy = Completer<void>();
          running.then((value) => onLate?.call(value)).whenComplete(() {
            _busy = null;
            busy.complete();
          }).ignore();
          throw const MediaViewerRefusal('PDFium took too long');
        },
      );
}

class _PdfiumDocument implements MediaViewerPdfDocument {
  new(this._document, this._engine);

  final PdfDocument _document;
  final MediaViewerPdfEngine _engine;
  final _closed = Completer<void>();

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
      await _engine.runOnceFree<void>(
        () => _document.loadPageMetadata(
          pageNumbers: [for (final index in indices) index + 1],
        ),
        cancelled: _closed.future,
      );
    } on Object {
      _unmeasurable.addAll(indices);
    }
  }

  @override
  MediaViewerPdfDraw draw(int index, {required Size full, required Rect part}) {
    final page = _document.pages[index];
    final token = page.createCancellationToken();
    final cancelled = Completer<void>();
    return MediaViewerPdfDraw(
      image: _image(page, token, cancelled.future, full, part),
      cancel: () {
        token.cancel();
        _complete(cancelled);
      },
    );
  }

  Future<ui.Image?> _image(
    PdfPage page,
    PdfPageRenderCancellationToken token,
    Future<void> cancelled,
    Size full,
    Rect part,
  ) async {
    try {
      return await _engine.runOnceFree(
        () => page.renderForDisplay(
          x: part.left.toInt(),
          y: part.top.toInt(),
          width: part.width.toInt(),
          height: part.height.toInt(),
          fullWidth: full.width,
          fullHeight: full.height,
          cancellationToken: token,
        ),
        cancelled: cancelled,
        onLate: (image) => image?.dispose(),
      );
    } on Object {
      token.cancel();
      return null;
    }
  }

  @override
  Future<void> close() {
    _complete(_closed);
    return _document.dispose();
  }
}
