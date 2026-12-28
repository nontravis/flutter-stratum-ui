import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_compare.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_pins.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_compare_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_point_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_threshold_line.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_today_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_value_rows.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// How a chart moves to new data: over [duration] on [curve], the one pair
/// the plot engine and the markers over it share.
///
/// Internal: no barrel exports this file.
class ChartMotion {
  const new({required this.duration, required this.curve});

  /// The theme's normal level: its duration, none while
  /// `context.reducesMotion` is true, on its curve or, with none, the
  /// default sine curve.
  factory of(BuildContext context, StratumAnimation animation) => ChartMotion(
    duration: loadingFillDuration(context, animation),
    curve: animation.normal.curve ?? Curves.easeInOutSine,
  );

  /// A chart that draws at once.
  static const ChartMotion none = ChartMotion(
    duration: Duration.zero,
    curve: Curves.easeInOutSine,
  );

  final Duration duration;
  final Curve curve;
}

/// The frame of a line or bar chart: it fills its parent's width at the
/// default height of [StratumChartMetrics] for the layout and direction of
/// [grid] (full and unmirrored with no grid), or at [customHeight], around the
/// [plot], over the value rows of [grid] when it is given, with the
/// [topDates] above the plot and the [bottomDates] under it; either needs a
/// [grid]. The frame keeps its height: a compare marker with a percent taller
/// than the frame as laid out, a parent's tight height included, gives way;
/// one that shows may widen the range of [grid] to keep room for its percent.
/// When the date rows would leave the plot under half of the frame, or too
/// short for that room or for the today card to stay off the dates, the top
/// date row hides first, then the bottom one.
/// While [loading] the markers over the plot are left out; the caller hands in
/// the loading [plot].
///
/// Every part it draws is left out of semantics; the [overlay], a
/// `ChartReadingOverlay`, fills the plot's box and keeps its own nodes.
///
/// The markers move to a new place by [motion], the plot's own, so they stay
/// with the data; the first build places them at once.
///
/// The parent must give a bounded width; an unbounded one fails a debug
/// assert. A [customHeight] that is not finite or not above zero fails a
/// debug assert, and release takes the default.
///
/// Internal: no barrel exports this file.
class ChartFrame extends StatelessWidget {
  const new({
    super.key,
    this.grid,
    this.topDates,
    this.bottomDates,
    this.today,
    this.compare,
    this.threshold,
    this.pins,
    this.plotFor,
    this.motion = ChartMotion.none,
    this.overlay,
    required this.plot,
    this.customHeight,
    this.loading = false,
  });

  final double? customHeight;
  final ChartGrid? grid;
  final ChartDates? topDates;
  final ChartDates? bottomDates;
  final ChartToday? today;
  final ChartCompare? compare;

  /// The line to draw at a value of [grid], which must hold it, or null for
  /// none.
  final StratumChartThreshold? threshold;

  /// The labels pinned to points of the plot's lines, over [grid], or null for
  /// none.
  final ChartPins? pins;
  final bool loading;
  final ChartMotion motion;
  final Widget? overlay;
  final Widget plot;

  /// Builds the plot for a grid whose range the compare marker widened, in
  /// place of [plot].
  final Widget Function(ChartGrid shown)? plotFor;

  /// The frame height for [customHeight]: itself when finite and above zero,
  /// else the default of [StratumChartMetrics] for [layout] and [isMirrored].
  static double heightFor(
    double? customHeight, {
    StratumChartLayout layout = StratumChartLayout.full,
    bool isMirrored = false,
  }) => _isLength(customHeight)
      ? customHeight!
      : const StratumChartMetrics().defaultHeightOf(
          layout,
          isMirrored: isMirrored,
        );

  static bool _isLength(double? value) =>
      value != null && value.isFinite && value > 0;

