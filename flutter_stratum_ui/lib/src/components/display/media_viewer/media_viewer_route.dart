import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart'
    show OpacityLayer, PipelineOwner, RenderProxyBox;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_registry.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The viewer's route: a full-screen page that stays see-through, so the
/// opener stays laid out behind it.
///
/// It adds no layer over the page: the viewer fades its ground and controls
/// by [fadeOf] and its item by [itemFadeOf], and a shared element flies beside
/// them.
class MediaViewerRoute extends PageRoute<void> {
  new({
    required this.builder,
    required this.transitionDuration,
    required this.reverseTransitionDuration,
    required this.curve,
    required this.carry,
    this.tags = const {},
  });

  final WidgetBuilder builder;

  /// The tags of the viewer's items, whose flights keep the route counted as
  /// opening or closing until they end.
  final Set<Object> tags;

  /// The curve the fade runs on.
  final Curve curve;

  /// Wraps the page in the themes captured from the opener.
  final Widget Function(Widget) carry;

  @override
  final Duration transitionDuration;

  @override
  final Duration reverseTransitionDuration;

  bool _isDisposed = false;
  final _isOpening = ValueNotifier<bool>(true);
  final _isOpened = ValueNotifier<bool>(false);
  late final Animation<double> _fade = animation!.drive(
    CurveTween(curve: curve),
  );
  late final _itemFade = _ItemFade(_fade, _isOpening);

  /// The viewer routes on this route's navigator that are opening or closing.
  Set<MediaViewerRoute>? _animatingPeers;

  /// The view the route's navigator draws in, where its items' flights fly.
  ui.FlutterView? _view;

  final _carried = <Object, bool>{};

  final _sourced = <Object, bool>{};

  bool _hasSource(Object tag) => _sourced.putIfAbsent(
    tag,
    () => SharedElementRegistry.instance.sourceFor(tag, this) != null,
  );

  bool _isCarried(Object tag) => _carried.putIfAbsent(tag, () {
    final source = SharedElementRegistry.instance.sourceFor(tag, this);
    return source != null &&
        !source.flyDestinationAlone &&
        source.decodeSize != null;
  });

  /// The route's progress on its curve, which the viewer's ground and
  /// controls follow; at its end outside this route.
  static Animation<double> fadeOf(BuildContext context) =>
      _scope(context)?.route._fade ?? kAlwaysCompleteAnimation;

  /// The item's opacity: full while the route opens, then down to none over
  /// the close from the strength it had when the close began; full outside
  /// this route.
  static Animation<double> itemFadeOf(BuildContext context) =>
      _scope(context)?.route._itemFade ?? kAlwaysCompleteAnimation;

  /// Whether the route has finished opening; true outside this route, and
  /// false for good when a close starts before the open ends, so a page that
  /// loads once the route has opened loads nothing for that close.
  static ValueListenable<bool> isOpenedOf(BuildContext context) =>
      _scope(context)?.route._isOpened ?? _opened;

  /// Whether the flight of [tag] carries the opener's decoded picture, as it
  /// does when a widget on the opener's screen shares the tag, has decoded its
  /// picture when the route first asks, and does not fly the destination
  /// alone; asked once per tag, so the answer
  /// holds once the flight has started. False outside this route.
  static bool isCarriedOf(BuildContext context, Object tag) =>
      _scope(context)?.route._isCarried(tag) ?? false;

  /// Whether a widget on the opener's screen shares [tag], so a flight can
  /// pair with it; asked once per tag, as [isCarriedOf] is. False outside
  /// this route.
  static bool hasSourceOf(BuildContext context, Object tag) =>
      _scope(context)?.route._hasSource(tag) ?? false;

  /// Whether the open has not moved yet, so that a flight can still pair with
  /// an element built now. Read from the controller, since the animation reads
  /// complete while the route lays out offstage. False outside this route.
  static bool isAtStartOf(BuildContext context) =>
      _scope(context)?.route.controller?.value == 0;

  /// Whether a viewer route on [navigator] is opening or closing, from the
  /// moment it is pushed.
  static bool isAnimatingOn(NavigatorState navigator) =>
      _animatingOn[navigator]?.isNotEmpty ?? false;

  /// Whether the viewer at [context] stands in a route of its own: this route,
  /// or any route with no page that scrolls up and down around the viewer.
  static bool isAloneAt(BuildContext context) =>
      _scope(context) != null ||
      Scrollable.maybeOf(context, axis: Axis.vertical) == null;

