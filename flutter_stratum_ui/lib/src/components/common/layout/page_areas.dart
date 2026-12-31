import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_areas.dart';

/// The handle one `PageLayout` publishes its [PageAreas] through; the
/// host reads the innermost one whose route is current.
class PageAreasHandle extends ValueNotifier<PageAreas?> {
  new() : super(null);

  /// The probe at the root of the owning page, while it is mounted.
  _PageAreasProbeState? _probe;

  /// Whether the page is on stage: on its navigator's current route, and
  /// in a shown, ticking branch; [PageAreasProbe] keeps it up to date.
  ///
  /// False while no probe is mounted, so a disposed page never wins.
  bool get isCurrent => _probe?._onStage ?? false;

  /// The probe's context, where the page sits in the tree; null while no
  /// probe is mounted.
  BuildContext? get _context => _probe?.context;

  /// While true, value writes notify no listener.
  bool _quiet = false;

  /// Zeros the value with no notification, for the owning page's
  /// dispose, which runs while the tree is locked and so may not notify
  /// the registry.
  void detach() {
    if (value == null) return;
    _quiet = true;
    value = null;
    _quiet = false;
  }

  /// Tells the registry the page went on or off stage, so a showing
  /// notice reads the current page again.
  void _restaged() => notifyListeners();

  /// Lets [probe] go, when it is the one this handle holds.
  void _release(_PageAreasProbeState probe) {
    if (identical(_probe, probe)) _probe = null;
  }

  @override
  void notifyListeners() {
    if (_quiet) return;
    super.notifyListeners();
  }
}

/// Keeps [handle]'s [PageAreasHandle.isCurrent] up to date from the root
/// of its page: the page's route is current, and no `TickerMode` or
/// `Visibility` above it hides its branch, as a go_router
/// `StatefulShellRoute.indexedStack` or an `IndexedStack` does.
///
/// The route and branch reads depend on this leaf alone, whose build
/// returns [child] unchanged, so a push, a pop, or a branch switch
/// rebuilds no page.
class PageAreasProbe extends StatefulWidget {
  const new({super.key, required this.handle, required this.child});

  final PageAreasHandle handle;
  final Widget child;

  @override
  State<PageAreasProbe> createState() => _PageAreasProbeState();
}

class _PageAreasProbeState extends State<PageAreasProbe> {
  /// Whether the page's own route, ticker mode, and visibility held it on
  /// stage at this leaf's last dependency change.
  bool _ownOnStage = false;

  /// Whether a deferred notification is already waiting for the frame.
  bool _restaging = false;

  /// Whether this leaf is out of the tree, where no ancestor may be looked up.
  bool _isDeactivated = false;

  /// Whether the page is on stage now: its own state at the last
  /// dependency change, and no open modal layout route above it.
  ///
  /// A modal layout route leaves a page in a nested navigator its own
  /// route's current, and [ModalRoute.isCurrentOf] registers on the
  /// nearest route only, so the registry's open routes answer, read when
  /// asked and with no dependency.
  bool get _onStage =>
      !_isDeactivated &&
      _ownOnStage &&
      !(PageAreasRegistry.controllerOf(context)?.covers(context) ?? false);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.handle._probe = this;
    final ownOnStage =
        (ModalRoute.isCurrentOf(context) ?? true) &&
        TickerMode.valuesOf(context).enabled &&
        Visibility.of(context);
    if (ownOnStage == _ownOnStage) return;
    _ownOnStage = ownOnStage;
    _restage();
  }

  @override
  void didUpdateWidget(PageAreasProbe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.handle, widget.handle)) return;
    oldWidget.handle._release(this);
    widget.handle._probe = this;
    _restage();
  }

  @override
  void deactivate() {
    _isDeactivated = true;
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _isDeactivated = false;
  }

  @override
  void dispose() {
    widget.handle._release(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;

  /// Notifies the handle after this frame: the registry's scope sits
  /// above the page, so a notification during this build would ask an
  /// ancestor to rebuild mid-build.
  void _restage() {
    if (_restaging) return;
    _restaging = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _restaging = false;
        if (mounted) widget.handle._restaged();
      })
      ..ensureVisualUpdate();
  }
}

/// The registry the toast host provides above the app's navigator, one for
/// every host nested below it, since the outer overlay draws their notices;
/// each mounted `PageLayout` adds its own handle through [maybeOf] and drops
/// it on dispose.
///
/// The host keeps the handles and a version notifier the registry
/// exposes, bumped on every registration change and every areas write,
/// so a reader picking the innermost current handle always rebuilds on
/// the next frame — the host's margin builders, from their own context,
/// never host state.
class PageAreasRegistry extends StatefulWidget {
  const new({super.key, required this.child});

