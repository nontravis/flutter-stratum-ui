import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/animations/page_transition.dart';
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The page transitions builder `StratumThemeData.toThemeData` installs
/// for every [TargetPlatform], so every
/// [MaterialPageRoute] and [MaterialPage] below the Stratum theme brings
/// its page in with the type [motion]'s `transition` names for the window
/// size.
/// `PageTransition`, `StratumTransitionPage`, and `NoPageTransition` show
/// their own transition, never this builder's. Internal: not exported.
@immutable
class StratumPageTransitionsBuilder extends PageTransitionsBuilder {
  const new({required this.motion, required this.platform});

  /// The theme's motion: its `transition` types, its transition level, and
  /// its `standard` curve.
  final StratumAnimation motion;

  /// The platform `toThemeData` installs this builder for, whose Flutter
  /// builder times `platform`: Flutter reads the durations with no context.
  final TargetPlatform platform;

  /// The type whose durations apply: the theme's type for the window size
  /// of the implicit view, else of `mobile`.
  ScreenTransitionType get _durationType =>
      motion.transition[windowSizeOfView(
        WidgetsBinding.instance.platformDispatcher.implicitView,
      )];

  @override
  Duration get transitionDuration =>
      transitionDurationOf(_durationType, platform, motion.transitionStyle);

  @override
  Duration get reverseTransitionDuration => reverseTransitionDurationOf(
    _durationType,
    platform,
    motion.transitionStyle,
  );

  /// The theme's type for the window size of the scope above [context],
  /// else of the window's size, which never throws. Shared by
  /// [buildTransitions] and [delegatedTransition] so both read the same
  /// window size the same way.
  ScreenTransitionType _typeOf(BuildContext context) =>
      motion.transition[WindowSizeScope.maybeOf(context) ??
          WindowSize.fromSize(MediaQuery.sizeOf(context))];

  /// [_typeOf]'s transition of [route]'s [child]. A type
  /// that needs a caller input gets one: the center for
  /// `scale`, `rotate`, and `size`, and the route's own secondary animation
  /// for the joined types.
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => buildScreenTransition<T>(
    _typeOf(context),
    route: route,
    context: context,
    animation: animation,
    secondaryAnimation: secondaryAnimation,
    child: child,
    standard: curveOf(motion.transitionStyle),
    alignment: Alignment.center,
    joinOnSecondary: true,
  );

  /// The transition a route below that is not a Material route leaves by in
  /// sync with this builder's route: the
  /// [_typeOf] type's by [delegatedScreenTransition], which every screen
  /// route shares, else the child unchanged. Never throws. This builder's
  /// routes are Material routes, which are opaque.
  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      (context, animation, secondaryAnimation, allowSnapshotting, child) =>
          delegatedScreenTransition(
            _typeOf(context),
            platform,
            opaque: true,
            joinOnSecondary: true,
          )?.call(
            context,
            animation,
            secondaryAnimation,
            allowSnapshotting,
            child,
          ) ??
          child;

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType &&
      other is StratumPageTransitionsBuilder &&
      other.motion == motion &&
      other.platform == platform;

  @override
  int get hashCode => Object.hash(motion, platform);
}

/// The window size of [view]'s logical size, else
/// [WindowSize.mobile] when there is no view, as in a multi-view embedding.
WindowSize windowSizeOfView(FlutterView? view) => view == null
    ? WindowSize.mobile
    : WindowSize.fromSize(view.physicalSize / view.devicePixelRatio);
