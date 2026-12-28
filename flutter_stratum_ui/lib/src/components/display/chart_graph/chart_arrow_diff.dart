import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_fit.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_percent.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows the direction and size of a change between two chart values: a
/// dashed arrow and the signed [percent] beside it.
///
/// Also called: Chart Diff, Percent Change.
///
/// A [percent] above zero draws the arrow rising in the positive color with
/// a "+" sign and the text above it; below zero it draws the arrow falling in
/// the negative color with a "−" sign and the text below it. The text shows
/// two decimals in the locale's digits and decimal mark, such as "+1.54%".
/// A change that rounds to zero draws no arrow and shows "0.00%" in the
/// neutral text color. The widget hugs its content.
///
/// ## Use when
///
/// - An annotation compares a current value with a prior value, target, or
///   benchmark
///
/// ## Don't use when
///
/// - The marker shows where estimates begin or where today sits on the time
///   axis; use the estimate or today line instead
///
/// ## Accessibility
///
/// - Reads as one node in words, such as "Up 1.54 percent", "Down 3.20
///   percent", or "No change"; [upLabel], [downLabel], and [noChangeLabel]
///   replace the whole phrase
/// - Direction never rests on color: the arrow's shape and the sign carry it
/// - Takes no focus and no tap, and moves nothing
class StratumChartArrowDiff extends StratumStatelessWidget {
  const new({
    super.key,
    required this.percent,
    this.upLabel,
    this.downLabel,
    this.noChangeLabel,
    this.customStyle,
  }) : assert(
         // `isFinite` is not const-evaluable; a NaN comparison is false.
         percent > double.negativeInfinity && percent < double.infinity,
         'StratumChartArrowDiff.percent must be a finite number.',
       );

  /// The change in percent units, such as 1.54 for "+1.54%"; negative for a
  /// fall. Must be finite: debug builds assert, and a release build shows a
  /// non-finite value as no change.
  final double percent;

  /// What a screen reader reads for a rise, in place of "Up 1.54 percent";
  /// null reads the built-in phrase.
  final String? upLabel;

  /// What a screen reader reads for a fall, in place of "Down 1.54 percent";
  /// null reads the built-in phrase.
  final String? downLabel;

  /// What a screen reader reads for no change, in place of "No change"; null
  /// reads the built-in phrase.
  final String? noChangeLabel;

  /// The diff's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  static const double _arrowWidth = 6;

  /// The height of the dashed arrow of a diff on its own.
  static const double arrowHeight = 54;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    // Rounded first, so a change that shows as 0.00 is the zero case and
    // never a signed "+0.00%".
    final isZero = roundedChartPercent(percent) == 0;
    final rises = percent > 0;
    final textColor = isZero
        ? theme.color.text.defaults.primary
        : rises
        ? theme.color.text.color.positive
        : theme.color.text.color.negative;
    // A slot narrower than the percent keeps it on one line, spilling evenly
    // past both sides so it stays centered on the arrow.
    final text = OverflowBox(
      maxWidth: double.infinity,
      fit: OverflowBoxFit.deferToChild,
      child: Text(
        chartDiffText(percent, builtInLocaleOf(context)),
        softWrap: false,
        textAlign: TextAlign.center,
        style: StratumTextStyle.number.s10.color(textColor).build(context),
      ),
    );
    final box = resolveStyle(context, const WidgetStyle(), customStyle);
    return Semantics(
      container: true,
      label: chartChangeReading(
        context,
        percent,
        up: upLabel,
        down: downLabel,
        noChange: noChangeLabel,
      ),
      excludeSemantics: true,
      child: ColumnLayout(
        style: box,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: switch (ChartArrowFit.maybeOf(context)) {
          final fit? => [_fitted(context, fit, text)],
          null when isZero => [text],
          null => [
            if (rises) text,
            _arrow(context, arrowHeight, rises: rises),
            if (!rises) text,
          ],
        },
      ),
    );
  }

  /// The arrow [fit] sizes, with [text] placed by it and taking no room.
  Widget _fitted(BuildContext context, ChartArrowFit fit, Widget text) =>
      SizedBox(
        width: _arrowWidth,
        height: fit.length,
        child: StackLayout(
          clipBehavior: Clip.none,
          children: [
            if (fit.length > 0) _arrow(context, fit.length, rises: fit.rises),
            Positioned(
              left: 0,
              right: 0,
              top: fit.textOffset.dy,
              child: Transform.translate(
                offset: Offset(fit.textOffset.dx, 0),
                child: text,
              ),
            ),
          ],
        ),
      );

  /// The arrow with its head up when [rises], in the color of [percent].
  Widget _arrow(BuildContext context, double height, {required bool rises}) {
    final colors = StratumTheme.of(context).color;
    final isGain = percent > 0;
    return SizedBox(
      width: _arrowWidth,
      height: height,
      child: CustomPaint(
        painter: _ArrowPainter(
          rises: rises,
          lineColor: isGain
              ? colors.border.color.positive
              : colors.border.color.negative,
          markColor: isGain
              ? colors.icon.color.positive
              : colors.icon.color.negative,
        ),
      ),
    );
  }
}

/// Paints the dashed line, its head at the tip, and its flat base at the far
/// end, in a box 6 px wide; Figma draws it 54 px tall.
class _ArrowPainter extends CustomPainter {
  const new({
    required this.rises,
    required this.lineColor,
    required this.markColor,
  });

  final bool rises;
  final Color lineColor;
  final Color markColor;

  static const double _headWidth = 5;
  static const double _headHeight = 4;
  static const double _dash = 2;
  static const double _gap = 2;
  static const double _stroke = 1;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final lineStart = rises ? _headHeight : 0.0;
    final lineEnd = rises ? size.height : size.height - _headHeight;
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = _stroke;
    for (var y = lineStart; y < lineEnd; y += _dash + _gap) {
      canvas.drawLine(
        Offset(centerX, y),
        Offset(centerX, (y + _dash).clamp(lineStart, lineEnd)),
        linePaint,
      );
    }
    final markPaint = Paint()..color = markColor;
    const halfHead = _headWidth / 2;
    final head = Path()
      ..moveTo(centerX, rises ? 0 : size.height)
      ..lineTo(
        centerX - halfHead,
        rises ? _headHeight : size.height - _headHeight,
      )
      ..lineTo(
        centerX + halfHead,
        rises ? _headHeight : size.height - _headHeight,
      )
      ..close();
    canvas
      ..drawPath(head, markPaint)
      ..drawRect(
        Rect.fromLTWH(
          0,
          rises ? size.height - _stroke : 0,
          size.width,
          _stroke,
        ),
        markPaint,
      );
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) =>
      rises != oldDelegate.rises ||
      lineColor != oldDelegate.lineColor ||
      markColor != oldDelegate.markColor;
}
