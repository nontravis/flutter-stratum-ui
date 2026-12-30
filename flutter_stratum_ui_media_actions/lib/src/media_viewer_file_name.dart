import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

const String _fallbackName = 'file';
const String _replacement = '_';

/// The longest name most file systems hold, in UTF-8 bytes.
const int _maxNameBytes = 255;

/// The longest path most Windows programs open, in UTF-16 units.
const int _maxWindowsPathLength = 259;

/// What Windows names the stream that marks a file as downloaded, after the
/// file's own path.
const String windowsMarkStream = ':Zone.Identifier';

final RegExp _windowsInvalidCharacters = RegExp('[<>:"|?*%]');

/// The device names Windows refuses, with or without an extension.
final RegExp _windowsDeviceName = RegExp(
  r'^(con|prn|aux|nul|com[0-9¹²³]|lpt[0-9¹²³]) *(\.|$)',
  caseSensitive: false,
);

/// The extension a file of each MIME type gets.
const Map<String, String> _extensionByMimeType = {
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/gif': 'gif',
  'image/webp': 'webp',
  'image/heic': 'heic',
  'image/heif': 'heif',
  'image/avif': 'avif',
  'image/bmp': 'bmp',
  'image/tiff': 'tiff',
  'image/svg+xml': 'svg',
  'video/mp4': 'mp4',
  'video/quicktime': 'mov',
  'video/x-m4v': 'm4v',
  'video/webm': 'webm',
  'video/x-matroska': 'mkv',
  'video/x-msvideo': 'avi',
  'video/3gpp': '3gp',
  'video/mpeg': 'mpg',
  'video/x-flv': 'flv',
  'video/x-ms-wmv': 'wmv',
  'video/ogg': 'ogv',
  'video/mp2t': 'ts',
  'audio/mpeg': 'mp3',
  'audio/mp4': 'm4a',
  'audio/x-m4a': 'm4a',
  'audio/aac': 'aac',
  'audio/wav': 'wav',
  'audio/x-wav': 'wav',
  'audio/ogg': 'ogg',
  'audio/opus': 'opus',
  'audio/flac': 'flac',
  'audio/webm': 'webm',
  'application/pdf': 'pdf',
  'application/json': 'json',
  'application/zip': 'zip',
  'text/plain': 'txt',
  'text/markdown': 'md',
  'text/csv': 'csv',
};

/// The type each extension names, for a system that is told one.
///
/// It holds what [playerExtensions] and [pictureExtensions] do, since a
/// gallery takes no file without a picture or video type.
const Map<String, String> _mimeTypeByExtension = {
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'jfif': 'image/jpeg',
  'png': 'image/png',
  'gif': 'image/gif',
  'webp': 'image/webp',
  'heic': 'image/heic',
  'heif': 'image/heif',
  'avif': 'image/avif',
  'bmp': 'image/bmp',
  'tif': 'image/tiff',
  'tiff': 'image/tiff',
  'svg': 'image/svg+xml',
  'mp4': 'video/mp4',
  'm4v': 'video/x-m4v',
  'mov': 'video/quicktime',
  'qt': 'video/quicktime',
  'mkv': 'video/x-matroska',
  'webm': 'video/webm',
  'avi': 'video/x-msvideo',
  'flv': 'video/x-flv',
  'wmv': 'video/x-ms-wmv',
  'ogv': 'video/ogg',
  'mpg': 'video/mpeg',
  'mpeg': 'video/mpeg',
  'ts': 'video/mp2t',
  'mts': 'video/mp2t',
  'm2ts': 'video/mp2t',
  '3gp': 'video/3gpp',
  '3gpp': 'video/3gpp',
  '3g2': 'video/3gpp2',
  'mp3': 'audio/mpeg',
  'm4a': 'audio/mp4',
  'm4b': 'audio/mp4',
  'aac': 'audio/aac',
  'wav': 'audio/wav',
  'ogg': 'audio/ogg',
  'oga': 'audio/ogg',
  'opus': 'audio/opus',
  'flac': 'audio/flac',
  'wma': 'audio/x-ms-wma',
  'aif': 'audio/aiff',
  'aiff': 'audio/aiff',
  'amr': 'audio/amr',
  'weba': 'audio/webm',
  'mka': 'audio/x-matroska',
  'pdf': 'application/pdf',
  'json': 'application/json',
  'zip': 'application/zip',
  'txt': 'text/plain',
  'md': 'text/markdown',
  'csv': 'text/csv',
};

