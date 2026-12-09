import 'package:material_ui/material_ui.dart' hide Badge;

/// A [MaterialPageRoute] that shows its page with no animation and zero
/// push and pop durations, whatever the theme's page transitions builder
/// supplies.
class NoPageTransition extends MaterialPageRoute<dynamic> {
  new({
    required super.builder,
    super.settings,
    super.maintainState,
    super.fullscreenDialog,
  });

  /// Zero, whatever the theme names.
  @override
  Duration get transitionDuration => Duration.zero;

  /// Zero, whatever the theme names.
  @override
  Duration get reverseTransitionDuration => Duration.zero;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
