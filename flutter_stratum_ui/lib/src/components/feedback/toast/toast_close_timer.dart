import 'dart:async';

import 'package:clock/clock.dart';

/// Runs `onEnd` once, after `duration` of running time: a pause holds the
/// time left until the next [start].
///
/// Package-internal: no barrel exports it.
final class ToastCloseTimer {
  new(this._duration, this._onEnd);

  final Duration _duration;
  final void Function() _onEnd;

  /// The running time so far, on the clock a test drives.
  final Stopwatch _elapsed = clock.stopwatch();
  Timer? _timer;
  bool _isDone = false;

  /// Starts or resumes the time; does nothing while it runs, or once it
  /// ended or was cancelled.
  void start() {
    if (_isDone || _timer != null) return;
    _elapsed.start();
    _timer = Timer(_duration - _elapsed.elapsed, () {
      cancel();
      _onEnd();
    });
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
    _elapsed.stop();
  }

  /// Ends the timer for good, so `onEnd` never runs after this.
  void cancel() {
    _isDone = true;
    pause();
  }
}
