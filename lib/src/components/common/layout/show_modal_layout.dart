import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart'
    show ModalLayoutScope, resolveModalLayoutType;
import 'package:flutter_stratum_ui/src/components/common/layout/scrim.dart'
    show Scrim;
import 'package:flutter_stratum_ui/src/src.dart';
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

/// Shows the [ModalLayout] that [builder] builds above the current page
/// and completes with the value it pops with, else with null when the
/// EndUser dismisses it.
///
/// A null [type] shows a bottom sheet below [WindowSize.tablet] and a centered
/// modal at tablet and above. The route sits over a
/// scrim of the theme's `background/default/normal-inverse` color at its
/// `opacity.scrim` opacity, blurred by `blur/1`, or of `background/default/normal`
/// with [inverseBackground]; with [showBackground]
/// false no scrim draws, while the page behind still refuses every tap and
/// a tap on it dismisses.
///
/// The route blocks the page behind for screen readers, reads as a named
/// screen labeled [semanticsLabel], else the built-in dialog or sheet
/// label in the current language; an empty [semanticsLabel] asserts in
/// debug builds, so pass null for the built-in label. The route keeps Tab
/// inside it, and gives focus back to the opener when it closes. Esc, a tap
/// outside, back, the close button on a centered modal, and a tap on the
/// handle or a drag down on a sheet dismiss it, unless a switch below turns
/// one off. It
/// enters and leaves over the theme's `normal` level, a sheet sliding and
/// a modal fading, and fades with no slide under reduced motion.
///
/// With [dismissOnDrag] false, a sheet still follows the drag between half
/// and full height, but a release or fling that would settle it hidden
/// settles it at half instead, over the theme's `fast` level and at once under
/// reduced motion, so a drag never dismisses it, and the handle is
/// decoration that takes no tap. A centered modal ignores it.
///
/// With [dismissOnTapOutside] false, a tap on the scrim, on the page behind
/// with no background, or beside a narrower sheet does nothing and adds no
/// dismiss node; Esc, back, and the close button still dismiss it.
///
/// [useRootNavigator], the default, pushes the route on the root
/// navigator, so it also covers what sits outside a nested navigator,
/// such as a tab bar; false pushes it on the nearest navigator.
///
/// A sheet follows the drag and, after every release, settles on its
/// nearest resting height, hidden, half, or full, over the theme's `fast`
/// level, at once under reduced motion; settling hidden dismisses it,
/// unless [dismissOnDrag] is false. It
/// rises by the keyboard height, and a modal moves clear of the keyboard.
/// A modal keeps the theme's `4xl` space above and below it, inside the
/// system insets, so a tall one scrolls its body instead of reaching the
/// window edge.
Future<T?> showModalLayout<T>(
  BuildContext context, {
  ModalLayoutType? type,
  required WidgetBuilder builder,
  String? semanticsLabel,
  bool showBackground = true,
  bool inverseBackground = false,
  bool dismissOnDrag = true,
  bool dismissOnTapOutside = true,
  bool useRootNavigator = true,
}) {
  assert(
    semanticsLabel != '',
    'showModalLayout semanticsLabel must not be empty; pass null for the '
    'built-in dialog or sheet label.',
  );
  final shown = resolveModalLayoutType(type, context.deviceWindow.windowSize);
  final labels = builtInLabelsOf(context);
  final motion = context.theme.animation.normal;
  final duration = motion.duration ?? Duration.zero;
  final reverseDuration = motion.reverseDuration ?? duration;
  final curve = motion.curve ?? Curves.easeInOutSine;
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  if (shown == ModalLayoutType.modal) {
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
      ),
    );
  }
  return navigator.push(
    _SheetLayoutRoute<T>(
      transitionDuration: duration,
      reverseTransitionDuration: reverseDuration,
      transitionCurve: curve,
      barrierLabel: labels.dismissLabel,
      barrierDismissible: dismissOnTapOutside,
      barrierBuilder: (route, dismiss) => Scrim(
        animation: route.animation!.drive(CurveTween(curve: curve)),
        showBackground: showBackground,
        inverse: inverseBackground,
        dismissible: dismissOnTapOutside,
        onDismiss: dismiss,
      ),
      builder: (context) => _SheetContent(
        type: shown,
        label: semanticsLabel,
        showBackground: showBackground,
        dismissOnDrag: dismissOnDrag,
        builder: builder,
      ),
    ),
  );
}

