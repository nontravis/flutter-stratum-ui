import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:path/path.dart' as p;

/// How often a clipboard that is read back is tried, and the wait between:
/// another app may hold a Windows clipboard for a moment.
const int _attempts = 5;
const Duration _pause = Duration(milliseconds: 100);

/// Puts the file at [path] on the clipboard of [platform] through [write], and
/// throws when it is not there after, with the system's own error when that
/// stopped every write.
///
/// The plugin answers true on Windows and Linux whether or not the system took
/// the file, so it is read back there through [read], and tried again for about
/// half a second. A clipboard that takes the write and can never be asked is
/// taken to hold it, and that is reported silently. macOS answers for itself,
/// Android reads back another address than the path, and what iOS reads back is
/// untried on a device.
Future<void> putFileOnClipboard(
  String path, {
  required TargetPlatform platform,
  required Future<bool> Function(List<String> paths) write,
  required Future<List<String>> Function() read,
}) async {
  final isWindows = platform == TargetPlatform.windows;
  if (!isWindows && platform != TargetPlatform.linux) {
    // The plugin answers false for every error, and names none.
    if (!await write([path])) throw _notTaken();
    return;
  }
  // The plugin puts `file://` before a Linux path as it is, so the path goes
  // encoded there.
  final address = isWindows ? path : Uri.file(path).path;
  var isWritten = false;
  var isEmptied = false;
  bool? isThere;
  (Object, StackTrace)? failure;
  for (var attempt = 0; attempt < _attempts; attempt++) {
    if (attempt > 0) await Future<void>.delayed(_pause);
    try {
      // Written again only when the last write did not land.
      if (!isWritten || isThere == false) {
        if (isWindows && !isEmptied) {
          // WORKAROUND: pasteboard's Windows writeFiles never calls
          // EmptyClipboard, so what was copied before stays beside the file;
          // remove when it empties the clipboard itself.
          await Clipboard.setData(const ClipboardData(text: ''));
          isEmptied = true;
        }
        if (!await write([address])) continue;
        isWritten = true;
        isThere = null;
      }
      final wanted = _spelled(path);
      isThere = (await read()).any((file) => _spelled(file) == wanted);
      if (isThere) return;
      // Another app may have written since.
      isEmptied = false;
    } on Exception catch (error, stack) {
      failure = (error, stack);
    }
  }
  if (!isWritten) {
    if (failure case (final error, final stack)) {
      Error.throwWithStackTrace(error, stack);
    }
    throw _notTaken();
  }
  if (isThere == false) throw _notTaken();
  if (failure case (final error, final stack)) {
    reportActionError(error, stack, action: 'Copy', isExpected: true);
  }
}

/// [path] as Linux gives it back, which may not be how it was put.
String _spelled(String path) => p.posix.normalize(path);

StateError _notTaken() => StateError('The clipboard did not take the file.');
