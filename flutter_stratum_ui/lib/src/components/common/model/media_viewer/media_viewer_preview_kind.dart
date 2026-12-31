import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/file_name.dart';

/// The preview a media viewer draws for a file.
///
/// [none] marks a file the viewer cannot preview.
enum MediaViewerPreviewKind {
  image,
  pdf,
  text,
  video,
  audio,
  none;

  // MARK: - Tables

  static const String _videoPrefix = 'video/';
  static const String _audioPrefix = 'audio/';

  /// MIME types that name no kind; the extension decides instead.
  static const Set<String> _genericMimeTypes = {
    '',
    'application/octet-stream',
    'binary/octet-stream',
  };

  static const Map<String, MediaViewerPreviewKind> _byExtension = {
    'jpg': image,
    'jpeg': image,
    'png': image,
    'gif': image,
    'webp': image,
    'heic': image,
    'pdf': pdf,
    'txt': text,
    'md': text,
    'csv': text,
    'json': text,
    'log': text,
    'dart': text,
    'js': text,
    'ts': text,
    'css': text,
    'py': text,
    'java': text,
    'c': text,
    'cpp': text,
    'kt': text,
    'swift': text,
    'yaml': text,
    'xml': text,
    'mp4': video,
    'mov': video,
    'm4v': video,
    'webm': video,
    'mkv': video,
    'avi': video,
    'mp3': audio,
    'm4a': audio,
    'aac': audio,
    'wav': audio,
    'ogg': audio,
    'opus': audio,
    'flac': audio,
  };

  static const Map<String, MediaViewerPreviewKind> _byMime = {
    'image/jpeg': image,
    'image/png': image,
    'image/gif': image,
    'image/webp': image,
    'image/heic': image,
    'image/heif': image,
    'application/pdf': pdf,
    'text/plain': text,
    'text/markdown': text,
    'text/x-markdown': text,
    'text/csv': text,
    'application/json': text,
    'application/xml': text,
    'text/xml': text,
    'text/yaml': text,
    'text/x-yaml': text,
    'application/yaml': text,
    'application/x-yaml': text,
    'text/css': text,
    'text/javascript': text,
    'application/javascript': text,
    'text/typescript': text,
    'application/typescript': text,
    'text/x-dart': text,
    'application/dart': text,
    'text/x-python': text,
    'text/x-java': text,
    'text/x-java-source': text,
    'text/x-c': text,
    'text/x-csrc': text,
    'text/x-c++src': text,
    'text/x-kotlin': text,
    'text/x-swift': text,
  };
}

/// Returns the preview kind of [file]: its MIME type decides when it names a
/// kind, else the extension of the [cleanFileName] of its name.
MediaViewerPreviewKind previewKindOf(MediaViewerFile file) {
  final mime = _normalizedMime(file.mimeType);
  if (!MediaViewerPreviewKind._genericMimeTypes.contains(mime)) {
    return _kindOfMime(mime);
  }
  final extension = _extensionOf(cleanFileName(file.name));
  return MediaViewerPreviewKind._byExtension[extension] ??
      MediaViewerPreviewKind.none;
}

MediaViewerPreviewKind _kindOfMime(String mime) {
  final mapped = MediaViewerPreviewKind._byMime[mime];
  if (mapped != null) return mapped;
  if (mime.startsWith(MediaViewerPreviewKind._videoPrefix)) {
    return MediaViewerPreviewKind.video;
  }
  if (mime.startsWith(MediaViewerPreviewKind._audioPrefix)) {
    return MediaViewerPreviewKind.audio;
  }
  return MediaViewerPreviewKind.none;
}

String _normalizedMime(String? mimeType) {
  if (mimeType == null) return '';
  return mimeType.split(';').first.trim().toLowerCase();
}

String _extensionOf(String name) {
  final dot = name.lastIndexOf('.');
  if (dot < 0) return '';
  return name.substring(dot + 1).toLowerCase();
}
