import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// Reports what made a ready action fail, since the viewer shows the reader a
/// Toast and reads no error.
void reportActionError(
  Object error,
  StackTrace stack, {
  required String action,
}) => FlutterError.reportError(
  FlutterErrorDetails(
    exception: error,
    stack: stack,
    library: 'flutter_stratum_ui_media_actions',
    context: ErrorDescription('while running the $action action'),
  ),
);
