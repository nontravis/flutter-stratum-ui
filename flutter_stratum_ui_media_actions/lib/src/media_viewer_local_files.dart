import 'dart:io';

import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';

/// Marks the file at [path] as come from the internet, so Windows warns before
/// it runs it, as it does for a browser's download.
Future<void> markAsDownloaded(String path) =>
    File('$path:Zone.Identifier')
        .writeAsString('[ZoneTransfer]\r\nZoneId=3\r\n');

/// Runs [use] on a private copy of the file at [path], removed when [use] ends.
///
/// A save dialog may empty its target before it reads the source, which
/// destroys the file when the reader picks the file itself as the target.
Future<T> withPrivateCopy<T>(
  String path,
  Future<T> Function(String copyPath) use,
) async {
  final folder = await Directory.systemTemp.createTemp('media_viewer');
  try {
    final copy = await File(path).copy('${folder.path}/source');
    return await use(copy.path);
  } finally {
    try {
      await folder.delete(recursive: true);
    } on FileSystemException catch (error, stack) {
      // The file is saved by now, so the reader is not told it failed.
      reportActionError(error, stack, action: 'Download');
    }
  }
}
