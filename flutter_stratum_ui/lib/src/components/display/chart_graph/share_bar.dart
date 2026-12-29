/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/segmented_bar/segmented_bar.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_share.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_share_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card_host.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card_placement.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_layer.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_shade.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar_plot.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar_widths.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_read_map.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Splits one whole into parts by share, in one low bar as wide as its parent,
/// and shows what each part is made of in rows below it.
///
/// Also called: Proportion Bar, Stacked Bar.
///
/// Each [StratumShare] takes the part its `value` holds of the sum, in its
/// `color`, in the order given from the start side, 4 px from the next. A part
/// never draws under 8 px while there is room; its reading keeps the true
/// share. A value that is zero, negative, or not finite draws nothing; with no
/// value left the bar is one gray row. [size] sets the height: small 8,
/// medium 16, or large 32 px. New data moves the parts over the theme's
/// motion.
///
/// The `parts` of a share stand in a second row, inside its width and in shades
/// of its color, and their own parts in a third one. Each row is as high as
/// [size] says, 4 px from the next, while [customHeight] is the height of the
/// whole bar. A share with no parts leaves the place below it empty. New data
/// with another shape shows at once.
///
/// A mouse that rests on a part reads it: it stays full with the share it
/// belongs to and the parts it holds, the others fade to 40%, and a small card
/// above the bar names it alone, as [tooltip] says. A finger or a pen reads by
/// a tap or a sideways drag, with a light haptic tick at each new part; a
/// vertical drag scrolls the page. What it read stays until a press elsewhere,
/// a scroll of the page, or data without that part. Under an app root from
/// Stratum a touch counts in a strip around a low bar too, 44 px high on iOS,
/// 48 on Android, and 24 elsewhere; the strip takes no room, and what stands in
/// it keeps its own taps. [showHover] turns the reading off, and [controller]
/// sets the part from the app or ties the bar to its legend. With
/// [onSelectionChanged] a click or a tap selects the part, and a parent hears
/// no tap: the part stays full and 2 px taller above and below until the same
/// again clears it.
///
/// The parent must give a bounded width, or [customWidth] must. More than six
/// shares, or parts of one parent, stop a debug build, and so do a fourth level
/// and parts that do not add up to their parent's value.
///
/// ## Keyboard
///
/// - Tab stops once at a bar that has a part to read or select, with the focus
///   ring around it
/// - Left and Right read the part on that side of the screen; with none read,
///   Right takes the first part and Left the last, and in right-to-left text
///   the other way around
/// - Home and End read the first and the last part, of the row being read
/// - Down reads the first part of the one read, and Up the one it belongs to;
///   with one row both go on to the page
/// - Enter and Space select the part read, or clear it when it is the selected
///   one, with [onSelectionChanged] only
/// - Escape clears the part read, then the selected one, then goes on to the
///   page, as every other key does
///
/// ## Use when
///
/// - Showing how one whole splits among 2 to 6 categories where a
///   [StratumPieChart] has no room
///
/// ## Don't use when
///
/// - The bar shows progress towards a goal; use [StratumProgressBar] instead
/// - The bar shows which stage is reached; use [StratumSegmentedBar] instead
///
/// ## Accessibility
///
/// - Put a [StratumChartLegend] entry for each share beside the bar: it draws
///   no legend, and color alone names no part. A share's entry looks read while
///   one of its parts is read or selected
/// - Reads as one image, "Share bar", over one node for each part, such as
///   "Food, 12,000, 50%", or "Food, Eating out, 4,080, 17%" for a part of a
///   share, right after that share; reads the loading word while [loading], or
///   the no-data word when no part is left
/// - Has one adjustable node before the part nodes, the stop the keys use,
///   named "Read values" or [readerLabel]: a swipe up or down reads the next
///   part or the one before, so a part too narrow for a finger is reached too
/// - With [onSelectionChanged] a double tap on that node or on a part's own
///   node selects the part; both say "selected"
/// - Holds the shimmer still, and moves and fades the parts at once, while
///   motion is reduced
class StratumShareBar extends StratumStatefulWidget {
  const new({
    super.key,
    required this.shares,
    this.periodLabel,
    this.formatValue,
    this.loadingLabel,
    this.noDataLabel,
    this.chartTypeLabel,
    this.semanticsLabel,
    this.readerLabel,
    this.controller,
    this.showHover = true,
    this.tooltip = const StratumChartTooltip(),
    super.size,
    super.customWidth,
    super.customHeight,
    super.loading,
    super.themeMode,
    this.onHighlightChanged,
    this.onSelectionChanged,
    this.customStyle,
  }) : assert(
         periodLabel != '',
         'StratumShareBar.periodLabel must not be empty; pass null for none.',
       ),
       assert(
         loadingLabel != '',
         'StratumShareBar.loadingLabel must not be empty; pass null for the '
         'built-in loading label.',
       ),
       assert(
         noDataLabel != '',
         'StratumShareBar.noDataLabel must not be empty; pass null for the '
         'built-in no-data label.',
       ),
       assert(
         chartTypeLabel != '',
         'StratumShareBar.chartTypeLabel must not be empty; pass null for '
         'the built-in type word.',
       ),
       assert(
         semanticsLabel != '',
         'StratumShareBar.semanticsLabel must not be empty; pass null for '
         'the built-in summary.',
       ),
       assert(
         readerLabel != '',
         'StratumShareBar.readerLabel must not be empty; pass null for the '
         'built-in name.',
       );

