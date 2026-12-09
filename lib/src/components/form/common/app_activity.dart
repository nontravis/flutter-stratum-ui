import 'package:material_ui/material_ui.dart' hide Badge;

/// Whether the app or its window is not the one the user works in, so a
/// focus loss now comes from the platform and not from the user.
///
/// The desktop and web focus manager drops the focus to the root scope when
/// the window goes inactive and returns it on resume.
///
/// Internal: no barrel exports this file.
bool get isAppInactive {
  final state = WidgetsBinding.instance.lifecycleState;
  return state != null && state != AppLifecycleState.resumed;
}
