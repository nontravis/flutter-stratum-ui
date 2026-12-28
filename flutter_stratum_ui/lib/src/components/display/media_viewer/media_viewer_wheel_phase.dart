import 'dart:ui' show Offset;

import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_travel.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_wheel.dart'
    show mediaViewerTrackpadLiftGap;

/// What a trackpad's wheel event is part of.
enum MediaViewerWheelPhase {
  /// The first event of fingers that touched the trackpad anew.
  newFlick,

  /// Fingers that go on moving.
  fingers,

  /// Late and slow, so either the first event of a new flick or one held up
  /// with others behind it; the phase of the next event holds for it too.
  undecided,

  /// The momentum after the fingers lifted.
  momentum,
}

/// Tells the phase of each wheel event of a trackpad.
///
/// The browser's own momentum flag tells it where there is one. Where there is
/// none, a new touch shows as a pause after which the wheel moves well slower
/// than before, as a turn of the momentum, or as [mediaViewerTrackpadLiftGap]
/// of silence. Speed is travel over time, so a late frame, which carries the
/// travel of those it stands for, is no pause; nor is one with the events it
/// held up right behind it, nor a gap no longer than others of the stream, as a
/// browser that sends its events in uneven pairs makes.
class MediaViewerWheelPhases {
  /// The shortest pause of a new touch: more than the 17 ms of a frame, less
  /// than the 28 ms of the shortest one recorded.
  static const Duration _landingPause = Duration(milliseconds: 24);

  /// The shortest pause where a browser that has a flag has told of no momentum
  /// yet, as on a system that makes none: there every lift is a true silence.
  static const Duration _silentLandingPause = Duration(milliseconds: 60);

  /// The share of the speed before the pause a new touch stays under.
  static const double _landingShare = 0.5;

  /// The speed before the pause, in px per ms, under which a pause tells
  /// nothing: the last events of momentum come late and slow on their own.
  static const double _landingSpeed = 0.12;

  /// How long the speed before the pause is taken over.
  static const Duration _speedWindow = Duration(milliseconds: 80);

  /// The shortest time between two touches: a finger moves for 40 ms at the
  /// least, and lifts and lands again.
  static const Duration _shortestFlick = Duration(milliseconds: 100);

  /// How soon after a late event all those held up with it have come.
  static const Duration _catchUpGap = Duration(milliseconds: 4);

  /// The longest pause each event of a catch-up stands for: a frame of 60 Hz
  /// and some slack.
  static const Duration _heldUpFrame = Duration(milliseconds: 20);

  /// The least px of an event that turns the momentum, more than its noise.
  static const double _turnTravel = 2;

  Duration? _lastAt;
  Duration _startedAt = Duration.zero;
  Offset _travel = Offset.zero;
  bool _isMomentum = false;

  /// Whether the browser has told of momentum, so its flag tells every lift.
  bool _hasToldMomentum = false;
  final _track = MediaViewerTravel(window: _speedWindow);
  final _decay = _Decay();

  /// The pause that the next event tells to be a new touch or a late frame.
  _Pause? _pause;

  /// The phase of the event at [at] that moved by [delta]; [isMomentum] is the
  /// browser's flag, null where it has none.
  MediaViewerWheelPhase read(Duration at, Offset delta, {bool? isMomentum}) {
    final last = _lastAt;
    final pause = _pause;
    _lastAt = at;
    if (isMomentum ?? false) _hasToldMomentum = true;
    final isNew = _isNewFlick(last, at, delta, isMomentum);
    if (_pause != null) return MediaViewerWheelPhase.undecided;
    final moved = pause == null ? delta : pause.travel + delta;
    if (isNew) {
      _start(pause?.at ?? at);
      _note(at, moved);
      return MediaViewerWheelPhase.newFlick;
    }
    _note(at, moved);
    _isMomentum = isMomentum ?? (_isMomentum || _decay.isMomentum(at, moved));
    return _isMomentum
        ? MediaViewerWheelPhase.momentum
        : MediaViewerWheelPhase.fingers;
  }

  bool _isNewFlick(Duration? last, Duration at, Offset delta, bool? flag) {
    final pause = _pause;
    _pause = null;
    if (flag ?? false) return false;
    if (last == null || at - last > mediaViewerTrackpadLiftGap) return true;
    if (_hasToldMomentum && flag != null) return _isMomentum;
    if (pause != null) {
      if (_isCatchUp(pause, at, delta)) return false;
      if (at - pause.at >= _catchUpGap) return true;
      _pause = pause..add(delta);
      return false;
    }
    if (_isTurn(delta)) return true;
    final least = flag == null ? _landingPause : _silentLandingPause;
    if (at - last >= least && _isLanding(last, at, delta)) {
      _pause = _Pause(from: last, at: at, speed: _track.speed)..add(delta);
    }
    return false;
  }

