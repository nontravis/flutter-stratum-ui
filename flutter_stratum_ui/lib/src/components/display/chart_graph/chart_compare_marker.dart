import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_diff.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_percent.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_text_height.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_today_marker.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Where a chart marks a change: at [position] across the plot, the last
/// [value] on the plot's y range [minY] to [maxY], and the change of
/// [percent].
///
/// Internal: no barrel exports this file.
@immutable
class ChartCompare {
  const new({
    required this.position,
    required this.value,
    required this.minY,
    required this.maxY,
    required this.percent,
  });

  /// The last point's place from 0 at the period start to 1 at its end.
  final double position;

  /// The last point's value.
  final double value;

  /// The lowest and highest value of the plot's y range.
  final double minY;
  final double maxY;

  /// The change from the compare value to the last value, in percent units.
  final double percent;

  /// The last value's place from 0 at the top of the plot to 1 at the bottom.
  double get valueFraction => (maxY - value) / (maxY - minY);

  /// The marker [t] of the way from [a] to [b], moving the place, the last
  /// value, and the y range the way the plot engine moves them, so the tip
  /// stays on the line; the percent is [b]'s at once.
  static ChartCompare lerp(ChartCompare a, ChartCompare b, double t) =>
      ChartCompare(
        position: _between(a.position, b.position, t),
        value: _between(a.value, b.value, t),
        minY: _between(a.minY, b.minY, t),
        maxY: _between(a.maxY, b.maxY, t),
        percent: b.percent,
      );

  /// This marker with the change of [percent].
  ChartCompare withPercent(double percent) => ChartCompare(
    position: position,
    value: value,
    minY: minY,
    maxY: maxY,
    percent: percent,
  );

  static double _between(double a, double b, double t) => a + (b - a) * t;

  @override
  bool operator ==(Object other) =>
      other is ChartCompare &&
      other.position == position &&
      other.value == value &&
      other.minY == minY &&
      other.maxY == maxY &&
      other.percent == percent;

  @override
  int get hashCode => Object.hash(position, value, minY, maxY, percent);

  /// The change from [compareValue] to [lastValue] in percent units, against
  /// the size of [compareValue] so a fall below a negative value reads as a
  /// fall; null when [compareValue] is 0, or either value or the change is
  /// not finite.
  static double? percentChange(num compareValue, num lastValue) {
    final compare = compareValue.toDouble();
    final last = lastValue.toDouble();
    if (!compare.isFinite || !last.isFinite || compare == 0) return null;
    final percent = (last - compare) / compare.abs() * 100;
    return percent.isFinite ? percent : null;
  }
}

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
      style: StratumTextStyle.number.s10.build(context),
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
      centeredLeft(position * size.width, childSize.width, size.width),
      top.clamp(0.0, room < 0 ? 0.0 : room),
    );
  }

  @override
  bool shouldRelayout(_MarkerDelegate oldDelegate) =>
      position != oldDelegate.position ||
      valueFraction != oldDelegate.valueFraction ||
      percent != oldDelegate.percent;
}
