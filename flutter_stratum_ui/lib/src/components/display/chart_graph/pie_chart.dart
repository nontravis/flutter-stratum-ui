/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
library;

import 'dart:math' as math;

import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/fl_chart_adapter.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// Draws a donut that splits one whole into slices, each in its own color.
///
/// Also called: Donut Chart, Ring Chart.
///
/// Each [StratumPieSlice] takes the share its `value` holds of the sum of the
/// slices, in its `color`, clockwise from the three o'clock mark, and
/// neighbors keep a gap. A slice whose value is zero, negative, or not finite
/// draws nothing. With one slice the ring is whole and has no gap; with no
/// positive slice it draws an empty ring. [loading] draws the ring as a
/// shimmer. The ring is round: it takes one side for both axes, the Figma
/// size or [customSize]. The slices move to new values over the theme's
/// motion, at once while `context.reducesMotion` is true. It takes no touch,
/// hover, or focus.
///
/// ## Use when
///
/// - Showing how one whole splits among a few categories that add up to it
///
/// ## Don't use when
///
/// - The values do not add up to one whole; use [StratumBarChart] instead
/// - The reader follows change over a sequence; use [StratumLineChart]
///   instead
///
/// ## Accessibility
///
/// - Reads as one image whose summary is the chart type word, over one node
///   for each drawn slice in order, such as "Direct, 28%", the share formatted
///   for the locale, each node over its own sector, or, with more than 32
///   drawn slices, over 32 nodes that each read a run of neighboring slices
///   in order; the summary holds no
///   total or lead slice because a ring's parts carry the meaning and a
///   total of shares is always 100%; reads the loading word instead while
///   [loading], or the no-data word when no slice has a share
/// - [chartTypeLabel] replaces the type word and [semanticsLabel] replaces the
///   whole summary
/// - Tells slices apart by more than color only when the app pairs each with
///   a [StratumChartLegend] entry or a text label beside the chart
/// - Holds the shimmer and the slices still while motion is reduced
class StratumPieChart extends StratumStatefulWidget {
  const new({
    super.key,
    required this.slices,
    this.loadingLabel,
    this.noDataLabel,
    this.chartTypeLabel,
    this.semanticsLabel,
    this.customSize,
    super.loading,
    this.customStyle,
  }) : assert(
         loadingLabel != '',
         'StratumPieChart.loadingLabel must not be empty; pass null for the '
         'built-in loading label.',
       ),
       assert(
         noDataLabel != '',
         'StratumPieChart.noDataLabel must not be empty; pass null for the '
         'built-in no-data label.',
       ),
       assert(
         chartTypeLabel != '',
         'StratumPieChart.chartTypeLabel must not be empty; pass null for '
         'the built-in type word.',
       ),
       assert(
         semanticsLabel != '',
         'StratumPieChart.semanticsLabel must not be empty; pass null for '
         'the built-in summary.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The slices to draw, first one first.
  final List<StratumPieSlice> slices;

  /// The side in logical px of both axes; null draws the Figma size.
  final double? customSize;

  /// The word read while [loading], instead of the built-in one.
  final String? loadingLabel;

  /// The word read when no slice has a share to draw, instead of the built-in
  /// one.
  final String? noDataLabel;

  /// The word that is the summary, instead of "Pie chart".
  final String? chartTypeLabel;

  /// The whole summary a screen reader reads, instead of the built-in one;
  /// the slice nodes stay.
  final String? semanticsLabel;

  /// The chart's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  @override
  State<StratumPieChart> createState() => _StratumPieChartState();
}

class _StratumPieChartState extends State<StratumPieChart> {
  static const double _defaultSize = 250;

  /// The inner edge of the ring as a share of the outer radius.
  static const double _innerShare = 0.8;

  /// The gap between neighbors as a share of the side.
  static const double _gapShare = 0.03;

  /// The least share of the ring a slice draws, so a slice never shrinks to
  /// the gap beside it and vanishes: about the gap plus a visible sliver.
  static const double _minSliceShare = 0.03;

  /// The share a slice under half a percent reads as: "<1%".
  static const double _minReadShare = 0.01;

