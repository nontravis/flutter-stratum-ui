/// @docImport 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
library;

import 'package:flutter/gestures.dart' show GestureBinding;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/loading_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_content.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart'
    show ModalPagesController, ModalPagesScope, PagedModalRoute;
import 'package:flutter_stratum_ui/src/components/common/layout/page_areas.dart'
    show PageAreasController, PageAreasRegistry;
import 'package:flutter_stratum_ui/src/components/common/layout/scrim.dart'
    show Scrim;
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_key_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/media_plate_ink.dart';
import 'package:smooth_sheets/smooth_sheets.dart'
    show
        BouncingSheetPhysics,
        ModalSheetRoute,
        Sheet,
        SheetController,
        SheetDragConfiguration,
        SheetMetrics,
        SheetOffset,
        SheetScrollConfiguration,
        SheetSnapGrid;

/// Shows the [ModalLayout] that [builder] builds as a centered modal at
/// [WindowSize.tablet] and above, else as a floating sheet on a screen whose
/// smaller bottom corner radius is 32 px or more, else as a bottom sheet;
/// completes with the value it pops with, else null when the EndUser
/// dismisses it.
///
/// With [showBackground] false no scrim draws, while the page behind still
/// refuses every tap; [inverseBackground] draws the scrim in the theme's
/// `background/default/normal` color instead of its inverse.
///
/// With [dismissOnTapOutside] false a tap on the scrim or beside a narrower
/// sheet does nothing; with [showBackground] false that tap lands on the page
/// behind. Esc, back, and the close button still dismiss it.
/// An alert modal in the layout also refuses that tap, unless it allows one.
/// With [dismissOnDrag] false a sheet settles at half height instead of
/// hidden, so a drag never dismisses it; a centered modal ignores it.
///
/// A screen reader names the modal by [semanticsLabel]; null gives the
/// built-in dialog or sheet label, and an empty string asserts in debug builds.
/// With an alert modal in the layout, the name is [semanticsLabel], else the
/// alert's title, then the alert's description.
///
/// While that alert is loading, a loading layer covers the navigator the route
/// is on, the whole window for the root one, and only the app's own pop closes
/// the modal. [builder] returns the alert from its first frame: until then, the
/// modal follows the rules of one with no alert.
///
/// [useRootNavigator] false pushes the route on the nearest navigator, not
/// the root one.
Future<T?> showAutoModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? semanticsLabel,
  bool showBackground = true,
  bool inverseBackground = false,
  bool dismissOnDrag = true,
  bool dismissOnTapOutside = true,
  bool useRootNavigator = true,
}) => pushModalLayoutRoute<T>(
  context,
  builder: builder,
  semanticsLabel: semanticsLabel,
  showBackground: showBackground,
  inverseBackground: inverseBackground,
  dismissOnDrag: dismissOnDrag,
  dismissOnTapOutside: dismissOnTapOutside,
  useRootNavigator: useRootNavigator,
  caller: 'showAutoModal',
);

/// Shows the [ModalLayout] that [builder] builds as a bottom sheet at every
/// window size; completes with the value it pops with, else null when the
/// EndUser dismisses it.
///
/// See [showAutoModal] for the params.
Future<T?> showSheetModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? semanticsLabel,
  bool showBackground = true,
  bool inverseBackground = false,
  bool dismissOnDrag = true,
  bool dismissOnTapOutside = true,
  bool useRootNavigator = true,
}) => pushModalLayoutRoute<T>(
  context,
  style: ModalLayoutStyle.bottomSheet,
  builder: builder,
  semanticsLabel: semanticsLabel,
  showBackground: showBackground,
  inverseBackground: inverseBackground,
  dismissOnDrag: dismissOnDrag,
  dismissOnTapOutside: dismissOnTapOutside,
  useRootNavigator: useRootNavigator,
  caller: 'showSheetModal',
);

/// Shows the [ModalLayout] that [builder] builds as a floating sheet at every
/// window size; completes with the value it pops with, else null when the
/// EndUser dismisses it.
///
/// See [showAutoModal] for the params.
Future<T?> showFloatModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? semanticsLabel,
  bool showBackground = true,
  bool inverseBackground = false,
  bool dismissOnDrag = true,
  bool dismissOnTapOutside = true,
  bool useRootNavigator = true,
}) => pushModalLayoutRoute<T>(
  context,
  style: ModalLayoutStyle.float,
  builder: builder,
  semanticsLabel: semanticsLabel,
  showBackground: showBackground,
  inverseBackground: inverseBackground,
  dismissOnDrag: dismissOnDrag,
  dismissOnTapOutside: dismissOnTapOutside,
  useRootNavigator: useRootNavigator,
  caller: 'showFloatModal',
);

