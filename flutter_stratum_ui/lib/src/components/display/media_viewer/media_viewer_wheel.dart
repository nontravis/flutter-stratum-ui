import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart' show TargetPlatform;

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

/// The least logical px of a notch in a native macOS app, where a wheel turned
/// slowly tells a tenth of a line of 40 px.
const double _macOSNotch = 4;

/// The physical px of a line in a native Windows app; a notch is one line at
/// the least.
const double _windowsLine = 100 / 3;

/// The logical px of a notch in a native Linux app.
const double _linuxNotch = 53;

/// How many notches a mouse wheel turned that a native app on [platform] tells
/// as [delta] logical px, on a screen of [pixelRatio]; zero on a phone, whose
/// notches are long enough by themselves.
Offset nativeNotchesOf(
  Offset delta, {
  required TargetPlatform platform,
  required double pixelRatio,
}) => switch (platform) {
  TargetPlatform.macOS => delta / _macOSNotch,
  TargetPlatform.windows => delta * pixelRatio / _windowsLine,
  TargetPlatform.linux => delta / _linuxNotch,
  TargetPlatform.android ||
  TargetPlatform.iOS ||
  TargetPlatform.fuchsia => Offset.zero,
};

/// The axis of a wheel's travel, open until the travel tells it.
class MediaViewerWheelAxis {
  /// The travel, in logical px, that settles the axis: the first event alone
  /// is often 1 or 2 px, any way.
  static const double _settledTravel = 10;

  Offset _travel = Offset.zero;
  bool _isSettled = false;

  /// Whether the travel so far is mostly sideways.
  bool get isSideways => _travel.dx.abs() > _travel.dy.abs();

  /// Whether no more travel changes the axis.
  bool get isSettled => _isSettled;

  /// Notes an event of [delta].
  void add(Offset delta) {
    if (_isSettled) return;
    _travel += delta;
    _isSettled = _travel.distance >= _settledTravel;
  }
}

/// One turn of a mouse wheel, however many notches it has, which moves one page
/// once it travels [mediaViewerWheelStepTravel] or turns half a notch: how many
/// px a notch is differs between systems, and with a page's zoom.
///
/// A wheel tells no end of its turn, so a turn ends after
/// [mediaViewerWheelBurstGap] of silence: a wheel that spins free moves one
/// page.
class MediaViewerWheelTurn {
  Duration? _lastAt;
  MediaViewerWheelAxis _axis = MediaViewerWheelAxis();
  bool _isDone = false;

  /// The part of a notch that asks for a step.
  static const double _stepNotches = 0.5;

  /// The travel since the turn started or last offered a step.
  Offset _travel = Offset.zero;

  /// The notches of that travel; zero where nothing tells them.
  Offset _notches = Offset.zero;

  /// Whether the turn is mostly sideways.
  bool get isSideways => _axis.isSideways;

  /// Notes that the wheel moved by [delta], and turned by [notches] where the
  /// platform tells them, at [at], wherever it goes.
  void note(Duration at, Offset delta, {Offset notches = Offset.zero}) {
    final last = _lastAt;
    _lastAt = at;
    if (last == null || at - last > mediaViewerWheelBurstGap) {
      _axis = MediaViewerWheelAxis();
      _isDone = false;
      _travel = Offset.zero;
      _notches = Offset.zero;
    }
    _axis.add(delta);
    _travel += delta;
    _notches += notches;
  }

  /// Whether an event at [at] goes on a turn that is used.
  bool isDoneAt(Duration at) {
    final last = _lastAt;
    return _isDone && last != null && at - last <= mediaViewerWheelBurstGap;
  }

  /// Marks the turn as used, so it moves no page.
  void markDone() => _isDone = true;

  /// The step the turn's travel asks for: 1, -1, or 0. Offering a step starts
  /// the travel over, so one no page could take leaves the rest free.
  int takeStep({required bool isRtl}) {
    final isFar = _longest(_travel) >= mediaViewerWheelStepTravel;
    if (_isDone || !isFar && _longest(_notches) < _stepNotches) return 0;
    final step = wheelStepOf(_travel, isRtl: isRtl);
    _travel = Offset.zero;
    _notches = Offset.zero;
    return step;
  }

  static double _longest(Offset offset) =>
      math.max(offset.dx.abs(), offset.dy.abs());
}

/// The page step of a wheel [delta] in reading direction: 1, -1, or 0; a
/// vertical delta counts as horizontal, as a mouse wheel has no other axis.
int wheelStepOf(Offset delta, {required bool isRtl}) {
  final isHorizontal = delta.dx.abs() > delta.dy.abs();
  final along = isHorizontal ? (isRtl ? -delta.dx : delta.dx) : delta.dy;
  return along.sign.toInt();
}