  @override
  Widget build(BuildContext context) {
    final side = widget.customSize ?? _defaultSize;
    final slices = _drawn();
    final format = ChartReadFormat.of(context);
    return ChartReading(
      label: _label(format, slices),
      child: ContainerLayout(
        style: widget.resolveStyle(
          context,
          WidgetStyle(width: side, height: side),
          widget.customStyle,
        ),
        child: widget.loading
            ? const ExcludeSemantics(
                child: _ShimmerRing(innerShare: _innerShare),
              )
            : StackLayout(
                fit: StackFit.expand,
                children: [
                  ExcludeSemantics(
                    child: LayoutBuilder(
                      builder: (context, constraints) => _ring(
                        context,
                        slices,
                        math.min(constraints.maxWidth, constraints.maxHeight),
                      ),
                    ),
                  ),
                  if (slices.isNotEmpty)
                    Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: ChartReadingOverlay(
                          nodes: _nodes(context, format, slices),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _ring(
    BuildContext context,
    List<StratumPieSlice> slices,
    double side,
  ) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final motion = ChartMotion.of(context, theme.animation);
    final empty = slices.isEmpty;
    final whole = slices.length < 2;
    final outer = side / 2;
    final plot = piePlot(
      values: [
        ..._sweeps(slices, whole: whole),
        if (empty) 1,
      ],
      colors: [
        for (final slice in slices) chartColorOf(context, slice.color),
        if (empty) theme.color.background.control.progress,
      ],
      centerRadius: outer * _innerShare,
      ringWidth: outer * (1 - _innerShare),
      gap: whole ? 0 : side * _gapShare,
      cornerRadius: whole ? 0 : theme.radius.xs,
      duration: motion.duration,
      curve: motion.curve,
    );
    return Directionality.of(context) == TextDirection.rtl
        ? Transform.flip(flipX: true, child: plot)
        : plot;
  }

  /// The slices that take part of the ring: a finite value above zero; none
  /// when their sum overflows, which no angle can hold.
  List<StratumPieSlice> _drawn() {
    final kept = [
      for (final slice in widget.slices)
        if (_shareable(slice.value)) slice,
    ];
    return _sumOf(kept).isFinite ? kept : const [];
  }

  bool _shareable(num value) => value.isFinite && value > 0;

  double _sumOf(List<StratumPieSlice> slices) =>
      slices.fold(0, (sum, slice) => sum + slice.value.toDouble());

  /// The value each slice draws by: its own, raised to the least share when
  /// the ring holds more than one slice.
  List<double> _sweeps(List<StratumPieSlice> slices, {required bool whole}) {
    final floor = whole ? 0.0 : _sumOf(slices) * _minSliceShare;
    return [
      for (final slice in slices) math.max(slice.value.toDouble(), floor),
    ];
  }

  /// The loading word while loading, the no-data word with no share to draw,
  /// else the summary.
  String _label(ChartReadFormat format, List<StratumPieSlice> slices) {
    final labels = format.labels;
    if (widget.loading) return widget.loadingLabel ?? labels.loadingLabel;
    if (slices.isEmpty) return widget.noDataLabel ?? labels.chartNoData;
    return widget.semanticsLabel ??
        widget.chartTypeLabel ??
        labels.chartTypePie;
  }

  /// The share as a percent; a drawn slice that would round to 0% reads
  /// under 1%, since the ring lifts it to a visible sliver.
  String _shareText(NumberFormat percent, double share) =>
      (share * 100).round() == 0
      ? '<${percent.format(_minReadShare)}'
      : percent.format(share);

  /// One node for each drawn slice over the box of its sector, reading its
  /// label and share, or, with more than 32 drawn slices, one node for each
  /// run of neighboring slices. A slice with no share draws nothing and reads
  /// nothing.
  List<ChartReadingNode> _nodes(
    BuildContext context,
    ChartReadFormat format,
    List<StratumPieSlice> slices,
  ) {
    final total = _sumOf(slices);
    final sweeps = _sweeps(slices, whole: slices.length < 2);
    final sweepTotal = sweeps.fold(0.0, (sum, sweep) => sum + sweep);
    final percent = NumberFormat.percentPattern(
      builtInLocaleOf(context).toLanguageTag(),
    );
    return chartPieNodes(
      format,
      labels: [for (final slice in slices) slice.label],
      shares: [for (final sweep in sweeps) sweep / sweepTotal],
      texts: [
        for (final slice in slices) _shareText(percent, slice.value / total),
      ],
      innerShare: _innerShare,
    );
  }
}

/// The shimmer ring: a skeleton square cut to the ring's shape.
class _ShimmerRing extends StatelessWidget {
  const new({required this.innerShare});

  final double innerShare;

  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: _RingClipper(innerShare: innerShare),
    child: const SkeletonShape(radius: 0),
  );
}

class _RingClipper extends CustomClipper<Path> {
  const new({required this.innerShare});

  final double innerShare;

  @override
  Path getClip(Size size) {
    final bounds = Offset.zero & size;
    final inner = Rect.fromCenter(
      center: bounds.center,
      width: size.width * innerShare,
      height: size.height * innerShare,
    );
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(bounds)
      ..addOval(inner);
  }

  @override
  bool shouldReclip(_RingClipper oldClipper) =>
      innerShare != oldClipper.innerShare;
}