/// Shows the [ModalLayout] that [builder] builds as a centered modal at every
/// window size; completes with the value it pops with, else null when the
/// EndUser dismisses it.
///
/// See [showAutoModal] for the params.
Future<T?> showCenterModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? semanticsLabel,
  bool showBackground = true,
  bool inverseBackground = false,
  bool dismissOnTapOutside = true,
  bool useRootNavigator = true,
}) => pushModalLayoutRoute<T>(
  context,
  style: ModalLayoutStyle.modal,
  builder: builder,
  semanticsLabel: semanticsLabel,
  showBackground: showBackground,
  inverseBackground: inverseBackground,
  dismissOnTapOutside: dismissOnTapOutside,
  useRootNavigator: useRootNavigator,
  caller: 'showCenterModal',
);

/// The route behind every show function: pushes the [ModalLayout] that
/// [builder] builds and shows [style], else the style the window and screen
/// give.
///
/// Internal: the layout barrel hides it. [caller] names the public function in
/// the empty-label assert.
Future<T?> pushModalLayoutRoute<T>(
  BuildContext context, {
  ModalLayoutStyle? style,
  required WidgetBuilder builder,
  String? semanticsLabel,
  bool showBackground = true,
  bool inverseBackground = false,
  bool dismissOnDrag = true,
  bool dismissOnTapOutside = true,
  bool useRootNavigator = true,
  required String caller,
}) {
  assert(
    semanticsLabel != '',
    '$caller semanticsLabel must not be empty; pass null for the '
    'built-in dialog or sheet label.',
  );
  final shown = resolveModalLayoutStyle(
    style,
    context.deviceWindow.windowSize,
    screen: context.deviceWindow.radius,
  );
  final labels = builtInLabelsOf(context);
  final motion = context.theme.animation.normal;
  final duration = motion.duration ?? Duration.zero;
  final reverseDuration = motion.reverseDuration ?? duration;
  final curve = motion.curve ?? Curves.easeInOutSine;
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final pageAreas = PageAreasRegistry.controllerOf(context);
  final carry = InheritedTheme.capture(
    from: context,
    to: navigator.context,
  ).wrap;
  if (shown == ModalLayoutStyle.modal) {
    return navigator.push(
      _ModalLayoutRoute<T>(
        builder: builder,
        label: semanticsLabel,
        barrierLabel: labels.dismissLabel,
        showBackground: showBackground,
        inverseBackground: inverseBackground,
        dismissOnTapOutside: dismissOnTapOutside,
        transitionDuration: duration,
        reverseTransitionDuration: reverseDuration,
        curve: curve,
        carry: carry,
      )..pageAreas = pageAreas,
    );
  }
  return navigator.push(
    _SheetLayoutRoute<T>(
      transitionDuration: duration,
      reverseTransitionDuration: reverseDuration,
      transitionCurve: curve,
      barrierLabel: labels.dismissLabel,
      barrierDismissible: dismissOnTapOutside,
      barrierBuilder: (route, _) {
        final paged = route as _PagedRoute<T>;
        return carry(
          ListenableBuilder(
            listenable: paged.content.settled,
            builder: (_, _) => Scrim(
              animation: route.animation!.drive(CurveTween(curve: curve)),
              showBackground: showBackground && !route.offstage,
              inverse: inverseBackground,
              dismissible: paged.allowsTapOutside(dismissOnTapOutside),
              onDismiss: paged.closeWhole,
            ),
          ),
        );
      },
      carry: carry,
      builder: (context) => carry(
        _SheetContent(
          style: shown,
          label: semanticsLabel,
          showBackground: showBackground,
          dismissOnDrag: dismissOnDrag,
          dismissOnTapOutside: dismissOnTapOutside,
          builder: builder,
        ),
      ),
    )..pageAreas = pageAreas,
  );
}

/// Tells the page-areas registry when its route is pushed, popped, and
/// disposed, so a notice recomputes its margin against the screen while
/// this route covers a page whose own route stays current.
mixin _PageAreasWake<T> on ModalRoute<T> {
  /// The registry above the opener; null with none.
  PageAreasController? pageAreas;

  @override
  TickerFuture didPush() {
    pageAreas?.modalOpened(this);
    return super.didPush();
  }

  /// Forgets this route only once it pops, since a back that removes a
  /// local history entry inside it leaves it open.
  @override
  bool didPop(T? result) {
    final popped = super.didPop(result);
    if (popped) pageAreas?.modalClosed(this);
    return popped;
  }

  @override
  void dispose() {
    pageAreas?.modalClosed(this);
    super.dispose();
  }
}