/// The centered modal's route: a fade over the theme's `normal` level on
/// its `standard` curve, the [Scrim] as its barrier, and the modal
/// layout centered above the keyboard, the `4xl` space in from the top and
/// bottom insets.
class _ModalLayoutRoute<T> extends PopupRoute<T> {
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
  });

  final WidgetBuilder builder;

  /// The theme's `standard` curve, which the scrim fades on.
  final Curve curve;

  /// The route's semantics label; null reads the built-in dialog label.
  final String? label;

  final bool showBackground;

  final bool inverseBackground;

  /// Whether a tap outside the modal layout dismisses it.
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
  bool get barrierDismissible => dismissOnTapOutside;

  @override
  Widget buildModalBarrier() => Scrim(
    animation: animation!.drive(CurveTween(curve: curve)),
    showBackground: showBackground,
    inverse: inverseBackground,
    dismissible: dismissOnTapOutside,
  );

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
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
          type: ModalLayoutType.modal,
          label: label,
          showBackground: showBackground,
          onDismiss: _dismiss,
          child: builder(context),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: animation.drive(CurveTween(curve: _standardCurve(context))),
    child: child,
  );

  /// Dismisses this route when it is the top one.
  void _dismiss() {
    if (isCurrent) navigator?.maybePop();
  }
}

/// The sheet's route: a slide on the theme's `standard` curve, or a fade
/// with no slide under reduced motion.
///
/// The package's swipe dismissal stays off: a drag never drives the route
/// animation, and the sheet dismisses by settling on its hidden resting
/// height through [_SnapPhysics] instead.
class _SheetLayoutRoute<T> extends ModalSheetRoute<T> {
  new({
    required super.builder,
    required super.transitionDuration,
    required this.reverseTransitionDuration,
    required super.transitionCurve,
    required super.barrierLabel,
    required super.barrierBuilder,
    required super.barrierDismissible,
  });

  @override
  final Duration reverseTransitionDuration;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (!context.reducesMotion) {
      return super.buildTransitions(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: transitionCurve)),
      child: child,
    );
  }
}

/// The sheet: hidden, half, and full resting heights, the settle of
/// [_SnapPhysics] after every release, a dismissal when it settles hidden,
/// the scroll handoff to the body, the keyboard lift, and the full-height
/// state the [ModalLayout] reads.
class _SheetContent extends StatefulWidget {
  const new({
    required this.type,
    required this.label,
    required this.showBackground,
    required this.dismissOnDrag,
    required this.builder,
  });

  final ModalLayoutType type;

  /// The route's semantics label; null reads the built-in sheet label.
  final String? label;

  final bool showBackground;

  /// Whether a drag may settle the sheet hidden and so dismiss it.
  final bool dismissOnDrag;

  final WidgetBuilder builder;

  @override
  State<_SheetContent> createState() => _SheetContentState();
}

class _SheetContentState extends State<_SheetContent> {
  final _controller = SheetController();

  /// Whether the sheet's top has reached the status bar.
  var _fullHeight = false;

  /// The status bar height at the last build.
  var _statusBar = 0.0;

  /// The pointers down on the sheet, a trackpad pan included: while any
  /// is, a drag may still move it, so reaching the hidden height dismisses
  /// nothing yet.
  var _pointers = 0;

