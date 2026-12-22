import 'dart:async' show Timer, unawaited;
import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart' show ValueChanged, ValueGetter;
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerScrollEvent, VelocityTracker;
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart'
    show MediaViewerHandOff;

/// The longest idle time inside one wheel burst, a run of wheel events, for
/// the item's zoom and the thumbnail strip alike.
const Duration mediaViewerWheelBurstGap = Duration(milliseconds: 200);

/// The idle time after a trackpad's last wheel event at which its fingers
/// count as lifted.
///
/// A browser sends one wheel event a frame while the fingers move, 17 ms
/// apart at 60 Hz, so nine frames with none outlast a frame or two dropped.
const Duration mediaViewerTrackpadLiftGap = Duration(milliseconds: 150);

/// The travel, in logical px, along which a mouse wheel burst moves a page.
const double mediaViewerWheelStepTravel = 50;

/// The travel, in logical px, at which a trackpad swipe moves a page once its
/// fingers lift.
///
/// A trackpad's finger travel is fixed, while a share of the viewer's width is
/// not: a slow swipe never reaches a third of a wide viewer.
const double mediaViewerTrackpadCommitTravel = 50;

/// Pages the viewer by the wheel at 1×: a trackpad's stream moves the pager
/// with the fingers, and a mouse wheel burst moves one page once it travels
/// [mediaViewerWheelStepTravel].
///
/// A wheel stream carries no gesture phase. A burst ends after an idle gap,
/// or on a rise inside its decayed tail, as a new flick makes; a trackpad
/// swipe lets go once its stream decays as momentum does.
class MediaViewerWheel {
  new({required this.handOff});

  /// The pager a trackpad swipe drags; null leaves the swipe unheard.
  final ValueGetter<MediaViewerHandOff?> handOff;

  /// The share of its peak a burst's delta falls under to count as low.
  static const double _lowShare = 0.25;

  /// How many low events in a row show a burst has decayed, and how many
  /// rising events in a row show a new flick inside its tail; one spike or
  /// dip, as finger jitter or a coalesced event makes, is neither.
  static const int _decayEvents = 3;
  static const int _riseEvents = 3;

  /// The delta a rising run must reach to start a new flick, in px, and how
  /// many times the decayed tail's floor it must reach: a tail ends at 1 px
  /// events, so 3 px is its noise ceiling, and 3x the floor holds a tail that
  /// settles higher.
  static const double _riseMin = 3;
  static const double _riseOverFloor = 3;

  /// How many two-event delta sums in a row, each [_momentumShareMin] to
  /// [_momentumShareMax] of the sum before, show a trackpad stream decays as
  /// momentum does, which falls a few percent a frame.
  static const int _momentumSums = 5;
  static const double _momentumShareMin = 0.6;
  static const double _momentumShareMax = 0.96;

  /// The px a tail's delta must pass, and the times the delta before, to be
  /// new fingers: momentum never jumps, and 1 px lets a 1.5 px swipe through.
  static const double _tailRiseMin = 1;
  static const double _tailRiseShare = 2;

  /// How many two-event sums in a row, each at least the one before and at
  /// least [_flatSumMin] px, show a tail stopped decaying, as fingers do.
  static const int _flatSums = 3;
  static const double _flatSumMin = 3;

  Duration? _lastAt;
  Offset _lastDelta = Offset.zero;
  double _peak = 0;
  double _floor = double.infinity;
  int _lowEvents = 0;
  int _risingEvents = 0;
  Offset _risingTravel = Offset.zero;
  bool _hasDecayed = false;
  bool _isBurstDone = false;

  /// The burst's travel since it started or last offered a step.
  Offset _travel = Offset.zero;

  Timer? _liftTimer;
  VelocityTracker _velocity = VelocityTracker.withKind(
    PointerDeviceKind.trackpad,
  );
  double _swipeTravel = 0;
  double _liftVelocity = 0;
  _SwipeState _swipeState = _SwipeState.idle;

  /// When the trackpad stream's last event came, and its delta along x.
  Duration? _swipeAt;
  double _swipeDelta = 0;

  /// The first delta of the stream's open two-event sum, the last sum, and
  /// how many sums in a row met the current state's test.
  double? _openDelta;
  double? _lastSum;
  int _sumRun = 0;

