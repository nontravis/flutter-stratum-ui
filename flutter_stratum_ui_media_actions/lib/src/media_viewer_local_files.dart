import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:path_provider/path_provider.dart';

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

/// The first [length] bytes of the file at [path], or all of a shorter one.
Future<Uint8List> readStart(String path, int length) async {
  final file = await File(path).open();
  try {
    return await file.read(length);
  } finally {
    await file.close();
  }
}

/// Whether the file at [path] starts as every Windows program does.
Future<bool> isWindowsProgram(String path) async {
  final start = await readStart(path, 2);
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
  await _removeLeftoverCopies(now ?? DateTime.now(), action: 'Download');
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

/// Removes the copies this package left a day or more before [now].
///
/// An app closed or killed while its dialog was open leaves a saved file's copy
/// behind, and a copy another app was given stays for that app to read.
Future<void> _removeLeftoverCopies(DateTime now, {required String action}) {
  final prefixes = [
    _copyFolderPrefix,
    _openedFolderPrefix,
    _sharedFolderPrefix,
  ];
  return _removeFolders(
    (folder, name) =>
        prefixes.any(name.startsWith) &&
        now.difference(folder.statSync().modified) >= _leftoverAge,
    action: action,
  );
}

/// Removes each temporary folder [isDue] picks, but for one whose open or
/// share still runs. One that cannot be removed fails nothing: Windows keeps a
/// file another app still holds open, and a later call tries again.
Future<void> _removeFolders(
  bool Function(Directory folder, String name) isDue, {
  required String action,
}) async {
  try {
    await for (final entry in Directory.systemTemp.list(followLinks: false)) {
      if (entry is! Directory) continue;
      try {
        final name = _nameOf(entry);
        if (!_runningCopies.contains(name) && isDue(entry, name)) {
          await entry.delete(recursive: true);
        }
      } on FileSystemException catch (error, stack) {
        reportActionError(error, stack, action: action, isExpected: true);
      }
    }
  } on FileSystemException catch (error, stack) {
    reportActionError(error, stack, action: action, isExpected: true);
  }
}

/// The running app's program name in letters, digits, and hyphens.
String get _appName => Platform.resolvedExecutable
    .split(Platform.pathSeparator)
    .last
    .replaceAll(RegExp('[^A-Za-z0-9]+'), '-');

/// How the folder of an opened file is named. The temporary folder of a desktop
/// is shared by every app of the user, so the name holds this app's.
String get _openedFolderPrefix => 'media_viewer_open_with_${_appName}_';

/// How the folder of a shared file is named, by the same rule.
String get _sharedFolderPrefix => 'media_viewer_share_${_appName}_';

/// The names of the folders whose open or share still runs, which a second
/// viewer's must not remove.
final Set<String> _runningCopies = {};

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
  await _removeOpened();
  return _lendPrivateCopy(
    folderPrefix: _openedFolderPrefix,
    action: 'Open with',
    name: name,
    path: path,
    bytes: bytes,
    use: open,
    isKept: (isOpened) => isOpened,
  );
}

/// Writes [bytes], or else the content of the file at [path], to a private
/// file called [name], and runs [share] on it.
///
/// The file goes when [share] throws or [isKept] refuses its answer. Else it
/// stays through later shares, since a slow transfer may still read it, and
/// goes with the copies left a day or more before [now], which are removed
/// first.
Future<T> sharePrivateCopy<T>({
  required String name,
  required String? path,
  required Uint8List? bytes,
  required Future<T> Function(String copyPath) share,
  required bool Function(T answer) isKept,
  DateTime? now,
}) async {
  await _removeLeftoverCopies(now ?? DateTime.now(), action: 'Share');
  return _lendPrivateCopy(
    folderPrefix: _sharedFolderPrefix,
    action: 'Share',
    name: name,
    path: path,
    bytes: bytes,
    use: share,
    isKept: isKept,
  );
}

Future<T> _lendPrivateCopy<T>({
  required String folderPrefix,
  required String action,
  required String name,
  required String? path,
  required Uint8List? bytes,
  required Future<T> Function(String copyPath) use,
  required bool Function(T answer) isKept,
}) async {
  // Made and noted in one step, so no other run sees it in between.
  final folder = Directory.systemTemp.createTempSync(folderPrefix);
  _runningCopies.add(_nameOf(folder));
  var isStaying = false;
  try {
    final copy = File('${folder.path}${Platform.pathSeparator}$name');
    if (path == null) {
      await copy.writeAsBytes(bytes!);
    } else {
      // Only the content: a system copy keeps the original's right to run.
      await File(path).openRead().pipe(copy.openWrite());
    }
    final answer = await use(copy.path);
    isStaying = isKept(answer);
    return answer;
  } finally {
    _runningCopies.remove(_nameOf(folder));
    if (!isStaying) await _removeUnusedCopy(folder, action: action);
  }
}

Future<void> _removeUnusedCopy(
  Directory folder, {
  required String action,
}) async {
  try {
    await folder.delete(recursive: true);
  } on FileSystemException catch (error, stack) {
    reportActionError(error, stack, action: action, isExpected: true);
  }
}

/// Removes the files this app opened or shared, except one whose open or share
/// still runs, and on Android the copy the share plugin made of the last one.
///
/// [isAndroid] replaces the running system.
Future<void> removeOpenedCopies({bool? isAndroid}) async {
  await _removeOpened();
  final prefix = _sharedFolderPrefix;
  await _removeFolders((_, name) => name.startsWith(prefix), action: 'Share');
  if (isAndroid ?? Platform.isAndroid) await _removePluginCopy();
}

Future<void> _removeOpened() {
  final prefix = _openedFolderPrefix;
  return _removeFolders(
    (_, name) => name.startsWith(prefix),
    action: 'Open with',
  );
}

/// Where share_plus puts the file it shares on Android, in the app's cache
/// folder. It empties the folder at the next share only.
const String _pluginFolder = 'share_plus';

Future<void> _removePluginCopy() async {
  final prefix = _sharedFolderPrefix;
  bool isSheetOpen() => _runningCopies.any((name) => name.startsWith(prefix));
  try {
    final cache = await getTemporaryDirectory();
    final folder = Directory('${cache.path}/$_pluginFolder');
    if (isSheetOpen() || !folder.existsSync()) return;
    await folder.delete(recursive: true);
  } on Exception catch (error, stack) {
    reportActionError(error, stack, action: 'Share', isExpected: true);
  }
}