  /// Whether [delta] moves against the momentum.
  bool _isTurn(Offset delta) =>
      _isMomentum &&
      delta.distance > _turnTravel &&
      _along(delta, _track.speed) < 0;

  bool _isLanding(Duration last, Duration at, Offset delta) {
    final before = _track.speed;
    final gap = at - last;
    return before.distance > _landingSpeed &&
        at - _startedAt > _shortestFlick &&
        gap >= _track.longestGapSince(at - _speedWindow) &&
        _along(delta, before) / _millisecondsOf(gap) <
            _landingShare * before.distance;
  }

  /// Whether the events up to the one of [delta] at [at] make up for [pause]:
  /// as many as it had room for, that travelled as far as the wheel would have.
  bool _isCatchUp(_Pause pause, Duration at, Offset delta) {
    final time = at - pause.from;
    return _heldUpFrame * (pause.events + 1) >= time &&
        _along(pause.travel + delta, pause.speed) / _millisecondsOf(time) >=
            _landingShare * pause.speed.distance;
  }

  /// The part of [delta] along the way of [speed].
  static double _along(Offset delta, Offset speed) => speed == Offset.zero
      ? 0
      : (delta.dx * speed.dx + delta.dy * speed.dy) / speed.distance;

  void _start(Duration at) {
    _startedAt = at;
    _travel = Offset.zero;
    _isMomentum = false;
    _track.clear();
    _decay.clear();
  }

  void _note(Duration at, Offset delta) {
    _travel += delta;
    _track.add(at, _travel);
  }
}

/// A pause of the wheel, and what came right after it.
class _Pause {
  new({required this.from, required this.at, required this.speed});

  /// When the last event before the pause came, and the first after it.
  final Duration from;
  final Duration at;

  /// The speed before the pause.
  final Offset speed;

  /// What the events since the pause travelled, and how many they are.
  Offset travel = Offset.zero;
  int events = 0;

  void add(Offset delta) {
    travel += delta;
    events++;
  }
}

/// Tells that a stream with no flag slows down as momentum does.
///
/// Momentum loses about a fifth of its speed every 75 ms, on and on. It is told
/// about 220 ms after the lift, and only so the viewer need not wait for the
/// silence at its end, up to a second later: no swipe is lost without it.
/// Fingers may slow down the same way, so a slow stream, or one that has gone
/// on for longer than a flick, is never called momentum.
class _Decay {
  /// The two spans, one after the other, whose speeds are compared.
  static const Duration _span = Duration(milliseconds: 75);

  /// The share of the earlier span's speed that the later one keeps.
  static const double _shareMin = 0.65;
  static const double _shareMax = 0.88;

  /// How long the speed must fall so.
  static const Duration _held = Duration(milliseconds: 80);

  /// The speed, in px per ms, under which a stream is never called momentum.
  static const double _leastSpeed = 0.2;

  /// The longest that a flick and the start of its momentum last.
  static const Duration _longest = Duration(milliseconds: 800);

  final _places = <_Place>[];
  double _travel = 0;
  Duration? _startedAt;
  Duration? _fallsSince;

  bool isMomentum(Duration at, Offset delta) {
    final start = _startedAt ??= at;
    _travel += delta.distance;
    _places.add(_Place(at, _travel));
    if (at - start < _span * 2 || at - start > _longest) return false;
    while (_places.length > 2 && at - _places[1].at >= _span * 2) {
      _places.removeAt(0);
    }
    final middle = _travelAt(at - _span);
    final later = _travel - middle;
    final earlier = middle - _travelAt(at - _span * 2);
    final falls =
        later >= earlier * _shareMin &&
        later <= earlier * _shareMax &&
        later >= _leastSpeed * _span.inMilliseconds;
    if (!falls) {
      _fallsSince = null;
      return false;
    }
    return at - (_fallsSince ??= at) >= _held;
  }

  /// The travel at [at], between the events around it.
  double _travelAt(Duration at) {
    final after = _places.indexWhere((place) => place.at > at);
    if (after <= 0) return _places.first.travel;
    final from = _places[after - 1];
    final to = _places[after];
    final share =
        (at - from.at).inMicroseconds / (to.at - from.at).inMicroseconds;
    return from.travel + (to.travel - from.travel) * share;
  }

  void clear() {
    _places.clear();
    _travel = 0;
    _startedAt = null;
    _fallsSince = null;
  }
}

class _Place {
  const new(this.at, this.travel);

  final Duration at;
  final double travel;
}

double _millisecondsOf(Duration time) =>
    time.inMicroseconds / Duration.microsecondsPerMillisecond;