  /// The parts of the whole, first one at the start side.
  final List<StratumShare> shares;

  /// The period the shares cover, such as "March 2026", the first line of the
  /// card; null for none.
  final String? periodLabel;

  /// Words a value in the card and for a screen reader, such as with a unit;
  /// null formats it for the locale.
  final String Function(num value)? formatValue;

  /// The word read while [loading], instead of the built-in one.
  final String? loadingLabel;

  /// The word read when no part is left to draw, instead of the built-in one.
  final String? noDataLabel;

  /// The word that is the summary, instead of "Share bar".
  final String? chartTypeLabel;

  /// The whole summary a screen reader reads, instead of the built-in one;
  /// the part nodes stay.
  final String? semanticsLabel;

  /// The name of the node a screen reader steps through the parts with,
  /// instead of "Read values".
  final String? readerLabel;

  /// Holds the part the bar reads, for an app that sets it or shares it with
  /// another chart or a [StratumChartLegend]; null keeps it in the bar.
  ///
  /// The share at index 1 as given is `StratumChartPlace.slice(1)`, and its
  /// first part `StratumChartPlace.slice(1, part: 0)`. A part the app sets as
  /// `highlighted` or `selected` shows with [showHover] off too and calls no
  /// callback. One the bar does not draw shows nothing.
  final StratumChartController? controller;

  /// Whether a mouse, a finger, a pen, a key, a screen reader's swipe, or a
  /// legend entry reads the bar, part by part.
  ///
  /// With reading off no card shows but for a part the app sets as
  /// `highlighted` on [controller]. With [onSelectionChanged] the bar still
  /// takes a pick, and the keys and a screen reader move its look alone.
  final bool showHover;

  /// What the card of the part read shows, or null for no card. With none read
  /// it names the selected one, while [showHover] is on.
  ///
  /// The card shows [periodLabel], then the part's label and value. It stands
  /// above the top row, centered on the part, or below the last one with no
  /// room above, and needs an [Overlay] above the bar, which an app with a
  /// navigator has.
  final StratumChartTooltip? tooltip;

  /// Called with the part a pointer, a key, a screen reader, or a mouse on a
  /// legend entry reads, and with null when it clears.
  ///
  /// It clears when the mouse leaves, on a press elsewhere or a scroll of the
  /// page, when the focus leaves, on Escape, also for a part the app set, when
  /// another chart on the same [controller] reads instead, when the app swaps
  /// the [controller], and when no chart of it has the part any more. A new
  /// value of a part calls nothing, nor does a bar that leaves the page, while
  /// its [controller] drops the part it read.
  final ValueChanged<StratumChartHit?>? onHighlightChanged;

  /// Called with the part a click, a tap, Enter, Space, or a screen reader's
  /// double tap selects, here or on a legend entry of the [controller], and
  /// with null when the same again, Escape, data without the part, or a pick on
  /// another chart of the [controller] ends it; null for a bar nobody selects
  /// on.
  ///
  /// The bar then takes a tap for itself, so a parent's own `onTap` does not
  /// run. A part the app sets as `selected` on [controller] calls none. A
  /// [controller] swapped for one without the part calls with null. A bar
  /// that leaves the page calls nothing; give it a [controller] to keep the
  /// pick.
  final ValueChanged<StratumChartHit?>? onSelectionChanged;

  /// The bar's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  @override
  State<StratumShareBar> createState() => _StratumShareBarState();
}

class _StratumShareBarState extends State<StratumShareBar> {
  static const int _maxShares = 6;

  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  final ChartReader _reader = ChartReader();
  late ShareReadMap _map;

  @override
  void initState() {
    super.initState();
    _updateReader();
  }

  @override
  void didUpdateWidget(StratumShareBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateReader();
  }

  @override
  void dispose() {
    _reader.dispose();
    super.dispose();
  }

