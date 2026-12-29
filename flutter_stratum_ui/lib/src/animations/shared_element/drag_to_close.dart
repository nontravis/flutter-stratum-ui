import 'dart:async' show unawaited;
import 'dart:math' as math show max, min;

import 'package:flutter/gestures.dart'
    show
        PointerDeviceKind,
        PointerDownEvent,
        PointerEvent,
        VelocityTracker,
        VerticalDragGestureRecognizer,
        kTouchSlop;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/animations/shared_element/click_watch.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The ways a drag may close a [DragToClose] page.
enum DragToCloseDirection {
  /// A drag down closes the page.
  down,

  /// A drag up closes the page.
  up,

  /// A drag in either vertical direction closes the page.
  both,
}

/// Lets a vertical drag pull its page away and close it along the flight the
/// page arrived by.
///
/// Place it around the page's whole content. The content follows the finger. A
/// release past a sixth of the height, or a vertical fling, pops the route; any
/// other release settles the content back by the theme's `normal` level, or at
/// once when motion is reduced. The close flight then starts at the rect the
/// content was dragged to. Inside a container transform page the content also
/// shrinks with the distance and the scrim fades with it.
///
/// A mouse press on a control of the page stays a click for 18 px, and past
/// them is a drag. A control is what offers a screen reader a tap or a value to
/// change, shows the click pointer, or is the track of a scrollbar. A mouse
/// press on a text field of the library never pulls the page: a drag there
/// selects text. A PIN input selects none, so it is a control like any other.
///
/// Content that scrolls moves the page only for a drag that starts at its
/// scroll edge and keeps pulling past it, whether its physics clamps or
/// bounces. It draws no button: the page keeps its own back or close button as
/// the way to close with a single pointer.
///
/// A plain page fades no ground of its own as the content leaves; it draws one
/// itself if it wants one. A container transform page gets its scrim faded.
///
/// One [DragToClose] owns a drag: inside a container transform route that sets
/// `dragToClose`, a [DragToClose] the page places itself does nothing, so set
/// one or the other.
class DragToClose extends StatefulWidget {
  const new({
    super.key,
    this.direction = DragToCloseDirection.down,
    this.isEnabled,
    required this.child,
  });

  /// The share of the height a drag must pass to close.
  static const double closeFraction = 1 / 6;

  /// The fling speed, in logical px per second, above which a fling closes.
  static const double flingVelocity = 650;

  /// The directions a drag may close the page.
  final DragToCloseDirection direction;

  /// Whether a drag may start now; null is always. A drag never starts while
  /// the route is opening or closing.
  final ValueGetter<bool>? isEnabled;

  /// The page's content, which the drag moves.
  final Widget child;

  /// Whether a release at [offset] and [velocity] closes, in a window
  /// [height] tall; a fling against the drag's own way does not.
  static bool shouldClose({
    required double offset,
    required double velocity,
    required double height,
  }) {
    if (offset.abs() > height * closeFraction) return true;
    return velocity.abs() > flingVelocity && velocity * offset >= 0;
  }

  @override
  State<DragToClose> createState() => _DragToCloseState();
}

/// How far a drag holds a page, which the route's scrim and the page's close
/// flight read.
@internal
class DragToClosePose extends ChangeNotifier {
  double _offset = 0;
  double _scale = 1;
  double _ground = 1;

  Animation<double>? _tether;

  /// How far a drag held the content from its place; positive is down.
  double get offset => _offset;

  /// The content's size, as a share of its own, a drag held it at.
  double get scale => _scale;

  /// Ties the content to a close flight: it returns to its place by the
  /// flight's progress, so the clip that shrinks toward the source stays inside
  /// it. Null leaves the content where the drag held it.
  set tether(Animation<double>? value) {
    if (identical(_tether, value)) return;
    _tether?.removeListener(notifyListeners);
    _tether = value;
    value?.addListener(notifyListeners);
  }

