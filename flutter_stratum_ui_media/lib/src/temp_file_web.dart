import 'dart:typed_data';

/// A browser plays bytes itself, so nothing writes a file there.
Future<String> writeTempFile(
  Uint8List bytes, {
  String name = 'clip',
  String prefix = 'stratum_audio_',
}) => throw UnsupportedError('A browser has no temporary file.');

Future<void> deleteTempFile(String path) async {}
