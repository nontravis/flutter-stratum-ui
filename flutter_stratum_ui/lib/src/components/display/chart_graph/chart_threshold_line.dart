import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_text_height.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The length of each dash and of each gap between dashes.
const double _dashLength = 4;

/// The space over the middle of the line, before the label's own padding.
const double _lineInset = 1;

final StratumTextStyle _labelStyle = StratumTextStyle.body.s12.regular;

/// The box the label takes: above the line's start, or below with no room
/// above.
///
/// Measured from the plot's start edge, so right-to-left text mirrors it. The
/// line lies at [y], the box keeps [gap] px from it, and a [label] wider than
/// the [plot] takes the plot's width.
@internal
Rect chartThresholdLabelRect({
  required Size plot,
  required double y,
  required Size label,
  required double gap,
}) {
  final above = y - gap - label.height;
  return Rect.fromLTWH(
    0,
    above >= 0 ? above : y + gap,
    math.min(label.width, plot.width),
    label.height,
  );
}

/// The box the label of [threshold] takes in [plot] with its line at [y], as
/// [chartThresholdLabelRect] places it; null with no label.
@internal
Rect? chartThresholdLabelBox(
  BuildContext context,
  StratumChartThreshold threshold, {
  required Size plot,
  required double y,
  ThemeMode? themeMode,
}) {
  final label = threshold.label;
  if (label == null) return null;
  final space = StratumTheme.of(context, themeMode: themeMode).space;
  final padding = EdgeInsets.symmetric(horizontal: space.xs4);
  final text = chartTextLayout(
    context,
    text: label,
    style: _labelStyle.build(context),
    maxWidth: math.max(0, plot.width - padding.horizontal),
    maxLines: 1,
  ).size;
  return chartThresholdLabelRect(
    plot: plot,
    y: y,
    label: padding.inflateSize(text),
    gap: space.xs5 + _lineInset,
  );
}

/// The [threshold] of a chart over its plot, its line at the place of the
/// value on the range [minY] to [maxY].
///
/// The value and the range each move to a new one, as the plot engine moves
/// them, so the line stays on its value; the first build places it at once.
///
/// Internal: no barrel exports this file.
class ChartThresholdMarker extends ImplicitlyAnimatedWidget {
  const new({
    super.key,
    required this.threshold,
    required this.minY,
    required this.maxY,
    required super.duration,
    super.curve,
    this.themeMode,
  });

  final StratumChartThreshold threshold;
  final double minY;
  final double maxY;
  final ThemeMode? themeMode;

  @override
  AnimatedWidgetBaseState<ChartThresholdMarker> createState() =>
      _ChartThresholdMarkerState();
}

class _ChartThresholdMarkerState
    extends AnimatedWidgetBaseState<ChartThresholdMarker> {
  Tween<double>? _value;
  Tween<double>? _minY;
  Tween<double>? _maxY;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    Tween<double>? toward(Tween<double>? tween, double target) =>
        visitor(tween, target, (value) => Tween<double>(begin: value as double))
            as Tween<double>?;
    _value = toward(_value, widget.threshold.value.toDouble());
    _minY = toward(_minY, widget.minY);
    _maxY = toward(_maxY, widget.maxY);
  }

  @override
  Widget build(BuildContext context) {
    final maxY = _maxY!.evaluate(animation);
    final range = maxY - _minY!.evaluate(animation);
    return ChartThresholdLine(
      threshold: widget.threshold,
      level: (maxY - _value!.evaluate(animation)) / range,
      themeMode: widget.themeMode,
    );
  }
}

/// The dashed line of a [threshold] across the plot it fills, at [level] from
/// 0 at the top to 1 at the bottom, with its label above the line's start, or
/// below it with no room above.
///
/// The label keeps to one line and ends in an ellipsis when the plot is
/// narrower; a null label draws the line alone. Right-to-left text mirrors
/// both.
///
/// Internal: no barrel exports this file.
class ChartThresholdLine extends StatelessWidget {
  const new({
    super.key,
    required this.threshold,
    required this.level,
    this.themeMode,
  });

  final StratumChartThreshold threshold;
  final double level;
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final text = theme.color.text;
    final border = theme.color.border.color;
    final (textColor, lineColor) = switch (threshold.color) {
      StratumChartThresholdColor.warning => (
        text.color.warning,
        border.warning,
      ),
      StratumChartThresholdColor.negative => (
        text.color.negative,
        border.negative,
      ),
      StratumChartThresholdColor.positive => (
        text.color.positive,
        border.positive,
      ),
      StratumChartThresholdColor.brand => (text.color.brand, border.brand),
      StratumChartThresholdColor.neutral => (
        text.defaults.primary,
        border.gray,
      ),
    };
    final thickness = theme.border.md;
    final label = threshold.label;
    return LayoutBuilder(
      builder: (context, constraints) {
        final plot = constraints.biggest;
        final y = level * plot.height;
        return StackLayout(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: y - thickness / 2,
              height: thickness,
              child: CustomPaint(
                painter: _DashPainter(
                  color: lineColor,
                  thickness: thickness,
                  textDirection: Directionality.of(context),
                ),
              ),
            ),
            if (label != null)
              _label(
                context,
                label,
                _labelStyle.color(textColor).build(context),
                plot: plot,
                y: y,
              ),
          ],
        );
      },
    );
  }

  Widget _label(
    BuildContext context,
    String label,
    TextStyle style, {
    required Size plot,
    required double y,
  }) {
    final space = StratumTheme.of(context, themeMode: themeMode).space;
    final box = chartThresholdLabelBox(
      context,
      threshold,
      plot: plot,
      y: y,
      themeMode: themeMode,
    );
    if (box == null) return const SizedBox.shrink();
    return PositionedDirectional(
      start: box.left,
      top: box.top,
      width: box.width,
      height: box.height,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: space.xs4),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      ),
    );
  }
}

/// Paints dashes across its width from the start edge.
class _DashPainter extends CustomPainter {
  const new({
    required this.color,
    required this.thickness,
    required this.textDirection,
  });

  final Color color;
  final double thickness;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    Offset at(double fromStart) => Offset(
      textDirection == TextDirection.rtl ? size.width - fromStart : fromStart,
      size.height / 2,
    );
    for (var x = 0.0; x < size.width; x += _dashLength * 2) {
      final end = math.min(x + _dashLength, size.width);
      canvas.drawLine(at(x), at(end), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.thickness != thickness ||
      oldDelegate.textDirection != textDirection;
}
