/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
library;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_center.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_detail.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card_host.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card_placement.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_marks.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_pie_center.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_layer.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_ring_angles.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_shade.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/donut_plot.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/fl_chart_adapter.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_read_map.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Draws a donut that splits one whole into slices, each in its own color.
///
/// Also called: Donut Chart, Ring Chart.
///
/// Each [StratumPieSlice] takes the share its `value` holds of the sum of the
/// slices, in its `color`, clockwise from the three o'clock mark, and
/// neighbors keep a gap. A slice whose value is zero, negative, or not finite
/// draws nothing. With one slice the ring is whole and has no gap; with no
/// positive slice it draws an empty ring. [loading] draws the ring as a
/// shimmer. The chart is round: it takes one side for both axes, the Figma
/// size or [customSize]. The slices move to new values over the theme's
/// motion, at once while `context.reducesMotion` is true.
///
/// A slice's `parts` stand in a second ring, inside exactly its angles, in
/// shades of its color, and their own parts in a third one; a slice with none
/// leaves its place there empty. Each ring is then 8% of the side thick, and
/// the center has less room. While the pie has more than one ring, or takes or
/// loses one, new data with another shape, such as a part more or less, shows
/// at once. The least share a slice draws goes to each item with no parts, so a
/// slice of many tiny parts takes more of the ring than its value; its share is
/// still named as it is. A debug build stops on a fourth level and on parts
/// that do not add up to their item's value.
///
/// A mouse that rests on the ring reads the slice at its angle: the others fade
/// to 40%, and the ring's [center] shows its icon, name, value, and share. With
/// [detail] set to [StratumPieDetail.tooltip], or in a hole too small for the
/// widest value, a small card above the ring names it instead, as [tooltip]
/// says. A finger or a pen reads by a tap or a sideways drag, with a light
/// haptic tick at each new slice; a vertical drag scrolls the page. The hole
/// and the corners around the ring read nothing. What a finger read stays until
/// a press elsewhere, a scroll of the page, or data without that slice. A tap
/// reaches the app's own parent too. A part reads and selects as a slice does:
/// the slice it belongs to and its own parts stay full with it, and the chart
/// names the part alone. [showHover] turns all of this off, and [controller]
/// sets the slice from the app or ties the chart to its legend.
/// With [onSelectionChanged] a click or a tap selects the slice, and the parent
/// hears no tap: the slice stays full and thicker toward the center until the
/// same again clears it.
///
/// ## Keyboard
///
/// - Tab stops once at a chart that has a slice to read or select, with the
///   focus ring around it
/// - Right reads the next slice and Left the one before, each staying at its
///   end; with none read, Right takes the first slice and Left the last, and
///   in right-to-left text both turn around
/// - Home and End read the first and the last slice
/// - With parts, Down reads the first part of the item read and Up the item it
///   is a part of, or the first slice with none read; the other keys stay on
///   that ring, and the page never scrolls
/// - With no parts, Up and Down scroll the page, or with a screen reader on
///   read the next slice and the one before
/// - Enter and Space select the slice read, or clear it when it is the selected
///   one, with [onSelectionChanged] only
/// - Escape clears the slice read, then the selected one, then goes on to the
///   page, as every other key does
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
///   for each drawn slice in order, such as "Food, 12,000, 50%", its value and
///   its share, each node a box inside its own sector, or, with more than 32
///   drawn slices, over 32 nodes that each read a run of neighboring slices
///   in order; a part comes right after what it belongs to and reads its names
///   down to it, "Food, Eating out, 4,080, 17%"; the summary holds no
///   total or lead slice because a ring's parts carry the meaning and a
///   total of shares is always 100%; reads the loading word instead while
///   [loading], or the no-data word when no slice has a share
/// - Has one adjustable node before the slice nodes, the stop the keys use,
///   named "Read values" or [readerLabel]: a swipe up or down reads the next
///   slice or the one before, so a slice too thin for a finger is reached too
/// - With [onSelectionChanged] a double tap on that node or on a slice's own
///   node selects the slice; both say "selected". A node of several slices does
///   neither
/// - [chartTypeLabel] replaces the type word and [semanticsLabel] replaces the
///   whole summary
/// - Skips the center, whose words the nodes above say; words at rest, such as
///   a total, need a [semanticsLabel] that holds them
/// - At a larger text size the center takes a smaller size, then gives way to
///   the card
/// - Tells slices apart by more than color only when the app pairs each with
///   a [StratumChartLegend] entry or a text label beside the chart
/// - Holds the shimmer still, and moves and fades the slices at once, while
///   motion is reduced
class StratumPieChart extends StratumStatefulWidget {
  const new({
    super.key,
    required this.slices,
    this.periodLabel,
    this.formatValue,
    this.loadingLabel,
    this.noDataLabel,
    this.chartTypeLabel,
    this.semanticsLabel,
    this.readerLabel,
    this.controller,
    this.showHover = true,
    this.detail = StratumPieDetail.center,
    this.center = const StratumPieCenter(),
    this.tooltip = const StratumChartTooltip(),
    this.customSize,
    super.loading,
    super.themeMode,
    this.onHighlightChanged,
    this.onSelectionChanged,
    this.customStyle,
  }) : assert(
         periodLabel != '',
         'StratumPieChart.periodLabel must not be empty; pass null for none.',
       ),
       assert(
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
       assert(
         readerLabel != '',
         'StratumPieChart.readerLabel must not be empty; pass null for the '
         'built-in name.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The slices to draw, first one first.
  final List<StratumPieSlice> slices;

  /// The period the slices cover, such as "March 2026", the first line of the
  /// card, which the center leaves out; null for none.
  final String? periodLabel;

  /// Words a value in the center, in the card, and for a screen reader, such as
  /// with a unit; null formats it for the locale.
  final String Function(num value)? formatValue;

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

  /// The name of the node a screen reader steps through the slices with,
  /// instead of "Read values".
  final String? readerLabel;

  /// Holds the slice the chart reads, for an app that sets it or shares it with
  /// another chart or a [StratumChartLegend]; null keeps it in the chart.
  ///
  /// The slice at index 1 as given is `StratumChartPlace.slice(1)`, slices that
  /// draw nothing counted, and its first part `.slice(1, part: 0)`. A slice the
  /// app sets as `highlighted` or `selected` shows with [showHover] off too and
  /// calls no callback. One the ring does not draw shows nothing.
  final StratumChartController? controller;

  /// Whether a mouse, a finger, a pen, a key, a screen reader's swipe, or a
  /// legend entry reads the chart, slice by slice.
  ///
  /// With reading off the center or the card names no slice but one the app
  /// sets as `highlighted` on [controller]. With [onSelectionChanged] the chart
  /// still takes a pick, and the keys and a screen reader move its look alone.
  final bool showHover;

  /// Where the chart names the slice read, or with none read the selected one
  /// while [showHover] is on: in the ring's center or in the card, never both.
  final StratumPieDetail detail;

  /// What the hole of the ring shows with [detail] at its default: the slice,
  /// and at rest the app's own words, such as a total.
  ///
  /// A loading or empty ring has an empty center.
  final StratumPieCenter center;

  /// What the card shows, or null for no card, also where the center has no
  /// room.
  ///
  /// The card shows [periodLabel], then the slice's label and value. It stands
  /// above the ring, centered on the middle of the slice, and needs an
  /// [Overlay] above the chart, which an app with a navigator has.
  final StratumChartTooltip? tooltip;

  /// Called with the slice a pointer, a key, a screen reader, or a mouse on a
  /// legend entry reads, and with null when it clears.
  ///
  /// It clears when the mouse leaves, on a press elsewhere or a scroll of the
  /// page, when the focus leaves, on Escape, also for a slice the app set, when
  /// another chart on the same [controller] reads instead, when the app swaps
  /// the [controller], and when no chart of it has the slice any more. A new
  /// value of a slice calls nothing, nor does a chart that leaves the page,
  /// while its [controller] drops the slice it read.
  final ValueChanged<StratumChartHit?>? onHighlightChanged;

  /// Called with the slice a click, a tap, Enter, Space, or a screen reader's
  /// double tap selects, here or on a legend entry of the [controller], and
  /// with null when the same again, Escape, data without the slice, or a pick
  /// on another chart of the [controller] ends it; null for a chart nobody
  /// selects on.
  ///
  /// The chart then takes a tap for itself, so a parent's own `onTap` does not
  /// run. A slice the app sets as `selected` on [controller] calls none. A
  /// [controller] swapped for one without the slice calls with null. A chart
  /// that leaves the page calls nothing; give it a [controller] to keep the
  /// pick.
  final ValueChanged<StratumChartHit?>? onSelectionChanged;

  /// The chart's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  @override
  State<StratumPieChart> createState() => _StratumPieChartState();
}

class _StratumPieChartState extends State<StratumPieChart> {
  static const double _defaultSize = 250;

  /// How far a selected slice grows toward the center, as a share of the side.
  static const double _growthShare = 0.011;

  final ChartReader _reader = ChartReader();
  late PieReadMap _map;
  late List<List<RingPlace>> _rings;
  late _ReaderLook _look;

  @override
  void initState() {
    super.initState();
    _updateReader();
  }

  @override
  void didUpdateWidget(StratumPieChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateReader();
  }

  @override
  void dispose() {
    _reader.dispose();
    super.dispose();
  }

  void _updateReader() {
    final levels = ChartLevels.of([
      for (final slice in widget.slices)
        ChartCategory(
          label: slice.label,
          value: slice.value,
          color: slice.color,
          parts: slice.parts,
        ),
    ]);
    _map = PieReadMap(levels);
    _rings = chartRingPlaces(levels);
    _look = _ReaderLook(_reader, levels, _rings);
    _reader.update(
      map: _map,
      isLoading: widget.loading,
      controller: widget.controller,
      isReadable: widget.showHover,
      onHighlightChanged: widget.onHighlightChanged,
      onSelectionChanged: widget.onSelectionChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final side = widget.customSize ?? _defaultSize;
    final format = ChartReadFormat.of(context, formatValue: widget.formatValue);
    final style = widget.resolveStyle(
      context,
      WidgetStyle(width: side, height: side),
      widget.customStyle,
    );
    return ChartReading(
      label: _label(format),
      child: ChartFocus(
        reader: _reader,
        borderRadius: style.borderRadius ?? BorderRadius.circular(side / 2),
        child: ContainerLayout(
          style: style,
          child: widget.loading
              ? const ExcludeSemantics(
                  child: _ShimmerRing(innerShare: chartOneRingHole),
                )
              : Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: _readable(context, format),
                  ),
                ),
        ),
      ),
    );
  }

  /// The ring, its center, and its nodes under the pointers and the card.
  Widget _readable(BuildContext context, ChartReadFormat format) =>
      LayoutBuilder(
        builder: (context, constraints) =>
            _named(context, format, constraints.maxWidth),
      );

  /// The rings of [side] that name their items in the center or in the card.
  Widget _named(BuildContext context, ChartReadFormat format, double side) {
    final hole = chartRingBands(side, _map.rings).last.inner * 2;
    final hasCenter =
        widget.detail == StratumPieDetail.center && _map.count > 0;
    final centerSize = hasCenter ? _centerSizeIn(context, format, hole) : null;
    final slotBuilder = hasCenter ? widget.center.slotBuilder : null;
    return ChartCardHost(
      reader: _reader,
      tooltip: widget.tooltip,
      namesItem: (context, hit) =>
          centerSize != null || slotBuilder?.call(context, hit) != null,
      headOf: (_) => widget.periodLabel,
      wordValue: format.value,
      placeOf: (_) => ChartCardPlace.above,
      anchorOf: _map.anchorOf,
      markColorOf: _markColorOf,
      gap: StratumTheme.of(context, themeMode: widget.themeMode).space.xs4,
      themeMode: widget.themeMode,
      child: ChartReadLayer(
        reader: _reader,
        isMirrored: Directionality.of(context) == TextDirection.rtl,
        child: StackLayout(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: RepaintBoundary(child: _plot(context, side)),
            ),
            if (_map.count > 0) _nodes(context, format),
            if (centerSize != null || slotBuilder != null)
              ChartPieCenter(
                reader: _reader,
                center: widget.center,
                size: centerSize,
                hole: hole,
                wordValue: format.value,
                wordShare: chartShareFormatter(builtInLocaleOf(context)),
                iconOf: _iconOf,
                markColorOf: _markColorOf,
                themeMode: widget.themeMode,
              ),
          ],
        ),
      ),
    );
  }

  /// The one size the lines of the center take for every slice, or null when
  /// none fits.
  WidgetSize? _centerSizeIn(
    BuildContext context,
    ChartReadFormat format,
    double hole,
  ) {
    final StratumPieCenter(:size, :value) = widget.center;
    return size ??
        pieCenterSizeFor(
          context,
          hole: hole,
          values: [
            for (final item in _map.items) format.value(item.value),
            if (value != null) format.value(value),
          ],
        );
  }

  /// The icon of the slice the item at [index] is or belongs to.
  Widget? _iconOf(int index) =>
      widget.slices[_map.items[index].place.index].icon;

  Color _markColorOf(BuildContext context, int index) =>
      chartItemColorOf(context, _map.items[index]);

  Widget _plot(BuildContext context, double side) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final motion = ChartMotion.of(context, theme.animation);
    final fade = chartFadeMotion(context, theme.animation);
    final whole = _map.count < 2;
    final plot = piePlot(
      rings: _donutRings(context, side),
      gap: whole ? 0 : chartRingGap(side, _map.rings),
      cornerRadius: whole ? 0 : theme.radius.xs,
      look: _look,
      growth: side * _growthShare,
      fadedOpacity: chartFadedOpacity,
      fadeDuration: fade.duration,
      fadeCurve: fade.curve,
      duration: motion.duration,
      curve: motion.curve,
    );
    return KeyedSubtree(
      key: ValueKey(_shape),
      child: Directionality.of(context) == TextDirection.rtl
          ? Transform.flip(flipX: true, child: plot)
          : plot,
    );
  }

  /// Which part stands under which item, empty with one ring. Rings of another
  /// shape cannot move into these, so they get a plot of their own.
  String get _shape => _map.rings == 1
      ? ''
      : _map.items.map((item) => item.parent ?? '').join(',');

  /// The rings with each item in its shade, or one muted ring with no item.
  List<DonutRing> _donutRings(BuildContext context, double side) {
    final track = StratumTheme.of(
      context,
      themeMode: widget.themeMode,
    ).color.background.control.progress;
    final isEmpty = _map.count == 0;
    return [
      for (final (ring, RingBand(:inner, :outer)) in chartRingBands(
        side,
        _map.rings,
      ).indexed)
        DonutRing(
          values: [
            for (final place in _rings[ring]) place.value,
            if (isEmpty) 1,
          ],
          colors: [
            for (final RingPlace(:index) in _rings[ring])
              if (index == null) null else _markColorOf(context, index),
            if (isEmpty) track,
          ],
          centerRadius: inner,
          ringWidth: outer - inner,
        ),
    ];
  }

  /// The loading word while loading, the no-data word with no share to draw,
  /// else the summary.
  String _label(ChartReadFormat format) {
    final labels = format.labels;
    if (widget.loading) return widget.loadingLabel ?? labels.loadingLabel;
    if (_map.count == 0) return widget.noDataLabel ?? labels.noDataLabel;
    return widget.semanticsLabel ??
        widget.chartTypeLabel ??
        labels.chartTypePie;
  }

  /// The adjustable node and one node for each drawn item inside its slice.
  Widget _nodes(BuildContext context, ChartReadFormat format) {
    final PieReadMap(:items) = _map;
    final wordsOf = chartShareWording(format, builtInLocaleOf(context));
    return ChartReadingOverlay(
      reader: _reader,
      readerNode: _reader.isStop
          ? ChartReaderNode(
              reader: _reader,
              label: widget.readerLabel ?? format.labels.chartReaderLabel,
              restingValue: chartItemsText(
                format,
                items.first.names.last,
                items.last.names.last,
              ),
              wordsOf: (index) => wordsOf(items[index]),
            )
          : null,
      nodes: chartShareNodes(
        items: items,
        rects: [
          for (var index = 0; index < items.length; index++)
            _map.bandOf(index, const Size.square(1)),
        ],
        wordsOf: wordsOf,
      ),
    );
  }
}

/// The look the rings take from what the reader reads and what is selected; the
/// selected item decides what is lit only while none is read.
class _ReaderLook implements ValueListenable<DonutLook> {
  new(this._reader, this._levels, List<List<RingPlace>> rings)
    : _places = [
        for (final ring in rings)
          for (final place in ring) place.index,
      ];

  final ChartReader _reader;
  final ChartLevels _levels;

  /// The item at each place through the rings, null for an empty one.
  final List<int?> _places;

  @override
  DonutLook get value {
    final ChartReadView(:read, :cursor, :selected) = _reader.value;
    final marked = {?read, ?cursor};
    final leading = marked.isEmpty ? {?selected} : marked;
    final lit = {for (final index in leading) ..._levels.litBy(index)};
    return DonutLook(
      lit: lit.isEmpty ? null : lit.map(_places.indexOf).toSet(),
      grown: selected == null ? null : _places.indexOf(selected),
    );
  }

  @override
  void addListener(VoidCallback listener) => _reader.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _reader.removeListener(listener);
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
