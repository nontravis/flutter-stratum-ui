import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows that the next items of a list or feed are loading, in one row at
/// the list's end.
///
/// Also called: Load More Indicator, List Footer Loader.
///
/// Draws one row as wide as its parent, a spinner side plus twice the
/// theme's `space.sm` tall, with an indeterminate [StratumSpinner] centered
/// in it. The Figma sizes small, medium, and large (`small` by default; a
/// smaller size takes small, a larger one large) draw a 16, 24, or 32 px
/// spinner from the [StratumSpinnerMetrics] side, in a 40, 48, or 56 px row
/// under the default theme; [spinnerMetrics] replaces the spinner's lengths,
/// and the row grows to hold its side. Starts no fetch and takes no callback
/// or scroll listener: the app decides when to show the row and when to
/// fetch. Adds no semantics node of its own; the spinner reads as a loading
/// spinner with the [label] or else the built-in loading more label and
/// announces once each time the row mounts; a lazy list that unmounts the row
/// off screen and builds it again announces again. A [customWidth] sets the
/// row's width, the spinner staying centered in it; a parent that gives the
/// row a tight width, such as a list, overrides it, so wrap the row in an
/// `Align` there. A [customHeight] sets the row's minimum height; the spinner
/// keeps the side of the largest row step that fits it. The row never draws
/// narrower or shorter than its spinner plus its padding.
///
/// ## Use when
///
/// - A list or feed fetches its next page after a scroll or a load-more tap,
///   while loaded items stay visible
///
/// ## Don't use when
///
/// - A page or a single spot loads from scratch, or a user action must lock
///   the whole screen; use [StratumSpinner] or the planned FullLoadingModal
///   instead
/// - Users move through the list page by page; use the planned
///   SimplePagination instead
/// - The load reports a percent; use the progress bar instead
///
/// ## Accessibility
///
/// - Announces the [label] or else the built-in loading more label once
///   through the spinner; announce the number of new items from the app when
///   they arrive
/// - Honors reduced motion by stopping the spinner's arc on a still frame
class StratumLoadingMore extends StratumStatelessWidget {
  const new({
    super.key,
    this.colored = false,
    this.label,
    super.size = WidgetSize.small,
    super.customWidth,
    super.customHeight,
    super.themeMode,
    this.spinnerMetrics,
  }) : assert(
         label != '',
         'StratumLoadingMore.label must not be empty; pass null for the '
         'built-in loading more label.',
       );

  /// True: the arc takes the brand color of the Figma set's colored look.
  final bool colored;

  /// What a screen reader reads and hears when the row shows; null stands for
  /// the built-in loading more label. Never shows on screen. Must not be
  /// empty: a debug build asserts.
  final String? label;

  /// The lengths the spinner draws in place of its step's, passed on as its
  /// `metrics`; null draws the step.
  final StratumSpinnerMetrics? spinnerMetrics;

  /// The spinner step the Figma row of [rowSize] draws: one size step below
  /// the row's own.
  static WidgetSize _spinnerStepOf(WidgetSize rowSize) {
    if (rowSize >= WidgetSize.large) return WidgetSize.medium;
    if (rowSize == WidgetSize.medium) return WidgetSize.small;
    return WidgetSize.tiny;
  }

  String _spokenLabel(BuildContext context) =>
      label ?? builtInLabelsOf(context).loadingMoreLabel;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final padding = theme.space.sm;
    double rowOf(WidgetSize step) =>
        StratumSpinnerMetrics.of(_spinnerStepOf(step)).side + 2 * padding;
    final fit = resolveBoxSize(
      context,
      boxOf: rowOf,
      steps: const [WidgetSize.small, WidgetSize.medium, WidgetSize.large],
    );
    final spinnerSize = _spinnerStepOf(fit.step);
    final spinner = spinnerMetrics ?? StratumSpinnerMetrics.of(spinnerSize);
    final content = spinner.side + 2 * padding;
    final fitWidth = fit.width;
    return ContainerLayout(
      style: WidgetStyle(
        width: fitWidth == null ? null : math.max(fitWidth, content),
        height: math.max(fit.height ?? 0, content),
        padding: SpaceDirectional.insetAll(padding),
        alignment: AlignmentDirectional.center,
      ),
      child: StratumSpinner(
        size: spinnerSize,
        metrics: spinnerMetrics,
        themeMode: themeMode,
        label: _spokenLabel(context),
        showLabel: false,
        colored: colored,
      ),
    );
  }
}
