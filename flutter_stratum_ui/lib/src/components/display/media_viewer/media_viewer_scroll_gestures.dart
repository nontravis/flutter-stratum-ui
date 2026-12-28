import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart'
    show
        Drag,
        PointerDeviceKind,
        PointerScrollEvent,
        PointerSignalEvent,
        TapGestureRecognizer,
        VelocityTracker;
import 'package:flutter_stratum_ui/src/animations/shared_element/click_watch.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_block_list.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_hand_off.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_touch_recognizer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The fingers and the list of an item that scrolls inside the viewer's zoom.
///
/// One finger scrolls or pages, by the way it first moves, and two fingers
/// always zoom. What the scroll cannot use pans a zoomed page, and at 1× a
/// downward drag that started at the top pulls the viewer's
/// [MediaViewerDismiss].
mixin MediaViewerScrollGestures<T extends StatefulWidget> on State<T> {
  /// Scrolls the list; the zoom around the page reads it for keys and wheel.
  ScrollController get scroll;

  /// The zoom around the page; null on a page that is not in view.
  MediaViewerZoomController? get zoom;

  /// Whether the page is the one in view, whose chrome is the viewer's own.
  bool get isInView => zoom != null;

  /// The viewer's swipe, which a sideways drag goes to.
  MediaViewerHandOff? get handOff;

  /// The room the viewer's chrome takes, which both ends scroll clear of.
  ValueListenable<EdgeInsets> get chrome;

  /// The devices whose drag scrolls the list.
  Set<PointerDeviceKind> get dragDevices;

  /// Runs when a lone pointer of a kind outside [dragDevices] comes down.
  void onOtherPointerDown(PointerDownEvent event) {}

  /// Runs when the last pointer on the page lifts.
  void onPointersGone() {}

  /// Runs when a second finger starts a pinch with one a long press won.
  void onSharedPinch() {}

  final _pointers = <int>{};

  /// The swipe that takes what a zoomed page cannot pan of the drag now, else
  /// null.
  MediaViewerHandOff? _pager;

  /// Whether the viewer's swipe has taken the whole drag.
  bool _isTaken = false;
  VelocityTracker? _finger;

  /// Whether the drag started at the top, so it may pull the viewer away.
  bool _isPullAllowed = false;

  MediaViewerDismissState? _dismissing;

  /// Where a lone finger came down; null once a second one has.
  Offset? _press;

  /// The mouse press on the page, while it may still be a click.
  PointerDownEvent? _click;

  /// Whether the last mouse press stands on a control of the page.
  bool isOnControl = false;

  /// Where the one-finger drag's travel counts from, and its last place.
  Offset _dragOrigin = Offset.zero;
  Offset _dragAt = Offset.zero;

  /// The way the one-finger drag first moved; null until it has.
  Axis? _dragAxis;

  /// Stops a fling while a finger rests, and the drag that then scrolls.
  ScrollHoldController? _hold;
  Drag? _drag;

  /// Whether the finger down stopped a fling, so its tap does nothing else.
  bool _didStopFling = false;

  /// The point of the page a pinch took hold of; null while none runs.
  Offset? _pinched;

  /// The chrome's room as of the last time this page was in view, so another
  /// item's caption or title never moves this one.
  EdgeInsets? _room;

  @override
  void dispose() {
    _dismissing?.cancel();
    if (_pager case final pager?) {
      // The release moves what the controls name, which no unmount may rebuild.
      WidgetsBinding.instance.addPostFrameCallback((_) => pager.release(0));
    }
    super.dispose();
  }

  /// Hears every pointer on [child], which holds what [touches] returns.
  Widget pointers({required Widget child}) => Listener(
    onPointerDown: _onPointerDown,
    onPointerMove: _onPointerMove,
    onPointerUp: _onPointerEnd,
    onPointerCancel: _onPointerEnd,
    child: child,
  );

  /// Takes every drag and tap of [dragDevices] on [child].
  Widget touches(
    BuildContext context, {
    required VoidCallback onTap,
    required Widget child,
  }) => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    gestures: {
      MediaViewerTouchRecognizer:
          GestureRecognizerFactoryWithHandlers<MediaViewerTouchRecognizer>(
            () => MediaViewerTouchRecognizer(
              debugOwner: this,
              supportedDevices: dragDevices,
            ),
            (recognizer) => recognizer
              ..useSettings(MediaQuery.maybeGestureSettingsOf(context))
              // The scrollbar keeps the finger that drags its thumb.
              ..canShare = ((event) => !isOnBar(event.position))
              ..isOnControl = (() => isOnControl)
              ..onSharedPinch = onSharedPinch
              ..onStart = _onTouchStart
              ..onUpdate = _onTouchUpdate
              ..onEnd = _onTouchEnd,
          ),
      TapGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
            () => TapGestureRecognizer(
              debugOwner: this,
              supportedDevices: dragDevices,
            ),
            (recognizer) => recognizer
              ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context)
              ..onTap = () {
                if (!_didStopFling) onTap();
              },
          ),
    },
    child: ClickWatch(
      onPress: ({required isOnControl}) => this.isOnControl = isOnControl,
      child: child,
    ),
  );

  /// A list of [itemCount] blocks laid out only near the screen. [itemBuilder]
  /// gets the room the chrome takes, which its first and last block keep. The
  /// block just below the top chrome stays there when the width changes.
  Widget blocks({
    required int itemCount,
    required Widget Function(BuildContext context, int index, EdgeInsets room)
    itemBuilder,
  }) => ValueListenableBuilder(
    valueListenable: chrome,
    builder: (context, insets, _) {
      if (isInView || _room == null) _room = insets;
      final room = _room!;
      return ScrollConfiguration(
        // [MediaViewerTouchRecognizer] owns the fingers, so the list drags by
        // a trackpad only. A `ListViewLayout` takes the theme's drag devices
        // and offers no other, so this list resolves the same behavior itself.
        behavior: resolveScrollBehavior(
          context,
          // The viewer draws the bar outside the zoom.
          scrollbars: false,
        ).copyWith(dragDevices: const {PointerDeviceKind.trackpad}),
        child: MediaViewerBlockList.builder(
          controller: scroll,
          physics: MediaViewerHandOffPhysics(
            _takeDrag,
            parent: const AlwaysScrollableScrollPhysics(),
          ),
          // The chrome's room already holds the top and bottom insets.
          padding: EdgeInsets.zero,
          itemCount: itemCount,
          topInset: room.top,
          itemBuilder: (context, index) => Listener(
            behavior: HitTestBehavior.opaque,
            onPointerSignal: _onSignal,
            child: itemBuilder(context, index, room),
          ),
        ),
      );
    },
  );

  /// Whether a press at [global] belongs to the scrollbar over the page.
  bool isOnBar(Offset global) =>
      context.findAncestorStateOfType<MediaViewerScrollbarState>()?.holds(
        global,
      ) ??
      false;

  void _onPointerDown(PointerDownEvent event) {
    _pointers.add(event.pointer);
    if (_pointers.length == 1) {
      _finger = VelocityTracker.withKind(event.kind)
        ..addPosition(event.timeStamp, event.position);
      _press = event.position;
      _isPullAllowed =
          scroll.hasClients &&
          scroll.position.pixels <= scroll.position.minScrollExtent;
      if (!dragDevices.contains(event.kind)) {
        onOtherPointerDown(event);
        return;
      }
      _click = event.kind == PointerDeviceKind.mouse ? event : null;
      if (scroll.hasClients) {
        _didStopFling = scroll.position.isScrollingNotifier.value;
        if (_didStopFling) handOff?.refuseClick(event.pointer);
        _hold = scroll.position.hold(() => _hold = null);
      }
      return;
    }
    _press = null;
    _click = null;
    _isPullAllowed = false;
    _dismissing?.cancel();
    _dismissing = null;
  }

  void _onPointerMove(PointerMoveEvent event) {
    _click = clickAt(event.position, _click);
    _finger?.addPosition(event.timeStamp, event.position);
  }

  void _onPointerEnd(PointerEvent event) {
    _pointers.remove(event.pointer);
    _isPullAllowed = false;
    if (_pointers.isEmpty) {
      _hold?.cancel();
      onPointersGone();
    }
    final dismiss = _dismissing;
    _dismissing = null;
    if (event is PointerCancelEvent) {
      dismiss?.cancel();
      _drag?.cancel();
      _releasePager(0);
      return;
    }
    dismiss?.release(_finger?.getVelocity().pixelsPerSecond.dy ?? 0);
  }

  void _onTouchStart(ScaleStartDetails details) {
    if (details.pointerCount > 1) {
      final pinching = zoom?..startGesture();
      final at = _toViewport(details.focalPoint);
      if (at != null) _pinched = pinching?.transformation.toScene(at);
      return;
    }
    if (_click?.pointer case final pointer?) handOff?.takePress(pointer);
    _dragAxis = null;
    _dragAt = details.focalPoint;
    // The finger a pinch left behind counts from where it is.
    _dragOrigin = _press ?? details.focalPoint;
  }

  void _onTouchUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount > 1) {
      _pinch(details);
      return;
    }
    final moved = details.focalPoint - _dragOrigin;
    if (moved == Offset.zero) return;
    final delta = details.focalPoint - _dragAt;
    _dragAt = details.focalPoint;
    final isFirst = _dragAxis == null;
    final axis = _dragAxis ??= moved.dx.abs() > moved.dy.abs()
        ? Axis.horizontal
        : Axis.vertical;
    switch (axis) {
      case Axis.horizontal:
        // A press that may still be a click moves no item.
        if (_isTaken || (_isAt1x && _click != null)) return;
        if (_handOver()) return;
        // The first move carries the travel the recognizer's slop kept back.
        _dragSideways(isFirst ? moved.dx : delta.dx);
      case Axis.vertical:
        _dragScroll(details, delta.dy / _scale);
    }
  }

  void _onTouchEnd(ScaleEndDetails details) {
    if (_pinched != null) {
      _pinched = null;
      zoom?.endPinch();
      return;
    }
    final velocity = details.velocity.pixelsPerSecond;
    // The swipe hears a lone finger lift by itself; a second one ends it here.
    if (_isTaken && details.pointerCount > 0) handOff?.release(velocity.dx);
    _isTaken = false;
    _releasePager(velocity.dx);
    final speed = velocity.dy / _scale;
    _drag?.end(
      DragEndDetails(
        velocity: Velocity(pixelsPerSecond: Offset(0, speed)),
        primaryVelocity: speed,
      ),
    );
    _click = null;
  }

  double get _scale => zoom?.scale ?? 1;

  bool get _isAt1x => !(zoom?.isZoomed ?? false);

  Offset? _toViewport(Offset global) => context
      .findAncestorStateOfType<MediaViewerZoomState>()
      ?.toViewport(global);

  /// Zooms by the fingers' span, and keeps the point they took hold of
  /// between them as far as the bounds allow.
  void _pinch(ScaleUpdateDetails details) {
    final zoom = this.zoom;
    final pinched = _pinched;
    final at = _toViewport(details.focalPoint);
    if (zoom == null || pinched == null || at == null) return;
    zoom.updatePinch(details.scale, at);
    final shown = MatrixUtils.transformPoint(
      zoom.transformation.value,
      pinched,
    );
    zoom.panBy(at - shown);
  }

  /// Scrolls by [dy] of the text's own pixels, through [_takeDrag].
  void _dragScroll(ScaleUpdateDetails details, double dy) {
    if (!scroll.hasClients) return;
    _drag ??= scroll.position.drag(
      DragStartDetails(
        globalPosition: details.focalPoint,
        sourceTimeStamp: details.sourceTimeStamp,
      ),
      () => _drag = null,
    );
    _drag?.update(
      DragUpdateDetails(
        globalPosition: details.focalPoint,
        sourceTimeStamp: details.sourceTimeStamp,
        delta: Offset(0, dy),
        primaryDelta: dy,
      ),
    );
  }

  /// Hands the drag over to the viewer's swipe, unless a zoomed page pans by
  /// it.
  bool _handOver() {
    final swipe = handOff;
    final isPanning = (zoom?.isZoomed ?? false) && !(swipe?.isLeaving ?? false);
    final pointer = _pointers.singleOrNull;
    if (swipe == null || pointer == null || isPanning || _pager != null) {
      return false;
    }
    _isTaken = true;
    swipe.take(pointer, from: _dragOrigin);
    return true;
  }

  /// Moves a zoomed page sideways by [moved], and past its bound the pager,
  /// as a drag on a picture does.
  void _dragSideways(double moved) {
    final zoom = this.zoom;
    final pager = _pager ??= handOff;
    if (pager == null || zoom == null) return;
    final dx = pager.isDisplaced ? pager.drag(moved) : moved;
    final before = zoom.transformation.value.getTranslation().x;
    zoom.panBy(Offset(dx, 0));
    final rest = dx - (zoom.transformation.value.getTranslation().x - before);
    if (rest.abs() > _panTolerance) pager.drag(rest);
  }

  void _releasePager(double velocityX) {
    final pager = _pager;
    _pager = null;
    pager?.release(velocityX);
  }

  /// Takes the part of the drag's [offset], positive downward, that the
  /// scroll cannot use, and returns it.
  double _takeDrag(ScrollMetrics metrics, double offset) {
    final pulled = _dismissing;
    if (pulled != null && offset < 0) {
      final back = math.max(offset, -pulled.offset.value);
      pulled.dragBy(back);
      return back;
    }
    final past = offset > 0
        ? math.max(0.0, offset - (metrics.pixels - metrics.minScrollExtent))
        : math.min(0.0, offset + (metrics.maxScrollExtent - metrics.pixels));
    if (past == 0) return 0;
    final zoom = this.zoom;
    if (zoom != null && zoom.isZoomed) {
      zoom.panBy(Offset(0, past * zoom.scale));
      return past;
    }
    // The scrollbar's thumb drags through here too, and never closes.
    if (past < 0 || !_isPullAllowed || _drag == null) return 0;
    final dismiss = _dismissing ??= _grabDismiss();
    if (dismiss == null) return 0;
    dismiss.dragBy(past);
    return past;
  }

  MediaViewerDismissState? _grabDismiss() {
    final dismiss = context.findAncestorStateOfType<MediaViewerDismissState>();
    return dismiss != null && dismiss.grab() ? dismiss : null;
  }

  /// Runs below the list, whose own scroll would else take a wheel that zooms
  /// or pages.
  void _onSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    context.findAncestorStateOfType<MediaViewerZoomState>()?.claimWheel(event);
  }
}

/// How far a drag may differ from the pan before the rest goes to the pager.
const double _panTolerance = 1e-3;

/// Clamps at both ends, and gives [takeDrag] each drag before the scroll.
class MediaViewerHandOffPhysics extends ClampingScrollPhysics {
  const new(this.takeDrag, {super.parent});

  final double Function(ScrollMetrics metrics, double offset) takeDrag;

  @override
  MediaViewerHandOffPhysics applyTo(ScrollPhysics? ancestor) =>
      MediaViewerHandOffPhysics(takeDrag, parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) =>
      super.applyPhysicsToUserOffset(
        position,
        offset - takeDrag(position, offset),
      );
}