  /// Notes a wheel event of [delta] at [time] over the viewer, so a burst goes
  /// on through a page move, when no page hears its events. Noting the same
  /// event twice changes nothing.
  void note(Duration time, Offset delta) {
    final last = _lastAt;
    final lastMagnitude = _lastDelta.distance;
    if (time == last && delta == _lastDelta) return;
    _lastAt = time;
    _lastDelta = delta;
    final magnitude = delta.distance;
    if (last == null || time - last > mediaViewerWheelBurstGap) {
      _startBurst(magnitude, delta);
      return;
    }
    _travel += delta;
    _peak = math.max(_peak, magnitude);
    final isLow = magnitude < _peak * _lowShare;
    if (isLow) _floor = math.min(_floor, magnitude);
    _lowEvents = isLow ? _lowEvents + 1 : 0;
    final isRising = magnitude > lastMagnitude;
    _risingEvents = isRising ? _risingEvents + 1 : 0;
    _risingTravel = isRising ? _risingTravel + delta : Offset.zero;
    final hasDecayed = _lowEvents >= _decayEvents || _hasDecayed;
    if (hasDecayed && _isNewFlick(magnitude)) {
      _startBurst(magnitude, _risingTravel);
    } else {
      _hasDecayed = hasDecayed;
    }
  }

  /// Notes a wheel event that zoomed or panned, so its burst never pages.
  void hold(Duration time, Offset delta) {
    note(time, delta);
    _isBurstDone = true;
  }

  /// Pages by a wheel [event] at 1×: a trackpad's moves the pager with the
  /// fingers, and a mouse wheel's calls [onStep] with 1 or -1 in reading
  /// direction once its burst has travelled far enough that way.
  void page(
    PointerScrollEvent event, {
    required bool isRtl,
    required ValueChanged<int> onStep,
  }) {
    note(event.timeStamp, event.scrollDelta);
    if (event.kind == PointerDeviceKind.trackpad) {
      _swipe(event.timeStamp, event.scrollDelta);
      return;
    }
    final step = _takeStep(isRtl: isRtl);
    if (step != 0) onStep(step);
  }

  /// Marks the burst as having moved a page, so it moves no other.
  void markPaged() => _isBurstDone = true;

  /// Stops the lift timer, so a swipe in progress never settles.
  void dispose() => _liftTimer?.cancel();

  // A wheel stream carries no gesture phase, so one slow swipe that pauses
  // to a near-zero tail and resumes cannot be told from two flicks.
  bool _isNewFlick(double magnitude) {
    final needed = math.max(_riseMin, _riseOverFloor * _floor);
    return _risingEvents >= _riseEvents && magnitude >= needed;
  }

  /// Starts a burst at an event of [magnitude], its travel so far [travel].
  void _startBurst(double magnitude, Offset travel) {
    _isBurstDone = false;
    _hasDecayed = false;
    _peak = magnitude;
    _floor = double.infinity;
    _lowEvents = 0;
    _risingEvents = 0;
    _risingTravel = Offset.zero;
    _travel = travel;
  }

  /// The step the burst's travel asks for: 1, -1, or 0. Offering a step
  /// starts the travel over, so one no page could take leaves the rest free.
  int _takeStep({required bool isRtl}) {
    final along = math.max(_travel.dx.abs(), _travel.dy.abs());
    if (_isBurstDone || along < mediaViewerWheelStepTravel) return 0;
    final step = wheelStepOf(_travel, isRtl: isRtl);
    _travel = Offset.zero;
    return step;
  }

  /// Moves the pager by the stream's [delta] at [time] as a drag does, and
  /// releases it once the fingers lift or the stream decays as momentum, whose
  /// tail then moves nothing. A swipe whose first travel is mostly vertical
  /// moves nothing until the fingers lift.
  void _swipe(Duration time, Offset delta) {
    final pager = handOff();
    if (pager == null) return;
    final last = _swipeAt;
    _swipeAt = time;
    if (last != null && time - last > mediaViewerTrackpadLiftGap) {
      if (_swipeState == _SwipeState.drag) _release(pager);
      _swipeState = _SwipeState.idle;
    }
    final dx = delta.dx;
    if (_swipeState == _SwipeState.vertical) return;
    if (_swipeState == _SwipeState.tail && (dx == 0 || !_endsTail(dx))) {
      return;
    }
    if (_swipeState != _SwipeState.drag) {
      if (delta == Offset.zero) return;
      if (dx.abs() <= delta.dy.abs()) {
        _swipeState = _SwipeState.vertical;
        return;
      }
      _startDrag();
    }
    _follow(pager, time, dx);
  }