  static _MediaViewerRouteScope? _scope(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_MediaViewerRouteScope>();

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
  void install() {
    super.install();
    _animatingPeers = _animatingOn[navigator!] ??= {};
    _view = View.maybeOf(navigator!.context);
    // The controller, not the animation, which reads complete while the
    // route lays out offstage for its heroes.
    controller!.addStatusListener(_onStatus);
  }

  @override
  void dispose() {
    _isDisposed = true;
    _releaseOnceFlightEnds();
    controller?.removeStatusListener(_onStatus);
    _isOpening.dispose();
    _isOpened.dispose();
    super.dispose();
  }

  /// Takes the route out of the opening or closing viewers once its
  /// controller rests and the flight of any of its tags has ended; the flight
  /// ends a frame after the route rests, or before it when it turned.
  void _releaseOnceFlightEnds() {
    final peers = _animatingPeers;
    if (peers == null) return;
    final isMoving = !_isDisposed && (controller?.isAnimating ?? false);
    final isFlying = tags.any(
      (tag) => SharedElementRegistry.instance.isInFlight(tag, _view),
    );
    if (!isMoving && !isFlying) {
      peers.remove(this);
      return;
    }
    peers.add(this);
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => _releaseOnceFlightEnds(),
    );
  }

  void _onStatus(AnimationStatus status) {
    if (status.isAnimating) {
      _animatingPeers?.add(this);
    } else {
      _releaseOnceFlightEnds();
    }
    if (status == AnimationStatus.reverse) _itemFade.closeFrom(_fade.value);
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.reverse) {
      _isOpening.value = false;
    }
    if (status == AnimationStatus.completed) _isOpened.value = true;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => carry(
    // No page lies above the route's content, so this gives its texts their
    // base style; a transparent Material paints nothing and adds no layer.
    Material(type: MaterialType.transparency, child: builder(context)),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _MediaViewerRouteScope(route: this, child: child);
}

/// The route's progress scaled so the close starts at full strength.
class _ItemFade extends Animation<double>
    with AnimationWithParentMixin<double> {
  new(this.parent, this.isOpening);

  @override
  final Animation<double> parent;

  final ValueListenable<bool> isOpening;
  double _from = 1;

  void closeFrom(double value) => _from = value;

  @override
  double get value => isOpening.value || _from <= 0
      ? 1
      : (parent.value / _from).clamp(0.0, 1.0);
}

/// Paints [child] at [opacity], through a layer only while it is between
/// none and full, so an item at rest or opening draws straight to the page.
class MediaViewerItemFade extends SingleChildRenderObjectWidget {
  const new({super.key, required this.opacity, super.child});

  /// The child's opacity, from 0 to 1.
  final Animation<double> opacity;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderMediaViewerItemFade(opacity);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMediaViewerItemFade renderObject,
  ) {
    renderObject.opacity = opacity;
  }
}

/// The render object of [MediaViewerItemFade].
class RenderMediaViewerItemFade extends RenderProxyBox {
  new(this._opacity);

  Animation<double> _opacity;
  int _alpha = 255;

  set opacity(Animation<double> value) {
    if (value == _opacity) return;
    if (attached) _opacity.removeListener(_update);
    _opacity = value;
    if (attached) {
      value.addListener(_update);
      _update();
    }
  }

  bool get _isPartial => _alpha > 0 && _alpha < 255;

  @override
  bool get alwaysNeedsCompositing => child != null && _isPartial;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _opacity.addListener(_update);
    _update();
  }

  @override
  void detach() {
    _opacity.removeListener(_update);
    super.detach();
  }

  void _update() {
    final alpha = ui.Color.getAlphaFromOpacity(_opacity.value);
    if (alpha == _alpha) return;
    final wasPartial = _isPartial;
    _alpha = alpha;
    if (wasPartial != _isPartial) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || _alpha == 0) {
      layer = null;
      return;
    }
    if (_alpha == 255) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushOpacity(
      offset,
      _alpha,
      super.paint,
      oldLayer: layer as OpacityLayer?,
    );
  }
}

final ValueListenable<bool> _opened = ValueNotifier<bool>(true);

/// The opening or closing viewer routes of each navigator; an entry goes with
/// its navigator.
final _animatingOn = Expando<Set<MediaViewerRoute>>();

class _MediaViewerRouteScope extends InheritedWidget {
  const new({required this.route, required super.child});

  final MediaViewerRoute route;

  @override
  bool updateShouldNotify(_MediaViewerRouteScope oldWidget) =>
      route != oldWidget.route;
}