  final Widget child;

  /// The registry controller above [context], null with no registry: a
  /// *dependent* read, for a reader (the toast host's margin) that must
  /// rebuild on every version bump.
  static PageAreasController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PageAreasScope>()?.controller;

  /// The registry controller above [context], null with no registry: a
  /// non-dependent read, for a page's own registration bookkeeping, which
  /// must not subscribe the page to every other page's areas writes.
  static PageAreasController? controllerOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_PageAreasScope>()?.controller;

  @override
  State<PageAreasRegistry> createState() => _PageAreasRegistryState();
}

class _PageAreasRegistryState extends State<PageAreasRegistry> {
  final controller = PageAreasController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (PageAreasRegistry.controllerOf(context) != null) return widget.child;
    return _PageAreasScope(
      controller: controller,
      notifier: controller.version,
      child: widget.child,
    );
  }
}

/// Publishes the registry controller to the pages and readers below;
/// the controller's version notifier drives the dependents' rebuilds.
class _PageAreasScope extends InheritedNotifier<ValueNotifier<int>> {
  const new({
    required this.controller,
    required super.notifier,
    required super.child,
  });

  final PageAreasController controller;
}

/// Owns the pages' handles: added in mount order, dropped on dispose,
/// and the innermost current one wins a read.
class PageAreasController extends ChangeNotifier {
  // A plain unnamed constructor; the lint wants `new`, which this
  // package reserves for widgets.
  // ignore: unnecessary_type_name_in_constructor
  PageAreasController();

  final _handles = <PageAreasHandle>[];

  /// Bumped on every change, so the scope rebuilds its readers.
  final version = ValueNotifier<int>(0);

  /// The global rect of the overlay the notices lie in, as the host last read
  /// it. An app box that moves repaints no page, so each
  /// [PageAreasReporter] measures again on a change of this.
  final overlayRect = ValueNotifier<Rect?>(null);

  /// Adds [handle], the hosting page calling this from its own mount.
  void add(PageAreasHandle handle) {
    _handles.add(handle);
    handle.addListener(_handleWrote);
    version.value++;
  }

  /// Drops [handle]; safe once its page has disposed it.
  void remove(PageAreasHandle handle) {
    if (!_handles.remove(handle)) return;
    handle.removeListener(_handleWrote);
    version.value++;
  }

  void _handleWrote() => version.value++;

  bool _disposed = false;

  /// The handles [keepStage] found on stage; null while none are kept.
  Set<PageAreasHandle>? _kept;
  bool _releasing = false;

  /// Keeps the pages now on stage read as on stage until [releaseStage], for
  /// a route pushed over them that draws nothing yet.
  void keepStage() {
    _releasing = false;
    _kept ??= {..._handles.where((handle) => handle.isCurrent)};
  }

