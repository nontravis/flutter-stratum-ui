import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The indent of a tree row: [base] plus [step] for each level of [depth],
/// never wider than [maxWidth], with a guide line at each level when
/// [showGuideLines] is set; the lines stop where the indent stops growing.
///
/// It fills the height of its row. Library-internal: the barrel never
/// exports it; tests read it.
class TreeLevelSpace extends StatelessWidget {
  const new({
    super.key,
    required this.depth,
    required this.base,
    required this.step,
    required this.guideOffset,
    this.maxWidth = double.infinity,
    this.showGuideLines = false,
  });

  /// How many levels the row sits below the top of the tree.
  final int depth;

  /// The width of the level space at depth 0.
  final double base;

  /// The width each level of depth adds.
  final double step;

  /// The distance from the start of a level to its guide line, which is
  /// where the chevron of the row above it centers.
  final double guideOffset;

  /// The widest the level space grows; it never takes less than [base].
  final double maxWidth;

  /// Whether a guide line paints at each level.
  final bool showGuideLines;

  /// The width of the level space of a row at [depth], held to [maxWidth].
  static double widthAt(
    int depth, {
    required double base,
    required double step,
    double maxWidth = double.infinity,
  }) => math.min(base + depth * step, math.max(base, maxWidth));

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    return ContainerLayout(
      style: WidgetStyle(
        width: widthAt(depth, base: base, step: step, maxWidth: maxWidth),
      ),
      child: CustomPaint(
        painter: showGuideLines && depth > 0
            ? _GuideLinePainter(
                depth: depth,
                base: base,
                step: step,
                maxWidth: math.max(base, maxWidth),
                offset: guideOffset,
                color: theme.color.border.defaults.normal,
                textDirection: Directionality.of(context),
              )
            : null,
      ),
    );
  }
}

/// Paints one vertical line at each level, counted from the start edge of
/// the ambient text direction.
class _GuideLinePainter extends CustomPainter {
  const new({
    required this.depth,
    required this.base,
    required this.step,
    required this.maxWidth,
    required this.offset,
    required this.color,
    required this.textDirection,
  });

  /// The stroke width of a guide line.
  static const _strokeWidth = 1.0;

  final int depth;
  final double base;
  final double step;
  final double maxWidth;
  final double offset;
  final Color color;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = _strokeWidth;
    for (var level = 0; level < depth; level++) {
      if (base + level * step >= maxWidth) break;
      final fromStart = base + level * step + offset;
      final x = textDirection == TextDirection.ltr
          ? fromStart
          : size.width - fromStart;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_GuideLinePainter oldDelegate) =>
      oldDelegate.depth != depth ||
      oldDelegate.base != base ||
      oldDelegate.step != step ||
      oldDelegate.maxWidth != maxWidth ||
      oldDelegate.offset != offset ||
      oldDelegate.color != color ||
      oldDelegate.textDirection != textDirection;
}
