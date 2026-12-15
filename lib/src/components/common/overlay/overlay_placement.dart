import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/rendering.dart' show BoxConstraints;
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:meta/meta.dart';

/// The least distance an overlay keeps from the edges of the safe area.
@internal
const double overlayScreenMargin = 8;

/// Where an overlay sits and how large it may grow.
@internal
@immutable
class OverlayPlacement {
  /// Creates a placement.
  const new({
    required this.side,
    required this.origin,
    required this.arrowOffset,
    required this.constraints,
  });

  /// The side of the trigger the overlay sits on after any flip.
  ///
  /// `start` and `end` stay logical.
  final StratumOverlaySide side;

  /// The top-left corner of the overlay in the same coordinate space as
  /// `trigger` and `safeArea`.
  final Offset origin;

  /// Where the pointer aims along the edge facing the trigger, from 0 to 1.
  ///
  /// It counts from that edge's visual left on a `top` or `bottom` overlay and
  /// from its top on a `start` or `end` overlay.
  final double arrowOffset;

  /// The largest size the overlay may take at [origin].
  ///
  /// The cap on the open axis is the room on the open side less the gap and
  /// the screen margin, so the overlay with its gap ends at the margin.
  final BoxConstraints constraints;

  @override
  bool operator ==(Object other) =>
      other is OverlayPlacement &&
      other.side == side &&
      other.origin == origin &&
      other.arrowOffset == arrowOffset &&
      other.constraints == constraints;

  @override
  int get hashCode => Object.hash(side, origin, arrowOffset, constraints);
}

/// Places an overlay of [content] size beside [trigger] inside [safeArea].
///
/// It keeps the [preferred] side, takes the opposite side when the preferred
/// one lacks room and the opposite one has more, then shifts along the edge to
/// stay [overlayScreenMargin] inside [safeArea]. [gap] is the distance between
/// trigger and overlay. With [alignStart] a `top` or `bottom` overlay puts its
/// start edge at the trigger's start edge instead of centering on the trigger.
@internal
OverlayPlacement placeOverlay({
  required Rect trigger,
  required Size content,
  required Rect safeArea,
  required StratumOverlaySide preferred,
  required TextDirection direction,
  required double gap,
  bool alignStart = false,
}) {
  final side = _resolveSide(
    trigger: trigger,
    content: content,
    safeArea: safeArea,
    preferred: preferred,
    direction: direction,
    gap: gap,
  );
  final vertical =
      side == StratumOverlaySide.top || side == StratumOverlaySide.bottom;
  final openRoom = _roomOn(
    _physical(side, direction),
    trigger: trigger,
    safeArea: safeArea,
    gap: gap,
  );
  final crossRoom = math.max(
    0.0,
    (vertical ? safeArea.width : safeArea.height) - 2 * overlayScreenMargin,
  );
  final constraints = vertical
      ? BoxConstraints(maxWidth: crossRoom, maxHeight: openRoom)
      : BoxConstraints(maxWidth: openRoom, maxHeight: crossRoom);
  final size = constraints.constrain(content);
  final origin = _originFor(
    physical: _physical(side, direction),
    trigger: trigger,
    size: size,
    safeArea: safeArea,
    gap: gap,
    alignStart: alignStart,
    direction: direction,
  );

  return OverlayPlacement(
    side: side,
    origin: origin,
    arrowOffset: _arrowOffset(vertical, trigger, origin, size),
    constraints: constraints,
  );
}

enum _PhysicalSide { top, bottom, left, right }

_PhysicalSide _physical(StratumOverlaySide side, TextDirection direction) {
  final rtl = direction == TextDirection.rtl;
  return switch (side) {
    StratumOverlaySide.top => _PhysicalSide.top,
    StratumOverlaySide.bottom => _PhysicalSide.bottom,
    StratumOverlaySide.start => rtl ? _PhysicalSide.right : _PhysicalSide.left,
    StratumOverlaySide.end => rtl ? _PhysicalSide.left : _PhysicalSide.right,
  };
}

StratumOverlaySide _opposite(StratumOverlaySide side) => switch (side) {
  StratumOverlaySide.top => StratumOverlaySide.bottom,
  StratumOverlaySide.bottom => StratumOverlaySide.top,
  StratumOverlaySide.start => StratumOverlaySide.end,
  StratumOverlaySide.end => StratumOverlaySide.start,
};

double _roomOn(
  _PhysicalSide side, {
  required Rect trigger,
  required Rect safeArea,
  required double gap,
}) {
  final room = switch (side) {
    _PhysicalSide.top => trigger.top - safeArea.top,
    _PhysicalSide.bottom => safeArea.bottom - trigger.bottom,
    _PhysicalSide.left => trigger.left - safeArea.left,
    _PhysicalSide.right => safeArea.right - trigger.right,
  };
  return math.max(0, room - gap - overlayScreenMargin);
}

StratumOverlaySide _resolveSide({
  required Rect trigger,
  required Size content,
  required Rect safeArea,
  required StratumOverlaySide preferred,
  required TextDirection direction,
  required double gap,
}) {
  double room(StratumOverlaySide side) => _roomOn(
    _physical(side, direction),
    trigger: trigger,
    safeArea: safeArea,
    gap: gap,
  );
  final needed =
      preferred == StratumOverlaySide.top ||
          preferred == StratumOverlaySide.bottom
      ? content.height
      : content.width;
  final opposite = _opposite(preferred);

  return room(preferred) < needed && room(opposite) > room(preferred)
      ? opposite
      : preferred;
}

Offset _originFor({
  required _PhysicalSide physical,
  required Rect trigger,
  required Size size,
  required Rect safeArea,
  required double gap,
  required bool alignStart,
  required TextDirection direction,
}) {
  double shifted(double ideal, double min, double max) =>
      max < min ? min : ideal.clamp(min, max);

  final minX = safeArea.left + overlayScreenMargin;
  final maxX = safeArea.right - overlayScreenMargin - size.width;
  final minY = safeArea.top + overlayScreenMargin;
  final maxY = safeArea.bottom - overlayScreenMargin - size.height;

  final idealX = alignStart
      ? (direction == TextDirection.rtl
            ? trigger.right - size.width
            : trigger.left)
      : trigger.center.dx - size.width / 2;

  return switch (physical) {
    _PhysicalSide.top => Offset(
      shifted(idealX, minX, maxX),
      trigger.top - gap - size.height,
    ),
    _PhysicalSide.bottom => Offset(
      shifted(idealX, minX, maxX),
      trigger.bottom + gap,
    ),
    _PhysicalSide.left => Offset(
      trigger.left - gap - size.width,
      shifted(trigger.center.dy - size.height / 2, minY, maxY),
    ),
    _PhysicalSide.right => Offset(
      trigger.right + gap,
      shifted(trigger.center.dy - size.height / 2, minY, maxY),
    ),
  };
}

double _arrowOffset(bool vertical, Rect trigger, Offset origin, Size size) {
  final extent = vertical ? size.width : size.height;
  if (extent <= 0) return 0.5;
  final along = vertical
      ? trigger.center.dx - origin.dx
      : trigger.center.dy - origin.dy;
  return (along / extent).clamp(0.0, 1.0);
}
