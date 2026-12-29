/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/segmented_bar/segmented_bar.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_share.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar_plot.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Splits one whole into parts by share, in one low bar as wide as its parent.
///
/// Also called: Proportion Bar, Stacked Bar.
///
/// Each [StratumShare] takes the part its `value` holds of the sum, in its
/// `color`, in the order given from the start side, 4 px from the next. A part
/// never draws under 8 px while there is room; its reading keeps the true
/// share. A value that is zero, negative, or not finite draws nothing; with no
/// value left the bar is one gray row. [size] sets the height: small 8,
/// medium 16, or large 32 px. New data moves the parts over the theme's
/// motion. It takes no touch, hover, or focus.
///
/// The parent must give a bounded width, or [customWidth] must. More than six
/// shares stop a debug build.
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
///   no legend, and color alone names no part
/// - Reads as one image, "Share bar", over one node for each part, such as
///   "Food, 4,800, 20%"; reads the loading word while [loading], or the
///   no-data word when no part is left
/// - Holds the shimmer and the parts still while motion is reduced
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
    super.size,
    super.customWidth,
    super.customHeight,
    super.loading,
    super.themeMode,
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
       );

  /// The parts of the whole, first one at the start side.
  final List<StratumShare> shares;

  /// The period the shares cover, such as "March 2026". The bar does not show
  /// it yet.
  final String? periodLabel;

  /// Words a value for the reading, such as with a unit; null formats it for
  /// the locale.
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

  @override
  Widget build(BuildContext context) {
    final shares = widget.shares;
    assert(
      shares.length <= _maxShares,
      'StratumShareBar takes $_maxShares shares at most, but got '
      '${shares.length}: group the smallest into one named "Other".',
    );
    assert(
      shares.every((share) => share.parts.isEmpty),
      'StratumShareBar draws no parts of a share yet: leave '
      'StratumShare.parts empty.',
    );
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final fit = widget.resolveBoxSize(
      context,
      boxOf: _heightOf,
      steps: _steps,
      bounds: widget.customStyle,
    );
    final radius = _radiusOf(theme, fit.step);
    final format = ChartReadFormat.of(context, formatValue: widget.formatValue);
    final levels = ChartLevels.of([
      for (final share in shares)
        ChartCategory(
          label: share.label,
          value: share.value,
          color: share.color,
          parts: share.parts,
        ),
    ]);
    final isEmpty = levels.items.isEmpty;
    return ChartReading(
      label: _label(format, isEmpty: isEmpty),
      child: ContainerLayout(
        style: widget.resolveStyle(
          context,
          WidgetStyle(
            width: fit.width,
            height: fit.height ?? _heightOf(fit.step),
          ),
          widget.customStyle,
        ),
        child: CustomSingleChildLayout(
          delegate: _FullWidth(),
          child: switch (widget.loading) {
            true => SkeletonShape(radius: radius, themeMode: widget.themeMode),
            false when isEmpty => ContainerLayout(
              style: WidgetStyle(
                backgroundColor: theme.color.background.control.progress,
                borderRadius: BorderRadius.circular(radius),
              ),
            ),
            false => ShareBarPlot(
              levels: levels,
              format: format,
              radius: radius,
              motion: ChartMotion.of(context, theme.animation),
            ),
          },
        ),
      ),
    );
  }

  static double _heightOf(WidgetSize step) => switch (step) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => 8,
    WidgetSize.medium => 16,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => 32,
  };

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
    if (isEmpty) return widget.noDataLabel ?? labels.chartNoData;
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
