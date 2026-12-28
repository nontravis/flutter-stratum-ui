import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_compare.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_diff.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_percent.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_text_height.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The compare marker over a plot: a [StratumChartArrowDiff] whose arrow tip
/// rests on the last value, centered on the last point's place in the
/// period.
///
/// The place follows the text direction, so right-to-left text mirrors it.
/// A change that rounds to zero has no arrow, so its text sits centered on
/// the last value. The whole marker stays inside the plot: near an edge it
/// slides along the edge, and its tip then leaves the last value.
///
/// Internal: no barrel exports this file.
class ChartCompareMarker extends StatelessWidget {
  const new({super.key, required this.compare});

  final ChartCompare compare;

  /// The height the marker for [percent] lays out at: the text of the diff,
  /// and its arrow when the change does not round to zero.
  static double heightAt(BuildContext context, double percent) {
    final text = chartTextHeight(
      context,
      text: '0',
      style: StratumTextStyle.number.s10.colorPrimary.build(context),
      maxWidth: double.infinity,
    );
    return roundedChartPercent(percent) == 0
        ? text
        : text + StratumChartArrowDiff.arrowHeight;
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return CustomSingleChildLayout(
      delegate: _MarkerDelegate(
        position: isRtl ? 1 - compare.position : compare.position,
        valueFraction: compare.valueFraction,
        percent: compare.percent,
      ),
      child: StratumChartArrowDiff(percent: compare.percent),
    );
  }
}

/// Places the diff so its arrow tip rests on the last value and keeps the
/// whole diff inside the plot.
class _MarkerDelegate extends SingleChildLayoutDelegate {
  const new({
    required this.position,
    required this.valueFraction,
    required this.percent,
  });

  /// The last point's place from 0 at the plot's left edge to 1 at its right.
  final double position;
  final double valueFraction;
  final double percent;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final tip = valueFraction * size.height;
    final textHeight = childSize.height - StratumChartArrowDiff.arrowHeight;
    final top = switch (roundedChartPercent(percent)) {
      0 => tip - childSize.height / 2,
      _ when percent > 0 => tip - textHeight,
      _ => tip - StratumChartArrowDiff.arrowHeight,
    };
    final room = size.height - childSize.height;
    return Offset(
      _centeredLeft(position * size.width, childSize.width, size.width),
      top.clamp(0.0, room < 0 ? 0.0 : room),
    );
  }

  @override
  bool shouldRelayout(_MarkerDelegate oldDelegate) =>
      position != oldDelegate.position ||
      valueFraction != oldDelegate.valueFraction ||
      percent != oldDelegate.percent;
}

/// The left edge of a box [width] wide centered on [anchorX] and kept inside
/// a plot [plotWidth] wide; a box wider than the plot sits at 0.
double _centeredLeft(double anchorX, double width, double plotWidth) {
  final room = plotWidth - width;
  return (anchorX - width / 2).clamp(0.0, room < 0 ? 0.0 : room);
}