  /// Reads each page as it stands again after the next frame, by when a page
  /// the route uncovered reads as current.
  void releaseStage() {
    if (_kept == null || _releasing) return;
    _releasing = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (_disposed || !_releasing) return;
        _releasing = false;
        _kept = null;
        version.value++;
      })
      ..ensureVisualUpdate();
  }

  bool _isOnStage(PageAreasHandle handle) =>
      handle.isCurrent || (_kept?.contains(handle) ?? false);

  /// The open modal layout routes in push order, each with the ticker
  /// notifier of its subtree once it has built.
  final _modals = <ModalRoute<Object?>>[];
  final _tickers = <ModalRoute<Object?>, ValueListenable<TickerModeData>>{};

  /// Records [route], a modal layout route now open above the pages, and
  /// tells every reader to recompute after the frame.
  void modalOpened(ModalRoute<Object?> route) {
    if (_modals.contains(route)) return;
    _modals.add(route);
    SchedulerBinding.instance.addPostFrameCallback((_) => _watch(route));
    wake();
  }

  /// Forgets [route], once it is popped or disposed.
  void modalClosed(ModalRoute<Object?> route) {
    _tickers.remove(route)?.removeListener(wake);
    if (_modals.remove(route)) wake();
  }

  /// Whether an open modal layout route covers the page at [page]: one
  /// opened after the innermost modal the page sits inside, if any, that
  /// the page does not sit inside, whose navigator holds the page, that lies
  /// above the page's own route there, and no full page buries; a modal in a
  /// nested navigator covers that navigator only.
  bool covers(BuildContext page) {
    final inner = _modals.lastIndexWhere(
      (route) => _sitsInside(page, route.subtreeContext),
    );
    return _modals
        .skip(inner + 1)
        .any(
          (route) =>
              _sitsInside(page, route.navigator?.context) &&
              _liesAbove(route, page) &&
              !_buried(route),
        );
  }

  /// Whether [route] lies above the route that holds [page] on [route]'s
  /// navigator, by their order in its overlay, whose children run from the
  /// bottom up; true until [route] has built.
  static bool _liesAbove(ModalRoute<Object?> route, BuildContext page) {
    final subtree = route.subtreeContext;
    if (subtree == null) return true;
    final aroundPage = <Element>{};
    page.visitAncestorElements(aroundPage.add);
    var routeEntry = subtree as Element;
    Element? overlay;
    subtree.visitAncestorElements((element) {
      if (aroundPage.contains(element)) {
        overlay = element;
        return false;
      }
      routeEntry = element;
      return true;
    });
    var isAbove = true;
    overlay?.visitChildren((entry) {
      if (entry == routeEntry) isAbove = true;
      if (aroundPage.contains(entry)) isAbove = false;
    });
    return isAbove;
  }

  /// A full page above [route] stops the tickers of its subtree, which a
  /// dialog above it leaves running.
  bool _buried(ModalRoute<Object?> route) {
    final context = route.subtreeContext;
    if (context == null) return false;
    return !TickerMode.getValuesNotifier(context).value.enabled;
  }

  /// Wakes the readers whenever [route]'s subtree changes whether its
  /// tickers run, which is when a full page comes above it or leaves.
  void _watch(ModalRoute<Object?> route) {
    final context = route.subtreeContext;
    if (_disposed || context == null || !_modals.contains(route)) return;
    _tickers[route] = TickerMode.getValuesNotifier(context)..addListener(wake);
  }

  static bool _sitsInside(BuildContext page, BuildContext? route) {
    if (route == null) return false;
    var inside = false;
    page.visitAncestorElements((element) {
      inside = element == route;
      return !inside;
    });
    return inside;
  }

  /// Has every reader read the areas again after this frame.
  void wake() {
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (!_disposed) version.value++;
      })
      ..ensureVisualUpdate();
  }

  /// The innermost handle on stage; null while none is.
  ///
  /// Walks from the most recently added on-stage handle, promoting an
  /// earlier one only when it truly nests inside the pick so far
  /// ([_nestedIn]): tree position wins over add order. Siblings that
  /// nest in neither direction keep the add-order tie-break.
  PageAreasHandle? current() {
    PageAreasHandle? best;
    for (final handle in _handles.reversed) {
      if (!_isOnStage(handle)) continue;
      if (best == null || _nestedIn(handle, best)) best = handle;
    }
    return best;
  }

  /// The areas of [current]'s page and of every on-stage page it nests in,
  /// in any order; empty while no page is on stage. An outer page's
  /// `footer` or `bottom` still shows over the pages nested in its body.
  List<PageAreas> currentNest() {
    final inner = current();
    if (inner == null) return const [];
    return [
      for (final handle in _handles)
        if (_isOnStage(handle) &&
            (identical(handle, inner) || _nestedIn(inner, handle)))
          ?handle.value,
    ];
  }

  /// Whether [candidate]'s page sits below [of]'s in the widget tree, so
  /// [candidate] is the one actually nested inside [of] regardless of
  /// which one registered first.
  static bool _nestedIn(PageAreasHandle candidate, PageAreasHandle of) {
    final target = of._context;
    final from = candidate._context;
    if (target == null || from == null) return false;
    var nested = false;
    from.visitAncestorElements((element) {
      if (element == target) {
        nested = true;
        return false;
      }
      return true;
    });
    return nested;
  }

  @override
  void dispose() {
    _disposed = true;
    for (final ticker in _tickers.values) {
      ticker.removeListener(wake);
    }
    for (final handle in _handles) {
      handle.removeListener(_handleWrote);
    }
    _handles.clear();
    version.dispose();
    overlayRect.dispose();
    super.dispose();
  }
}

/// Writes [child]'s global corner and own size into [report] whenever its place
/// on screen changes, post-frame, so a pane drag, a resize within one window
/// size, the keyboard, or a route transition reaches the registry with no
/// rebuild of the page.
class PageAreasReporter extends SingleChildRenderObjectWidget {
  const new({super.key, required this.report, required super.child});