/// Lets a route leave one page of its modal layout before the route itself.
///
/// A pop that comes through the navigator (`Navigator.maybePop`: Esc, system
/// back) leaves the shown page while one past the first shows, unless a pop
/// guard in the layout refuses it, and then closes the route. `Navigator.pop`
/// still closes the route with its value, and [closeWhole] closes it with
/// every page.
mixin _PagedRoute<T> on ModalRoute<T> implements PagedModalRoute {
  /// What the content of the layout asks of this route.
  late final ModalContentController content = ModalContentController(
    isRouteCurrent: () => isCurrent,
  );

  /// The page stack of the modal layout this route shows.
  @override
  late final ModalPagesController pages = ModalPagesController(
    focus: content.focus,
  );

  /// The pointers down on the modal layout, a trackpad pan included.
  final Set<int> pointers = {};

  /// Wraps what the route draws in the themes captured from the opener.
  Widget Function(Widget) get carry;

  /// Whether the content asks for the loading layer. While it does, only the
  /// app's own `Navigator.pop` closes the route.
  bool get isLoading => content.spec?.loading ?? false;

  /// Whether a tap outside dismisses: the call's [callAllows] and the
  /// content must both allow it, and nothing is loading.
  bool allowsTapOutside(bool callAllows) =>
      !isLoading && callAllows && (content.spec?.dismissOnTapOutside ?? true);

  /// Refuses while loading; else the app's guard wins; else a page past the
  /// first shows, or the first holds unsaved changes, and the route refuses
  /// the pop to leave that page, or to ask, in [onPopInvokedWithResult].
  @override
  RoutePopDisposition get popDisposition {
    if (isLoading) return RoutePopDisposition.doNotPop;
    final leavesPage =
        pages.canPop || (!willHandlePopInternally && pages.holdsShownPage);
    return leavesPage ? RoutePopDisposition.doNotPop : super.popDisposition;
  }

  /// Asks when the shown page holds unsaved changes, else leaves it, and tells
  /// no pop entry, unless the app's guard is what refused; a press while
  /// loading does nothing.
  @override
  void onPopInvokedWithResult(bool didPop, T? result) {
    if (!didPop && isLoading) return;
    if (didPop || super.popDisposition == RoutePopDisposition.doNotPop) {
      return super.onPopInvokedWithResult(didPop, result);
    }
    final shown = pages.entries.lastOrNull;
    void leave() {
      if (!isCurrent || pages.entries.lastOrNull != shown) return;
      shown == null ? navigator?.pop(result) : pages.pop<Object?>();
    }

    if (pages.askToLeaveShown(leave)) return;
    if (pages.canPop) return leave();
    super.onPopInvokedWithResult(didPop, result);
  }

  /// Refuses while loading before any `WillPopScope` callback runs, since
  /// the navigator awaits this ahead of [popDisposition].
  // WORKAROUND: a dependent app may still guard the pop through the
  // deprecated `WillPopScope`; remove when Flutter removes `WillPopScope`
  // and `Route.willPop`.
  @override
  Future<RoutePopDisposition> willPop() async {
    if (isLoading) return RoutePopDisposition.doNotPop;
    // The route keeps asking the callbacks Flutter still supports.
    // ignore: deprecated_member_use
    return super.willPop();
  }

  /// Completes every page's push before the route's own result, unless the
  /// pop only removes a local history entry and leaves the route open.
  @override
  bool didPop(T? result) {
    if (!willHandlePopInternally) pages.completeAllWithNull();
    return super.didPop(result);
  }

  @override
  void dispose() {
    pages.dispose();
    content.dispose();
    super.dispose();
  }

  /// Whether an ask of [popOne] still waits for the guards' answer.
  bool _isPopping = false;

  /// Asks the navigator to pop, which leaves the shown page, else the route;
  /// does nothing unless this is the top route, or while an earlier ask waits
  /// for the guards' answer, so two asks in one turn leave one page.
  Future<void> popOne() async {
    final navigator = this.navigator;
    if (isLoading || !isCurrent || navigator == null || _isPopping) return;
    _isPopping = true;
    try {
      await navigator.maybePop();
    } finally {
      _isPopping = false;
    }
  }

  /// Closes this route whatever page shows, through the app's guards, as
  /// `Navigator.maybePop` does for a route with no pages: the guard's own
  /// answer decides, and a refusal tells the pop entries. A page that holds
  /// unsaved changes asks first. Does nothing unless this is the top route, or
  /// while loading.
  @override
  Future<void> closeWhole() async {
    final navigator = this.navigator;
    if (isLoading || !isCurrent || navigator == null) return;
    // WORKAROUND: a dependent app may still guard the pop through the
    // deprecated `WillPopScope`, which only `willPop` consults; remove when
    // Flutter removes `WillPopScope` and `Route.willPop`.
    if (await willPop() == RoutePopDisposition.doNotPop) return;
    if (isLoading || !navigator.mounted || !isCurrent) return;
    switch (super.popDisposition) {
      case RoutePopDisposition.bubble:
        return;
      case RoutePopDisposition.pop:
        void close() {
          if (isCurrent) navigator.pop();
        }

        if (willHandlePopInternally || !pages.askToCloseAll(close)) close();
      case RoutePopDisposition.doNotPop:
        _markClosingWhole();
        super.onPopInvokedWithResult(false, null);
    }
  }

  /// Marks [pages] as closing whole until the frame ends: a handler that
  /// refused passes the pop to a navigator in the page, which asks its guards
  /// only after a few microtasks.
  void _markClosingWhole() {
    pages.isClosingWhole = true;
    unawaited(
      WidgetsBinding.instance.endOfFrame.then(
        (_) => pages.isClosingWhole = false,
      ),
    );
  }

  /// The route's own fade, which the loading layer follows.
  Animation<double> get fade;

  /// One widget for the route's life, so a frame of the route's transition
  /// rebuilds none of it.
  late final Widget _loadingLayer = carry(
    ListenableBuilder(
      listenable: content.settled,
      builder: (context, _) {
        final spec = content.spec;
        return LoadingLayer(
          loading: isLoading,
          builder: null,
          label: spec?.loadingLabel,
          showLabel: spec?.showLoadingLabel ?? true,
          inverse: false,
          spinnerMetrics: null,
          wash: LoadingLayer.washOf(context.theme),
          wrap: (layer) => FadeTransition(
            opacity: fade,
            child: Material(type: MaterialType.transparency, child: layer),
          ),
        );
      },
    ),
  );

  /// [route] under the loading layer, which covers the route's navigator, the
  /// scrim included, fades with the route, and never moves with a sheet.
  Widget underLoadingLayer(Widget route) =>
      StackLayout(fit: StackFit.passthrough, children: [route, _loadingLayer]);
}

