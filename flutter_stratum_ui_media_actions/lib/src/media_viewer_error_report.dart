import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_file_error_stub.dart'
    if (dart.library.io) 'package:flutter_stratum_ui_media_actions/src/media_viewer_file_error.dart';

/// A file this package refuses: the file is the cause, not the app.
final class MediaViewerRefusal implements Exception {
  /// Creates a refusal that [message] explains.
  const new(this.message);

  /// Why the file was refused.
  final String message;

  @override
  String toString() => 'MediaViewerRefusal: $message';
}

/// Reports what made a ready action fail, since the viewer shows the reader a
/// Toast and reads no error.
///
/// The report is silent when the file or the reader caused the failure, so a
/// stranger's file does not fill an app's crash log: a [MediaViewerRefusal], a
/// refused permission, and a failure the caller knows is [isExpected], such as
/// a mark a drive does not keep. The viewer itself reports a failing loader.
///
/// A plugin's error is reported by its code alone, and a file error by its type
/// and system code, since the text of each may hold the path.
void reportActionError(
  Object error,
  StackTrace stack, {
  required String action,
  bool isExpected = false,
}) => FlutterError.reportError(
  FlutterErrorDetails(
    exception: switch (error) {
      PlatformException(:final code) => PlatformException(code: code),
      _ => withoutPath(error),
    },
    stack: stack,
    library: 'flutter_stratum_ui_media_actions',
    context: ErrorDescription('while running the $action action'),
    silent:
        isExpected || error is MediaViewerRefusal || _isPermissionError(error),
  ),
);

bool _isPermissionError(Object error) => switch (error) {
  PlatformException(code: 'PermissionDenied' || 'permission_denied') => true,
  // A browser's DOMException reads as its name, then its message.
  _ => '$error'.startsWith('NotAllowedError'),
};