  /// Receives the child's global corner and its own size, which a scaled app
  /// draws at another one, after each move or rescale.
  final ValueChanged<Rect> report;

  @override
  RenderObject createRenderObject(BuildContext context) => PageAreasReporterBox(
    report,
    ModalRoute.of(context),
    PageAreasRegistry.controllerOf(context)?.overlayRect,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant PageAreasReporterBox renderObject,
  ) {
    renderObject
      ..report = report
      ..route = ModalRoute.of(context)
      ..overlayRect = PageAreasRegistry.controllerOf(context)?.overlayRect;
  }
}

/// [PageAreasReporter]'s render box: compares its global rect after a
/// layout, after a paint at a new offset, once its route comes to rest, and
/// on a change of the overlay's rect, reporting a change post-frame.
///
/// A route transition moves the page by a paint-time transform with no
/// layout or paint of this box, so only the route's rest catches it; a
/// parent that moves this box without laying it out repaints it at a new
/// offset. Neither measures per frame.
class PageAreasReporterBox extends RenderProxyBox {
  // A render object, not a widget: the class-named constructor follows
  // Flutter's own render-box style.
  // ignore: unnecessary_type_name_in_constructor
  PageAreasReporterBox(this._report, this._route, this._overlayRect);

  ValueListenable<Rect?>? _overlayRect;

  set overlayRect(ValueListenable<Rect?>? value) {
    if (identical(value, _overlayRect)) return;
    if (attached) {
      _overlayRect?.removeListener(_measure);
      value?.addListener(_measure);
    }
    _overlayRect = value;
  }

  void _measure() {
    if (!_detached && hasSize) _compare();
  }

  ValueChanged<Rect> _report;

  set report(ValueChanged<Rect> value) {
    if (value == _report) return;
    _report = value;
    _changed = true;
  }

  /// The route whose transitions move this box; null outside a route.
  ModalRoute<Object?>? _route;

  set route(ModalRoute<Object?>? value) {
    if (identical(value, _route)) return;
    if (attached) _unlistenRoute();
    _route = value;
    if (attached) _listenRoute();
  }

  Rect? _lastRect;

  /// The box as drawn, whose size a scaled app changes and [_lastRect]'s does
  /// not.
  Rect? _lastDrawn;
  Offset? _lastOffset;
  bool _changed = false;
  bool _detached = false;

  @override
  void performLayout() {
    super.performLayout();
    _changed = true;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (offset != _lastOffset) {
      _lastOffset = offset;
      _changed = true;
    }
    if (!_changed || _detached) return;
    _changed = false;
    _compare();
  }

  /// Measures the global rect and reports a change after this frame.
  void _compare() {
    final rect = localToGlobal(Offset.zero) & size;
    final drawn = MatrixUtils.transformRect(
      getTransformTo(null),
      Offset.zero & size,
    );
    if (rect == _lastRect && drawn == _lastDrawn) return;
    _lastRect = rect;
    _lastDrawn = drawn;
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.postFrameCallbacks) {
      _report(rect);
      return;
    }
    scheduler.addPostFrameCallback((_) {
      if (_detached) return;
      _report(rect);
    });
  }

  void _listenRoute() {
    _route?.animation?.addStatusListener(_onRouteStatus);
    _route?.secondaryAnimation?.addStatusListener(_onRouteStatus);
  }

  void _unlistenRoute() {
    _route?.animation?.removeStatusListener(_onRouteStatus);
    _route?.secondaryAnimation?.removeStatusListener(_onRouteStatus);
  }

  /// Measures again after the frame in which the route comes to rest:
  /// fully in, with nothing above it moving it aside.
  void _onRouteStatus(AnimationStatus status) {
    final route = _route;
    if (route == null) return;
    final atRest =
        (route.animation?.isCompleted ?? true) &&
        (route.secondaryAnimation?.isDismissed ?? true);
    if (!atRest) return;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (_detached || !hasSize) return;
        _compare();
      })
      ..ensureVisualUpdate();
  }

  @override
  void detach() {
    _detached = true;
    _lastRect = null;
    _lastDrawn = null;
    _lastOffset = null;
    _unlistenRoute();
    _overlayRect?.removeListener(_measure);
    super.detach();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _detached = false;
    _changed = true;
    _listenRoute();
    _overlayRect?.addListener(_measure);
  }
}
