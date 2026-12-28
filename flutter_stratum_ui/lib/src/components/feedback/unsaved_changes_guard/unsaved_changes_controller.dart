/// @docImport 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_guard.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/leave_requests.dart';

/// Holds whether a page has changes it has not saved, which an
/// [UnsavedChangesGuard] reads before the page closes.
///
/// The app makes one and disposes of it. On each edit and after each save, it
/// sets [hasUnsavedChanges] to whether the values differ from the last saved
/// ones, so a value typed back to the saved one is no change.
///
/// ## Use when
///
/// - A page under an [UnsavedChangesGuard] can lose what the EndUser typed
///
/// ## Don't use when
///
/// - Nothing guards the page; keep the flag in the page's own state
class UnsavedChangesController extends ChangeNotifier {
  new({bool hasUnsavedChanges = false})
    : _hasUnsavedChanges = hasUnsavedChanges;

  bool _hasUnsavedChanges;

  /// Whether leaving the page now would lose changes; a new value takes effect
  /// at once, before the next build.
  bool get hasUnsavedChanges => _hasUnsavedChanges;

  set hasUnsavedChanges(bool value) {
    if (value == _hasUnsavedChanges) return;
    _hasUnsavedChanges = value;
    notifyListeners();
  }

  /// The mounted guards of this controller.
  @internal
  final Set<LeaveAsker> guards = {};

  /// Asks the EndUser as the guard does, for a router's own leave check, such
  /// as `onExit` of `go_router`: true to leave, false to stay.
  ///
  /// True at once when nothing in the guard's page is unsaved, whichever guard
  /// holds it, or with no [UnsavedChangesGuard] on screen. Else a call while an
  /// alert of any guard shows gets the same answer.
  Future<bool> confirmLeave() =>
      guards.firstOrNull?.confirmLeave() ?? SynchronousFuture<bool>(true);
}
