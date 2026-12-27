import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/tab_close_question_none.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/tab_close_question_web.dart';

/// Who can ask the EndUser whether to leave what has unsaved changes.
abstract interface class LeaveAsker {
  /// Whether its alert shows now.
  bool get isAsking;

  /// The alert's answer, true to leave; a call while the alert shows gets the
  /// same answer.
  Future<bool> ask();
}

/// Every guard that has unsaved changes, app wide, for the ways out that no
/// route hears, such as closing the browser tab.
final class LeaveRequests {
  new _();

  static final LeaveRequests instance = LeaveRequests._();

  final Set<LeaveAsker> _askers = {};

  /// Takes a guard that now has unsaved changes; adding it again does nothing.
  void add(LeaveAsker asker) {
    if (_askers.add(asker) && _askers.length == 1) startTabCloseQuestion();
  }

  /// Drops a guard that saved or unmounted.
  void remove(LeaveAsker asker) {
    if (_askers.remove(asker) && _askers.isEmpty) stopTabCloseQuestion();
  }

  /// Says the EndUser chose Leave for a way out of the app, so the browser does
  /// not ask them again.
  void leaveGiven() => passNextTabCloseQuestion();

  @visibleForTesting
  static void resetForTesting() {
    instance._askers.clear();
    stopTabCloseQuestion();
  }
}
