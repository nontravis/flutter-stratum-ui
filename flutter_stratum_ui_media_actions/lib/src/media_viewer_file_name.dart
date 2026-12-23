import 'dart:convert';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

const String _fallbackName = 'file';
const String _replacement = '_';

/// The longest name most file systems hold, in UTF-8 bytes.
const int _maxNameBytes = 255;

final RegExp _pathSeparator = RegExp(r'[/\\]');

/// Control characters, characters nobody sees, and the marks that reorder
/// text, which can show `gpj.exe` as `exe.jpg`.
final RegExp _hiddenCharacters = RegExp(
  r'[\x00-\x1F\x7F-\x9F\u00AD\u061C\u115F\u1160\u180E\u200B\u200E\u200F'
  r'\u202A-\u202E\u2060-\u2064\u2066-\u2069\u2800\u3164\uFEFF\uFFA0]',
);

/// A long run of spaces pushes the extension out of a name field's view.
final RegExp _whiteSpaceRun = RegExp(r'\s+');
final RegExp _windowsInvalidCharacters = RegExp('[<>:"|?*%]');
final RegExp _trailingDotsAndSpaces = RegExp(r'[. ]+$');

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

/// What a video or a sound may be called: none of these runs as a program, and
/// playlists, which point at addresses, stay out.
const Set<String> _playerExtensions = {
  'mp4',
  'm4v',
  'mov',
  'qt',
  'mkv',
  'webm',
  'avi',
  'flv',
  'wmv',
  'ogv',
  'mpg', //
  'mpeg', 'ts', 'mts', 'm2ts', '3gp', '3gpp', '3g2', 'mp3', 'm4a', 'm4b', //
  'aac', 'wav', 'ogg', 'oga', 'opus', 'flac', 'wma', 'aif', 'aiff', 'amr', //
  'weba', 'mka',
};

/// What a picture may be called. SVG stays out, since it can run script.
const Set<String> _pictureExtensions = {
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
    return _playerExtensions.contains(extension);
  }
  if (mimeType == 'application/pdf' || mimeType == 'image/svg+xml') {
    return extension == own;
  }
  return family != 'image' || _pictureExtensions.contains(extension);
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
  var segment = fileName
      .split(_pathSeparator)
      .last
      .replaceAll(_hiddenCharacters, '')
      .replaceAll(_whiteSpaceRun, ' ')
      .replaceAll(_windowsInvalidCharacters, _replacement)
      .replaceAll(_trailingDotsAndSpaces, '')
      .trimLeft();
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

/// The longest start of [name] within [maxBytes] that splits no character.
String _cutToBytes(String name, int maxBytes) {
  if (utf8.encode(name).length <= maxBytes) return name;
  final kept = StringBuffer();
  var bytes = 0;
  for (final character in name.characters) {
    bytes += utf8.encode(character).length;
    if (bytes > maxBytes) break;
    kept.write(character);
  }
  final cut = kept.toString().replaceAll(_trailingDotsAndSpaces, '');
  return cut.isEmpty ? _fallbackName : cut;
}