  /// The plot with the threshold over it, then the today marker, then the
  /// pinned labels, then the compare marker when [showsCompare], when there are
  /// any and the chart is not [loading].
  ///
  /// The plot sits at the same place in the same widgets whether or not a
  /// marker shows, so a marker toggling never remounts the engine and drops
  /// its animation.
  Widget _marked(
    double baseline, {
    required ChartMarkerRoom? room,
    required bool showsCompare,
    double bottomRoom = 0,
    double lineLead = 0,
  }) {
    final today = this.today;
    final threshold = this.threshold;
    final shown = room?.grid;
    var compare = this.compare;
    final isPercentAbove = room?.isPercentAbove ?? (compare?.percent ?? 0) >= 0;
    if (shown != null) {
      compare = compare?.copyWith(minY: shown.minY, maxY: shown.maxY);
    }
    final pins = shown == null
        ? null
        : this.pins?.copyWith(minY: shown.minY, maxY: shown.maxY);
    // Built once, so the zero row's move does not place the labels again.
    final pinned = pins == null || loading
        ? null
        : LayoutBuilder(
            builder: (context, constraints) => ChartPointLabels(
              pins: pins,
              placed: _placedPins(
                context,
                pins,
                plot: constraints.biggest,
                baseline: baseline,
                bottomRoom: bottomRoom,
                compare: showsCompare ? compare : null,
                isPercentAbove: isPercentAbove,
              ),
              plot: constraints.biggest,
              duration: motion.duration,
              curve: motion.curve,
              themeMode: shown?.themeMode,
            ),
          );
    return TweenAnimationBuilder<double>(
      tween: Tween(end: baseline),
      duration: motion.duration,
      curve: motion.curve,
      child: shown == null || identical(shown, grid)
          ? plot
          : plotFor?.call(shown) ?? plot,
      builder: (context, animatedBaseline, plot) => StackLayout(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          plot!,
          if (!loading && threshold != null && shown != null)
            ChartThresholdMarker(
              threshold: threshold,
              minY: shown.minY,
              maxY: shown.maxY,
              themeMode: shown.themeMode,
              duration: motion.duration,
              curve: motion.curve,
            ),
          if (!loading && today != null)
            ChartTodayMarker(
              today: today,
              baseline: animatedBaseline,
              bottomRoom: bottomRoom,
              lineLead: lineLead,
            ),
          ?pinned,
          if (showsCompare && compare != null)
            _compareMarker(compare, isPercentAbove: isPercentAbove),
        ],
      ),
    );
  }

  /// Where the labels of [pins] stand in [plot], at rest: clear of the change
  /// marker of [compare] and of the today card, and off the threshold's label
  /// when one of their sides is.
  List<PlacedPointLabel> _placedPins(
    BuildContext context,
    ChartPins pins, {
    required Size plot,
    required double baseline,
    required double bottomRoom,
    required ChartCompare? compare,
    required bool isPercentAbove,
  }) {
    final themeMode = grid?.themeMode;
    final threshold = this.threshold;
    return placeChartPins(
      context,
      pins,
      plot: plot,
      taken: [
        if (compare != null)
          chartMirrored(
            context,
            chartCompareRect(
              context,
              compare,
              plot: plot,
              isPercentAbove: isPercentAbove,
            ),
            plot,
          ),
        ?today?.cardRectFor(
          context,
          plot: plot,
          baseline: baseline,
          bottomRoom: bottomRoom,
        ),
      ],
      avoided: [
        if (threshold != null)
          ?chartThresholdLabelBox(
            context,
            threshold,
            plot: plot,
            y:
                (pins.maxY - threshold.value) /
                (pins.maxY - pins.minY) *
                plot.height,
            themeMode: themeMode,
          ),
      ],
      themeMode: themeMode,
    );
  }

  /// The compare marker, its place and range moving with the data and its
  /// percent reading the new change at once.
  Widget _compareMarker(ChartCompare compare, {required bool isPercentAbove}) =>
      TweenAnimationBuilder<ChartCompare>(
        tween: _CompareTween(end: compare),
        duration: motion.duration,
        curve: motion.curve,
        builder: (context, moved, _) => ChartCompareMarker(
          compare: moved.copyWith(percent: compare.percent),
          isPercentAbove: isPercentAbove,
        ),
      );

  /// Whether the compare marker shows: it gives way in a frame shorter than
  /// its percent, [frameHeight] being the height the frame lays out at.
  bool _showsCompare(BuildContext context, double frameHeight) =>
      !loading &&
      compare != null &&
      frameHeight >= ChartCompareMarker.heightAt(context);

  @override
  Widget build(BuildContext context) {
    assert(
      customHeight == null || _isLength(customHeight),
      'customHeight must be finite and above zero',
    );
    assert(
      (topDates == null && bottomDates == null) || grid != null,
      'dates need a grid',
    );
    final height = heightFor(
      customHeight,
      layout: grid?.layout ?? StratumChartLayout.full,
      isMirrored: grid?.isMirrored ?? false,
    );
    return _BoundedWidth(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showsCompare = _showsCompare(
            context,
            constraints.constrainHeight(height),
          );
          final compare = this.compare;
          return ContainerLayout(
            style: WidgetStyle(width: double.infinity, height: height),
            child: switch (grid) {
              final grid? => ChartValueRows(
                grid: grid,
                plot: (room, bottomRoom, lineLead) => _marked(
                  room.grid.zeroFraction,
                  room: room,
                  showsCompare: showsCompare,
                  bottomRoom: bottomRoom,
                  lineLead: lineLead,
                ),
                withRoom: showsCompare && compare != null
                    ? (grid, plot) => chartMarkerRoom(
                        context,
                        grid,
                        compare,
                        plot,
                        threshold: threshold,
                      )
                    : null,
                plotFloor: showsCompare ? chartPlotFloor(context, grid) : null,
                today: loading ? null : today,
                topDates: topDates,
                bottomDates: bottomDates,
                overlay: overlay,
              ),
              null => StackLayout(
                fit: StackFit.expand,
                children: [
                  ExcludeSemantics(
                    child: _marked(1, room: null, showsCompare: showsCompare),
                  ),
                  ?overlay,
                ],
              ),
            },
          );
        },
      ),
    );
  }
}

