import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';

/// A copy of [trail] with every other prop kept and the last section a link.
///
/// Library-internal: the barrel never exports it. A bar that draws the trail
/// before its title uses it, so the app passes a plain trail.
StratumBreadcrumb breadcrumbEndingAtParent(StratumBreadcrumb trail) =>
    StratumBreadcrumb(
      key: trail.key,
      items: trail.items,
      separator: trail.separator,
      semanticsLabel: trail.semanticsLabel,
      currentPageLabel: trail.currentPageLabel,
      size: trail.size,
      customWidth: trail.customWidth,
      customHeight: trail.customHeight,
      metrics: trail.metrics,
      endsAtParent: true,
    );
