import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_step.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The separator of [trail] at the step the trail resolves in this context,
/// for a bar that draws one mark after the trail.
///
/// Library-internal: the barrel never exports it. The mark follows the trail's
/// separator kind, size, and metrics, and mirrors with the text direction.
class BreadcrumbTrailingSeparator extends StatelessWidget {
  const new({super.key, required this.trail});

  /// The breadcrumb whose separator look this mark takes.
  final StratumBreadcrumb trail;

  @override
  Widget build(BuildContext context) => BreadcrumbSeparator(
    separator: trail.separator,
    metrics: resolveBreadcrumbStep(
      context,
      breadcrumb: trail,
      metrics: trail.metrics,
    ).lengths,
  );
}
