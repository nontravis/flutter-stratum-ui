import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A [ScrollBehavior] that draws [StratumScrollbar] wherever [base] draws a
/// scrollbar.
///
/// Every other member comes from [base], so its axis and platform gating, and
/// a `scrollbars: false` choice, still decide where a bar appears. Without a
/// [StratumThemeApplication] above, the bar has no tokens to draw from, so
/// [base]'s own scrollbar stays.
class StratumScrollbarBehavior extends ScrollBehavior {
  const new({required this.base});

  final ScrollBehavior base;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final built = base.buildScrollbar(context, child, details);
    if (identical(built, child) ||
        StratumThemeApplication.maybeOf(context) == null) {
      return built;
    }
    return StratumScrollbar(controller: details.controller, child: child);
  }

  @override
  TargetPlatform getPlatform(BuildContext context) => base.getPlatform(context);

  @override
  Set<PointerDeviceKind> get dragDevices => base.dragDevices;

  @override
  MultitouchDragStrategy getMultitouchDragStrategy(BuildContext context) =>
      base.getMultitouchDragStrategy(context);

  @override
  Set<LogicalKeyboardKey> get pointerAxisModifiers => base.pointerAxisModifiers;

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => base.buildOverscrollIndicator(context, child, details);

  @override
  GestureVelocityTrackerBuilder velocityTrackerBuilder(BuildContext context) =>
      base.velocityTrackerBuilder(context);

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      base.getScrollPhysics(context);

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(
    BuildContext context,
  ) => base.getKeyboardDismissBehavior(context);

  @override
  bool shouldNotify(covariant ScrollBehavior oldDelegate) {
    if (oldDelegate is! StratumScrollbarBehavior ||
        oldDelegate.base.runtimeType != base.runtimeType) {
      return true;
    }
    return base.shouldNotify(oldDelegate.base);
  }
}
