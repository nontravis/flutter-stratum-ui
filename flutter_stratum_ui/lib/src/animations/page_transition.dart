import 'package:flutter_stratum_ui/src/animations/screen_transition.dart';
import 'package:flutter_stratum_ui/src/themes/media_plate_ink.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

enum ScreenTransitionType {
  /// Fade Animation
  fade,

  /// Right to left animation
  rightToLeft,

  /// Left to right animation
  leftToRight,

  /// Top the bottom animation
  topToBottom,

  /// bottom the top animation
  bottomToTop,

  /// scale animation
  scale,

  /// Rotate animation
  rotate,

  /// Size animation
  size,

  /// Right to left with fading animation
  rightToLeftWithFade,

  /// Left to right with fading animation
  leftToRightWithFade,

  /// Left to right slide as if joined
  leftToRightJoined,

  /// Right to left slide as if joined
  rightToLeftJoined,

  /// Flutter's default page motion for the platform, the builder of
  /// `const PageTransitionsTheme()`, with its own durations and curve.
  platform,

  /// No animation: the new page shows at once, in push and pop.
  none,

  /// The Cupertino slide with swipe-back on every platform, with its own
  /// durations and curve.
  cupertino,

  /// The current page fades out, then the new page fades in and scales up
  /// (package `animations`).
  fadeThrough,

  /// Both pages move along the x axis and share one fade (package
  /// `animations`).
  sharedAxisHorizontal,

  /// Both pages move along the y axis and share one fade (package
  /// `animations`).
  sharedAxisVertical,

  /// Both pages scale along the z axis and share one fade (package
  /// `animations`).
  sharedAxisScaled,
}

/// The context a capture from [from] stops at: the nearest context that sits
/// above both [from] and the navigator [route] lands on, [route]'s own when it
/// sits above [from]; null when none does.
BuildContext? _captureTarget(BuildContext from, NavigatorState route) {
  final routeSide = <Element>{route.context as Element};
  route.context.visitAncestorElements((ancestor) {
    routeSide.add(ancestor);
    return true;
  });
  Element? common;
  from.visitAncestorElements((ancestor) {
    if (!routeSide.contains(ancestor)) return true;
    common = ancestor;
    return false;
  });
  return common;
}

class PageTransition<T> extends PageRouteBuilder<T> {
  /// Page transition constructor. We can pass the next page as a child,
  new({
    required this.child,
    required this.type,
    this.childCurrent,
    this.ctx,
    this.inheritTheme = false,
    this.curve,
    this.alignment = Alignment.center,
    this.duration,
    this.reverseDuration,
    super.fullscreenDialog = false,
    super.opaque = false,
    super.settings,
  }) : assert(
         !inheritTheme || ctx != null,
         "'ctx' cannot be null when 'inheritTheme' is true, set ctx: context",
       ),
       super(
         pageBuilder: (context, animation, secondaryAnimation) => inheritTheme
             ? InheritedTheme.capture(
                 from: ctx!,
                 to: _captureTarget(ctx, Navigator.of(context)),
               ).wrap(MediaPlateInk.end(ctx, child: child))
             : child,
         maintainState: true,
       );

  /// Child for your next page
  final Widget child;

  /// Child for your next page
  final Widget? childCurrent;

  /// The transition; the theme's type never replaces it.
  final ScreenTransitionType type;

  /// The curve; null takes the theme's `standard` curve.
  /// `platform` and `cupertino` keep the Flutter motion's own curve, but
  /// the fade a reduced-motion `platform` draws runs on the theme's.
  final Curve? curve;

  /// The point `scale`, `rotate`, and `size` grow from; the center when
  /// the caller sets none.
  final Alignment alignment;

  /// The push duration; null takes zero for `none`, else the
  /// level the theme names for page transitions.
  final Duration? duration;

  /// The pop duration; null takes zero for `none`, else the reverse of
  /// the level the theme names for page transitions.
  final Duration? reverseDuration;

  /// Context for inherit theme
  final BuildContext? ctx;

  /// Optional inherit theme
  final bool inheritTheme;

  /// [child] in a route scope, as a [MaterialPageRoute] gives its page, so
  /// a screen reader announces the new page's name.
  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: super.buildPage(context, animation, secondaryAnimation),
  );

  /// [type]'s transition, by the one function every screen route shares.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => buildScreenTransition<T>(
    type,
    route: this,
    context: context,
    animation: animation,
    secondaryAnimation: secondaryAnimation,
    child: child,
    curve: curve,
    standard: curveOf(transitionStyleOf(context)),
    alignment: alignment,
    childCurrent: childCurrent,
  );

  /// The transition the route below leaves by, by the one function every
  /// screen route shares. Null
  /// for a joined type: [childCurrent] already leaves in this route. Null
  /// too unless [opaque], which is false by default: the route below then
  /// shows through this one, unmoved.
  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      delegatedScreenTransition(
        type,
        platformOf(navigator?.context),
        opaque: opaque,
        curve: curve,
      );

  /// Whether this route's page moves out under [nextRoute]: only under a
  /// page route that is opaque or hands its own delegated transition
  /// ([leavesUnder]).
  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      leavesUnder(nextRoute);

  /// Whether the page below moves out under this route: only while it is
  /// [opaque] ([leavesUnder]).
  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) =>
      leavesUnder(this) && super.canTransitionFrom(previousRoute);

  /// [duration], else zero for `none`, else the Flutter
  /// builder's for `platform` and `cupertino`, else the transition level of
  /// the theme above the navigator, else the package default's.
  @override
  Duration get transitionDuration =>
      duration ??
      transitionDurationOf(
        type,
        platformOf(navigator?.context),
        transitionStyleOf(navigator?.context),
      );

  /// [reverseDuration], else zero for `none`, else the
  /// Flutter builder's for `platform` and `cupertino`, else the transition
  /// level's reverse duration.
  @override
  Duration get reverseTransitionDuration =>
      reverseDuration ??
      reverseTransitionDurationOf(
        type,
        platformOf(navigator?.context),
        transitionStyleOf(navigator?.context),
      );
}