/// The type of a file whose extension the table lacks.
const String unknownMimeType = 'application/octet-stream';

/// The type the system is told for a file saved with [extension].
///
/// The sender's declared type is never used: a system that trusts it over the
/// name would save a `holiday.jpg` as the app it declares. [isVideo] tells an
/// MPEG clip from a TypeScript file, which share an extension.
String mimeTypeOfExtension(String extension, {required bool isVideo}) {
  final key = extension.toLowerCase();
  if (key == 'ts' && !isVideo) return unknownMimeType;
  return _mimeTypeByExtension[key] ?? unknownMimeType;
}

/// The type a browser is told for a file saved with [extension].
///
/// A page type, opened by a web view that ignores the download, would run its
/// script in the app's own origin. So only a picture, video, audio, or PDF
/// keeps its type, and an SVG picture, which can hold a script, does not.
String browserMimeTypeOfExtension(String extension, {required bool isVideo}) {
  final mimeType = mimeTypeOfExtension(extension, isVideo: isVideo);
  final isShown =
      mimeType == 'application/pdf' ||
      mimeType != 'image/svg+xml' &&
          const {'image', 'video', 'audio'}.contains(mimeType.split('/').first);
  return isShown ? mimeType : unknownMimeType;
}

/// What a video or a sound may be called: none of these runs as a program, and
/// playlists, which point at addresses, stay out.
const Set<String> playerExtensions = {
  'mp4', 'm4v', 'mov', 'qt', 'mkv', 'webm', 'avi', 'flv', 'wmv', 'ogv', //
  'mpg', //
  'mpeg', 'ts', 'mts', 'm2ts', '3gp', '3gpp', '3g2', 'mp3', 'm4a', 'm4b', //
  'aac', 'wav', 'ogg', 'oga', 'opus', 'flac', 'wma', 'aif', 'aiff', 'amr', //
  'weba', 'mka',
};

/// What a picture may be called. SVG stays out, since it can run script.
const Set<String> pictureExtensions = {
  'jpg', 'jpeg', 'jfif', 'png', 'gif', 'webp', 'heic', 'heif', 'avif', 'bmp', //
  'tif', 'tiff',
};

/// The extension a video or a sound type that the table lacks adds.
const Map<String, String> _fallbackExtensions = {
  'video': 'mp4',
  'audio': 'mp3',
};

/// Whether a file of [mimeType], whose own extension is [own], may keep
/// [extension], given in lower case.
///
/// Only what the viewer shows or plays is held, since the reader takes it for
/// harmless. The lists are fixed: the sender writes both the type and the name.
bool _mayKeep(
  String extension, {
  required String mimeType,
  required String own,
}) {
  final family = mimeType.split('/').first;
  if (_fallbackExtensions.containsKey(family)) {
    return playerExtensions.contains(extension);
  }
  if (mimeType == 'application/pdf' || mimeType == 'image/svg+xml') {
    return extension == own;
  }
  return family != 'image' || pictureExtensions.contains(extension);
}

