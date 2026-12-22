import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_clipboard_stub.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_clipboard_web.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';
import 'package:pasteboard/pasteboard.dart';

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
    try {
      await _copy(previewKindOf(file), run.file);
      return const MediaViewerActionOutcome.done();
    } on Object catch (error, stack) {
      reportActionError(error, stack, action: 'Copy');
      return MediaViewerActionOutcome.failed(error);
    }
  }

  /// Nothing is awaited before the browser's write, which must start while
  /// the press is being handled.
  Future<void> _copy(
    MediaViewerPreviewKind kind,
    Future<Uint8List> Function() read,
  ) async {
    if (kind == MediaViewerPreviewKind.text) {
      await Clipboard.setData(ClipboardData(text: utf8.decode(await read())));
      return;
    }
    if (platform.isWeb) {
      // A browser's clipboard takes no picture format but PNG.
      final write = _writeWebImage ?? writePictureToBrowserClipboard;
      return write(_readPicture(read, asPng: true));
    }
    // Windows reads neither WebP nor HEIC, and fails only after it has
    // emptied the clipboard.
    final picture = await _readPicture(
      read,
      asPng: platform.targetPlatform == TargetPlatform.windows,
    );
    await (_writeImage ?? Pasteboard.writeImage)(picture);
  }

  /// The bytes come from a stranger, and both the re-encode and the plugin
  /// decode them at full size.
  Future<Uint8List> _readPicture(
    Future<Uint8List> Function() read, {
    required bool asPng,
  }) async {
    final bytes = await read();
    if (!canDecodeMediaPicture(bytes)) {
      throw StateError(
        'The file is no picture, or it is too large to decode safely.',
      );
    }
    return asPng ? _encodePng(bytes) : bytes;
  }
}

Future<Uint8List> _encodePng(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  try {
    final image = (await codec.getNextFrame()).image;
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
