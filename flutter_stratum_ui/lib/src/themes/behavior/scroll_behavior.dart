/// @docImport 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
library;

import 'package:material_ui/material_ui.dart' hide Badge;

/// The design system's scroll behavior: Material physics, no overscroll glow
/// or stretch on any platform, and a scrollbar on both axes on desktop.
///
/// Layout scroll views draw [StratumScrollbar] where this behavior would
/// draw a Material scrollbar.
class StratumScrollBehavior extends MaterialScrollBehavior {
  const new();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => super.buildScrollbar(
    context,
    child,
    // Material draws no sideways bar; asking as for a vertical view applies its
    // platform rule to both axes, and the bar reads its side from the view.
    ScrollableDetails.vertical(controller: details.controller),
  );

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
