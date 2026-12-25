import 'dart:math' as math;

import 'package:meta/meta.dart';

/// How close two distances must be to count as the same, in logical px.
const double _kSameDistance = 1e-9;

/// One of the two handles of a range; a one-value slider has only [end].
///
/// Internal: no barrel exports this file.
@internal
enum SliderHandle { start, end }

/// Where the handles of a track stand, in logical px along its axis from the
/// left or the top.
///
/// On a range, one value has one point on the track: the edge the two handles
/// share when they meet, with each handle's center half a handle to its own
/// side. Internal: no barrel exports this file.
@internal
final class SliderGeometry {
  const new({
    required this.length,
    required this.handleExtent,
    required this.isRange,
    required this.isReversed,
  });

  // MARK: - Properties

  /// The length of the track.
  final double length;

  /// The length of one handle along the axis.
  final double handleExtent;

  final bool isRange;

  /// Whether the minimum is at the far end: a vertical track, or a horizontal
  /// one right to left.
  final bool isReversed;

  // MARK: - Public Methods

  /// The offset of the value at [fraction] of the scale.
  double pointOf(double fraction) => _mirrored(_inset + fraction * _travel);

  /// The offset of the center of [handle] while it holds [fraction].
  double centerOf(double fraction, SliderHandle handle) =>
      _mirrored(_inset + fraction * _travel + _sideOf(handle));

  /// The fraction, 0 to 1, that puts the center of [handle] at [offset].
  double fractionAt(double offset, SliderHandle handle) {
    if (_travel <= 0) return 0;
    final distance = _mirrored(offset) - _sideOf(handle) - _inset;
    return (distance / _travel).clamp(0.0, 1.0);
  }

  /// The handle a tap or drag at [offset] moves, the two holding the fractions
  /// [start] and [end].
  ///
  /// Handles on one value give the one on the side of [direction], the sign of
  /// the pointer's move in offsets, or with no move the one on the side of
  /// [offset]. A point as far from both gives [SliderHandle.end].
  SliderHandle nearerTo(
    double offset, {
    required double start,
    required double end,
    double direction = 0,
  }) {
    if (!isRange) return SliderHandle.end;
    if (start == end) {
      final move = direction != 0 ? direction : offset - pointOf(end);
      final towardMaximum = isReversed ? -move : move;
      return towardMaximum < 0 ? SliderHandle.start : SliderHandle.end;
    }
    final toStart = (offset - centerOf(start, SliderHandle.start)).abs();
    final toEnd = (offset - centerOf(end, SliderHandle.end)).abs();
    return toStart < toEnd - _kSameDistance
        ? SliderHandle.start
        : SliderHandle.end;
  }

  // MARK: - Private Methods

  /// From an end of the track to the point of the value at that end.
  double get _inset => isRange ? handleExtent : handleExtent / 2;

  /// The length a value moves over; 0 on a track shorter than its handles.
  double get _travel => math.max(0, length - 2 * _inset);

  /// Turns a distance from the minimum's end into an offset, and back.
  double _mirrored(double distance) =>
      isReversed ? length - distance : distance;

  /// From a value's point to the center of [handle], toward the maximum.
  double _sideOf(SliderHandle handle) {
    if (!isRange) return 0;
    return handle == SliderHandle.start ? -handleExtent / 2 : handleExtent / 2;
  }
}