  /// Whether the tail's delta [dx] is new fingers: it flips sign, jumps over
  /// the delta before, or the stream stopped decaying.
  bool _endsTail(double dx) {
    final before = _swipeDelta;
    _swipeDelta = dx;
    _addToSums(dx, _isFlat);
    final isFlip = (dx > 0) != (before > 0);
    final isRise =
        dx.abs() > math.max(_tailRiseMin, _tailRiseShare * before.abs());
    return isFlip || isRise || _sumRun >= _flatSums;
  }

  void _startDrag() {
    _swipeState = _SwipeState.drag;
    _restartSums();
    _velocity = VelocityTracker.withKind(PointerDeviceKind.trackpad);
    _swipeTravel = 0;
  }

  /// Moves the pager by the stream's [dx] at [time], then releases it if the
  /// stream now decays as momentum, else restarts the lift timer.
  void _follow(MediaViewerHandOff pager, Duration time, double dx) {
    _swipeDelta = dx;
    _swipeTravel -= dx;
    _velocity.addPosition(time, Offset(_swipeTravel, 0));
    _liftVelocity = _velocity.getVelocity().pixelsPerSecond.dx;
    pager.drag(-dx);
    _addToSums(dx, _isMomentum);
    if (_sumRun >= _momentumSums) {
      _release(pager);
      return;
    }
    _liftTimer?.cancel();
    _liftTimer = Timer(mediaViewerTrackpadLiftGap, () => _release(handOff()));
  }

  /// Settles [pager] at the velocity of the swipe's last moves, read as they
  /// came, paging once the swipe travelled [mediaViewerTrackpadCommitTravel],
  /// and reads the stream after as the swipe's tail.
  void _release(MediaViewerHandOff? pager) {
    _liftTimer?.cancel();
    _swipeState = _SwipeState.tail;
    _restartSums(_swipeDelta);
    if (pager != null) {
      unawaited(
        pager.release(
          _liftVelocity,
          commitDistance: mediaViewerTrackpadCommitTravel,
        ),
      );
    }
  }

  /// Starts the two-event sums over, [open] as the first delta of the first.
  void _restartSums([double? open]) {
    _openDelta = open;
    _lastSum = null;
    _sumRun = 0;
  }

  /// Adds [delta] to the stream's two-event sums and, on each sum it ends,
  /// counts the run of sums that [meets] against the sum before.
  void _addToSums(
    double delta,
    bool Function(double sum, double before) meets,
  ) {
    final open = _openDelta;
    if (open == null) {
      _openDelta = delta;
      return;
    }
    _openDelta = null;
    final sum = open + delta;
    final before = _lastSum;
    _lastSum = sum;
    if (before != null) _sumRun = meets(sum, before) ? _sumRun + 1 : 0;
  }

  static bool _isMomentum(double sum, double before) {
    final share = sum / before;
    return share >= _momentumShareMin && share <= _momentumShareMax;
  }

  static bool _isFlat(double sum, double before) =>
      sum.abs() >= before.abs() && sum.abs() >= _flatSumMin;
}

/// Where a trackpad stream stands: between swipes, dragging the pager, in a
/// released swipe's tail, or in a mostly vertical swipe; the last two move
/// nothing.
enum _SwipeState { idle, drag, tail, vertical }

/// The page step of a wheel [delta] in reading direction: 1, -1, or 0; a
/// vertical delta counts as horizontal, as a mouse wheel has no other axis.
int wheelStepOf(Offset delta, {required bool isRtl}) {
  final isHorizontal = delta.dx.abs() > delta.dy.abs();
  final along = isHorizontal ? (isRtl ? -delta.dx : delta.dx) : delta.dy;
  return along.sign.toInt();
}