/// Moves a [ChartCompare] between two states.
class _CompareTween extends Tween<ChartCompare> {
  new({required ChartCompare super.end});

  @override
  ChartCompare lerp(double t) => ChartCompare.lerp(begin ?? end!, end!, t);
}

class _BoundedWidth extends SingleChildRenderObjectWidget {
  const new({required this.height, required super.child});

  final double height;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBoundedWidth(height);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderBoundedWidth renderObject,
  ) {
    renderObject.height = height;
  }
}

/// Lays its child out and asserts the width bound.
///
/// An unbounded width lays the child out at the least width, so the assert is
/// the only error and no infinite size reaches the framework.
///
/// The frame has no width of its own and a fixed [height], so it answers every
/// intrinsic and dry-layout query itself and never asks its child; the
/// layout builders below it are never queried for an intrinsic size.
class _RenderBoundedWidth extends RenderProxyBox {
  new(this._height);

  double _height;

  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => 0;

  @override
  double computeMinIntrinsicHeight(double width) => _height;

  @override
  double computeMaxIntrinsicHeight(double width) => _height;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(constraints.hasBoundedWidth ? constraints.maxWidth : 0, _height),
  );

  @override
  void performLayout() {
    final bounded = constraints.hasBoundedWidth;
    child!.layout(
      bounded
          ? constraints
          : constraints.copyWith(maxWidth: constraints.minWidth),
      parentUsesSize: true,
    );
    size = child!.size;
    assert(
      bounded,
      'A chart needs a bounded width: place it in a parent that gives one, '
      'not in an unbounded horizontal scroll view or row.',
    );
  }
}
