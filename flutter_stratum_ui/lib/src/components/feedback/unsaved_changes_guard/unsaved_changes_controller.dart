/// @docImport 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_guard.dart';
library;

import 'package:flutter/foundation.dart';

/// Holds whether a page has changes it has not saved, which an
/// [UnsavedChangesGuard] reads before the page closes.
///
/// The app makes one, sets [hasUnsavedChanges] as the EndUser edits and back to
/// false once it saved, and disposes of it.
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
}
