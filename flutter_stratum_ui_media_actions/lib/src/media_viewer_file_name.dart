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
  r'[\x00-\x1F\x7F-\x9F\u00AD\u061C\u200B\u200E\u200F\u202A-\u202E\u2060'
  r'\u2066-\u2069\uFEFF]',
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

/// The extensions that fit a MIME type, the one a file gets first.
const Map<String, List<String>> _extensionsByMimeType = {
  'image/jpeg': ['jpg', 'jpeg'],
  'image/png': ['png'],
  'image/gif': ['gif'],
  'image/webp': ['webp'],
  'image/heic': ['heic', 'heif'],
  'image/heif': ['heif', 'heic'],
  'image/avif': ['avif'],
  'image/bmp': ['bmp'],
  'image/tiff': ['tiff', 'tif'],
  'image/svg+xml': ['svg'],
  'video/mp4': ['mp4', 'm4v'],
  'video/quicktime': ['mov', 'qt'],
  'video/x-m4v': ['m4v', 'mp4'],
  'video/webm': ['webm'],
  'video/x-matroska': ['mkv'],
  'video/x-msvideo': ['avi'],
  'video/3gpp': ['3gp'],
  'video/mpeg': ['mpg', 'mpeg'],
  'audio/mpeg': ['mp3'],
  'audio/mp4': ['m4a', 'mp4'],
  'audio/x-m4a': ['m4a'],
  'audio/aac': ['aac'],
  'audio/wav': ['wav'],
  'audio/x-wav': ['wav'],
  'audio/ogg': ['ogg', 'oga', 'opus'],
  'audio/opus': ['opus', 'ogg'],
  'audio/flac': ['flac'],
  'audio/webm': ['webm', 'weba'],
  'application/pdf': ['pdf'],
  'application/json': ['json'],
  'application/zip': ['zip'],
  'text/plain': ['txt'],
  'text/markdown': ['md'],
  'text/csv': ['csv'],
};

/// The extension a clip or a sound that the table lacks adds to a foreign one.
/// The viewer plays any such type but draws only pictures the table holds.
const Map<String, String> _fallbackExtensions = {
  'video': 'mp4',
  'audio': 'mp3',
};

/// The extensions a file of [mimeType] may keep, the one to add first, or null
/// when the type holds the name to nothing.
///
/// Only what the viewer shows or plays is held to its type, since the reader
/// takes it for harmless.
List<String>? _requiredExtensions(String mimeType) {
  final family = mimeType.split('/').first;
  final fallback = _fallbackExtensions[family];
  if (fallback == null) {
    return family == 'image' || mimeType == 'application/pdf'
        ? _extensionsByMimeType[mimeType]
        : null;
  }
  return _extensionsByMimeType[mimeType] ??
      [
        fallback,
        for (final MapEntry(:key, :value) in _extensionsByMimeType.entries)
          if (key.startsWith('$family/')) ...value,
      ];
}

/// Makes a stranger's [fileName] safe to hand to a plugin, as a name and an
/// extension of at most 255 UTF-8 bytes together.
///
/// Keeps the last path segment without hidden characters, in a form every
/// platform takes. A name with no extension gets the one [mimeType] names, and
/// a picture, video, audio, or PDF whose extension belongs to another type gets
/// its own added after it.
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
  final required = _requiredExtensions(mimeType);
  if (required != null && !required.contains(extension.toLowerCase())) {
    name = segment;
    extension = required.first;
  } else if (extension.isEmpty) {
    extension = _extensionsByMimeType[mimeType]?.first ?? '';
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
