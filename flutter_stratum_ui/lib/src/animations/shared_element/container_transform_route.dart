import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf, flutterTransitionsBuilder, platformOf, slowOf;
import 'package:flutter_stratum_ui/src/animations/shared_element/drag_to_close.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scrim.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A route that grows the [SharedElement] tagged [sourceTag] into its page, so
/// the page reads as the same thing opened up, and shrinks the page back to it
/// on a pop.
///
/// The page below holds still under the theme's scrim, the one a modal layout
/// uses, while the source's corners morph to the page's square ones and the
/// page's content fades in over the source's within the first quarter of the
/// open. It runs on the theme's `slow` level and `standard` curve, closes as
/// slowly as it opens, and reverses, follows a back swipe, and returns to the
/// current item's source as an element flight does. A page whose source is
/// missing or off screen fades in and out in place over the scrim, and so does
/// every page when motion is reduced.
///
/// With [dragToClose] a drag pulls the page away, shrinking it and fading the
/// scrim, and a release that closes shrinks it into its source from where it
/// was dragged to.
///
/// Use it when the new page is the same thing opened up:
///
/// - a card or a list row opening to its detail page,
/// - a floating action button opening to its create page,
/// - a search field opening to the full search page.
///
/// Use none of it for a peer page that sits beside the one it leaves, for a
/// page opened from a plain button that is not the page's own source, or for a
/// dialog or a sheet, whose modal layout keeps its own motion.
class ContainerTransformRoute<T> extends PageRoute<T> {
  new({
    required this.builder,
    required this.sourceTag,
    this.motion,
    this.dragToClose,
    super.settings,
  });

  /// Builds the page, laid out at the route's full size.
  final WidgetBuilder builder;

  /// The tag of the [SharedElement] the page grows out of.
  final Object sourceTag;

  /// The motion level of the run, whose duration and curve time both ways;
  /// null takes the theme's `slow` level.
  final AnimationStyle? motion;

  /// The directions a drag may close the page; null leaves drag-to-close off.
  /// One is enough: a [DragToClose] the page places itself does nothing while
  /// this is set.
  final DragToCloseDirection? dragToClose;

  /// What a drag holds, which the scrim and the close flight read.
  final DragToClosePose _pose = DragToClosePose();

  @override
  bool get opaque => false;

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => durationOf(_levelOf(navigator?.context));

  @override
  Duration get reverseTransitionDuration => transitionDuration;

  /// The page the route was built from, which a router may replace with a
  /// new one under the same key.
  ContainerTransformPage<T>? get _page => switch (settings) {
    final ContainerTransformPage<T> page => page,
    _ => null,
  };

  Object get _tag => _page?.sourceTag ?? sourceTag;

  DragToCloseDirection? get _dragToClose => switch (_page) {
    final page? => page.dragToClose,
    _ => dragToClose,
  };

  AnimationStyle _levelOf(BuildContext? context) {
    final page = _page;
    return (page == null ? motion : page.motion) ?? slowOf(context);
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final page = _page?.child ?? builder(context);
    final direction = _dragToClose;
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: direction == null
          ? page
          : DragToClose(direction: direction, child: page),
    );
  }

  /// The scrim over the page below, and the page that grows over it.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final level = _levelOf(context);
    return DragToCloseScope(
      pose: _pose,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Scrim(
            animation: _Dimmed(
              animation.drive(CurveTween(curve: curveOf(level))),
              _pose,
            ),
            dismissible: false,
          ),
          _withEdgeSwipe(
            context,
            _ContainerTransformHost(tag: _tag, motion: level, child: child),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pose.dispose();
    super.dispose();
  }

  /// [child] under the Cupertino edge swipe wherever the theme's page
  /// transition for this window gives one. The builder runs on held
  /// animations, so it draws no slide of its own: only its swipe drives this
  /// route, and the flight follows the finger.
  Widget _withEdgeSwipe(BuildContext context, Widget child) {
    final motion =
        StratumThemeApplication.maybeOf(context)?.animation ??
        StratumAnimation.packageDefault;
    final type =
        motion.transition[WindowSizeScope.maybeOf(context) ??
            WindowSize.fromSize(MediaQuery.sizeOf(context))];
    final builder = flutterTransitionsBuilder(type, platformOf(context));
    if (builder is! CupertinoPageTransitionsBuilder) return child;
    return builder.buildTransitions<T>(
      this,
      context,
      kAlwaysCompleteAnimation,
      kAlwaysDismissedAnimation,
      child,
    );
  }

  /// The page below never moves out under this route.
  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) => false;
}

/// A page for a declarative router's page builder, such as go_router's
/// `pageBuilder` (`key: state.pageKey`), or a Navigator 2.0 page list, whose
/// route is a [ContainerTransformRoute] that grows [child] out of the
/// [SharedElement] tagged [sourceTag].
///
/// A new page under the same key replaces [sourceTag] in place, so a page
/// that paged to another item closes into that item's source. Choose it for
/// the cases [ContainerTransformRoute] names, and for none that it rules out.
class ContainerTransformPage<T> extends Page<T> {
  const new({
    required this.child,
    required this.sourceTag,
    this.motion,
    this.dragToClose,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The new page.
  final Widget child;

  /// The tag of the [SharedElement] the page grows out of.
  final Object sourceTag;

  /// The motion level of the run; null takes the theme's `slow` level.
  final AnimationStyle? motion;

  /// The directions a drag may close the page; null leaves drag-to-close off.
  final DragToCloseDirection? dragToClose;

  @override
  Route<T> createRoute(BuildContext context) => ContainerTransformRoute<T>(
    builder: (_) => child,
    sourceTag: sourceTag,
    motion: motion,
    dragToClose: dragToClose,
    settings: this,
  );
}

/// The element that stands for the page of a container transform: it pairs
/// with the source of [tag] and clips the page it holds instead of flying it.
class _ContainerTransformHost extends SharedElement {
  const new({required super.tag, required super.motion, required super.child});

  @override
  bool get isScreen => true;
}

/// The route's fade times what a drag leaves of the ground, so the scrim
/// fades with the distance as well as with the route.
class _Dimmed extends Animation<double> {
  const new(this._base, this._pose);

  final Animation<double> _base;
  final DragToClosePose _pose;

  @override
  double get value => _base.value * _pose.ground;

  @override
  AnimationStatus get status => _base.status;

  @override
  void addListener(VoidCallback listener) {
    _base.addListener(listener);
    _pose.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    _base.removeListener(listener);
    _pose.removeListener(listener);
  }

  @override
  void addStatusListener(AnimationStatusListener listener) =>
      _base.addStatusListener(listener);

  @override
  void removeStatusListener(AnimationStatusListener listener) =>
      _base.removeStatusListener(listener);
}