  /// Whether the sheet sits hidden and has asked the route to pop, so it
  /// asks once each time it settles there.
  var _hidden = false;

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

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onMoved);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onMoved)
      ..dispose();
    super.dispose();
  }

  void _onMoved() {
    final metrics = _controller.metrics;
    if (metrics == null || !mounted) return;
    final tolerance = Tolerance.defaultTolerance.distance;
    if (metrics.offset > tolerance) {
      _hidden = false;
    } else if (widget.dismissOnDrag && _pointers == 0 && !_hidden) {
      _hidden = true;
      unawaited(_settleHidden());
    }
    final reaches = metrics.rect.top <= _statusBar + tolerance;
    if (reaches != _fullHeight) setState(() => _fullHeight = reaches);
  }

  /// Pops the route with null once the sheet settles hidden.
  /// It never pops another route: a route already
  /// popped stays as it is, and a route that another route covers, or that is
  /// still active after the pop attempt, brings the sheet back to full height.
  /// A refusal through a `PopScope`, a deprecated `WillPopScope`, or any
  /// later refusal takes that one path, also when the refusal opens a dialog
  /// over the sheet, and a scope still hears the attempt.
  Future<void> _settleHidden() async {
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    if (route.isCurrent) {
      await Navigator.maybePop(context);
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
        if (!mounted) return;
        unawaited(
          _controller.animateTo(
            const SheetOffset(1),
            duration: _physics.duration > Duration.zero
                ? _physics.duration
                // WORKAROUND: smooth_sheets 1.3.0 animateTo asserts a
                // non-zero duration and exposes no jump; remove when it
                // does.
                : const Duration(microseconds: 1),
            curve: _physics.curve,
          ),
        );
      });
  }

  /// Dismisses this route when it is the top one.
  void _dismiss() {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.maybePop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final window = context.deviceWindow;
    final snap = context.theme.animation.fast;
    _statusBar = window.safeArea.top;
    _physics = _SnapPhysics(
      duration: context.reducesMotion
          ? Duration.zero
          : snap.duration ?? Duration.zero,
      curve: snap.curve ?? Curves.easeInOutSine,
    );
    return Sheet(
      controller: _controller,
      snapGrid: widget.dismissOnDrag ? _dismissibleGrid : _keptOpenGrid,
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
        child: Listener(
          onPointerDown: (_) => _pointers++,
          onPointerUp: (_) => _pointers--,
          onPointerCancel: (_) => _pointers--,
          onPointerPanZoomStart: (_) => _pointers++,
          onPointerPanZoomEnd: (_) => _pointers--,
          child: Builder(
            builder: (context) => PrimaryScrollController(
              controller: PrimaryScrollController.of(context),
              automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
              child: _RouteScope(
                type: widget.type,
                label: widget.label,
                showBackground: widget.showBackground,
                fullHeight: _fullHeight,
                dismissOnDrag: widget.dismissOnDrag,
                onDismiss: _dismiss,
                child: widget.builder(context),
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
  const new({required this.duration, required this.curve});

  final Duration duration;
  final Curve curve;

  @override
  Simulation? createBallisticSimulation(
    double velocity,
    SheetMetrics metrics,
    SheetSnapGrid snapGrid,
  ) {
    final target = snapGrid
        .getSnapOffset(metrics, metrics.offset, velocity)
        .resolve(metrics);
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
/// labeled [label], a focus scope that takes focus when it shows, Esc as a
/// dismissal, a transparent [Material] so an SDK widget such as a list tile
/// works in it, and the [ModalLayoutScope].
class _RouteScope extends StatelessWidget {
  const new({
    required this.type,
    required this.label,
    required this.showBackground,
    required this.onDismiss,
    this.fullHeight = false,
    this.dismissOnDrag = true,
    required this.child,
  });

  final ModalLayoutType type;

  /// The route's label; null reads the built-in dialog label for a modal
  /// and the sheet label for a sheet, in the current language.
  final String? label;

  final bool showBackground;
  final VoidCallback onDismiss;
  final bool fullHeight;
  final bool dismissOnDrag;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    scopesRoute: true,
    namesRoute: true,
    explicitChildNodes: true,
    label:
        label ??
        switch (type) {
          ModalLayoutType.modal => builtInLabelsOf(context).dialogLabel,
          _ => builtInLabelsOf(context).sheetLabel,
        },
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
              onDismiss();
              return null;
            },
          ),
        },
        child: FocusScope(
          autofocus: true,
          child: Material(
            type: MaterialType.transparency,
            child: ModalLayoutScope(
              type: type,
              onDismiss: onDismiss,
              showBackground: showBackground,
              fullHeight: fullHeight,
              dismissOnDrag: dismissOnDrag,
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// The theme's `standard` curve at [context], the `normal` level's curve.
Curve _standardCurve(BuildContext context) =>
    context.theme.animation.normal.curve ?? Curves.easeInOutSine;