/// Makes a stranger's [fileName] safe to hand to a plugin, as a name and an
/// extension of at most 255 UTF-8 bytes together.
///
/// Keeps the last path segment without hidden characters, in a form every
/// platform takes. A name with no extension gets the one [mimeType] names, and
/// a picture, video, audio, or PDF whose extension belongs to another kind of
/// file gets its own added after it.
({String name, String extension}) safeFileName(
  String fileName, {
  required String mimeType,
}) {
  final lastSeparator = math.max(
    fileName.lastIndexOf('/'),
    fileName.lastIndexOf(r'\'),
  );
  // The cleaner reads the end of a long name only, so no name takes long.
  var segment = _withoutTrailingDots(
    cleanFileName(fileName.substring(lastSeparator + 1))
        .replaceAll(_windowsInvalidCharacters, _replacement),
  );
  if (segment.isEmpty) segment = _fallbackName;
  if (_windowsDeviceName.hasMatch(segment)) segment = '$_replacement$segment';

  final dot = segment.lastIndexOf('.');
  var name = dot > 0 ? segment.substring(0, dot).trim() : segment;
  var extension = dot > 0 ? segment.substring(dot + 1).trim() : '';
  // An "extension" that leaves no room for a name is part of the name.
  if (utf8.encode(extension).length >= _maxNameBytes ~/ 2) {
    name = segment;
    extension = '';
  }
  // A type with no extension of its own holds the name to nothing.
  final own =
      _extensionByMimeType[mimeType] ??
      _fallbackExtensions[mimeType.split('/').first];
  if (own != null &&
      !_mayKeep(extension.toLowerCase(), mimeType: mimeType, own: own)) {
    name = segment;
    extension = own;
  } else if (extension.isEmpty) {
    extension = _extensionByMimeType[mimeType] ?? '';
  }
  final suffixBytes = extension.isEmpty ? 0 : utf8.encode('.$extension').length;
  return (
    name: _cutToBytes(name, _maxNameBytes - suffixBytes),
    extension: extension,
  );
}

/// [name] cut so that the path of its file in the folder at [folderPath], with
/// [windowsMarkStream] after it, is one Windows programs open. The extension
/// stays.
String fitWindowsPath(String name, {required String folderPath}) {
  // One unit goes to the separator.
  final room =
      _maxWindowsPathLength - folderPath.length - 1 - windowsMarkStream.length;
  if (name.length <= room) return name;
  final dot = name.lastIndexOf('.');
  final extension = dot > 0 ? name.substring(dot) : '';
  final stem = name.substring(0, name.length - extension.length);
  final kept = _cut(
    stem,
    room - extension.length,
    (character) => character.length,
  );
  return '$kept$extension';
}

/// The one name a copy of [file] gets, made safe as [safeFileName] does.
String safeFullName(MediaViewerFile file) {
  final declared = file.mimeType?.split(';').first.trim().toLowerCase() ?? '';
  final (:name, :extension) = safeFileName(file.name, mimeType: declared);
  return extension.isEmpty ? name : '$name.$extension';
}

/// The extension of the file [name] in lower case, empty for a name with no
/// dot, or with its only one at the start.
String extensionOf(String name) {
  final dot = name.lastIndexOf('.');
  return dot > 0 ? name.substring(dot + 1).toLowerCase() : '';
}

/// The type the system is told for a copy of [file], by the final extension of
/// its [safeFullName].
String safeMimeType(MediaViewerFile file) => mimeTypeOfExtension(
  extensionOf(safeFullName(file)),
  isVideo: previewKindOf(file) == MediaViewerPreviewKind.video,
);

/// The longest start of [name] within [maxBytes] that splits no character.
String _cutToBytes(String name, int maxBytes) =>
    _cut(name, maxBytes, (text) => utf8.encode(text).length);

/// The longest start of [name] whose characters, each of the size [sizeOf]
/// gives, sum to no more than [max].
String _cut(String name, int max, int Function(String text) sizeOf) {
  if (sizeOf(name) <= max) return name;
  final kept = StringBuffer();
  var size = 0;
  for (final character in name.characters) {
    size += sizeOf(character);
    if (size > max) break;
    kept.write(character);
  }
  final cut = _withoutTrailingDots(kept.toString());
  return cut.isEmpty ? _fallbackName : cut;
}

/// Drops the dots and spaces at the end, which Windows refuses. A loop, since
/// an expression tries again from every dot of a long run.
String _withoutTrailingDots(String name) {
  var end = name.length;
  while (end > 0 && (name[end - 1] == '.' || name[end - 1] == ' ')) {
    end--;
  }
  return name.substring(0, end);
}