  /// How far the content sits from its place now.
  double get shownOffset => _offset * (_tether?.value ?? 1);

  /// The content's size now, as a share of its own.
  double get shownScale => 1 - (1 - _scale) * (_tether?.value ?? 1);

  /// The share of the ground or scrim that shows, 1 at rest.
  double get ground => _ground;

  /// Holds the content at [offset], [scale] and [ground].
  void hold({
    required double offset,
    required double scale,
    required double ground,
  }) {
    if (offset == _offset && scale == _scale && ground == _ground) return;
    _offset = offset;
    _scale = scale;
    _ground = ground;
    notifyListeners();
  }

  /// The ticker source the settle runs on; set by the [DragToClose] that
  /// drives this pose, and cleared when it goes.
  TickerProvider? _vsync;
  AnimationController? _ease;
  VoidCallback? _onEase;

  set vsync(TickerProvider? value) {
    if (identical(_vsync, value)) return;
    _stopAndDropEase();
    _vsync = value;
    // Made while the driving state is live: a late drag end, as a torn-down
    // tree's recognizer sends, then never asks a dead state for a ticker.
    if (value != null) _ease = AnimationController(vsync: value);
  }

  /// Stops a settle, as a new drag or pull takes the content.
  void stopSettle() => _ease?.stop();

  /// Eases the content home over [duration] on [curve], reporting each offset
  /// to [moveTo]; at once when [duration] is zero. One settle runs at a time,
  /// whoever asks, so no two engines write the pose.
  void settle({
    required Duration duration,
    required Curve curve,
    required ValueChanged<double> moveTo,
  }) {
    final from = _offset;
    stopSettle();
    if (from == 0) return;
    final ease = _ease;
    if (duration == Duration.zero || ease == null) {
      moveTo(0);
      return;
    }
    if (_onEase case final old?) ease.removeListener(old);
    void onEase() => moveTo(from * (1 - curve.transform(ease.value)));
    _onEase = onEase;
    ease
      ..addListener(onEase)
      ..duration = duration
      ..forward(from: 0);
  }

  void _stopAndDropEase() {
    _ease?.dispose();
    _ease = null;
    _onEase = null;
  }

  @override
  void dispose() {
    _stopAndDropEase();
    _tether?.removeListener(notifyListeners);
    super.dispose();
  }

  /// [rect] as the content draws it where the drag held it: scaled about its
  /// center, then moved by [offset].
  Rect apply(Rect rect) => Rect.fromCenter(
    center: rect.center + Offset(0, _offset),
    width: rect.width * _scale,
    height: rect.height * _scale,
  );
}

/// What a container transform route shares with the [DragToClose] in its page
/// and with the view that clips the page along the flight.
@internal
class DragToCloseScope extends InheritedWidget {
  const new({
    super.key,
    required this.pose,
    this.onMouseTaken,
    required super.child,
  });

  /// The pose the page's drag holds.
  final DragToClosePose pose;

  /// Runs as the drag takes the mouse press of a pointer, for a page that reads
  /// its own clicks. A drag that never leaves the slack of a click then closes
  /// nothing. Null for a page that does not.
  final ValueChanged<int>? onMouseTaken;

  /// The scope above [context], depended on; null outside a container route.
  static DragToCloseScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DragToCloseScope>();

  /// The pose above [context], without depending on it.
  static DragToClosePose? poseOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DragToCloseScope>()?.pose;

  @override
  bool updateShouldNotify(DragToCloseScope oldWidget) =>
      pose != oldWidget.pose || onMouseTaken != oldWidget.onMouseTaken;
}

/// The share a container page shrinks by at a drag of its whole height.
const double _shrinkAtFullDrag = 0.3;

/// The share of a window [height] tall that a drag to [offset] covers, from
/// 0 to 1; 0 for a window of no height, which nothing can be dragged across.
@internal
double dragShareOf(double offset, double height) =>
    height > 0 ? (offset.abs() / height).clamp(0.0, 1.0) : 0;

