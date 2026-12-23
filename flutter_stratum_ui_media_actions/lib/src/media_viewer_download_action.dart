import 'package:file_saver/file_saver.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_file_name.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files_stub.dart'
    if (dart.library.io) 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';

/// Saves the item's file by the platform's own route: the gallery or
/// Downloads on Android, Photos or the document picker on iOS, a Save As
/// dialog on desktop, and a browser download on the web.
class MediaViewerDownloadAction extends MediaViewerReadyAction {
  /// Creates the Download action; [markDownloaded] replaces the write that
  /// marks a file saved on Windows as come from the internet.
  const new({
    super.label,
    FileSaver? saver,
    Future<void> Function(String path)? markDownloaded,
    this.platform = const MediaViewerPlatform(),
  }) : _saver = saver,
       _markDownloaded = markDownloaded;

  final FileSaver? _saver;
  final Future<void> Function(String path)? _markDownloaded;

  /// The platform whose route saves the file.
  final MediaViewerPlatform platform;

  @override
  MediaViewerReadyRole get role => MediaViewerReadyRole.download;

  @override
  IconData get icon => PhosphorIconsRegular.downloadSimple;

  @override
  String builtInLabel(StratumLabels labels) => labels.mediaViewerDownload;

  @override
  String successText(StratumLabels labels) => labels.mediaViewerSaved;

  @override
  bool canRun(MediaViewerItem item) => true;

  @override
  Future<MediaViewerActionOutcome> run(MediaViewerActionRun run) async {
    final file = run.item.file;
    if (file == null) {
      return MediaViewerActionOutcome.failed(
        StateError('The item carries no file to save.'),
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
      // A file on the device goes to the plugin by its path, which it copies
      // without holding the whole file in memory. A browser takes only bytes.
      final path = switch (file) {
        MediaViewerPathFile(:final path) when !platform.isWeb => path,
        _ => null,
      };
      final bytes = path == null ? await read() : null;
      final isSaved = await _save(file, path: path, bytes: bytes);
      return isSaved
          ? const MediaViewerActionOutcome.done()
          : const MediaViewerActionOutcome.cancelled();
    } on Object catch (error, stack) {
      // The viewer reported it when its load failed.
      if (!identical(error, loaderError)) {
        reportActionError(error, stack, action: 'Download');
      }
      return MediaViewerActionOutcome.failed(error);
    }
  }

  /// Returns false when the EndUser closed the picker or the dialog.
  Future<bool> _save(
    MediaViewerFile file, {
    required String? path,
    required Uint8List? bytes,
  }) async {
    final saver = _saver ?? FileSaver.instance;
    final declared = file.mimeType?.split(';').first.trim().toLowerCase() ?? '';
    final (:name, :extension) = safeFileName(file.name, mimeType: declared);
    final resolvedType = _mimeTypeOf(declared, extension);
    final mimeType = platform.isWeb
        ? _browserTypeOf(resolvedType)
        : resolvedType;
    final kind = previewKindOf(file);
    // A name such as `.png` reads as a picture but gives no type, and the
    // gallery refuses a file without one.
    final isMedia =
        (kind == MediaViewerPreviewKind.image ||
            kind == MediaViewerPreviewKind.video) &&
        (mimeType.startsWith('image/') || mimeType.startsWith('video/'));

    Future<bool> saveInBrowser() async {
      await saver.saveFile(
        name: name,
        bytes: bytes,
        fileExtension: extension,
        mimeType: MimeType.custom,
        customMimeType: mimeType,
      );
      return true;
    }

    Future<bool> saveToGallery() async {
      await saver.saveToGallery(
        name: name,
        bytes: bytes,
        filePath: path,
        fileExtension: extension,
        mimeType: MimeType.custom,
        customMimeType: mimeType,
      );
      return true;
    }

    Future<bool> saveToDownloads() async {
      await saver.saveToDownloads(
        name: name,
        bytes: bytes,
        filePath: path,
        fileExtension: extension,
        mimeType: MimeType.custom,
        customMimeType: mimeType,
      );
      return true;
    }

    Future<bool> askFor(String? source) async {
      final savedPath = await saver.saveAs(
        name: name,
        bytes: bytes,
        filePath: source,
        fileExtension: extension,
        mimeType: MimeType.custom,
        customMimeType: mimeType,
      );
      if (savedPath == null) return false;
      if (platform.targetPlatform == TargetPlatform.windows) {
        await _mark(savedPath);
      }
      return true;
    }

    // iOS stages a copy of its own; a desktop dialog writes straight over the
    // file it is given when the reader picks that file.
    Future<bool> askWhere() =>
        path == null || platform.targetPlatform == TargetPlatform.iOS
        ? askFor(path)
        : withPrivateCopy(path, askFor);

    if (platform.isWeb) return saveInBrowser();
    return switch (platform.targetPlatform) {
      TargetPlatform.android => isMedia ? saveToGallery() : saveToDownloads(),
      TargetPlatform.iOS => isMedia ? saveToGallery() : askWhere(),
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux ||
      TargetPlatform.fuchsia => askWhere(),
    };
  }

  /// The file is saved by now, so a drive that keeps no mark fails nothing.
  Future<void> _mark(String savedPath) async {
    try {
      await (_markDownloaded ?? markAsDownloaded)(savedPath);
    } on Exception catch (error, stack) {
      reportActionError(error, stack, action: 'Download', isExpected: true);
    }
  }
}

const String _unknownMimeType = 'application/octet-stream';

/// The pictures and clips the viewer knows by extension, which the gallery
/// takes only with a media type.
const Map<String, String> _mediaMimeTypes = {
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'gif': 'image/gif',
  'webp': 'image/webp',
  'heic': 'image/heic',
  'mp4': 'video/mp4',
  'mov': 'video/quicktime',
  'm4v': 'video/x-m4v',
  'webm': 'video/webm',
  'mkv': 'video/x-matroska',
  'avi': 'video/x-msvideo',
};

/// The type handed to a browser. A stranger's page type, opened by a web view
/// that ignores the download, would run its script in the app's own origin, so
/// only a picture, video, audio, or PDF keeps its type.
String _browserTypeOf(String mimeType) {
  // An SVG picture is a document too, and can hold a script.
  final isShown =
      mimeType == 'application/pdf' ||
      (!mimeType.contains('xml') &&
          (mimeType.startsWith('image/') ||
              mimeType.startsWith('video/') ||
              mimeType.startsWith('audio/')));
  return isShown ? mimeType : _unknownMimeType;
}

String _mimeTypeOf(String declared, String extension) {
  final isGeneric =
      declared.isEmpty ||
      declared == _unknownMimeType ||
      declared == 'binary/octet-stream';
  if (!isGeneric) return declared;
  return _mediaMimeTypes[extension.toLowerCase()] ?? _unknownMimeType;
}
