import 'dart:ui' as ui show FlutterView, Image;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart'
    show
        RenderAbstractViewport,
        RenderImage,
        RenderObjectWithChildMixin,
        RenderOffstage;
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_look.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_registry.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/media_plate_ink.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The least share of its area an element shows inside the window and its
/// scroll viewport to count as on screen; a source that shows less fades in
/// place of a flight.
const double _minVisibleShare = 0.5;

/// Marks [child] as the source or the destination of [tag], so a route change
/// flies it between the two pages that carry the tag.
///
/// Source and destination pair under any navigator with no setup. A tag that
/// pairs with nothing leaves the page to its route's own transition.
///
/// A Stratum picture component in [child] gives the flight its own corner
/// radius and crop fit; for any other child, set [borderRadius] and [fit].
class SharedElement extends StatefulWidget {
  const new({
    super.key,
    required this.tag,
    this.borderRadius,
    this.fit,
    this.alignment,
    this.pictureSize,
    this.flyDestinationAlone = false,
    this.motion,
    required this.child,
  });

  /// The value a widget on the other page shares; compared with `==`. Two
  /// elements a route shows at once must not share it; a debug build
  /// asserts that.
  final Object tag;

  /// The corner radius of [child]'s clip, which the flight morphs; null reads
  /// as square corners. A Stratum picture component in [child] overrides it.
  final BorderRadiusGeometry? borderRadius;

  /// How [child]'s picture crops to its box, which the flight morphs; null
  /// reads as [BoxFit.cover]. A Stratum picture component in [child]
  /// overrides it.
  final BoxFit? fit;

  /// Where [child]'s picture sits in its box when [fit] leaves room, which
  /// the flight morphs; null reads as [Alignment.center]. A Stratum picture
  /// component in [child] overrides it.
  final AlignmentGeometry? alignment;

  /// The size in logical px of the real picture [child] shows once it has
  /// decoded, when the element knows it; the flight aims at that picture's
  /// rect from its first frame. Null takes the size from the decode when it
  /// lands.
  final Size? pictureSize;

  /// Whether a flight draws only the destination's [child], scaled, with no
  /// fade and no shared picture.
  final bool flyDestinationAlone;

  /// The motion level of the flight, whose duration and curve time it both
  /// ways; null takes the theme's `normal` level.
  final AnimationStyle? motion;

  /// A flight builds this widget a second time in the root overlay, which
  /// carries over the themes above it and no other inherited widget. So it
  /// must hold no `GlobalKey` and must not read an inherited widget placed
  /// below the navigator, such as a provider or a local `Directionality` or
  /// `MediaQuery`.
  final Widget child;

  /// Whether this element is the page of a container transform: it draws its
  /// [child] where it is, clipped to the rect a flight grows, and never serves
  /// as a source.
  @internal
  bool get isScreen => false;

  @override
  State<SharedElement> createState() => SharedElementState();
}