  void _updateReader() {
    _map = ShareReadMap(
      ChartLevels.of([
        for (final share in widget.shares)
          ChartCategory(
            label: share.label,
            value: share.value,
            color: share.color,
            parts: share.parts,
          ),
      ]),
    );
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
    final shares = widget.shares;
    assert(
      shares.length <= _maxShares,
      'StratumShareBar takes $_maxShares shares at most, but got '
      '${shares.length}: group the smallest into one named "Other".',
    );
    for (final StratumShare(:label, :parts) in shares) {
      assert(_crowdedIn(label, parts) == null, _crowdedIn(label, parts));
    }
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final fit = widget.resolveBoxSize(
      context,
      boxOf: _barHeightOf,
      steps: _steps,
      bounds: widget.customStyle,
    );
    final radius = _radiusOf(theme, fit.step);
    final format = ChartReadFormat.of(context, formatValue: widget.formatValue);
    final isEmpty = _map.count == 0;
    final style = widget.resolveStyle(
      context,
      WidgetStyle(
        width: fit.width,
        height: fit.height ?? _barHeightOf(fit.step),
      ),
      widget.customStyle,
    );
    return ChartReading(
      label: _label(format, isEmpty: isEmpty),
      child: ChartFocus(
        reader: _reader,
        borderRadius: style.borderRadius ?? BorderRadius.circular(radius),
        child: ContainerLayout(
          style: style,
          child: CustomSingleChildLayout(
            delegate: _FullWidth(),
            child: switch (widget.loading) {
              true => _loadingRows(radius),
              false when isEmpty => ContainerLayout(
                style: WidgetStyle(
                  backgroundColor: theme.color.background.control.progress,
                  borderRadius: BorderRadius.circular(radius),
                ),
              ),
              false => _readable(
                theme,
                format,
                ShareBarPlot(
                  map: _map,
                  reader: _reader,
                  format: format,
                  radius: radius,
                  motion: ChartMotion.of(context, theme.animation),
                  readerLabel: widget.readerLabel,
                ),
              ),
            },
          ),
        ),
      ),
    );
  }

  /// One shimmer for each row the shares would draw.
  Widget _loadingRows(double radius) => LayoutBuilder(
    builder: (context, constraints) => SkeletonZone(
      themeMode: widget.themeMode,
      child: ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: shareRowGap(constraints.maxHeight, _map.rows),
        children: [
          for (var row = 0; row < _map.rows; row++)
            Expanded(
              child: SkeletonShape(radius: radius, themeMode: widget.themeMode),
            ),
        ],
      ),
    ),
  );

  /// [plot] with its pointers and its card.
  Widget _readable(StratumTheme theme, ChartReadFormat format, Widget plot) {
    final layer = ChartReadLayer(
      reader: _reader,
      isMirrored: Directionality.of(context) == TextDirection.rtl,
      child: plot,
    );
    // Only a region above can hand the bar a touch beside its box.
    final hasRegion =
        context.findAncestorRenderObjectOfType<RenderHitOnlyRegion>() != null;
    return ChartCardHost(
      reader: _reader,
      tooltip: widget.tooltip,
      headOf: (_) => widget.periodLabel,
      wordValue: format.value,
      placeOf: (_) => ChartCardPlace.aboveOrBelow,
      anchorOf: _map.anchorOf,
      gap: theme.space.xs4,
      markColorOf: (context, index) =>
          chartItemColorOf(context, _map.items[index]),
      themeMode: widget.themeMode,
      child: hasRegion
          ? TapTargetPadding(
              minSize: TapTargetSize.currentMinimum,
              hitOnly: true,
              child: layer,
            )
          : layer,
    );
  }

  /// What a debug build stops on in the [parts] of [label] and below, or null
  /// when each parent has few enough.
  static String? _crowdedIn(String label, List<StratumChartPart> parts) {
    if (parts.length > _maxShares) {
      return 'StratumShareBar takes $_maxShares parts in one parent at most, '
          'but "$label" has ${parts.length}: group the smallest into one named '
          '"Other".';
    }
    return parts
        .map((part) => _crowdedIn(part.label, part.parts))
        .nonNulls
        .firstOrNull;
  }

  /// The height of the whole bar at [step], every row and the gaps between.
  double _barHeightOf(WidgetSize step) =>
      StratumShareBarMetrics.of(step).rowHeight * _map.rows +
      shareBarGap * (_map.rows - 1);

  static double _radiusOf(StratumTheme theme, WidgetSize step) =>
      switch (step) {
        WidgetSize.extraTiny ||
        WidgetSize.tiny ||
        WidgetSize.small => theme.radius.xs2,
        WidgetSize.medium => theme.radius.xs,
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => theme.radius.sm,
      };

  String _label(ChartReadFormat format, {required bool isEmpty}) {
    final labels = format.labels;
    if (widget.loading) return widget.loadingLabel ?? labels.loadingLabel;
    if (isEmpty) return widget.noDataLabel ?? labels.noDataLabel;
    return widget.semanticsLabel ??
        widget.chartTypeLabel ??
        labels.chartTypeShareBar;
  }
}

/// Takes the parent's whole width, and answers a parent that measures it
/// without asking the child, whose layout builders cannot be measured.
class _FullWidth extends SingleChildLayoutDelegate {
  bool _isBounded = true;

  @override
  Size getSize(BoxConstraints constraints) => Size(
    constraints.hasBoundedWidth ? constraints.maxWidth : constraints.minWidth,
    constraints.maxHeight,
  );

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    _isBounded = constraints.hasBoundedWidth;
    return BoxConstraints.tight(getSize(constraints));
  }

  /// Asserts here, once the child has a size: one with no layout would fail
  /// the framework a second time.
  @override
  Offset getPositionForChild(Size size, Size childSize) {
    assert(
      _isBounded,
      'StratumShareBar needs a bounded width: place it in a parent that gives '
      'one, not in an unbounded horizontal scroll view or row, or set '
      'customWidth.',
    );
    return Offset.zero;
  }

  @override
  bool shouldRelayout(_FullWidth oldDelegate) => false;
}
