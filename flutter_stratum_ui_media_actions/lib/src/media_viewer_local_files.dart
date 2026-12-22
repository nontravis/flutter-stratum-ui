import 'dart:io';

import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';

/// Marks the file at [path] as come from the internet, so Windows warns before
/// it runs it, as it does for a browser's download.
Future<void> markAsDownloaded(String path) =>
    File('$path:Zone.Identifier')
        .writeAsString('[ZoneTransfer]\r\nZoneId=3\r\n');

/// How the folder of a private copy is named, so that a sweep removes this
/// package's own folders only.
const String _copyFolderPrefix = 'stratum_media_actions_';

/// How long a copy is left alone, since another window may still be saving it.
const Duration _leftoverAge = Duration(days: 1);

/// Runs [use] on a private copy of the file at [path], removed when [use] ends.
///
/// A save dialog may empty its target before it reads the source, which
/// destroys the file when the reader picks the file itself as the target.
///
/// Copies left behind a day or more before [now] are removed first.
Future<T> withPrivateCopy<T>(
  String path,
  Future<T> Function(String copyPath) use, {
  DateTime? now,
}) async {
  await _removeLeftoverCopies(now ?? DateTime.now());
  final folder = await Directory.systemTemp.createTemp(_copyFolderPrefix);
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

/// An app closed or killed while its dialog was open leaves a copy behind. One
/// that cannot be removed fails no save.
Future<void> _removeLeftoverCopies(DateTime now) async {
  try {
    await for (final entry in Directory.systemTemp.list(followLinks: false)) {
      final name = entry.path.split(Platform.pathSeparator).last;
      if (entry is Directory && name.startsWith(_copyFolderPrefix)) {
        await _removeIfLeftover(entry, now);
      }
    }
  } on FileSystemException catch (error, stack) {
    reportActionError(error, stack, action: 'Download', isExpected: true);
  }
}

Future<void> _removeIfLeftover(Directory folder, DateTime now) async {
  try {
    final modified = (await folder.stat()).modified;
    if (now.difference(modified) >= _leftoverAge) {
      await folder.delete(recursive: true);
    }
  } on FileSystemException catch (error, stack) {
    reportActionError(error, stack, action: 'Download', isExpected: true);
  }
}
