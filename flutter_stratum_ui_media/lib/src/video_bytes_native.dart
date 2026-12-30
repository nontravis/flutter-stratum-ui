import 'dart:typed_data';

import 'package:flutter_stratum_ui_media/src/temp_file.dart';

/// The extension each type goes by; the engines read the format from it.
const _extensions = {
  'video/mp4': 'mp4',
  'video/quicktime': 'mov',
  'video/webm': 'webm',
  'video/x-m4v': 'm4v',
  'video/x-matroska': 'mkv',
  'video/mpeg': 'mpg',
  'video/ogg': 'ogv',
  'video/3gpp': '3gp',
  'video/x-msvideo': 'avi',
  'video/mp2t': 'ts',
  'application/vnd.apple.mpegurl': 'm3u8',
  'application/x-mpegurl': 'm3u8',
};

/// Writes [bytes] to a file of the caller's own, with the extension of
/// [mimeType], or `mp4` for a type it does not know, and answers its path.
Future<String> createVideoAddress(Uint8List bytes, String mimeType) {
  final extension = _extensions[mimeType.toLowerCase()] ?? 'mp4';
  return writeTempFile(
    bytes,
    name: 'clip.$extension',
    prefix: 'stratum_video_',
  );
}

/// Deletes a file [createVideoAddress] made; a second call does nothing.
Future<void> revokeVideoAddress(String path) => deleteTempFile(path);
