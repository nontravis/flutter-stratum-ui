import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';

/// How far a simple tooltip's tail reaches out of its bubble, from the Figma
/// set.
@internal
const double simpleTooltipTailHeight = 5;

/// How far a rich tooltip's tail reaches out of its bubble, from the Figma set.
@internal
const double richTooltipTailHeight = 6;

/// How far a popover's tail reaches out of its shell, from the Figma set.
@internal
const double popoverTailHeight = 8;

/// The side of a bubble that faces a trigger the bubble sits [side] of.
@internal
StratumOverlaySide tailSideToward(StratumOverlaySide side) => switch (side) {
  StratumOverlaySide.top => StratumOverlaySide.bottom,
  StratumOverlaySide.bottom => StratumOverlaySide.top,
  StratumOverlaySide.start => StratumOverlaySide.end,
  StratumOverlaySide.end => StratumOverlaySide.start,
};

/// The outline of an overlay bubble: a rounded rectangle with an optional
/// pointing tail on one side, drawn as one path so the fill, the stroke, and
/// the shadow follow the tail with no seam.
///
/// The box the border paints in holds the tail: [dimensions] is the room the
/// tail takes on its side, and the bubble fills the rest. Pad the content by
/// [dimensions] to keep it inside the bubble.
@internal
class OverlayBubbleBorder extends OutlinedBorder {
  const new({
    required this.radius,
    required this.tailWidth,
    required this.tailHeight,
    this.tailSide,
    this.tailOffset = 0.5,
    super.side,
  }) : assert(
         tailWidth > 2 * tailTipRadius,
         'OverlayBubbleBorder.tailWidth must exceed twice the tip radius.',
       );

  /// The radius that rounds the tail's tip, shared by every bubble.
  static const double tailTipRadius = 2;

  /// The bubble's corner radii.
  final BorderRadiusGeometry radius;

  /// The tail's width where it leaves the bubble.
  final double tailWidth;

  /// How far the tail reaches out of the bubble.
  final double tailHeight;

  /// The side of the bubble the tail points out of; null draws no tail.
  ///
  /// `start` and `end` follow the text direction.
  final StratumOverlaySide? tailSide;

  /// Where the tail centre sits along its edge, from 0 to 1.
  ///
  /// Measured from the edge's visual left on the top and bottom, and from its
  /// top on the start and end side. The tail stays clear of the corners.
  final double tailOffset;

  @override
  EdgeInsetsGeometry get dimensions {
    return switch (tailSide) {
      null => EdgeInsets.zero,
      StratumOverlaySide.top => EdgeInsets.only(top: tailHeight),
      StratumOverlaySide.bottom => EdgeInsets.only(bottom: tailHeight),
      StratumOverlaySide.start => EdgeInsetsDirectional.only(start: tailHeight),
      StratumOverlaySide.end => EdgeInsetsDirectional.only(end: tailHeight),
    };
  }