/// The centered modal's route: a fade over the theme's `normal` level on
/// its `standard` curve, the [Scrim] as its barrier, and the modal
/// layout centered above the keyboard, the `4xl` space in from the top and
/// bottom insets.
class _ModalLayoutRoute<T> extends PopupRoute<T>
    with _PageAreasWake<T>, _PagedRoute<T> {
  new({
    required this.builder,
    required this.label,
    required this.barrierLabel,
    required this.showBackground,
    required this.inverseBackground,
    required this.dismissOnTapOutside,
    required this.transitionDuration,
    required this.reverseTransitionDuration,
    required this.curve,
    required this.carry,
  });

  final WidgetBuilder builder;

  /// The theme's `standard` curve, which the scrim fades on.
  final Curve curve;

  @override
  late final Animation<double> fade = animation!.drive(
    CurveTween(curve: curve),
  );

  @override
  final Widget Function(Widget) carry;

  /// The route's semantics label; null reads the built-in dialog label.
  final String? label;

  final bool showBackground;

  final bool inverseBackground;

  /// Whether the call lets a tap outside dismiss the modal layout.
  final bool dismissOnTapOutside;

  @override
  final String barrierLabel;

  @override
  final Duration transitionDuration;

  @override
  final Duration reverseTransitionDuration;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => allowsTapOutside(dismissOnTapOutside);

  @override
  Widget buildModalBarrier() => carry(
    ListenableBuilder(
      listenable: content.settled,
      builder: (_, _) => Scrim(
        animation: animation!.drive(CurveTween(curve: curve)),
        showBackground: showBackground,
        inverse: inverseBackground,
        dismissible: barrierDismissible,
        onDismiss: closeWhole,
      ),
    ),
  );

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return carry(
      Builder(
        builder: (context) {
          final window = context.deviceWindow;
          final margin = context.theme.space.xl4;
          return ContainerLayout(
            style: WidgetStyle(
              alignment: Alignment.center,
              padding: EdgeInsets.only(
                top: window.safeArea.top + margin,
                bottom: window.safeArea.bottom + window.keyboardHeight + margin,
              ),
            ),
            // The padding above keeps the card clear of the top and bottom
            // insets, so the modal layout's own safe area skips them.
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              child: _RouteScope(
                style: ModalLayoutStyle.modal,
                label: label,
                showBackground: showBackground,
                onDismiss: closeWhole,
                onPop: popOne,
                pages: pages,
                content: content,
                pointers: pointers,
                child: builder(context),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => underLoadingLayer(FadeTransition(opacity: fade, child: child));
}

/// The sheet's route: a slide on the theme's `standard` curve, or a fade
/// with no slide under reduced motion.
///
/// The package's swipe dismissal stays off: a drag never drives the route
/// animation, and the sheet dismisses by settling on its hidden resting
/// height through [_SnapPhysics] instead.
class _SheetLayoutRoute<T> extends ModalSheetRoute<T>
    with _PageAreasWake<T>, _PagedRoute<T> {
  new({
    required super.builder,
    required super.transitionDuration,
    required this.reverseTransitionDuration,
    required super.transitionCurve,
    required super.barrierLabel,
    required super.barrierBuilder,
    required super.barrierDismissible,
    required this.carry,
  });

  @override
  final Widget Function(Widget) carry;

  @override
  late final Animation<double> fade = animation!.drive(
    CurveTween(curve: transitionCurve),
  );

  @override
  final Duration reverseTransitionDuration;

  @override
  bool get barrierDismissible => allowsTapOutside(super.barrierDismissible);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => underLoadingLayer(
    context.reducesMotion
        ? FadeTransition(opacity: fade, child: child)
        : super.buildTransitions(context, animation, secondaryAnimation, child),
  );
}

/// The sheet: hidden, half, and full resting heights, the settle of
/// [_SnapPhysics] after every release, a dismissal when it settles hidden,
/// the scroll handoff to the body, the keyboard lift, and the full-height
/// state the [ModalLayout] reads.
class _SheetContent extends StatefulWidget {
  const new({
    required this.style,
    required this.label,
    required this.showBackground,
    required this.dismissOnDrag,
    required this.dismissOnTapOutside,
    required this.builder,
  });

  final ModalLayoutStyle style;

  /// The route's semantics label; null reads the built-in sheet label.
  final String? label;

  final bool showBackground;

  /// Whether a drag may settle the sheet hidden and so dismiss it.
  final bool dismissOnDrag;

  /// Whether the call lets a tap on the scrim dismiss the route; while such a
  /// tap dismisses, a tap on the handle does not.
  final bool dismissOnTapOutside;

  final WidgetBuilder builder;

  @override
  State<_SheetContent> createState() => _SheetContentState();
}

class _SheetContentState extends State<_SheetContent> {
  final _controller = SheetController();

  /// Whether the sheet's top has reached the status bar.
  var _reachesTop = false;

  /// Whether no scrim is left for a pointer to tap: the strip above the
  /// sheet and the strips beside it are each thinner than the platform's
  /// minimum tap size.
  var _noScrimLeft = false;

  /// The window width at the last build.
  var _windowWidth = 0.0;

  /// The drawn modal layout's box, whose width is the sheet's.
  final GlobalKey _contentKey = GlobalKey();

  /// Whether the sheet is pulled up past its height.
  var _pulledUp = false;

  /// The status bar height at the last build.
  var _statusBar = 0.0;

  /// The content of the route, listened to for [_loading].
  ModalContentController? _content;

  /// Whether the route is loading, so a release never settles hidden.
  var _loading = false;

  /// Whether the sheet sits hidden and has asked the route to pop, so it
  /// asks once each time it settles there.
  var _hidden = false;

  /// Whether the last settle to start ends on the hidden resting height.
  var _settlesHidden = false;

  /// Hidden, half, and full resting heights.
  static const _dismissibleGrid = SheetSnapGrid(
    snaps: [SheetOffset(0), SheetOffset(0.5), SheetOffset(1)],
  );

  /// Half and full only, so a drag never settles the sheet hidden.
  static const _keptOpenGrid = SheetSnapGrid(
    snaps: [SheetOffset(0.5), SheetOffset(1)],
  );

  /// The settle of the last build, which also brings a sheet a pop scope
  /// keeps back to full height.
  late _SnapPhysics _physics;

  /// The app's scroll behavior the last build read, and the behavior built
  /// from it; kept so a rebuild under the same ambient behavior hands the
  /// body's scroll views the same one and notifies none of them.
  ScrollBehavior? _ambientScroll;
  late ScrollBehavior _sheetScroll;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onMoved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final content = _route.content;
    if (content == _content) return;
    _content?.settled.removeListener(_onContent);
    _content = content..settled.addListener(_onContent);
  }

  @override
  void dispose() {
    _content?.settled.removeListener(_onContent);
    _controller
      ..removeListener(_onMoved)
      ..dispose();
    super.dispose();
  }

  /// Drops the hidden resting height while the route loads, and brings back a
  /// sheet already on its way there.
  void _onContent() {
    final loading = _route.isLoading;
    if (loading == _loading) return;
    setState(() => _loading = loading);
    if (loading && _settlesHidden && _route.pointers.isEmpty) _moveToFull();
  }

  void _onMoved() {
    final metrics = _controller.metrics;
    if (metrics == null || !mounted) return;
    final tolerance = Tolerance.defaultTolerance.distance;
    if (metrics.offset > tolerance) {
      _hidden = false;
    } else if (widget.dismissOnDrag && _route.pointers.isEmpty && !_hidden) {
      _hidden = true;
      unawaited(_settleHidden());
    }
    final reaches = metrics.rect.top <= _statusBar + tolerance;
    if (reaches != _reachesTop) setState(() => _reachesTop = reaches);
    _refreshScrim(metrics.rect.top);
    final pulled = metrics.offset > metrics.maxOffset + tolerance;
    if (pulled != _pulledUp) setState(() => _pulledUp = pulled);
  }

  /// Rereads whether no scrim is left, for a sheet whose top is at
  /// [sheetTop]; rebuilds only when the answer changes.
  void _refreshScrim(double sheetTop) {
    final noScrim = _hasNoScrimLeft(sheetTop);
    if (noScrim != _noScrimLeft) setState(() => _noScrimLeft = noScrim);
  }

  /// Whether the scrim leaves no strip a pointer can tap: the one above a
  /// sheet whose top is at [sheetTop] (below the status bar inset), and the
  /// ones beside it, are each thinner than the platform's minimum tap size.
  bool _hasNoScrimLeft(double sheetTop) {
    final minimum = TapTargetSize.currentMinimum;
    final box = _contentKey.currentContext?.findRenderObject();
    final width = box is RenderBox && box.hasSize
        ? box.size.width
        : _windowWidth;
    return sheetTop - _statusBar < minimum.height &&
        (_windowWidth - width) / 2 < minimum.width;
  }

  /// Pops the route with null once the sheet settles hidden.
  /// It never pops another route: a route already
  /// popped stays as it is, and a route that another route covers, or that is
  /// still active after the pop attempt, brings the sheet back to full height.
  /// A refusal through a `PopScope`, a deprecated `WillPopScope`, or any
  /// later refusal takes that one path, also when the refusal opens a dialog
  /// over the sheet, and a scope still hears the attempt.
  Future<void> _settleHidden() async {
    // The settle ends ahead of this frame's build, which may start loading.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route is! _PagedRoute<Object?> || !route.isActive) return;
    if (route.isCurrent) {
      await route.closeWhole();
      if (!mounted || !route.isActive) return;
    }
    _returnToFull();
  }

  /// Brings the sheet back to full height over the snap's duration.
  ///
  /// The settle reports its last offset from inside its own tick, so the
  /// way back starts after the frame, once that settle has ended; a pop
  /// refusal that answers outside a frame schedules one.
  void _returnToFull() {
    WidgetsBinding.instance
      ..ensureVisualUpdate()
      ..addPostFrameCallback((_) {
        if (mounted) _moveToFull();
      });
  }

  void _moveToFull() => unawaited(
    _controller.animateTo(
      const SheetOffset(1),
      duration: _physics.duration > Duration.zero
          ? _physics.duration
          // WORKAROUND: smooth_sheets 1.3.0 animateTo asserts a non-zero
          // duration and exposes no jump; remove when it does.
          : const Duration(microseconds: 1),
      curve: _physics.curve,
    ),
  );

  /// The route this sheet sits in.
  _PagedRoute<Object?> get _route =>
      ModalRoute.of(context)! as _PagedRoute<Object?>;

  @override
  Widget build(BuildContext context) {
    final window = context.deviceWindow;
    final snap = context.theme.animation.fast;
    final windowWidth = MediaQuery.sizeOf(context).width;
    final resized =
        windowWidth != _windowWidth || window.safeArea.top != _statusBar;
    _statusBar = window.safeArea.top;
    _windowWidth = windowWidth;
    // A resize moves the scrim's strips without moving the sheet, so no
    // offset change reports it.
    if (resized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final metrics = _controller.metrics;
        if (mounted && metrics != null) _refreshScrim(metrics.rect.top);
      });
    }
    _physics = _SnapPhysics(
      duration: context.reducesMotion
          ? Duration.zero
          : snap.duration ?? Duration.zero,
      curve: snap.curve ?? Curves.easeInOutSine,
      onSettle: (target) =>
          _settlesHidden = target <= Tolerance.defaultTolerance.distance,
    );
    // A mouse drags the sheet and its body's scroll views as touch does, on
    // top of the devices the app's scroll behavior lets drag.
    final scroll = ScrollConfiguration.of(context);
    if (!identical(scroll, _ambientScroll)) {
      _ambientScroll = scroll;
      _sheetScroll = scroll.copyWith(
        dragDevices: {...scroll.dragDevices, PointerDeviceKind.mouse},
      );
    }
    return ScrollConfiguration(
      behavior: _sheetScroll,
      child: Sheet(
        controller: _controller,
        snapGrid: widget.dismissOnDrag && !_loading
            ? _dismissibleGrid
            : _keptOpenGrid,
        physics: _physics,
        scrollConfiguration: const SheetScrollConfiguration(),
        // Only the drawn modal layout takes a drag, so a press beside a
        // narrower one reaches the scrim.
        dragConfiguration: const SheetDragConfiguration(
          hitTestBehavior: HitTestBehavior.deferToChild,
        ),
        padding: EdgeInsets.only(bottom: window.keyboardHeight),
        // The sheet lays its child out at the viewport's full width; the
        // align hands the modal layout its own content width, at its own
        // height.
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: KeyedSubtree(
            key: _contentKey,
            child: Builder(
              builder: (context) => PrimaryScrollController(
                controller: PrimaryScrollController.of(context),
                automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
                child: ListenableBuilder(
                  listenable: _route.content.settled,
                  // Built outside, so the app's content never rebuilds for
                  // what it attached itself.
                  child: widget.builder(context),
                  builder: (_, child) => _RouteScope(
                    style: widget.style,
                    label: widget.label,
                    showBackground: widget.showBackground,
                    reachesTop: _reachesTop,
                    pulledUp: _pulledUp,
                    // With no scrim left to tap, a pointer user keeps a
                    // non-drag way out through the handle.
                    handleTapDismisses:
                        !_route.allowsTapOutside(widget.dismissOnTapOutside) ||
                        _noScrimLeft,
                    dismissOnDrag: widget.dismissOnDrag,
                    dragsSheet: true,
                    onDismiss: _route.closeWhole,
                    onPop: _route.popOne,
                    onPageSwitched: _returnToFull,
                    pages: _route.pages,
                    content: _route.content,
                    pointers: _route.pointers,
                    child: child!,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A sheet physics that settles a released drag on the nearest resting
/// height over [duration] on [curve], and at once when [duration] is zero,
/// instead of the package spring.
class _SnapPhysics extends BouncingSheetPhysics {
  const new({
    required this.duration,
    required this.curve,
    required this.onSettle,
  });

  final Duration duration;
  final Curve curve;

  /// Hears the offset each settle ends on, as it starts.
  final ValueChanged<double> onSettle;

  @override
  Simulation? createBallisticSimulation(
    double velocity,
    SheetMetrics metrics,
    SheetSnapGrid snapGrid,
  ) {
    final target = snapGrid
        .getSnapOffset(metrics, metrics.offset, velocity)
        .resolve(metrics);
    onSettle(target);
    if ((target - metrics.offset).abs() < Tolerance.defaultTolerance.distance) {
      return null;
    }
    return _CurveSimulation(
      from: metrics.offset,
      to: target,
      duration: duration,
      curve: curve,
    );
  }
}

/// Moves from [from] to [to] over a duration on [curve]; done at once, at
/// [to], when the duration is zero.
class _CurveSimulation extends Simulation {
  new({
    required this.from,
    required this.to,
    required Duration duration,
    required this.curve,
  }) : _seconds = duration.inMicroseconds / Duration.microsecondsPerSecond;

  final double from;
  final double to;
  final Curve curve;
  final double _seconds;

  /// The time step of [dx]'s finite difference, in seconds.
  static const double _step = 1e-3;

  @override
  double x(double time) =>
      isDone(time) ? to : from + (to - from) * curve.transform(time / _seconds);

  @override
  double dx(double time) =>
      isDone(time) ? 0 : (x(time + _step) - x(time)) / _step;

  @override
  bool isDone(double time) => time >= _seconds;
}

/// The route state and semantics around the modal layout: a named route scope
/// of [ModalRouteSemantics], a focus scope that takes focus when it shows, Esc
/// as a dismissal, a transparent [Material] so an SDK widget such as a list
/// tile works in it, and the [ModalLayoutScope]. While [content] is loading,
/// no key, focus, or screen reader reaches what is inside.
class _RouteScope extends StatelessWidget {
  const new({
    required this.style,
    required this.label,
    required this.showBackground,
    required this.onDismiss,
    required this.onPop,
    this.onPageSwitched,
    required this.pages,
    required this.content,
    required this.pointers,
    this.reachesTop = false,
    this.pulledUp = false,
    this.handleTapDismisses = true,
    this.dismissOnDrag = true,
    this.dragsSheet = false,
    required this.child,
  });

  final ModalLayoutStyle style;

  /// The show call's label; null reads the name [content] attached, else the
  /// built-in dialog label for a modal and the sheet label for a sheet, in the
  /// current language.
  final String? label;

  final bool showBackground;
  final VoidCallback onDismiss;
  final VoidCallback onPop;
  final VoidCallback? onPageSwitched;
  final ModalPagesController pages;
  final ModalContentController content;

  /// Filled with the pointers down on the modal layout.
  final Set<int> pointers;
  final bool reachesTop;
  final bool pulledUp;
  final bool handleTapDismisses;
  final bool dismissOnDrag;
  final bool dragsSheet;
  final Widget child;

  /// The keys the device itself acts on, which loading lets through.
  static final Set<LogicalKeyboardKey> _deviceKeys = {
    LogicalKeyboardKey.audioVolumeDown,
    LogicalKeyboardKey.audioVolumeMute,
    LogicalKeyboardKey.audioVolumeUp,
    LogicalKeyboardKey.brightnessDown,
    LogicalKeyboardKey.brightnessUp,
    LogicalKeyboardKey.headsetHook,
    LogicalKeyboardKey.mediaApps,
    LogicalKeyboardKey.mediaAudioTrack,
    LogicalKeyboardKey.mediaClose,
    LogicalKeyboardKey.mediaFastForward,
    LogicalKeyboardKey.mediaLast,
    LogicalKeyboardKey.mediaPause,
    LogicalKeyboardKey.mediaPlay,
    LogicalKeyboardKey.mediaPlayPause,
    LogicalKeyboardKey.mediaRecord,
    LogicalKeyboardKey.mediaRewind,
    LogicalKeyboardKey.mediaSkip,
    LogicalKeyboardKey.mediaSkipBackward,
    LogicalKeyboardKey.mediaSkipForward,
    LogicalKeyboardKey.mediaStepBackward,
    LogicalKeyboardKey.mediaStepForward,
    LogicalKeyboardKey.mediaStop,
    LogicalKeyboardKey.mediaTopMenu,
    LogicalKeyboardKey.mediaTrackNext,
    LogicalKeyboardKey.mediaTrackPrevious,
    LogicalKeyboardKey.microphoneVolumeDown,
    LogicalKeyboardKey.microphoneVolumeMute,
    LogicalKeyboardKey.microphoneVolumeUp,
    LogicalKeyboardKey.power,
    LogicalKeyboardKey.powerOff,
  };

  /// Takes every key while loading, so none reaches a control or a shortcut
  /// outside the focus path.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final blocked = content.spec?.loading ?? false;
    return blocked && !_deviceKeys.contains(event.logicalKey)
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => ScrollKeyLayer(
    child: ModalRouteSemantics(
      label: label,
      fallbackLabel: switch (style) {
        ModalLayoutStyle.modal => builtInLabelsOf(context).dialogLabel,
        _ => builtInLabelsOf(context).sheetLabel,
      },
      content: content,
      // Esc sits above the focus scope so it also reaches a scope node that
      // holds focus itself, and it asks the route to pop through the
      // navigator, so a `PopScope` stays in charge. The route's own Esc
      // action is off whenever its barrier refuses a tap.
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
        },
        child: Actions(
          actions: {
            DismissIntent: CallbackAction<DismissIntent>(
              onInvoke: (_) {
                onPop();
                return null;
              },
            ),
          },
          child: FocusScope(
            autofocus: true,
            onKeyEvent: _onKey,
            onFocusChange: (hasFocus) {
              if (hasFocus) content.reopen();
            },
            child: ListenableBuilder(
              listenable: content.settled,
              child: Material(
                type: MaterialType.transparency,
                child: ModalLayoutScope(
                  style: style,
                  onDismiss: onDismiss,
                  onPop: onPop,
                  onPageSwitched: onPageSwitched,
                  pages: pages,
                  showBackground: showBackground,
                  reachesTop: reachesTop,
                  pulledUp: pulledUp,
                  handleTapDismisses: handleTapDismisses,
                  dismissOnDrag: dismissOnDrag,
                  dragsSheet: dragsSheet,
                  child: ModalContentScope(
                    controller: content,
                    child: MediaPlateInk.resume(
                      context,
                      // Keeps the content's state when a plate's color starts
                      // or ends.
                      child: KeyedSubtree(
                        key: GlobalObjectKey(context),
                        child: ModalPagesScope.end(child: child),
                      ),
                    ),
                  ),
                ),
              ),
              builder: (_, inside) => _LoadingHold(
                loading: content.spec?.loading ?? false,
                content: content,
                pointers: pointers,
                child: inside!,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Keeps focus and the screen reader out of [child] while [loading], then has
/// [content] place the focus again. It records in [pointers] what is down on
/// [child] and cancels each as loading starts, so neither a drag nor a press
/// already under way acts.
class _LoadingHold extends StatefulWidget {
  const new({
    required this.loading,
    required this.content,
    required this.pointers,
    required this.child,
  });

  final bool loading;
  final ModalContentController content;
  final Set<int> pointers;
  final Widget child;

  @override
  State<_LoadingHold> createState() => _LoadingHoldState();
}

class _LoadingHoldState extends State<_LoadingHold> {
  /// Runs too when the route becomes current again, as a dialog over it closes.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) ?? true) widget.content.reopen();
  }

  @override
  void didUpdateWidget(_LoadingHold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.loading) return widget.content.reopen();
    if (oldWidget.loading) return;
    widget.content.focus.noteMove();
    // After this frame, so a sheet has dropped its hidden resting height.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.pointers.toList().forEach(GestureBinding.instance.cancelPointer);
    });
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (event) => widget.pointers.add(event.pointer),
    onPointerUp: (event) => widget.pointers.remove(event.pointer),
    onPointerCancel: (event) => widget.pointers.remove(event.pointer),
    onPointerPanZoomStart: (event) => widget.pointers.add(event.pointer),
    onPointerPanZoomEnd: (event) => widget.pointers.remove(event.pointer),
    child: Focus(
      focusNode: widget.content.focus.node,
      includeSemantics: false,
      // Not `descendantsAreTraversable`: a `Focus` with its own node that
      // rebuilds under it stays skipped by Tab after loading ends.
      descendantsAreFocusable: !widget.loading,
      child: ExcludeSemantics(excluding: widget.loading, child: widget.child),
    ),
  );
}
