import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/src.dart';

/// How far in from the box's corner, per unit of side, the center of a mark
/// resting on a circle at 45 degrees lies along each axis.
final double _circleCornerShare = (1 - math.cos(math.pi / 4)) / 2;

/// Lays the status ring, the status dot, and the count badge over an avatar
/// box, all outside its layout: the stack keeps the box's size.
///
/// The dot sits at the bottom end and the badge at the top end, mirrored in
/// right to left: on a circle each rests on the circle at 45 degrees, on a
/// squared box on its corner. No mark takes a pointer or reads to a screen
/// reader, so the box alone is the tap area and the avatar's label reads
/// every mark.
/// Internal: no barrel exports this file.
class AvatarMarks extends StatelessWidget {
  const new({
    super.key,
    required this.isCircle,
    required this.step,
    required this.side,
    required this.child,
    this.statusRingColor,
    this.statusDotColor,
    this.badgeCount,
  });

  /// Whether the box is round; else the ring and the marks follow the squared
  /// corners.
  final bool isCircle;

  /// The size step whose ladders give each mark's numbers.
  final WidgetSize step;

  /// The side of the box; a circle's marks move in by the share of what it
  /// adds to the step's own side, so they rest on the circle.
  final double side;

  /// The avatar box the marks surround.
  final Widget child;

  final StratumBadgeColor? statusRingColor;
  final ColorEnum? statusDotColor;

  /// Shows a badge only above zero.
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final ring = statusRingColor;
    final dot = statusDotColor;
    final count = badgeCount ?? 0;
    final ladder = theme.component.avatar;
    // A stack even with no mark, so a mark coming or going keeps the box's
    // element, and with it the box's focus and its loaded picture.
    return StackLayout(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        child,
        if (ring != null) _ring(theme, ring),
        if (dot != null)
          _corner(
            theme,
            bottom: true,
            inset: _circleInset(ladder, ladder.circleDotInset(step)),
            mark: _dot(theme, dot),
          ),
        if (count > 0)
          _corner(
            theme,
            bottom: false,
            inset: _circleInset(ladder, ladder.circleBadgeInset(step)),
            mark: _badge(theme, count),
          ),
      ],
    );
  }

  /// The step's tabulated [inset] on a circle, moved by what [side] adds to the
  /// step's own side; 0 on a squared box, whose marks sit on the corner.
  double _circleInset(StratumAvatarLadders ladder, double inset) =>
      isCircle ? inset + (side - ladder.side(step)) * _circleCornerShare : 0;

  Widget _ring(StratumTheme theme, StratumBadgeColor color) {
    final ladder = theme.component.avatar;
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: AvatarRingPainter(
            color: _ringColor(theme.color.border.color, color),
            width: ladder.ringWidth(step),
            gap: ladder.ringGap(step),
            innerRadius: isCircle ? null : ladder.ringRadius(step),
          ),
        ),
      ),
    );
  }

  Widget _dot(StratumTheme theme, ColorEnum color) {
    final side = theme.component.avatar.statusDot(step);
    return StratumStatusDot.decorative(
      color: color,
      customStyle: WidgetStyle(width: side, height: side),
    );
  }

  /// A small red counter from `large` up; below, a red dot.
  Widget _badge(StratumTheme theme, int count) => switch (step) {
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => StratumCounter(
      count: count,
      color: StratumBadgeColor.red,
      size: WidgetSize.small,
    ),
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small ||
    WidgetSize.medium => _dot(theme, ColorEnum.red),
  };

  /// Places [mark] in its white cut-out with its own edges [inset] in from the
  /// box's [bottom] or top end corner, the cut-out outside.
  Widget _corner(
    StratumTheme theme, {
    required bool bottom,
    required double inset,
    required Widget mark,
  }) {
    final cutOut = theme.component.avatar.cutOut(step);
    final ringed = IgnorePointer(
      child: ExcludeSemantics(
        child: ContainerLayout(
          style: WidgetStyle(
            padding: SpaceDirectional.insetAll(cutOut),
            backgroundColor: theme.color.border.color.white,
            borderRadius: BorderRadius.circular(theme.radius.full),
          ),
          child: mark,
        ),
      ),
    );
    final edge = inset - cutOut;
    return PositionedDirectional(
      top: bottom ? null : edge,
      bottom: bottom ? edge : null,
      end: edge,
      child: ringed,
    );
  }
}

/// Strokes the status ring [gap] outside the box it paints over, so the ring
/// never enters layout.
///
/// - [innerRadius]: the corner radius of the ring's inner edge; null rounds
///   the ring fully.
class AvatarRingPainter extends CustomPainter {
  const new({
    required this.color,
    required this.width,
    required this.gap,
    this.innerRadius,
  });

  final Color color;
  final double width;
  final double gap;
  final double? innerRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final band = (Offset.zero & size).inflate(gap + width / 2);
    final radius = switch (innerRadius) {
      null => band.shortestSide / 2,
      final inner => inner + width / 2,
    };
    canvas.drawRRect(
      RRect.fromRectAndRadius(band, Radius.circular(radius)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(AvatarRingPainter oldDelegate) =>
      color != oldDelegate.color ||
      width != oldDelegate.width ||
      gap != oldDelegate.gap ||
      innerRadius != oldDelegate.innerRadius;
}

/// The ring's border color: the hue's, or black's or white's.
Color _ringColor(StratumColorBorderColorTokens t, StratumBadgeColor color) =>
    switch (color.hue) {
      final hue? => t[hue] ?? t.brand,
      null => color == StratumBadgeColor.black ? t.black : t.white,
    };
