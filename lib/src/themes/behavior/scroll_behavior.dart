import 'package:flutter_stratum_ui/src/src.dart';

/// The design system's scroll behavior: Material physics and no overscroll
/// glow or stretch on any platform.
///
/// Layout scroll views draw [StratumScrollbar] where this behavior would
/// draw a Material scrollbar.
class StratumScrollBehavior extends MaterialScrollBehavior {
  const new();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
