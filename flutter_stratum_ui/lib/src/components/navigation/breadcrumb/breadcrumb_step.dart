import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart'
    show StratumBoxSize;
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The size a breadcrumb draws at: its box and the lengths of its step.
///
/// Library-internal: the barrel never exports it.
class BreadcrumbStep {
  const new({required this.fit, required this.lengths});

  /// The width, height, and size step the breadcrumb resolves.
  final StratumBoxSize fit;

  /// The lengths of that step, or the breadcrumb's own metrics.
  final StratumBreadcrumbMetrics lengths;
}

/// Resolves the step [breadcrumb] draws at in [context], with [metrics] in
/// place of the step's lengths when set.
///
/// The breadcrumb and a bar that draws one separator after it both call it, so
/// the two never differ.
BreadcrumbStep resolveBreadcrumbStep(
  BuildContext context, {
  required StratumStatelessWidget breadcrumb,
  required StratumBreadcrumbMetrics? metrics,
}) {
  final fit = breadcrumb.resolveBoxSize(
    context,
    boxOf: (step) => StratumBreadcrumbMetrics.of(step).height,
    steps: const [WidgetSize.small, WidgetSize.medium, WidgetSize.large],
  );
  return BreadcrumbStep(
    fit: fit,
    lengths: metrics ?? StratumBreadcrumbMetrics.of(fit.step),
  );
}
