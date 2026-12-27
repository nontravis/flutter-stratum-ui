import 'dart:io';
import 'dart:typed_data';

/// Writes [bytes] to a file named [name] in a new folder, whose name starts
/// with [prefix], and answers its path.
Future<String> writeTempFile(
  Uint8List bytes, {
  String name = 'clip',
  String prefix = 'stratum_audio_',
}) async {
  final folder = await Directory.systemTemp.createTemp(prefix);
  final file = File('${folder.path}/$name');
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
