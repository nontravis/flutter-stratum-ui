import 'package:material_ui/material_ui.dart' hide Badge;

/// The viewer's route: a full-screen page that stays see-through, so the
/// opener stays laid out behind it, and fades in and out over [curve].
///
/// A [Hero] inside the page, where the item carries a tag, flies beside the
/// fade.
class MediaViewerRoute extends PageRoute<void> {
  new({
    required this.builder,
    required this.transitionDuration,
    required this.reverseTransitionDuration,
    required this.curve,
    required this.carry,
  });

  final WidgetBuilder builder;

  /// The curve the fade runs on.
  final Curve curve;

  /// Wraps the page in the themes captured from the opener.
  final Widget Function(Widget) carry;

  @override
  final Duration transitionDuration;

  @override
  final Duration reverseTransitionDuration;

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => carry(builder(context));

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: animation.drive(CurveTween(curve: curve)),
    child: child,
  );
}
