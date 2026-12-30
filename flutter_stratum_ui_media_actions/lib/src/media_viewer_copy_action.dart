import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_clipboard_stub.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_clipboard_web.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_file_name.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files_stub.dart'
    if (dart.library.io) 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';
import 'package:pasteboard/pasteboard.dart';

/// The largest picture a phone copies. The system ends an app that runs out of
/// memory, and the plugin decodes the picture again; Android's does so on the
/// Java heap.
const int _maxPhonePixels = 16 * 1000 * 1000;

/// The longest side of a picture copied off the web. A wider or taller one
/// than the graphics chip takes is cut on that side alone, which squashes it.
const int _maxSide = 8192;

/// The longest text file Copy takes, in bytes. Android hands the clipboard
/// over in one message of about 1 MiB, and drops a larger one without an error.
const int _maxAndroidTextBytes = 256 * 1024;

/// The longest text file Copy takes elsewhere, in bytes: the whole text is held
/// several times over while it is copied.
const int _maxTextBytes = 8 * 1024 * 1024;

/// Copies the item's file to the clipboard: a picture as a picture, a text
/// file as text, and in an app any other file as the file itself, so it pastes
/// into another app or a folder.
///
/// In an app the file itself also goes for a picture or a text that cannot go
/// as such. The web takes pictures and text only: Copy hides there for another
/// kind, for a text known to be too long, and on a page the browser gives no
/// clipboard.
class MediaViewerCopyAction extends MediaViewerReadyAction {
  /// Creates the Copy action; [writeImage] replaces the plugin call that puts
  /// a picture on the clipboard, [writeWebImage] the browser's own,
  /// [writeFiles] the call that puts a file there, [readFiles] the one that
  /// reads it back, and [markDownloaded] the write that marks its copy as come
  /// from the internet on Windows and macOS.
  const new({
    super.label,
    Future<void> Function(Uint8List bytes)? writeImage,
    Future<void> Function(Future<Uint8List> png)? writeWebImage,
    Future<bool> Function(List<String> paths)? writeFiles,
    Future<List<String>> Function()? readFiles,
    Future<void> Function(String path)? markDownloaded,
    this.platform = const MediaViewerPlatform(),
  }) : _writeImage = writeImage,
       _writeWebImage = writeWebImage,
       _writeFiles = writeFiles,
       _readFiles = readFiles,
       _markDownloaded = markDownloaded;

  final Future<void> Function(Uint8List bytes)? _writeImage;
  final Future<void> Function(Future<Uint8List> png)? _writeWebImage;
  final Future<bool> Function(List<String> paths)? _writeFiles;
  final Future<List<String>> Function()? _readFiles;
  final Future<void> Function(String path)? _markDownloaded;

  /// The platform that decides whether Copy shows and how it copies.
  final MediaViewerPlatform platform;

  @override
  MediaViewerReadyRole get role => MediaViewerReadyRole.copy;

  @override
  IconData get icon => PhosphorIconsRegular.copy;

  @override
  String builtInLabel(StratumLabels labels) => labels.mediaViewerCopy;

  @override
  bool canRun(MediaViewerItem item) {
    final file = item.file;
    if (file == null) return false;
    if (!platform.isWeb) return true;
    if (!hasBrowserClipboard) return false;
    return switch (previewKindOf(file)) {
      MediaViewerPreviewKind.image => true,
      MediaViewerPreviewKind.text => _fitsAsText(file),
      _ => false,
    };
  }

  /// Whether no size [file] is known to have is over the text limit.
  bool _fitsAsText(MediaViewerFile file) {
    final held = switch (file) {
      MediaViewerBytesFile(:final bytes) => bytes.length,
      _ => 0,
    };
    return math.max(held, file.byteSize ?? 0) <= _textLimit;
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
    Future<Uint8List> load() async {
      try {
        return await run.file();
      } on Object catch (error) {
        loaderError = error;
        rethrow;
      }
    }

    Future<Uint8List>? loading;
    Future<Uint8List> read() => loading ??= load();

    try {
      await (platform.isWeb
          ? _copyContent(file, read)
          : _copyInApp(file, read));
      return const MediaViewerActionOutcome.done();
    } on MediaViewerRefusal catch (error, stack) {
      reportActionError(error, stack, action: 'Copy');
      return const MediaViewerActionOutcome.unsupported();
    } on Object catch (error, stack) {
      // The viewer reported it when its load failed.
      if (!identical(error, loaderError)) {
        reportActionError(error, stack, action: 'Copy');
      }
      return MediaViewerActionOutcome.failed(error);
    }
  }

  Future<void> _copyInApp(
    MediaViewerFile file,
    Future<Uint8List> Function() read,
  ) async {
    final isAsContent = switch (previewKindOf(file)) {
      // The plugin writes no picture on Linux.
      MediaViewerPreviewKind.image =>
        platform.targetPlatform != TargetPlatform.linux,
      MediaViewerPreviewKind.text => _fitsAsText(file),
      _ => false,
    };
    if (isAsContent) {
      try {
        return await _copyContent(file, read);
      } on MediaViewerRefusal {
        // What cannot go as content still goes as the file.
      }
    }
    await _copyFile(file, read);
  }

