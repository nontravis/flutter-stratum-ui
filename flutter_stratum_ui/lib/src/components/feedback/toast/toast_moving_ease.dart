/// Reads one run of a timeline as an ease whose target may move while it runs.
///
/// A moved target keeps the run and its end time: the ease goes on from where
/// the last frame drew it over the time left. Only a run with little time left
/// that has moved starts again, so targets that move on every frame never hold
/// it back, however slow the frames.
/// Public for the toast folder, but no barrel exports it.
final class ToastMovingEase {
  /// The progress past which a run is too near its end to take a new target
  /// without a jump.
  static const double _nearlyOver = 0.8;

  /// The timeline's progress the ease starts at.
  double _start = 0;

  /// The timeline's progress the last frame drew.
  double _drawn = 1;

  /// Whether a run at [progress] still takes a new target in the time left.
  static bool takesNewTarget(double progress) => progress < _nearlyOver;

  /// Starts the ease with a run that starts from 0.
  void restart() => _start = 0;

  /// Starts the ease again from where the last frame drew it, and returns
  /// whether the run, now at the timeline's [progress], goes on; when false,
  /// the caller starts it from 0.
  bool retarget(double progress) {
    final hasMoved = _drawn > 0;
    final goesOn = takesNewTarget(progress) || !hasMoved;
    _start = goesOn ? _drawn : 0;
    return goesOn;
  }

  /// Moves on to the timeline's [progress] and returns how far the ease has
  /// come: 0 at its start, 1 at its end.
  double advance(double progress) {
    _drawn = progress;
    return progress >= 1 ? 1 : (progress - _start) / (1 - _start);
  }
}
