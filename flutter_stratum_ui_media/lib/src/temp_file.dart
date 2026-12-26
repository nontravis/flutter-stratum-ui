import 'dart:io';
import 'dart:typed_data';

/// Writes [bytes] to a file of the caller's own, and answers its path.
Future<String> writeTempFile(Uint8List bytes) async {
  final folder = await Directory.systemTemp.createTemp('stratum_audio_');
  final file = File('${folder.path}/clip');
  await file.writeAsBytes(bytes);
  return file.path;
}

/// Deletes a file [writeTempFile] made, with its folder.
Future<void> deleteTempFile(String path) async {
  try {
    await File(path).parent.delete(recursive: true);
  } on FileSystemException {
    // The system clears its temporary folder by itself.
  }
}
