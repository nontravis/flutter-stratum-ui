import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_clipboard_stub.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_clipboard_web.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';
import 'package:pasteboard/pasteboard.dart';

/// The largest picture Android copies. The plugin encodes it again on the Java
/// heap, where running out of memory ends the app.
const int _maxAndroidPixels = 16 * 1000 * 1000;

/// The longest text file Copy takes, in bytes. Android hands the clipboard
/// over in one message of about 1 MiB, and drops a larger one without an error.
const int _maxAndroidTextBytes = 256 * 1024;

/// The longest text file Copy takes elsewhere, in bytes: the whole text is held
/// several times over while it is copied.
const int _maxTextBytes = 8 * 1024 * 1024;

/// Copies the item's file to the clipboard: a picture as a picture, a text
/// file as text. It hides for every other kind and on Linux.
class MediaViewerCopyAction extends MediaViewerReadyAction {
  /// Creates the Copy action; [writeImage] replaces the plugin call that puts
  /// a picture on the clipboard, and [writeWebImage] the browser's own.
  const new({
    super.label,
    Future<void> Function(Uint8List bytes)? writeImage,
    Future<void> Function(Future<Uint8List> png)? writeWebImage,
    this.platform = const MediaViewerPlatform(),
  }) : _writeImage = writeImage,
       _writeWebImage = writeWebImage;

  final Future<void> Function(Uint8List bytes)? _writeImage;
  final Future<void> Function(Future<Uint8List> png)? _writeWebImage;

  /// The platform that decides whether Copy shows and how it copies.
  final MediaViewerPlatform platform;

  @override
  MediaViewerReadyRole get role => MediaViewerReadyRole.copy;

  @override
  IconData get icon => PhosphorIconsRegular.copy;

  @override
  String builtInLabel(StratumLabels labels) => labels.mediaViewerCopy;

  @override
  String successText(StratumLabels labels) => labels.mediaViewerCopied;

  @override
  bool canRun(MediaViewerItem item) {
    if (!platform.isWeb && platform.targetPlatform == TargetPlatform.linux) {
      return false;
    }
    final file = item.file;
    if (file == null) return false;
    final kind = previewKindOf(file);
    return kind == MediaViewerPreviewKind.image ||
        kind == MediaViewerPreviewKind.text;
  }

  @override
  Future<MediaViewerActionOutcome> run(MediaViewerActionRun run) async {
    final file = run.item.file;
    if (file == null) {
      return MediaViewerActionOutcome.failed(
        StateError('The item carries no file to copy.'),
      );
    }
    Object? loaderError;
    Future<Uint8List> read() async {
      try {
        return await run.file();
      } on Object catch (error) {
        loaderError = error;
        rethrow;
      }
    }

    try {
      await _copy(file, read);
      return const MediaViewerActionOutcome.done();
    } on Object catch (error, stack) {
      reportActionError(
        error,
        stack,
        action: 'Copy',
        isExpected: identical(error, loaderError),
      );
      return MediaViewerActionOutcome.failed(error);
    }
  }

  /// Nothing is awaited before the browser's write, which must start while
  /// the press is being handled.
  Future<void> _copy(
    MediaViewerFile file,
    Future<Uint8List> Function() read,
  ) async {
    if (previewKindOf(file) == MediaViewerPreviewKind.text) {
      return _copyText(file.byteSize, read);
    }
    // Only a picture the engine has decoded reaches a clipboard, as PNG: a
    // broken one would otherwise empty it and still report success.
    final png = _readPicture(read);
    if (platform.isWeb) {
      final write = _writeWebImage ?? writePictureToBrowserClipboard;
      return write(png);
    }
    await (_writeImage ?? Pasteboard.writeImage)(await png);
  }

  Future<void> _copyText(
    int? byteSize,
    Future<Uint8List> Function() read,
  ) async {
    final maxBytes = _isAndroidApp ? _maxAndroidTextBytes : _maxTextBytes;
    void check(int length) {
      if (length > maxBytes) {
        throw const MediaViewerRefusal('The text is too long to copy.');
      }
    }

    // A known size spares reading a file that would be refused.
    if (byteSize != null) check(byteSize);
    final bytes = await read();
    check(bytes.length);
    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException catch (error, stack) {
      Error.throwWithStackTrace(
        MediaViewerRefusal('The file is no UTF-8 text: ${error.message}'),
        stack,
      );
    }
    await Clipboard.setData(ClipboardData(text: text));
  }

  bool get _isAndroidApp =>
      !platform.isWeb && platform.targetPlatform == TargetPlatform.android;

  /// The bytes come from a stranger, and the decode takes its full size.
  Future<Uint8List> _readPicture(Future<Uint8List> Function() read) async {
    final bytes = await read();
    if (!canDecodeMediaPicture(bytes)) {
      throw const MediaViewerRefusal(
        'The file is no picture, or it is too large to decode safely.',
      );
    }
    try {
      return await _encodePng(
        bytes,
        maxPixels: _isAndroidApp ? _maxAndroidPixels : null,
      );
    } on Exception catch (error, stack) {
      Error.throwWithStackTrace(
        MediaViewerRefusal('The picture did not decode: $error'),
        stack,
      );
    }
  }
}

/// Encodes the first frame of [bytes] as PNG, scaled down to [maxPixels].
Future<Uint8List> _encodePng(Uint8List bytes, {int? maxPixels}) async {
  // A browser decodes at full size only, so it takes the plain call.
  final codec = maxPixels == null
      ? await ui.instantiateImageCodec(bytes)
      : await ui.instantiateImageCodecWithSize(
          await ui.ImmutableBuffer.fromUint8List(bytes),
          getTargetSize: (width, height) =>
              _sizeWithin(maxPixels, width, height),
        );
  try {
    final frame = (await codec.getNextFrame()).image;
    // The engine ignores the target size of an animated picture, so the frame
    // it answers with is measured again.
    final image = maxPixels == null
        ? frame
        : await _resize(
            frame,
            _sizeWithin(maxPixels, frame.width, frame.height),
          );
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('The picture did not encode as PNG.');
      return data.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

/// Redraws [image] at [size] and disposes it, or answers it as it is when
/// [size] names none.
Future<ui.Image> _resize(ui.Image image, ui.TargetImageSize size) async {
  final ui.TargetImageSize(:width, :height) = size;
  if (width == null || height == null) return image;
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawImageRect(
    image,
    ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..filterQuality = ui.FilterQuality.medium,
  );
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(width, height);
  } finally {
    picture.dispose();
    image.dispose();
  }
}

/// The size a [width] by [height] picture is decoded at to hold no more than
/// [maxPixels], in the same shape.
ui.TargetImageSize _sizeWithin(int maxPixels, int width, int height) {
  final pixels = width * height;
  if (pixels <= maxPixels) return const ui.TargetImageSize();
  final scale = math.sqrt(maxPixels / pixels);
  final targetWidth = math.max(1, (width * scale).floor());
  return ui.TargetImageSize(
    width: targetWidth,
    height: math.max(
      1,
      math.min((height * scale).floor(), maxPixels ~/ targetWidth),
    ),
  );
}
