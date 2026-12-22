import 'package:file_saver/file_saver.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';

/// Saves the item's file by the platform's own route: the gallery or
/// Downloads on Android, Photos or the document picker on iOS, a Save As
/// dialog on desktop, and a browser download on the web.
class MediaViewerDownloadAction extends MediaViewerReadyAction {
  /// Creates the Download action.
  const new({
    super.label,
    FileSaver? saver,
    this.platform = const MediaViewerPlatform(),
  }) : _saver = saver;

  final FileSaver? _saver;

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
    try {
      final isSaved = await _save(file, await run.file());
      return isSaved
          ? const MediaViewerActionOutcome.done()
          : const MediaViewerActionOutcome.cancelled();
    } on Object catch (error) {
      return MediaViewerActionOutcome.failed(error);
    }
  }

  /// Returns false when the EndUser closed the picker or the dialog.
  Future<bool> _save(MediaViewerFile file, Uint8List bytes) async {
    final saver = _saver ?? FileSaver.instance;
    final (:name, :extension) = _safeNameOf(file.name);
    final mimeType = _mimeTypeOf(file.mimeType, extension);
    final kind = previewKindOf(file);
    final isMedia =
        kind == MediaViewerPreviewKind.image ||
        kind == MediaViewerPreviewKind.video;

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
        fileExtension: extension,
        mimeType: MimeType.custom,
        customMimeType: mimeType,
      );
      return true;
    }

    Future<bool> askWhere() async =>
        await saver.saveAs(
          name: name,
          bytes: bytes,
          fileExtension: extension,
          mimeType: MimeType.custom,
          customMimeType: mimeType,
        ) !=
        null;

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
}

const String _fallbackName = 'file';
const String _unknownMimeType = 'application/octet-stream';
final RegExp _pathSeparator = RegExp(r'[/\\]');
final RegExp _controlCharacters = RegExp(r'[\x00-\x1F\x7F-\x9F]');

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

/// Splits the last path segment of a stranger's [fileName] into a name and an
/// extension safe to hand to a plugin.
({String name, String extension}) _safeNameOf(String fileName) {
  final segment = fileName
      .split(_pathSeparator)
      .last
      .replaceAll(_controlCharacters, '')
      .trim();
  if (segment.isEmpty || segment == '.' || segment == '..') {
    return (name: _fallbackName, extension: '');
  }
  final dot = segment.lastIndexOf('.');
  if (dot <= 0) return (name: segment, extension: '');
  return (
    name: segment.substring(0, dot),
    extension: segment.substring(dot + 1),
  );
}

String _mimeTypeOf(String? declared, String extension) {
  final mimeType = declared?.split(';').first.trim().toLowerCase() ?? '';
  final isGeneric =
      mimeType.isEmpty ||
      mimeType == _unknownMimeType ||
      mimeType == 'binary/octet-stream';
  if (!isGeneric) return mimeType;
  return _mediaMimeTypes[extension.toLowerCase()] ?? _unknownMimeType;
}
