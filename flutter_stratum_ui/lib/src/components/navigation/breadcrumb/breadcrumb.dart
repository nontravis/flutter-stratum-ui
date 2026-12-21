import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart' show StratumBoxSize;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_fit.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_section.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart' show internal;

/// Shows the path from a root page to the current one, one section per
/// level.
///
/// Also called: Trail. The parent draws every section from [items]; the last
/// one is the current page, or, with [endsAtParent], a link like the rest.
///
/// A [customWidth] sets the width of the breadcrumb in px, where it fills the
/// width its parent gives. A [customHeight] sets the height of each section
/// link in px; its text,
/// icon, padding, and gap take the largest size step that fits it. [metrics]
/// replaces the lengths of the step for this breadcrumb, below a custom height.
///
/// In a parent narrower than the row, the middle labels shrink first, each to
/// at least an ellipsis, then the first and last labels shrink to a minimum;
/// past that the row scrolls sideways, so every section stays reachable.
///
/// ## Use when
///
/// - Showing where a page sits in a deep hierarchy
///
/// ## Don't use when
///
/// - The levels are steps of a task; use a stepper instead
///
/// ## Accessibility
///
/// - Reads as a navigation region named [semanticsLabel], else the built-in
///   breadcrumb label
/// - Reads each earlier section with an `onPressed` as a link by its full
///   label, and one without as plain text with no hover, press, or focus
/// - Reads the last section as plain text that ends with [currentPageLabel],
///   else the built-in current page marker
/// - With [endsAtParent], reads the last section as a link too, with no marker
class StratumBreadcrumb extends StratumStatelessWidget {
  /// Creates a breadcrumb that draws a section for each of [items].
  const new({
    super.key,
    required this.items,
    this.separator = const StratumBreadcrumbSeparator.arrow(),
    this.semanticsLabel,
    this.currentPageLabel,
    super.size,
    super.customWidth,
    super.customHeight,
    this.metrics,
    this.endsAtParent = false,
  }) : assert(
         semanticsLabel != '',
         'StratumBreadcrumb.semanticsLabel must not be empty; pass null for '
         'the built-in label.',
       ),
       assert(
         currentPageLabel != '',
         'StratumBreadcrumb.currentPageLabel must not be empty; pass null for '
         'the built-in marker.',
       );

  /// The sections, from the root to the current page.
  final List<StratumBreadcrumbItem> items;

  /// The mark drawn between two sections.
  final StratumBreadcrumbSeparator separator;

  /// Replaces the lengths of the size step for this breadcrumb.
  final StratumBreadcrumbMetrics? metrics;

  /// Whether the last section is a parent page to go back to, not the page
  /// shown: it is a link with its own `onPressed` and `disabled`, a Tab stop,
  /// and no current page marker. A last item with no `onPressed` still draws
  /// as plain text, like any earlier one.
  final bool endsAtParent;

  /// The name a screen reader gives the navigation region; null reads the
  /// built-in breadcrumb label in the locale's language.
  final String? semanticsLabel;

  /// What a screen reader adds after the last section's label to say it is the
  /// page shown; null reads the built-in marker in the locale's language.
  final String? currentPageLabel;

  /// The size step, width, and height this breadcrumb draws at in [context].
  ///
  /// Library-internal: a bar that draws one separator after the trail reads
  /// the same step.
  @internal
  StratumBoxSize resolveFit(BuildContext context) => resolveBoxSize(
    context,
    boxOf: (step) => StratumBreadcrumbMetrics.of(step).height,
    steps: const [WidgetSize.small, WidgetSize.medium, WidgetSize.large],
  );

  /// The lengths of [step]: [metrics] when set, else the step's own.
  ///
  /// Library-internal, like [resolveFit].
  @internal
  StratumBreadcrumbMetrics lengthsOf(WidgetSize step) =>
      metrics ?? StratumBreadcrumbMetrics.of(step);

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final fit = resolveFit(context);
    final lengths = lengthsOf(fit.step);
    final marker =
        currentPageLabel ?? builtInLabelsOf(context).currentPageMarker;
    final theme = StratumTheme.of(context);
    final bar = Semantics(
      container: true,
      role: SemanticsRole.navigation,
      label: semanticsLabel ?? builtInLabelsOf(context).breadcrumbLabel,
      child: BreadcrumbFitBox(
        // The scroll view takes no Tab stop: each link is its own. It stays
        // through every width, so a link keeps focus as the width changes;
        // it scrolls only while the row is wider than the parent.
        child: ScrollViewBox(
          focusable: false,
          axis: Axis.horizontal,
          builder: (context, controller, padding) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            controller: controller,
            // The fit box clips while the row scrolls.
            clipBehavior: Clip.none,
            child: BreadcrumbFitRow(
              fixedWidths: [
                for (final item in items)
                  BreadcrumbSection.fixedWidthOf(
                    theme,
                    step: fit.step,
                    metrics: lengths,
                    hasIcon: item.icon != null,
                    hasLabel: _labelOf(item) != null,
                  ),
              ],
              labelWidths: [
                for (final item in items)
                  if (_labelOf(item) case final label?)
                    breadcrumbLabelWidth(
                      context,
                      label,
                      BreadcrumbSection.labelStyleOf(context, fit.step),
                    )
                  else
                    0.0,
              ],
              minWidths: [
                for (final (index, _) in items.indexed)
                  if (index == items.length - 1 && !endsAtParent)
                    0
                  else
                    TapTargetSize.currentMinimum.width,
              ],
              minMiddle: breadcrumbEllipsisWidth(
                context,
                BreadcrumbSection.labelStyleOf(context, fit.step),
              ),
              minEnds: lengths.minEnds,
              textDirection: Directionality.of(context),
              children: _parts(
                step: fit.step,
                height: fit.height,
                lengths: lengths,
                marker: marker,
              ),
            ),
          ),
        ),
      ),
    );
    final width = fit.width;
    return width == null ? bar : SizedBox(width: width, child: bar);
  }

  /// The item's label, or null when it is empty, so an icon-only section
  /// with an empty label draws and reads as one with none.
  static String? _labelOf(StratumBreadcrumbItem item) =>
      (item.label?.isNotEmpty ?? false) ? item.label : null;

  List<Widget> _parts({
    required WidgetSize step,
    required double? height,
    required StratumBreadcrumbMetrics lengths,
    required String marker,
  }) => [
    for (final (index, item) in items.indexed) ...[
      if (index > 0)
        BreadcrumbSeparator(separator: separator, metrics: lengths),
      BreadcrumbSection(
        label: _labelOf(item),
        semanticLabel: item.semanticLabel,
        step: step,
        metrics: lengths,
        height: height,
        icon: item.icon,
        onPressed: item.onPressed,
        state: item.disabled
            ? FullWidgetState.disabled
            : FullWidgetState.normal,
        isCurrent: index == items.length - 1 && !endsAtParent,
        currentPageMarker: marker,
      ),
    ],
  ];
}
