import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';

/// Marks the file at [path] as come from the internet, so Windows warns before
/// it runs it, as it does for a browser's download.
Future<void> markAsDownloaded(String path) =>
    File('$path:Zone.Identifier')
        .writeAsString('[ZoneTransfer]\r\nZoneId=3\r\n');

const String _xattrTool = '/usr/bin/xattr';
const String _quarantineAttribute = 'com.apple.quarantine';

/// Marks the file at [path] as come from the internet, so macOS checks it, as
/// it does a browser's download. A file the system has marked keeps its mark.
Future<void> quarantine(String path) async {
  final held = await Process.run(_xattrTool, [
    '-p',
    _quarantineAttribute,
    path,
  ]);
  if (held.exitCode == 0) return;
  final seconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  // The flags a browser sets, the time in hex, and the app that got the file.
  final mark = '0081;${seconds.toRadixString(16)};$_appName;';
  final written = await Process.run(_xattrTool, [
    '-w',
    _quarantineAttribute,
    mark,
    path,
  ]);
  if (written.exitCode != 0) {
    throw FileSystemException('The file took no mark: ${written.stderr}', path);
  }
}

/// Whether the file at [path] starts as every Windows program does.
Future<bool> isWindowsProgram(String path) async {
  final start = await File(path).openRead(0, 2).expand((part) => part).toList();
  return start.length == 2 && start[0] == 0x4D && start[1] == 0x5A;
}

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
    if (now.difference(folder.statSync().modified) >= _leftoverAge) {
      await folder.delete(recursive: true);
    }
  } on FileSystemException catch (error, stack) {
    reportActionError(error, stack, action: 'Download', isExpected: true);
  }
}

/// The running app's program name in letters, digits, and hyphens.
String get _appName => Platform.resolvedExecutable
    .split(Platform.pathSeparator)
    .last
    .replaceAll(RegExp('[^A-Za-z0-9]+'), '-');

/// The names of the folders whose open still runs, which a second viewer's open
/// must not remove.
final Set<String> _runningOpens = {};

String _nameOf(Directory folder) =>
    folder.path.split(Platform.pathSeparator).last;

/// Writes [bytes], or else the content of the file at [path], to a private
/// file called [name], and runs [open] on it.
///
/// The file stays once [open] answers true, since the other app may still read
/// it, and goes when it answers false or throws. The files this app opened
/// before are removed first, except one whose open still runs.
Future<bool> openPrivateCopy({
  required String name,
  required String? path,
  required Uint8List? bytes,
  required Future<bool> Function(String copyPath) open,
}) async {
  // The temporary folder of a desktop is shared by every app of the user.
  final prefix = 'media_viewer_open_with_${_appName}_';
  await _removeOpenedCopies(prefix);
  // Made and noted in one step, so no other open sees it in between.
  final folder = Directory.systemTemp.createTempSync(prefix);
  _runningOpens.add(_nameOf(folder));
  var isOpened = false;
  try {
    final copy = File('${folder.path}${Platform.pathSeparator}$name');
    if (path == null) {
      await copy.writeAsBytes(bytes!);
    } else {
      // Only the content: a system copy keeps the original's right to run.
      await File(path).openRead().pipe(copy.openWrite());
    }
    return isOpened = await open(copy.path);
  } finally {
    _runningOpens.remove(_nameOf(folder));
    if (!isOpened) await _removeOpenedCopy(folder);
  }
}

Future<void> _removeOpenedCopies(String prefix) async {
  try {
    await for (final entry in Directory.systemTemp.list(followLinks: false)) {
      if (entry is! Directory) continue;
      final name = _nameOf(entry);
      if (name.startsWith(prefix) && !_runningOpens.contains(name)) {
        await _removeOpenedCopy(entry);
      }
    }
  } on FileSystemException catch (error, stack) {
    reportActionError(error, stack, action: 'Open with', isExpected: true);
  }
}

/// Windows keeps a file that another app still holds open; the next open tries
/// again.
Future<void> _removeOpenedCopy(Directory folder) async {
  try {
    await folder.delete(recursive: true);
  } on FileSystemException catch (error, stack) {
    reportActionError(error, stack, action: 'Open with', isExpected: true);
  }
}
