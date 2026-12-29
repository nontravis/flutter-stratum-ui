import 'package:flutter_stratum_ui/src/components/display/media_viewer/browser_wheel/browser_wheel_note.dart';

/// Off the web Flutter itself tells when the fingers lift, so there is nothing
/// to follow.
void Function() followBrowserWheel(
  void Function(BrowserWheelNote note) onWheel,
) => () {};