  /// A copy with the given fields replaced; a null [tailSide] keeps the
  /// current one, so build a new border to draw no tail.
  @override
  OverlayBubbleBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? radius,
    double? tailWidth,
    double? tailHeight,
    StratumOverlaySide? tailSide,
    double? tailOffset,
  }) => OverlayBubbleBorder(
    radius: radius ?? this.radius,
    tailWidth: tailWidth ?? this.tailWidth,
    tailHeight: tailHeight ?? this.tailHeight,
    tailSide: tailSide ?? this.tailSide,
    tailOffset: tailOffset ?? this.tailOffset,
    side: side ?? this.side,
  );

  @override
  ShapeBorder scale(double t) => OverlayBubbleBorder(
    radius: radius * t,
    tailWidth: tailWidth * t,
    tailHeight: tailHeight * t,
    tailSide: tailSide,
    tailOffset: tailOffset,
    side: side.scale(t),
  );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_bubble(rect, textDirection).deflate(side.width));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final bubble = _bubble(rect, textDirection);
    final edge = _physicalEdge(textDirection);
    if (edge == null) return Path()..addRRect(bubble);
    return _outlineWithTail(bubble, edge);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final path = getOuterPath(rect, textDirection: textDirection);
    // The stroke sits inside the outline: twice the width, clipped to it.
    canvas
      ..save()
      ..clipPath(path)
      ..drawPath(path, side.toPaint()..strokeWidth = side.width * 2)
      ..restore();
  }

  RRect _bubble(Rect rect, TextDirection? textDirection) {
    final body = switch (_physicalEdge(textDirection)) {
      null => rect,
      AxisDirection.up => Rect.fromLTRB(
        rect.left,
        rect.top + tailHeight,
        rect.right,
        rect.bottom,
      ),
      AxisDirection.down => Rect.fromLTRB(
        rect.left,
        rect.top,
        rect.right,
        rect.bottom - tailHeight,
      ),
      AxisDirection.left => Rect.fromLTRB(
        rect.left + tailHeight,
        rect.top,
        rect.right,
        rect.bottom,
      ),
      AxisDirection.right => Rect.fromLTRB(
        rect.left,
        rect.top,
        rect.right - tailHeight,
        rect.bottom,
      ),
    };
    return radius.resolve(textDirection).toRRect(body);
  }

  AxisDirection? _physicalEdge(TextDirection? textDirection) {
    final rtl = textDirection == TextDirection.rtl;
    return switch (tailSide) {
      null => null,
      StratumOverlaySide.top => AxisDirection.up,
      StratumOverlaySide.bottom => AxisDirection.down,
      StratumOverlaySide.start =>
        rtl ? AxisDirection.right : AxisDirection.left,
      StratumOverlaySide.end => rtl ? AxisDirection.left : AxisDirection.right,
    };
  }

  /// The bubble's outline walked clockwise, with the tail spliced into [edge].
  Path _outlineWithTail(RRect bubble, AxisDirection edge) {
    final path = Path()..moveTo(bubble.left + bubble.tlRadiusX, bubble.top);
    _edge(
      path,
      edge: AxisDirection.up,
      target: edge,
      end: Offset(bubble.right - bubble.trRadiusX, bubble.top),
      bubble: bubble,
    );
    path.arcToPoint(
      Offset(bubble.right, bubble.top + bubble.trRadiusY),
      radius: bubble.trRadius,
    );
    _edge(
      path,
      edge: AxisDirection.right,
      target: edge,
      end: Offset(bubble.right, bubble.bottom - bubble.brRadiusY),
      bubble: bubble,
    );
    path.arcToPoint(
      Offset(bubble.right - bubble.brRadiusX, bubble.bottom),
      radius: bubble.brRadius,
    );
    _edge(
      path,
      edge: AxisDirection.down,
      target: edge,
      end: Offset(bubble.left + bubble.blRadiusX, bubble.bottom),
      bubble: bubble,
    );
    path.arcToPoint(
      Offset(bubble.left, bubble.bottom - bubble.blRadiusY),
      radius: bubble.blRadius,
    );
    _edge(
      path,
      edge: AxisDirection.left,
      target: edge,
      end: Offset(bubble.left, bubble.top + bubble.tlRadiusY),
      bubble: bubble,
    );
    path.arcToPoint(
      Offset(bubble.left + bubble.tlRadiusX, bubble.top),
      radius: bubble.tlRadius,
    );
    return path..close();
  }

  /// Draws the straight run of [edge] up to [end], with the tail when [edge]
  /// is the [target] edge.
  void _edge(
    Path path, {
    required AxisDirection edge,
    required AxisDirection target,
    required Offset end,
    required RRect bubble,
  }) {
    if (edge != target) {
      path.lineTo(end.dx, end.dy);
      return;
    }
    // The travel direction of a clockwise walk, and the way out of the bubble.
    final (travel, outward) = switch (edge) {
      AxisDirection.up => (const Offset(1, 0), const Offset(0, -1)),
      AxisDirection.right => (const Offset(0, 1), const Offset(1, 0)),
      AxisDirection.down => (const Offset(-1, 0), const Offset(0, 1)),
      AxisDirection.left => (const Offset(0, -1), const Offset(-1, 0)),
    };
    final centre = _tailCentre(bubble, edge);
    final half = tailWidth / 2;
    final sharpHeight = _sharpHeight(half);
    final tip = centre + outward * sharpHeight;
    final first = centre - travel * half;
    final last = centre + travel * half;
    // The tangent points where the tip's rounding meets the two flanks.
    final reach = tailTipRadius * sharpHeight / half;
    final firstTangent = tip + (first - tip) / (first - tip).distance * reach;
    final lastTangent = tip + (last - tip) / (last - tip).distance * reach;
    path
      ..lineTo(first.dx, first.dy)
      ..lineTo(firstTangent.dx, firstTangent.dy)
      ..arcToPoint(lastTangent, radius: const Radius.circular(tailTipRadius))
      ..lineTo(last.dx, last.dy)
      ..lineTo(end.dx, end.dy);
  }

  /// The height of the tail's flanks where they would meet in a point, so
  /// that the rounded tip, which falls short of that point, ends [tailHeight]
  /// out of the bubble.
  ///
  /// Solves `sharp - r * (slant / half - 1) = tailHeight` for `sharp`, where
  /// `slant` is the flank length from the base corner to the point and `r` is
  /// [tailTipRadius]: a quadratic in `sharp` whose larger root is the answer.
  double _sharpHeight(double half) {
    final ratio = tailTipRadius / half;
    final inset = tailHeight - tailTipRadius;
    final shrink = 1 - ratio * ratio;
    final root = math.sqrt(
      ratio * ratio * inset * inset + shrink * tailTipRadius * tailTipRadius,
    );
    return (inset + root) / shrink;
  }

  Offset _tailCentre(RRect bubble, AxisDirection edge) {
    final horizontal = edge == AxisDirection.up || edge == AxisDirection.down;
    final length = horizontal ? bubble.width : bubble.height;
    final (startInset, endInset) = switch (edge) {
      AxisDirection.up => (bubble.tlRadiusX, bubble.trRadiusX),
      AxisDirection.down => (bubble.blRadiusX, bubble.brRadiusX),
      AxisDirection.left => (bubble.tlRadiusY, bubble.blRadiusY),
      AxisDirection.right => (bubble.trRadiusY, bubble.brRadiusY),
    };
    final half = tailWidth / 2;
    final low = startInset + half;
    final high = math.max(low, length - endInset - half);
    final along = (length * tailOffset).clamp(low, high);
    return switch (edge) {
      AxisDirection.up => Offset(bubble.left + along, bubble.top),
      AxisDirection.down => Offset(bubble.left + along, bubble.bottom),
      AxisDirection.left => Offset(bubble.left, bubble.top + along),
      AxisDirection.right => Offset(bubble.right, bubble.top + along),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is OverlayBubbleBorder &&
      other.radius == radius &&
      other.tailWidth == tailWidth &&
      other.tailHeight == tailHeight &&
      other.tailSide == tailSide &&
      other.tailOffset == tailOffset &&
      other.side == side;

  @override
  int get hashCode =>
      Object.hash(radius, tailWidth, tailHeight, tailSide, tailOffset, side);
}