class _DragToCloseState extends State<DragToClose>
    with SingleTickerProviderStateMixin {
  DragToClosePose? _own;
  late DragToClosePose _pose;
  DragToClosePose? _bound;
  bool _isContainer = false;
  ModalRoute<Object?>? _route;
  Duration _duration = Duration.zero;
  Curve _curve = Curves.easeInOutSine;
  double _height = 1;

  /// Whether the scroll in progress started at its start or at its end.
  bool _startedAtStart = false;
  bool _startedAtEnd = false;

  /// Whether the drag recognizer drives the page, and whether its finger was
  /// cancelled, which ends the drag as a settle in place of a release.
  bool _isDragging = false;
  bool _isDragCancelled = false;

  /// Whether this pull may move the page: decided when its scroll starts.
  bool _isPullAllowed = false;

  /// The pointer whose scroll pulls the page now, null when none does.
  int? _pullPointer;

  /// The speed of each finger down, which ends a pull a scroll view took the
  /// drag of.
  final _fingers = <int, VelocityTracker>{};

  /// Whether the last mouse press stands on a control of the page.
  bool _isOnControl = false;

  /// Whether that press stands on what takes a mouse drag itself.
  ///
  /// The page's drag stays out of such a press. On a touch platform a text
  /// field drops a click that slips 1 px while another drag waits for it.
  bool _isOnDragSurface = false;

  /// The mouse press that may still be a click of the page's own.
  PointerDownEvent? _click;
  ValueChanged<int>? _onMouseTaken;

  /// Whether an ancestor [DragToClose] holds the same pose, so it alone acts.
  bool _isDuplicate = false;
  bool _hasWarned = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = DragToCloseScope.maybeOf(context);
    _isContainer = scope != null;
    _pose = scope?.pose ?? (_own ??= DragToClosePose());
    _onMouseTaken = scope?.onMouseTaken;
    _isDuplicate =
        context.dependOnInheritedWidgetOfExactType<_DragOwner>()?.pose == _pose;
    assert(() {
      if (_isDuplicate && !_hasWarned) {
        _hasWarned = true;
        debugPrint(
          'A DragToClose sits inside another one that holds the same drag, '
          'so it does nothing. Set dragToClose on the route or place the '
          'widget, not both.',
        );
      }
      return true;
    }(), 'The warning about a duplicate runs in a debug build only.');
    _route = ModalRoute.of(context);
    final level =
        (StratumThemeApplication.maybeOf(context)?.animation ??
                StratumAnimation.packageDefault)
            .normal;
    _duration = context.reducesMotion ? Duration.zero : durationOf(level);
    _curve = curveOf(level);
    _bindTicker(_isDuplicate ? null : _pose);
  }

  /// Lends this state's tickers to [pose], the one pose it drives, and takes
  /// them back from the pose it drove before.
  void _bindTicker(DragToClosePose? pose) {
    if (identical(_bound, pose)) return;
    _unbindTicker();
    _bound = pose?..vsync = this;
  }

  void _unbindTicker() {
    if (identical(_bound?._vsync, this)) _bound?.vsync = null;
    _bound = null;
  }

  @override
  void dispose() {
    _unbindTicker();
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDuplicate) return widget.child;
    return _DragOwner(pose: _pose, child: _detector());
  }

  Widget _detector() {
    return RawGestureDetector(
      behavior: HitTestBehavior.translucent,
      gestures: {
        _EnabledVerticalDrag:
            GestureRecognizerFactoryWithHandlers<_EnabledVerticalDrag>(
              () => _EnabledVerticalDrag(
                isEnabled: _isDragAllowed,
                isOnControl: () => _isOnControl,
                isOnDragSurface: () => _isOnDragSurface,
              ),
              (recognizer) {
                recognizer
                  ..onStart = (_) {
                    _isDragging = true;
                    _isDragCancelled = false;
                    if (_click?.pointer case final pointer?) {
                      _onMouseTaken?.call(pointer);
                    }
                    _pose.stopSettle();
                  }
                  ..onUpdate = (details) {
                    _dragBy(details.primaryDelta ?? 0);
                  }
                  ..onEnd = (details) {
                    final isNoRelease = _isDragCancelled || _click != null;
                    _isDragging = false;
                    _isDragCancelled = false;
                    if (isNoRelease) {
                      _settle();
                    } else {
                      _release(details.primaryVelocity ?? 0);
                    }
                  };
              },
            ),
      },
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (event) {
          _click =
              _onMouseTaken != null && event.kind == PointerDeviceKind.mouse
              ? event
              : null;
          _fingers[event.pointer] = VelocityTracker.withKind(event.kind)
            ..addPosition(event.timeStamp, event.position);
        },
        // A trackpad's pan comes with no press of its own.
        onPointerPanZoomStart: (_) => _click = null,
        onPointerMove: (event) {
          _click = clickAt(event.position, _click);
          _fingers[event.pointer]?.addPosition(event.timeStamp, event.position);
        },
        onPointerUp: (event) {
          final finger = _fingers.remove(event.pointer)
            ?..addPosition(event.timeStamp, event.position);
          if (event.pointer == _pullPointer) {
            _endPull(finger?.getVelocity().pixelsPerSecond.dy ?? 0);
          }
        },
        onPointerCancel: (event) {
          final isFirst = _fingers.keys.firstOrNull == event.pointer;
          _fingers.remove(event.pointer);
          if (event.pointer == _pullPointer) _cancelPull();
          // The recognizer reports a cancel as an end with no speed, which is
          // not a release: the drag settles back instead.
          if (_isDragging && isFirst) _isDragCancelled = true;
        },
        child: ClickWatch(
          onDragSurfacePress: (isOn) => _isOnDragSurface = isOn,
          onPress: ({required isOnControl}) => _isOnControl = isOnControl,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: LayoutBuilder(
              builder: (context, constraints) {
                _height = constraints.hasBoundedHeight
                    ? constraints.maxHeight
                    : MediaQuery.sizeOf(context).height;
                return ListenableBuilder(
                  listenable: _pose,
                  // The boundary keeps the page's raster, so a drag frame only
                  // moves and scales it.
                  child: RepaintBoundary(child: widget.child),
                  builder: (context, child) => Transform.translate(
                    offset: Offset(0, _pose.shownOffset),
                    child: Transform.scale(
                      scale: _pose.shownScale,
                      child: child,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  bool get _allowsDown => widget.direction != DragToCloseDirection.up;

  bool get _allowsUp => widget.direction != DragToCloseDirection.down;

  /// Whether a drag may start or end in a close: the page allows it and its
  /// route is the top one, resting open.
  bool _isDragAllowed() {
    if (widget.isEnabled case final isEnabled? when !isEnabled()) return false;
    final route = _route;
    return route == null ||
        (route.isCurrent && (route.animation?.isCompleted ?? true));
  }

  /// [value] held to the directions the page allows.
  double _allowed(double value) => switch (widget.direction) {
    DragToCloseDirection.down => math.max(value, 0.0),
    DragToCloseDirection.up => math.min(value, 0.0),
    DragToCloseDirection.both => value,
  };

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (notification.depth != 0 || metrics.axis != Axis.vertical) return false;
    switch (notification) {
      case ScrollStartNotification():
        _isPullAllowed = _isDragAllowed();
        _startedAtStart = metrics.extentBefore == 0;
        _startedAtEnd = metrics.extentAfter == 0;
      case OverscrollNotification(:final overscroll, :final dragDetails)
          when dragDetails != null &&
              _isPullAllowed &&
              _isPastItsEdge(overscroll):
        _pull(-overscroll);
      case ScrollUpdateNotification(:final scrollDelta?, :final dragDetails)
          when dragDetails != null &&
              _isPullAllowed &&
              metrics.outOfRange &&
              _isPastItsEdge(metrics.pixels < metrics.minScrollExtent ? -1 : 1):
        _pull(-scrollDelta);
      default:
    }
    return false;
  }

  void _pull(double dy) {
    final isFirst = _pullPointer == null;
    _pullPointer ??= _fingers.keys.firstOrNull;
    if (_pullPointer == null) return;
    if (isFirst) _pose.stopSettle();
    _dragBy(dy);
  }

  /// Ends the pull a scroll view's overscroll made, when its finger lifts.
  void _endPull(double velocityY) {
    _pullPointer = null;
    _release(velocityY);
  }

  /// Settles the page back when its pulling finger is cancelled.
  void _cancelPull() {
    _pullPointer = null;
    _settle();
  }

  /// Whether [overscroll] pulls past the edge the scroll started at, in a
  /// direction the page allows.
  bool _isPastItsEdge(double overscroll) => overscroll < 0
      ? _allowsDown && _startedAtStart
      : _allowsUp && _startedAtEnd;

  void _dragBy(double dy) => _moveTo(_allowed(_pose.offset + dy));

  void _moveTo(double offset) {
    final share = dragShareOf(offset, _height);
    _pose.hold(
      offset: offset,
      scale: _isContainer ? 1 - _shrinkAtFullDrag * share : 1,
      ground: 1 - share,
    );
  }

  /// Closes or settles the page as a drag or a pull ends at [velocityY] logical
  /// px per second; a fling against the allowed directions counts as none. A
  /// page whose drag is no longer allowed, as when its route is leaving, only
  /// settles.
  void _release(double velocityY) {
    if (!_isDragAllowed()) return _settle();
    final shouldClose = DragToClose.shouldClose(
      offset: _pose.offset,
      velocity: _allowed(velocityY),
      height: _height,
    );
    if (shouldClose) {
      unawaited(_close());
    } else {
      _settle();
    }
  }

  /// Pops the route; the content keeps its place for the close flight to
  /// leave from, and settles back only when the route stays, as a `PopScope`
  /// may keep it.
  Future<void> _close() async {
    await Navigator.maybePop(context);
    if (mounted && (_route?.isCurrent ?? true)) _settle();
  }

  void _settle() =>
      _pose.settle(duration: _duration, curve: _curve, moveTo: _moveTo);
}

/// A vertical drag that joins the arena only while [isEnabled] says so, and
/// leaves a mouse press on a control the slack of a tap, and one on a text
/// field all of it.
class _EnabledVerticalDrag extends VerticalDragGestureRecognizer {
  new({
    required this.isEnabled,
    required this.isOnControl,
    required this.isOnDragSurface,
  });

  final ValueGetter<bool> isEnabled;
  final ValueGetter<bool> isOnControl;
  final ValueGetter<bool> isOnDragSurface;

  @override
  bool isPointerAllowed(PointerEvent event) {
    final isMouse = event.kind == PointerDeviceKind.mouse;
    if (isMouse && isOnDragSurface()) return false;
    return isEnabled() && super.isPointerAllowed(event);
  }

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) {
    // The page may have said no since the press.
    if (!isEnabled()) return false;
    return pointerDeviceKind == PointerDeviceKind.mouse && isOnControl()
        ? globalDistanceMoved.abs() > kTouchSlop
        : super.hasSufficientGlobalDistanceToAccept(
            pointerDeviceKind,
            deviceTouchSlop,
          );
  }
}

/// Marks the pose a [DragToClose] holds, so one below it that holds the same
/// pose steps aside.
class _DragOwner extends InheritedWidget {
  const new({required this.pose, required super.child});

  final DragToClosePose pose;

  @override
  bool updateShouldNotify(_DragOwner oldWidget) => pose != oldWidget.pose;
}
