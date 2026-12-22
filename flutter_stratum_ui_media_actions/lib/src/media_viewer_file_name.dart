import 'dart:convert';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

const String _fallbackName = 'file';
const String _replacement = '_';

/// The longest name most file systems hold, in UTF-8 bytes.
const int _maxNameBytes = 255;

final RegExp _pathSeparator = RegExp(r'[/\\]');

/// Control characters and the marks that reorder text, which can show
/// `gpj.exe` as `exe.jpg`.
final RegExp _hiddenCharacters = RegExp(
  r'[\x00-\x1F\x7F-\x9F\u061C\u200E\u200F\u202A-\u202E\u2066-\u2069]',
);
final RegExp _windowsInvalidCharacters = RegExp('[<>:"|?*%]');
final RegExp _trailingDotsAndSpaces = RegExp(r'[. ]+$');

/// The device names Windows refuses, with or without an extension.
final RegExp _windowsDeviceName = RegExp(
  r'^(con|prn|aux|nul|com[0-9¹²³]|lpt[0-9¹²³]) *(\.|$)',
  caseSensitive: false,
);

const Map<String, String> _extensionsByMimeType = {
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/gif': 'gif',
  'image/webp': 'webp',
  'image/heic': 'heic',
  'image/heif': 'heif',
  'video/mp4': 'mp4',
  'video/quicktime': 'mov',
  'video/x-m4v': 'm4v',
  'video/webm': 'webm',
  'video/x-matroska': 'mkv',
  'video/x-msvideo': 'avi',
  'audio/mpeg': 'mp3',
  'audio/mp4': 'm4a',
  'audio/wav': 'wav',
  'audio/ogg': 'ogg',
  'application/pdf': 'pdf',
  'application/json': 'json',
  'application/zip': 'zip',
  'text/plain': 'txt',
  'text/markdown': 'md',
  'text/csv': 'csv',
};

/// Makes a stranger's [fileName] safe to hand to a plugin, as a name and an
/// extension of at most 255 UTF-8 bytes together.
///
/// Keeps the last path segment without hidden characters, in a form every
/// platform takes. A name with no extension gets the one [mimeType] names.
({String name, String extension}) safeFileName(
  String fileName, {
  required String mimeType,
}) {
  var segment = fileName
      .split(_pathSeparator)
      .last
      .replaceAll(_hiddenCharacters, '')
      .replaceAll(_windowsInvalidCharacters, _replacement)
      .replaceAll(_trailingDotsAndSpaces, '')
      .trimLeft();
  if (segment.isEmpty) segment = _fallbackName;
  if (_windowsDeviceName.hasMatch(segment)) segment = '$_replacement$segment';

  final dot = segment.lastIndexOf('.');
  var name = dot > 0 ? segment.substring(0, dot) : segment;
  var extension = dot > 0
      ? segment.substring(dot + 1)
      : _extensionsByMimeType[mimeType] ?? '';
  // An "extension" that leaves no room for a name is part of the name.
  if (utf8.encode(extension).length >= _maxNameBytes ~/ 2) {
    name = segment;
    extension = '';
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
