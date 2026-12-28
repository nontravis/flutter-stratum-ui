import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/app_window.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/tab_close_question_none.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/tab_close_question_web.dart';

/// Who can ask the EndUser whether to leave what has unsaved changes.
abstract interface class LeaveAsker {
  /// The alert's answer, true to leave; a call while the alert waits gets the
  /// same answer.
  Future<bool> ask();

  /// The same for a router's leave check, asked for every guard that shares
  /// this one's controller; true at once when no page of theirs has unsaved
  /// changes.
  Future<bool> confirmLeave();
}

/// An alert of a guard, from the moment it is asked for until it is gone from
/// the screen, whatever happens to the guard or to the alert's navigator.
final class LeaveAlert {
  /// [popped] ends with the alert's pop result, and never when its navigator is
  /// taken down; [gone] ends with the same result, in either case.
  new({required Future<bool?> popped, required this.gone})
    : answer = Future.any([popped, gone]).then((leave) => leave == true) {
    unawaited(answer.then((_) => _isWaiting = false));
  }

  /// True to leave, false to stay.
  final Future<bool> answer;

  /// The [answer] as every router's leave check hears it; null until one asks.
  Future<bool>? routerAnswer;

  /// Ends after the closing animation.
  final Future<Object?> gone;

  bool _isWaiting = true;

  /// Whether the EndUser has yet to answer.
  bool get isWaiting => _isWaiting;
}

/// Every guard that has unsaved changes, app wide, for the ways out that no
/// route hears: closing the browser tab, or a desktop app.
///
/// It refuses a close of the app at once, asks, and on Leave closes the app
/// itself. Holding the platform's request open while the alert shows would let
/// a second Command-Q on macOS close the app under it.
final class LeaveRequests with WidgetsBindingObserver {
  new _();

  static final LeaveRequests instance = LeaveRequests._();

  final Set<LeaveAsker> _askers = {};

  Iterable<LeaveAsker> get askers => _askers;

  /// The alerts asked for and not yet gone from the screen.
  final Set<LeaveAlert> _alerts = {};

  /// The alert the EndUser has yet to answer; null with none.
  LeaveAlert? get waitingAlert =>
      _alerts.where((alert) => alert.isWaiting).lastOrNull;

  /// Whether a close of the app waits for its answer, or for the exit after it.
  bool _isAskingToExit = false;

  /// Whether the EndUser chose Leave, so the next exit request passes.
  bool _isExitGranted = false;

  static bool get _isMacOS => defaultTargetPlatform == TargetPlatform.macOS;

  /// Takes a guard that now has unsaved changes; adding it again does nothing.
  void add(LeaveAsker asker) {
    if (!_askers.add(asker) || _askers.length > 1) return;
    // A Leave that closed nothing says nothing about these new changes.
    _isExitGranted = false;
    startTabCloseQuestion();
    WidgetsBinding.instance.addObserver(this);
  }

  /// Drops a guard that saved or unmounted.
  void remove(LeaveAsker asker) {
    if (_askers.remove(asker) && _askers.isEmpty) _stopListening();
  }

  void _stopListening() {
    stopTabCloseQuestion();
    WidgetsBinding.instance.removeObserver(this);
  }

  /// Says the EndUser chose Leave, and the guard now calls
  /// [SystemNavigator.pop], so neither the browser nor the app asks again.
  void leaveGiven() {
    passNextTabCloseQuestion();
    // Only macOS answers that call with an exit request. Elsewhere the grant
    // would stay, and pass a later close with no question.
    if (_isMacOS) _isExitGranted = true;
  }

  /// Takes an alert that a guard now asks, and holds it until it is gone.
  void alertAsked(LeaveAlert alert) {
    _alerts.add(alert);
    unawaited(alert.gone.whenComplete(() => _alerts.remove(alert)));
  }

  @override
  Future<AppExitResponse> didRequestAppExit() async {
    if (_isExitGranted) {
      _isExitGranted = false;
      return AppExitResponse.exit;
    }
    // With its window gone the app would run on, unseen, under the alert.
    if (_isMacOS && !await hasOpenAppWindow()) return AppExitResponse.exit;
    if (_askers.isEmpty) return AppExitResponse.exit;
    _heedClose();
    return AppExitResponse.cancel;
  }

  /// Asks for a close just refused; with an alert already on screen, shares its
  /// answer, or opens nothing when it has one.
  void _heedClose() {
    final waiting = waitingAlert;
    final isAnswered = _isAskingToExit || _alerts.isNotEmpty;
    if (waiting == null && isAnswered) return;
    if (_isMacOS) unawaited(reportCloseQuestion());
    if (_isAskingToExit) return;
    unawaited(_exitAfter(waiting?.answer ?? _askers.last.ask()));
  }

  /// Closes the app when [answer] is to leave, once no alert is on screen.
  Future<void> _exitAfter(Future<bool> answer) async {
    _isAskingToExit = true;
    try {
      if (!await answer) return;
      await Future.wait([for (final alert in _alerts) alert.gone]);
      await _exit();
    } finally {
      _isAskingToExit = false;
    }
  }

  /// Closes the app, unless another part of it refuses.
  Future<void> _exit() async {
    _isExitGranted = true;
    if (defaultTargetPlatform != TargetPlatform.linux) {
      // The response says nothing: Windows sends it before it asks the app.
      await ServicesBinding.instance.exitApplication(AppExitType.cancelable);
      return;
    }
    // WORKAROUND: the Linux engine keeps the exit call after a refusal, and
    // crashes on the next close as it answers that call again
    // (flutter/flutter#199487); remove when that issue is fixed. Until then the
    // app asks its own parts, then quits.
    final response = await WidgetsBinding.instance.handleRequestAppExit();
    _isExitGranted = false;
    if (response == AppExitResponse.exit) await SystemNavigator.pop();
  }

  @visibleForTesting
  static void resetForTesting() {
    instance
      .._askers.clear()
      .._alerts.clear()
      .._isAskingToExit = false
      .._isExitGranted = false
      .._stopListening();
  }
}
