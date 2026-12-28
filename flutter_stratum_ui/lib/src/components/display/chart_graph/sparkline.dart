import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows which way a number has moved lately: a tiny line through [values],
/// first to last, with no axis, label, or card.
///
/// The lowest value sits at the bottom and the highest at the top; equal
/// values, or one value, draw a flat line in the middle. A value that is not
/// finite is left out, and with no value nothing draws while the box keeps its
/// place. Under right-to-left text the line runs from the right.
///
/// [trendColor] says whether the move is good, which the direction of the line
/// does not: a rising cost is negative. [size] is medium, 32 by 12 px, or
/// small, 24 by 9 px; [customWidth] sets the line's length alone. The stroke
/// stays 1.5 px.
///
/// ## Use when
///
/// - The course of a number matters more than each value, beside the number or
///   in a table row
///
/// ## Don't use when
///
/// - The reader must read a value or a date; use a line chart instead
///
/// ## Accessibility
///
/// - Silent without [semanticsLabel]; with one it reads as one image with that
///   label, and an empty label stops a debug build
/// - The number beside the line, or the label, says the direction, so color
///   alone never carries it
/// - Takes no focus, pointer, or key, and moves nothing
// The height follows the size step, so a line takes a custom width alone.
// ignore: stratum_lint/stratum_custom_size_forwarding
class StratumSparkline extends StratumStatelessWidget {
  const new({
    super.key,
    required this.values,
    this.semanticsLabel,
    this.trendColor = StratumTrendColor.neutral,
    super.size,
    super.customWidth,
    super.themeMode,
    this.customStyle,
  }) : assert(
         semanticsLabel != '',
         'StratumSparkline.semanticsLabel must not be empty; leave it null '
         'for a line a screen reader skips.',
       );

  /// The real values, first to last.
  final List<num> values;

  /// What a screen reader reads, such as "Sales, rising over 30 days".
  final String? semanticsLabel;

  /// Whether the move is good, bad, or neither.
  final StratumTrendColor trendColor;

  /// The line's own style over the theme's; `foregroundColor` colors the line.
  final WidgetStyle? customStyle;

  static const List<WidgetSize> _steps = [WidgetSize.small, WidgetSize.medium];

  @override
  Widget build(BuildContext context) {
    final icon = StratumTheme.of(context).color.icon;
    final fit = resolveBoxSize(
      context,
      boxOf: (step) => _boxOf(step).height,
      steps: _steps,
      bounds: customStyle,
    );
    final box = _boxOf(fit.step);
    var style = resolveStyle(
      context,
      WidgetStyle(
        width: fit.width ?? box.width,
        height: box.height,
        foregroundColor: switch (trendColor) {
          StratumTrendColor.positive => icon.color.positive,
          StratumTrendColor.negative => icon.color.negative,
          StratumTrendColor.neutral => icon.defaults.secondary,
        },
      ),
      customStyle,
    );
    if (style.hasWindowOverrides) {
      style = style.resolve(resolveWindowSize(context));
    }
    final line = ContainerLayout(
      style: style,
      child: CustomPaint(
        painter: _SparklinePainter(
          values: [
            for (final value in values)
              if (value.isFinite) value.toDouble(),
          ],
          color: style.foregroundColor!,
          isRightToLeft: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
    final label = semanticsLabel;
    if (label == null) return line;
    return Semantics(container: true, image: true, label: label, child: line);
  }

  static Size _boxOf(WidgetSize step) => switch (step) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => const Size(24, 9),
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => const Size(32, 12),
  };
}

/// Paints [values] as one line of straight segments across the whole box.
class _SparklinePainter extends CustomPainter {
  const new({
    required this.values,
    required this.color,
    required this.isRightToLeft,
  });

  /// Finite values alone.
  final List<double> values;
  final Color color;
  final bool isRightToLeft;

  static const double _stroke = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    // Half the stroke in from each side, so no peak or end is cut.
    const inset = _stroke / 2;
    final length = size.width - _stroke;
    final rise = size.height - _stroke;
    var lowest = values.first;
    var highest = values.first;
    for (final value in values) {
      if (value < lowest) lowest = value;
      if (value > highest) highest = value;
    }
    final range = highest - lowest;
    Offset pointAt(int index, double value) {
      final along = values.length == 1 ? 0.0 : index / (values.length - 1);
      final x = inset + along * length;
      final up = range == 0 ? 0.5 : (value - lowest) / range;
      return Offset(
        isRightToLeft ? size.width - x : x,
        inset + (1 - up) * rise,
      );
    }

    final points = [
      for (final (index, value) in values.indexed) pointAt(index, value),
      // One value has no second point to run to: it runs to the far end.
      if (values.length == 1)
        pointAt(0, values.first) + Offset(isRightToLeft ? -length : length, 0),
    ];
    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter oldDelegate) =>
      color != oldDelegate.color ||
      isRightToLeft != oldDelegate.isRightToLeft ||
      !listEquals(values, oldDelegate.values);
}