  /// Copies a text file as text, and any other as a picture.
  ///
  /// Nothing is awaited before the browser's write, which must start while
  /// the press is being handled.
  Future<void> _copyContent(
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

  Future<void> _copyFile(
    MediaViewerFile file,
    Future<Uint8List> Function() read,
  ) async {
    // A file on the device is copied without holding it in memory.
    final path = switch (file) {
      MediaViewerPathFile(:final path) => path,
      _ => null,
    };
    await clipPrivateCopy(
      name: safeFullName(file),
      path: path,
      bytes: path == null ? await read() : null,
      isAndroid: _isAndroidApp,
      isWindows: platform.targetPlatform == TargetPlatform.windows,
      put: (copyPath) async {
        await _mark(copyPath);
        await _putOnClipboard(copyPath);
      },
    );
  }

  /// Puts the file at [path] on the clipboard, and throws when it is not there
  /// after.
  Future<void> _putOnClipboard(String path) async {
    if (platform.targetPlatform == TargetPlatform.windows) {
      // WORKAROUND: pasteboard's Windows writeFiles never calls EmptyClipboard,
      // so what was copied before stays beside the file; remove when it empties
      // the clipboard itself.
      await Clipboard.setData(const ClipboardData(text: ''));
    }
    final write = _writeFiles ?? Pasteboard.writeFiles;
    // The plugin answers false for every error, and names none.
    final isTaken =
        await write([_addressOf(path)]) && await _isOnClipboard(path);
    if (!isTaken) throw StateError('The clipboard did not take the file.');
  }

  /// The plugin answers true on Windows and Linux whether or not the system
  /// took the file, so it is read back there. macOS answers for itself, Android
  /// reads back another address than the path, and what iOS reads back is
  /// untried on a device.
  Future<bool> _isOnClipboard(String path) async {
    if (platform.targetPlatform != TargetPlatform.windows &&
        platform.targetPlatform != TargetPlatform.linux) {
      return true;
    }
    final files = await (_readFiles ?? Pasteboard.files)();
    return files.contains(path);
  }

  /// The plugin puts `file://` before a Linux path as it is, so the path goes
  /// encoded there.
  String _addressOf(String path) =>
      platform.targetPlatform == TargetPlatform.linux
      ? Uri.file(path).path
      : path;

  /// Nothing runs the copy here, so one that takes no mark is still copied.
  Future<void> _mark(String path) async {
    final mark = switch (platform.targetPlatform) {
      TargetPlatform.windows => _markDownloaded ?? markAsDownloaded,
      TargetPlatform.macOS => _markDownloaded ?? quarantine,
      _ => null,
    };
    try {
      await mark?.call(path);
    } on Exception catch (error, stack) {
      reportActionError(error, stack, action: 'Copy', isExpected: true);
    }
  }

  Future<void> _copyText(
    int? byteSize,
    Future<Uint8List> Function() read,
  ) async {
    void check(int length) {
      if (length > _textLimit) {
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
    // It would empty the clipboard and read as copied.
    if (text.isEmpty) {
      throw const MediaViewerRefusal('The file holds no text.');
    }
    await Clipboard.setData(ClipboardData(text: text));
  }

  int get _textLimit => _isAndroidApp ? _maxAndroidTextBytes : _maxTextBytes;

  bool get _isAndroidApp =>
      !platform.isWeb && platform.targetPlatform == TargetPlatform.android;

  bool get _isPhoneApp =>
      _isAndroidApp ||
      (!platform.isWeb && platform.targetPlatform == TargetPlatform.iOS);

  /// The bytes come from a stranger, and the decode takes its full size.
  Future<Uint8List> _readPicture(Future<Uint8List> Function() read) async {
    final bytes = await read();
    if (!canDecodeMediaPicture(bytes)) {
      throw const MediaViewerRefusal(
        'The file is no picture, or it is too large to decode safely.',
      );
    }
    try {
      // A browser is left to decode at full size.
      return await _encodePng(
        bytes,
        maxSide: platform.isWeb ? null : _maxSide,
        maxPixels: _isPhoneApp ? _maxPhonePixels : null,
      );
    } on Exception catch (error, stack) {
      Error.throwWithStackTrace(
        MediaViewerRefusal('The picture did not decode: $error'),
        stack,
      );
    }
  }
}

/// Encodes the first frame of [bytes] as PNG. With [maxSide], neither side of
/// it is longer, and with [maxPixels] too it holds no more pixels.
Future<Uint8List> _encodePng(
  Uint8List bytes, {
  int? maxSide,
  int? maxPixels,
}) async {
  ui.TargetImageSize fit(int width, int height) => maxSide == null
      ? const ui.TargetImageSize()
      : _sizeWithin(width, height, maxSide: maxSide, maxPixels: maxPixels);

  // A browser decodes at full size only, so it takes the plain call.
  final codec = maxSide == null
      ? await ui.instantiateImageCodec(bytes)
      : await ui.instantiateImageCodecWithSize(
          await ui.ImmutableBuffer.fromUint8List(bytes),
          getTargetSize: fit,
        );
  try {
    final frame = (await codec.getNextFrame()).image;
    // The engine ignores the target size of an animated picture, so the frame
    // it answers with is measured again.
    final image = await _resize(frame, fit(frame.width, frame.height));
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

/// The size a [width] by [height] picture is decoded at to keep each side
/// within [maxSide] and the whole within [maxPixels], in the same shape. It
/// names no size for a picture already within both.
ui.TargetImageSize _sizeWithin(
  int width,
  int height, {
  required int maxSide,
  int? maxPixels,
}) {
  var scale = math.min(1.0, maxSide / math.max(width, height));
  if (maxPixels != null) {
    scale = math.min(scale, math.sqrt(maxPixels / (width * height)));
  }
  if (scale == 1) return const ui.TargetImageSize();
  return ui.TargetImageSize(
    width: math.max(1, (width * scale).floor()),
    height: math.max(1, (height * scale).floor()),
  );
}