/// The state of a [SharedElement], which the registry pairs and a flight
/// hides and measures.
@internal
class SharedElementState extends State<SharedElement>
    with SingleTickerProviderStateMixin {
  /// The flight currently drawing this element, if any.
  SharedElementFlightHandle? flight;

  /// The routes the element sits under, nearest first: its own route, then
  /// the route that holds its navigator, and so on up to the root.
  List<_RouteLink> _links = const [];

  /// The route whose transition the element follows: the one that last left
  /// a rest end, else its own.
  _RouteLink? _driver;

  /// The route a pair waits on until the frame ends, and which way it runs.
  _RouteLink? _pending;
  AnimationStatus _pendingDirection = AnimationStatus.forward;
  ui.FlutterView? _view;
  Animation<double>? _fade;

  /// The opacity a fading flight gives the element in place of a path.
  Animation<double>? _flightFade;
  bool _isHidden = false;
  bool _isActive = true;
  bool _isDisposed = false;
  bool _hasWarned = false;

  /// The look of the outermost picture component under this element.
  SharedElementLook? _look;
  Object? _lookOwner;
  TextDirection _direction = TextDirection.ltr;

  /// How the picture component under this element reports its load, and the
  /// decode it reported.
  SharedElementLoad _load = SharedElementLoad.pending;
  Object? _loadOwner;
  RenderImage? _loadedPicture;

  /// The picture a flight left on this element until its own has decoded.
  ui.Image? _held;
  final GlobalKey _heldKey = GlobalKey();
  Size _heldSize = Size.zero;
  Size? _settledSize;
  AnimationController? _settle;
  Curve _settleCurve = Curves.easeInOutSine;

  Object get tag => widget.tag;

  Size? get pictureSize => widget.pictureSize;

  bool get flyDestinationAlone => widget.flyDestinationAlone;

  /// Whether the element is the page of a container transform.
  bool get isScreen => widget.isScreen;

  /// Whether a Stratum picture component sits in the element's child.
  bool get isPictureComponent => _look?.showsPicture ?? false;

  /// The corners of the element's clip: the wrapper's, else the outermost
  /// picture component's, else square.
  BorderRadius get borderRadius =>
      (widget.borderRadius ?? _look?.borderRadius ?? BorderRadius.zero).resolve(
        _direction,
      );

  /// How the element's picture crops: the wrapper's, else the outermost
  /// picture component's, else [BoxFit.cover].
  BoxFit get fit => widget.fit ?? _look?.fit ?? BoxFit.cover;

  /// Where the element's picture sits in its box: the wrapper's, else the
  /// outermost picture component's, else the center.
  Alignment get alignment =>
      (widget.alignment ?? _look?.alignment ?? Alignment.center).resolve(
        _direction,
      );

  /// Takes the look [owner] draws, replacing the one it gave before.
  void reportLook(Object owner, SharedElementLook look) {
    if (isScreen) return;
    _lookOwner = owner;
    _look = look;
  }

  /// Drops the look [owner] gave.
  void releaseLook(Object owner) {
    if (!identical(_lookOwner, owner)) return;
    _lookOwner = null;
    _look = null;
  }

  /// Whether a flight draws a copy of the opener's decoded picture over this
  /// element, or the element holds that copy until its own picture shows.
  bool get isCarryingPicture =>
      (flight?.carriesPicture ?? false) || _held != null;

  /// The route the element's page sits on; null when it sits on none.
  ModalRoute<Object?>? get route => _links.firstOrNull?.route;

  /// Whether the element sits under [route], as its own route or one that
  /// holds its navigator.
  bool isUnder(ModalRoute<Object?> route) =>
      _links.any((link) => identical(link.route, route));

  ui.FlutterView? get view => _view;

  /// Whether a flight draws this element, so it paints nothing itself.
  bool get isHidden => _isHidden;

  set isHidden(bool value) {
    if (_isHidden == value) return;
    _isHidden = value;
    _rebuild();
  }

  set flightFade(Animation<double>? value) {
    if (identical(_flightFade, value)) return;
    _flightFade = value;
    _rebuild();
  }

  /// Lets go of [handle]'s claim. The element paints again, unless its route
  /// is still leaving: then it paints nothing until that route rests.
  void release(SharedElementFlightHandle handle) {
    if (identical(flight, handle)) flight = null;
    flightFade = null;
    isHidden = _driver?.animation.status == AnimationStatus.reverse;
    if (isScreen) _rebuild();
  }

  /// Takes [handle]'s flight as the page's own: the page stays painted, and
  /// the flight's rect clips it; [fade] is the page's opacity when the flight
  /// only fades.
  void join(SharedElementFlightHandle handle, {Animation<double>? fade}) {
    flight = handle;
    _isHidden = false;
    _flightFade = fade;
    _rebuild();
  }

  /// The child wrapped in the themes and the plate color above it, for a
  /// flight to draw; null when the element is not mounted.
  Widget? get flightChild => _isActive && !_isDisposed && mounted
      ? InheritedTheme.captureAll(
          context,
          MediaPlateInk.carry(context, child: widget.child),
        )
      : null;

  /// The element's render box; null when not mounted or not laid out.
  RenderBox? get renderBox => _box;

  /// Whether the element is laid out, painted, and shows at least
  /// [_minVisibleShare] of its area inside the root overlay and its nearest
  /// scroll viewport.
  bool get isOnScreen {
    if (isScreen) return false;
    final box = _box;
    final overlay = _rootOverlayBox;
    if (box == null || overlay == null || !_isPainted(box)) return false;
    final rect = rectIn(overlay);
    if (rect == null || rect.isEmpty) return false;
    var shown = rect.intersect(Offset.zero & overlay.size);
    if (RenderAbstractViewport.maybeOf(box) case final RenderBox viewport
        when viewport.hasSize) {
      shown = shown.intersect(boxRectIn(viewport, overlay));
    }
    if (shown.width <= 0 || shown.height <= 0) return false;
    final share = (shown.width * shown.height) / (rect.width * rect.height);
    return share >= _minVisibleShare;
  }

  /// The size in logical px of the decoded picture that fills the element;
  /// null while it shows none. Walks the render tree when the picture
  /// component has not reported its decode.
  Size? get decodeSize => landedSize ?? _sizeOf(_renderedPicture);

  /// The size of the decode the picture component reported; null before it
  /// loaded. Reads a cached value.
  Size? get landedSize {
    final picture = _loadedPicture;
    return picture != null && picture.attached ? _sizeOf(picture) : null;
  }

  /// A copy of the decoded picture that fills the element, which the caller
  /// disposes; null while it shows none.
  ui.Image? cloneDecode() {
    final reported = _loadedPicture;
    final rendered = reported != null && reported.attached
        ? reported
        : _renderedPicture;
    return rendered?.image?.clone();
  }

  /// Takes the load state of the picture component [owner] under this
  /// element; [picture] is the render object its picture draws in.
  void reportLoad(Object owner, SharedElementLoad load, RenderObject? picture) {
    if (_isDisposed || isScreen) return;
    _loadOwner = owner;
    _load = load;
    final box = picture is RenderBox && picture.hasSize ? picture : _box;
    _loadedPicture = load == SharedElementLoad.loaded && box != null
        ? pictureIn(box, box.size)
        : null;
    if (_held != null) _settleHeld();
  }

  /// Drops the load state [owner] gave.
  void releaseLoad(Object owner) {
    if (!identical(_loadOwner, owner)) return;
    _loadOwner = null;
    _load = SharedElementLoad.pending;
    _loadedPicture = null;
  }

  /// Keeps [picture], of [size] in logical px, drawn over the element until
  /// the picture component under it reports its decode, then eases it to that
  /// picture's rect and fades it out, or just fades it out when the load
  /// fails; the element then owns and disposes [picture]. Returns false when
  /// the element cannot take it: it holds no picture component that shows a
  /// picture, or that component already reported its decode.
  bool hold(ui.Image picture, Size size) {
    if (_isDisposed ||
        !mounted ||
        !_isActive ||
        !isPictureComponent ||
        _load == SharedElementLoad.loaded) {
      return false;
    }
    _held?.dispose();
    _held = picture;
    _heldSize = size;
    _settledSize = null;
    (_settle ??= AnimationController(
      vsync: this,
    )..addStatusListener(_onSettleStatus)).value = 0;
    _rebuild();
    if (_load == SharedElementLoad.failed) _settleHeld();
    return true;
  }

  /// Whether the element's page gives it a place, so that it paints there.
  bool get hasPlace {
    final box = _box;
    final route = _driver?.route;
    return box != null && route != null && _isPaintedOnItsPage(box, route);
  }

  /// The element's rect in [overlay]'s space; null when not laid out.
  Rect? rectIn(RenderBox overlay) {
    final box = _box;
    if (box == null) return null;
    return boxRectIn(box, overlay);
  }

  @override
  void initState() {
    super.initState();
    assert(() {
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => _warnIfLookMissing(),
      );
      return true;
    }(), 'The warning about a missing look runs in a debug build only.');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    _view = View.maybeOf(context);
    final routes = _routesAbove();
    if (listEquals(routes, [for (final link in _links) link.route])) return;
    _detach();
    if (routes.isEmpty) {
      SharedElementRegistry.instance.unregister(this);
      return;
    }
    SharedElementRegistry.instance.register(this);
    _attach(routes);
  }

  @override
  void didUpdateWidget(SharedElement oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tag == widget.tag || _links.isEmpty) return;
    SharedElementRegistry.instance
      ..unregister(this)
      ..register(this);
  }

  @override
  void activate() {
    super.activate();
    _isActive = true;
  }

  @override
  void deactivate() {
    _isActive = false;
    super.deactivate();
  }

  @override
  void dispose() {
    _isDisposed = true;
    // A popped page that rests before its flight does leaves the flight to
    // draw on; any other unmount ends it, and a container page draws its own
    // flight, so it always does.
    if (isScreen || _driver?.animation.status != AnimationStatus.dismissed) {
      flight?.end();
    }
    _detach();
    SharedElementRegistry.instance.unregister(this);
    _settle?.dispose();
    _held?.dispose();
    _held = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final opacity = _isHidden
        ? kAlwaysDismissedAnimation
        : _flightFade ?? _fade ?? kAlwaysCompleteAnimation;
    if (isScreen) {
      final growing = flight;
      return SharedElementScreenView(
        destination: this,
        flight: growing != null && !growing.isFade ? growing : null,
        opacity: opacity,
        child: widget.child,
      );
    }
    return FadeTransition(
      opacity: opacity,
      alwaysIncludeSemantics: true,
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          widget.child,
          if (_held case final held?) _heldPicture(held),
        ],
      ),
    );
  }

  /// The held picture, moving from the rect it flew to toward the rect of
  /// the element's own decode and fading out as it goes.
  Widget _heldPicture(ui.Image held) => Positioned.fill(
    child: IgnorePointer(
      key: _heldKey,
      child: ExcludeSemantics(
        child: ListenableBuilder(
          listenable: _settle!,
          builder: (context, _) {
            final eased = _settleCurve.transform(_settle!.value);
            return Opacity(
              opacity: 1 - eased,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final box = Offset.zero & constraints.biggest;
                  final flown = widget.pictureSize ?? _heldSize;
                  final from = SharedElementFlightPath.place(
                    flown,
                    box,
                    fit,
                    alignment,
                  );
                  final to = SharedElementFlightPath.place(
                    widget.pictureSize ?? _settledSize ?? flown,
                    box,
                    fit,
                    alignment,
                  );
                  return ClipRRect(
                    borderRadius: borderRadius,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fromRect(
                          rect: Rect.lerp(from, to, eased)!,
                          child: RawImage(
                            image: held,
                            fit: BoxFit.fill,
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    ),
  );

  /// Starts the settle once the picture component reported: the picture
  /// moves to the decode's rect and fades out, or only fades out on failure.
  void _settleHeld() {
    if (_load == SharedElementLoad.pending || _settle!.isAnimating) return;
    _settledSize = landedSize;
    _settleCurve = curveOf(_theme.fast);
    _settle!.duration = durationOf(_theme.fast);
    if (context.reducesMotion) return _endHold();
    _settle!.forward(from: 0);
  }

  void _onSettleStatus(AnimationStatus status) {
    if (status.isCompleted) _endHold();
  }

  void _endHold() {
    final held = _held;
    if (held == null) return;
    _held = null;
    _settledSize = null;
    _rebuild();
    held.dispose();
  }

  Size? _sizeOf(RenderImage? rendered) {
    final image = rendered?.image;
    if (rendered == null || image == null) return null;
    return Size(image.width.toDouble(), image.height.toDouble()) /
        rendered.scale;
  }

  RenderImage? get _renderedPicture {
    final box = _box;
    if (box == null) return null;
    final held = _heldKey.currentContext?.findRenderObject();
    return pictureIn(box, box.size, skip: held);
  }

  /// Prints one line naming the tag and each value neither a picture
  /// component nor the wrapper gives; a debug build only.
  void _warnIfLookMissing() {
    if (_hasWarned || _isDisposed || isScreen) return;
    _hasWarned = true;
    final hasLook = _look != null;
    final missing = [
      if (!hasLook && widget.borderRadius == null) 'borderRadius',
      if (!hasLook && widget.fit == null) 'fit',
    ];
    if (missing.isEmpty) return;
    debugPrint(
      'SharedElement(tag: $tag) is missing ${missing.join(' and ')}; its '
      'flight reads square corners and BoxFit.cover for each. Set them on '
      'the SharedElement, or wrap a Stratum picture component.',
    );
  }

  /// The motion levels of the theme above the element, else the package
  /// default's.
  StratumAnimation get _theme =>
      StratumThemeApplication.maybeOf(context)?.animation ??
      StratumAnimation.packageDefault;

  RenderBox? get _box {
    if (_isDisposed || !_isActive || !mounted) return null;
    final box = context.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize ? box : null;
  }

  RenderBox? get _rootOverlayBox {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final box = overlay?.context.findRenderObject();
    return box is RenderBox && box.hasSize ? box : null;
  }

  /// Whether no ancestor keeps [box] from painting: an `Offstage`, or a
  /// container that paints only some children, such as an `IndexedStack` or
  /// an overlay's covered routes. With [until], only the ancestors below it
  /// count.
  bool _isPainted(RenderObject box, {RenderObject? until}) {
    var child = box;
    for (
      var parent = child.parent;
      parent != null && !identical(child, until);
      parent = child.parent
    ) {
      if (parent is RenderOffstage && parent.offstage) return false;
      if (parent is! RenderObjectWithChildMixin && !_isVisited(parent, child)) {
        return false;
      }
      child = parent;
    }
    return true;
  }

  /// Whether [box] paints within the page of [route]. The route's own
  /// offstage pass, in which a hero controller lays out a pushed page,
  /// does not count, and a container page always paints.
  bool _isPaintedOnItsPage(RenderBox box, ModalRoute<Object?> route) =>
      isScreen ||
      _isPainted(box, until: route.subtreeContext?.findRenderObject());

  bool _isVisited(RenderObject parent, RenderObject child) {
    var isVisited = false;
    parent.visitChildrenForSemantics((visited) {
      if (identical(visited, child)) isVisited = true;
    });
    return isVisited;
  }

  /// The element's own route, then the route that holds that route's
  /// navigator, and so on up to the root; each one animates.
  List<ModalRoute<Object?>> _routesAbove() {
    final routes = <ModalRoute<Object?>>[];
    var route = ModalRoute.of(context);
    while (route != null && route.animation != null) {
      routes.add(route);
      final navigator = route.navigator;
      if (navigator == null || !navigator.mounted) break;
      route = _routeHolding(navigator);
    }
    return routes;
  }

  /// The route whose page holds [navigator]. It is read through the nearest
  /// render object element above the navigator, so a change to that route
  /// only updates that render object and never rebuilds the navigator's
  /// pages, as reading it through the navigator's own context would.
  ModalRoute<Object?>? _routeHolding(NavigatorState navigator) {
    Element? anchor;
    navigator.context.visitAncestorElements((element) {
      if (element is! RenderObjectElement) return true;
      anchor = element;
      return false;
    });
    final found = anchor;
    return found == null ? null : ModalRoute.of(found);
  }

  void _attach(List<ModalRoute<Object?>> routes) {
    _links = [for (final route in routes) _RouteLink(route, _onStatus)];
    _driver = _links.first;
    for (final link in _links) {
      _onStatus(link, link.animation.status);
    }
  }

  void _detach() {
    for (final link in _links) {
      link.dispose();
    }
    _links = const [];
    _driver = null;
    _pending = null;
    _fade = null;
  }

  /// Pairs only a transition that starts from a rest end, never one that
  /// reverses halfway; a back swipe that leaves the end counts as a pop.
  void _onStatus(_RouteLink link, AnimationStatus status) {
    // A page-list route that was built at its rest end and then pushes
    // starts from 0: that is a start from dismissed, not a swipe from open.
    final previous =
        status == AnimationStatus.forward && link.animation.value == 0
        ? AnimationStatus.dismissed
        : link.lastStatus;
    link.lastStatus = status;
    final isSwipe =
        previous == AnimationStatus.completed &&
        (status == AnimationStatus.forward ||
            status == AnimationStatus.reverse) &&
        link.isGestureInProgress;
    final isStart =
        isSwipe ||
        (status == AnimationStatus.forward &&
            previous == AnimationStatus.dismissed) ||
        (status == AnimationStatus.reverse &&
            previous == AnimationStatus.completed);
    if (isStart) {
      _begin(link, isSwipe ? AnimationStatus.reverse : status);
    } else if (identical(link, _driver) &&
        (status.isCompleted || status.isDismissed)) {
      _stopFade();
      if (flight == null) isHidden = false;
    }
  }

  /// Follows [link]'s transition and pairs on it once the frame ends. When
  /// routes at several levels start in one frame, the outermost wins: its
  /// page carries every level below it.
  void _begin(_RouteLink link, AnimationStatus direction) {
    final pending = _pending;
    if (pending != null && _links.indexOf(pending) > _links.indexOf(link)) {
      return;
    }
    _driver = link;
    _pending = link;
    _pendingDirection = direction;
    try {
      _hideForPairing(link, direction);
    } finally {
      // Hiding asserts on a duplicate tag; pairing is still scheduled, so
      // `_pending` never outlives the frame.
      if (pending == null) _schedulePair(direction);
    }
  }

  void _schedulePair(AnimationStatus direction) {
    // A route that a hero controller laid out offstage flips to its real
    // animation in the post-frame phase, after layout: pair there, so the
    // flight draws in the next frame, not the one after.
    if (direction == AnimationStatus.forward &&
        SchedulerBinding.instance.schedulerPhase ==
            SchedulerPhase.postFrameCallbacks) {
      _pair();
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) => _pair());
    }
  }

  /// Paints nothing from the frame a push starts when a source is on screen,
  /// so the frame that measures the pair shows no jump. A pop keeps painting
  /// the element until the flight draws it, since its source appears only in
  /// the frame after the pop.
  void _hideForPairing(_RouteLink link, AnimationStatus status) {
    if (status != AnimationStatus.forward) return;
    if (SharedElementRegistry.instance.sourceFor(tag, link.route) == null) {
      return;
    }
    isHidden = true;
  }

  void _pair() {
    final link = _pending;
    final direction = _pendingDirection;
    _pending = null;
    if (_isDisposed || flight != null) return;
    final isLive = link != null && _links.contains(link);
    if (isLive && _start(link, direction)) return;
    _isHidden = false;
    final animation = link?.animation;
    if (isLive && animation != null && animation.status == direction) {
      if (isScreen) {
        _fade = animation.drive(
          CurveTween(curve: curveOf(widget.motion ?? _theme.slow)),
        );
      } else if (direction == AnimationStatus.reverse) {
        _fade = animation.drive(
          CurveTween(curve: curveOf(widget.motion ?? _theme.normal)),
        );
      }
    }
    _rebuild();
  }

  /// Starts a flight on [link]'s route from the source of [tag], if one
  /// pairs.
  bool _start(_RouteLink link, AnimationStatus direction) {
    final route = link.route;
    final animation = link.animation;
    if (animation.status != direction && !link.isGestureInProgress) {
      return false;
    }
    final box = _box;
    if (box == null || !_isPaintedOnItsPage(box, route)) return false;
    final source = SharedElementRegistry.instance.sourceFor(tag, route);
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (source == null || overlay == null) return false;
    SharedElementFlight.start(
      overlay: overlay,
      route: animation,
      motion: widget.motion ?? (isScreen ? _theme.slow : _theme.normal),
      isReverse: direction == AnimationStatus.reverse,
      isFade: context.reducesMotion,
      gesture: route.navigator?.userGestureInProgressNotifier,
      source: source,
      destination: this,
    );
    return true;
  }

  void _stopFade() {
    if (_fade == null) return;
    _fade = null;
    _rebuild();
  }

  /// Rebuilds now, or after the frame when the framework has the tree locked.
  void _rebuild() {
    if (!mounted || _isDisposed) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isDisposed) setState(() {});
      });
    } else {
      setState(() {});
    }
  }
}

/// One route an element sits under, whose transition status it listens to.
class _RouteLink {
  new(this.route, void Function(_RouteLink, AnimationStatus) onStatus)
    : animation = route.animation! {
    // A route that has not ticked yet still sits at its dismissed end.
    lastStatus =
        animation.status == AnimationStatus.forward && animation.value == 0
        ? AnimationStatus.dismissed
        : animation.status;
    _listener = (status) => onStatus(this, status);
    animation.addStatusListener(_listener);
  }

  final ModalRoute<Object?> route;
  final Animation<double> animation;

  /// The status the route's animation reported last.
  late AnimationStatus lastStatus;
  late final AnimationStatusListener _listener;

  /// Whether a finger, a back swipe or a predictive back, drives the route.
  bool get isGestureInProgress =>
      route.navigator?.userGestureInProgress ?? false;

  /// Stops listening to the route.
  void dispose() => animation.removeStatusListener(_listener);
}
