import 'dart:ui' show Offset;

import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_travel.dart';

/// The speed, in logical px per second, above which a release pages however
/// short its travel.
const double mediaViewerFlingSpeed = 650;

/// The travel, in logical px, at which a trackpad swipe pages.
///
/// A trackpad's finger travel is fixed, while a share of the viewer's width is
/// not: a slow swipe never reaches a third of a wide viewer.
const double mediaViewerTrackpadCommitTravel = 50;

/// One swipe's own travel along the screen, and the item it pages to as the
/// fingers lift.
class MediaViewerFlick {
  /// A finger or a mouse, which pages past [distance] px.
  new drag({required this.distance}) : isTrackpad = false;

  /// Two fingers on a trackpad.
  new trackpad()
    : distance = mediaViewerTrackpadCommitTravel,
      isTrackpad = true;

  /// The speed, in logical px per second, above which a native pan's lift
  /// counts as one that momentum follows, since no platform tells of it.
  ///
  /// The lightest recorded flicks with momentum lifted at 285, and a slow swipe
  /// that is to settle back moves at 250.
  static const double _momentumSpeed = 270;

  /// The travel, in logical px, under which a native pan is a twitch of resting
  /// fingers: the lightest recorded flick moved this far.
  static const double _leastTravel = 6;

  /// How long the speed at the lift is taken over: long enough for three events
  /// at 60 Hz, short enough to leave out the slow start of a flick.
  static const Duration _speedWindow = Duration(milliseconds: 50);

  /// How long fingers may rest before the lift and still fling.
  static const Duration _stillTime = Duration(milliseconds: 40);

  /// The travel, in logical px, at which the swipe pages.
  final double distance;

  /// Whether the swipe pages by the rule of a trackpad: past [distance] only
  /// when its last move went the same way, and when momentum follows its lift.
  final bool isTrackpad;

  final _track = MediaViewerTravel(window: _speedWindow);
  double _travel = 0;
  double _lastWay = 0;

  /// How far the fingers moved along the screen; positive to the right.
  double get travel => _travel;

  /// When the fingers were last heard of; zero before that.
  Duration get lastAt => _track.lastAt ?? Duration.zero;

  /// Notes that the fingers moved by [dx] at [at]; 0 as they land.
  void moveBy(double dx, Duration at) {
    _travel += dx;
    if (dx != 0) _lastWay = dx.sign;
    _track.add(at, Offset(_travel, 0));
  }

  /// The speed of a lift at [at], in logical px per second, positive to the
  /// right; 0 once the fingers rested.
  double speedAt(Duration at) {
    final last = _track.lastAt;
    if (last == null || at - last > _stillTime) return 0;
    return _track.speed.dx * Duration.millisecondsPerSecond;
  }

  /// The way the swipe pages as the fingers lift at [at]: 1 with the content
  /// moved to the right, -1 to the left, 0 to settle back. [hasMomentum] tells
  /// whether momentum follows; null when nothing tells.
  int wayAt(Duration at, {bool? hasMomentum}) {
    final speed = speedAt(at) * _travel.sign;
    final isBack = isTrackpad
        ? _lastWay != _travel.sign
        : speed < -mediaViewerFlingSpeed;
    final isTwitch =
        isTrackpad && hasMomentum == null && _travel.abs() < _leastTravel;
    if (isBack || isTwitch) return 0;
    final isFollowed = isTrackpad && (hasMomentum ?? speed > _momentumSpeed);
    final pages =
        isFollowed ||
        speed > mediaViewerFlingSpeed ||
        _travel.abs() >= distance;
    return pages ? _travel.sign.toInt() : 0;
  }
}
