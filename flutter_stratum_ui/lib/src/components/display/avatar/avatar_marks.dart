import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_dot.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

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
    required this.metrics,
    this.counterMetrics,
  });

  /// Whether the box is round; else the ring and the marks follow the squared
  /// corners.
  final bool isCircle;

  /// The size step whose theme radius token rounds a squared box's ring.
  final WidgetSize step;

  /// The side of the box; a circle's marks move in by the share of what it
  /// adds to the side of [metrics], so they rest on the circle.
  final double side;

  /// The lengths of the ring, the dot, and the count's cut-out and insets.
  final StratumAvatarMetrics metrics;

  /// The avatar box the marks surround.
  final Widget child;

  final StratumBadgeColor? statusRingColor;
  final ColorEnum? statusDotColor;

  /// Shows a badge only above zero.
  final int? badgeCount;

  /// The lengths of the corner counter drawn from `large` up; null draws the
  /// counter's own step.
  final StratumCounterMetrics? counterMetrics;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final ring = statusRingColor;
    final dot = statusDotColor;
    final count = badgeCount ?? 0;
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
            inset: _circleInset(metrics.circleDotInset),
            mark: _dot(theme, dot),
          ),
        if (count > 0)
          _corner(
            theme,
            bottom: false,
            inset: _circleInset(metrics.circleBadgeInset),
            mark: _badge(theme, count),
          ),
      ],
    );
  }

  /// The tabulated [inset] on a circle, moved by what [side] adds to the side
  /// of [metrics]; 0 on a squared box, whose marks sit on the corner.
  double _circleInset(double inset) =>
      isCircle ? inset + (side - metrics.side) * _circleCornerShare : 0;

  Widget _ring(StratumTheme theme, StratumBadgeColor color) {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: AvatarRingPainter(
            color: _ringColor(theme.color.border.color, color),
            width: metrics.ringWidth,
            gap: metrics.ringGap,
            innerRadius: isCircle ? null : _ringRadiusOf(theme.radius),
          ),
        ),
      ),
    );
  }

  /// The inner corner radius of a squared ring: the theme's `radius.sm` at the
  /// tiny step; at small `radius.md`; and from medium up `radius.lg`.
  double _ringRadiusOf(StratumRadiusTokens radius) => switch (step) {
    WidgetSize.extraTiny || WidgetSize.tiny => radius.sm,
    WidgetSize.small => radius.md,
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => radius.lg,
  };

  Widget _dot(StratumTheme theme, ColorEnum color) {
    final side = metrics.statusDot;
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
      metrics: counterMetrics,
    ),
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small ||
    WidgetSize.medium => _dot(theme, ColorEnum.red),
  };

  /// Places [mark] in its page-colored cut-out, its own edges [inset] in from
  /// the box's [bottom] or top end corner, the cut-out outside.
  Widget _corner(
    StratumTheme theme, {
    required bool bottom,
    required double inset,
    required Widget mark,
  }) {
    final cutOut = metrics.cutOut;
    final ringed = IgnorePointer(
      child: ExcludeSemantics(
        child: ContainerLayout(
          style: WidgetStyle(
            padding: SpaceDirectional.insetAll(cutOut),
            backgroundColor: theme.color.background.defaults.normal,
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
