import 'dart:async' show Timer, unawaited;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show HardwareKeyboard;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/click_watch.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/browser_wheel/browser_wheel_none.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui/src/components/display/media_viewer/browser_wheel/browser_wheel_web.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/browser_wheel/browser_wheel_note.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_flick.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_hand_off.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_wheel.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_wheel_phase.dart';

/// The one owner of the gesture that pages the viewer, whatever makes it: a
/// finger, a mouse drag, a trackpad, or a mouse wheel.
///
/// It sits above the pages and the controls, so a swipe pages wherever it
/// starts and goes on though the page it started on leaves. Each swipe moves
/// the pager's aim by one, so quick ones add up whatever still moves.
///
/// Any part under a finger may claim it, as gestures in Flutter do: a slider,
/// a text selection, the thumbnail strip, a pinch. A wheel goes to the first
/// part that registers for it. A page speaks through [MediaViewerHandOff].
class MediaViewerSwipe implements MediaViewerHandOff {
  /// Pages through [pager].
  new({
    required this.pager,
    required this.canPage,
    required this.isLeavingItem,
    required this.landOnAim,
    required this.pageBy,
  }) {
    _stopBrowserWheel = followBrowserWheel(noteBrowserWheel);
  }

  /// Moves the pages.
  final MediaViewerPagerController pager;

  /// Whether a swipe may page now; false while the item in view is zoomed and
  /// keeps its drags.
  final ValueGetter<bool> canPage;

  /// Whether the pager heads to another item than the one in view.
  final ValueGetter<bool> isLeavingItem;

  /// Makes the item the pager heads to the one in view at once.
  final VoidCallback landOnAim;

  /// Pages once by 1 or -1 in reading direction for a turn of a mouse wheel;
  /// false when no item lies that way.
  final bool Function(int step) pageBy;

  @override
  bool standsAlone = true;

  late final VoidCallback _stopBrowserWheel;
  late final _recognizer = _SwipeRecognizer(this);
  final _fingers = <int, _Finger>{};

  /// The pans whose light flicks a part under them keeps.
  final _keptPans = <int>{};

  /// The controls whose drag runs.
  final _holders = <Object>{};

  /// The finger whose drag moves the pager now, else null.
  _Finger? _dragging;

  final _phases = MediaViewerWheelPhases();
  final _turn = MediaViewerWheelTurn();
  BrowserWheelNote? _note;

  /// The wheel event read last, whether a trackpad sent it, and how far it
  /// moved.
  PointerEvent? _read;
  bool _isTrackpad = false;
  Offset _wheelMove = Offset.zero;

  /// The travel of the wheel events whose phase the next one tells.
  Offset _undecided = Offset.zero;

  /// The trackpad swipe the wheel makes now; null once it lifted or an item
  /// used it.
  _WheelSwipe? _wheel;

  /// Whether the last swipe of the wheel was mostly sideways, which its
  /// momentum goes on to be.
  bool _wasSideways = false;
  Timer? _liftTimer;

  bool _isRtl = false;

  /// The view of the area, whose scale changes with the monitor and tells no
  /// widget of it.
  FlutterView? _view;

  /// Whether the last mouse press stands on a control.
  bool _isOnControl = false;

  /// The last mouse press that a drag of the viewer took, and the last one that
  /// is no click.
  int? _taken;
  int? _refused;

  @override
  bool get isDisplaced => pager.isDisplaced;

  @override
  bool get isLeaving => isLeavingItem();

  /// Whether a control holds a drag now, the one thing that keeps the other
  /// fingers from the viewer. A finger that only rests keeps nothing.
  bool get isHeld => _holders.isNotEmpty;

  /// Notes what the browser tells of the wheel event Flutter sends next.
  @visibleForTesting
  void noteBrowserWheel(BrowserWheelNote note) => _note = note;

  /// Ends every swipe with no move.
  void dispose() {
    _stopBrowserWheel();
    _liftTimer?.cancel();
    _recognizer.dispose();
  }

  // MARK: Fingers, a mouse drag, and a native pan

  void _land(int pointer, _Finger finger) {
    final others = _fingers.keys.toList();
    // Two fingers make a pinch, which is the page's, unless the first one
    // swipes already or another part holds it.
    if (_dragging == null) others.forEach(_giveUp);
    _fingers[pointer] = finger;
    if (others.isNotEmpty || !canPage()) _giveUp(pointer);
  }

  void _giveUp(int pointer) =>
      _recognizer.settle(pointer, GestureDisposition.rejected);

  void _win(int pointer) {
    final finger = _fingers[pointer];
    if (finger == null) return;
    finger.hasWon = true;
    if (finger.isMouse) takePress(pointer);
    if (finger.isSwipe) _startOwnDrag(finger);
  }

  void _lose(int pointer) => _fingers[pointer]?.isLost = true;

  /// Notes that [pointer] moved by [delta], in the area's own px, to the global
  /// [place] at [at].
  void _move(int pointer, Offset delta, Offset place, Duration at) {
    final finger = _fingers[pointer];
    if (finger == null) return;
    finger
      ..moveBy(delta, at)
      ..click = clickAt(place, finger.click);
    if (identical(finger, _dragging)) {
      _follow(finger);
    } else if (!finger.isLost && finger.isSwipe) {
      if (finger.hasWon) {
        _startOwnDrag(finger);
      } else {
        _recognizer.settle(pointer, GestureDisposition.accepted);
      }
    }
  }

  void _lift(int pointer, Duration at) {
    final finger = _fingers[pointer];
    if (finger == null) return;
    // A light flick of a trackpad lifts before it travels the slop.
    final isLightFlick =
        finger.kind == PointerDeviceKind.trackpad &&
        !finger.isLost &&
        !_keptPans.contains(pointer) &&
        finger.isSideways &&
        finger.flick.wayAt(at) != 0;
    if (_dragging == null && isLightFlick) {
      _recognizer.settle(pointer, GestureDisposition.accepted);
      if (!finger.isLost) _startDrag(finger);
    }
    if (identical(finger, _dragging)) {
      _settle(finger, finger.wayAt(at), finger.flick.speedAt(at));
    }
    _forget(pointer);
  }

  void _cancel(int pointer) {
    final finger = _fingers[pointer];
    if (finger != null && identical(finger, _dragging)) _settle(finger, 0, 0);
    _forget(pointer);
  }

  void _forget(int pointer) {
    _giveUp(pointer);
    _fingers.remove(pointer);
    _keptPans.remove(pointer);
  }

  /// Starts the drag of a finger that no part under it claimed, once a mouse
  /// has slipped too far for a click.
  void _startOwnDrag(_Finger finger) {
    if (finger.click != null) return;
    finger.withholdSlop();
    _startDrag(finger);
  }

  void _startDrag(_Finger finger) {
    if (_dragging != null) return;
    if (isHeld) {
      finger.isLost = true;
      return;
    }
    _yieldWheel();
    _dragging = finger;
    _follow(finger);
  }

  void _follow(_Finger finger) {
    if (!finger.drag.follow(finger.flick.travel - finger.withheld, pager)) {
      _dragging = null;
      finger.isLost = true;
    }
  }

  void _settle(_Finger finger, int way, double speed) {
    _dragging = null;
    finger
      ..isLost = true
      ..hasPaged = way != 0;
    unawaited(pager.lift(way, speed));
  }

  @override
  void take(int pointer, {Offset? from}) {
    final finger = _fingers[pointer];
    // One touch moves one item, whatever other fingers came and went.
    if (finger == null || _dragging != null || finger.hasPaged) return;
    if (from != null) finger.countFrom(from);
    finger
      ..isLost = false
      ..withheld = 0
      ..drag = _Drag();
    if (finger.isMouse) finger.withholdSlop();
    _startDrag(finger);
  }

  @override
  void takePress(int pointer) => _taken = pointer;

  @override
  void refuseClick(int pointer) => _refused = pointer;

  @override
  bool leavesClick(int pointer) => pointer == _taken && pointer != _refused;

  @override
  void leaveLightFlick(int pointer) => _keptPans.add(pointer);

  @override
  void holdFor(Object control, {required bool isOn}) {
    if (!isOn) {
      _holders.remove(control);
      return;
    }
    _holders.add(control);
    _dropWheel();
    if (_dragging case final finger?) {
      _settle(finger, 0, 0);
    } else if (pager.isDragging) {
      unawaited(pager.lift(0, 0));
    }
  }

  @override
  void land() {
    if (isLeaving) landOnAim();
  }

  @override
  double drag(double dx) => isHeld ? dx : pager.drag(dx);

  @override
  void release(double velocityX) {
    final finger = _dragging;
    if (finger == null) {
      unawaited(pager.release(velocityX));
      return;
    }
    final at = finger.lastAt;
    _settle(finger, finger.wayAt(at), finger.flick.speedAt(at));
  }

  // MARK: Wheel

  /// Reads the wheel [event] once, whichever part hears it first.
  void _readWheel(PointerScrollEvent event) {
    final source = event.original ?? event;
    if (identical(source, _read)) return;
    _read = source;
    final note = _note?.timeStamp == event.timeStamp ? _note : null;
    // A browser may show the trackpad only some events into a swipe, so each is
    // read both ways until then, and one that has moved its item as a turn of a
    // mouse wheel moves no second one.
    final wasTrackpad = _isTrackpad;
    final hasTurned = !wasTrackpad && _turn.isDoneAt(event.timeStamp);
    _isTrackpad =
        event.kind == PointerDeviceKind.trackpad || (note?.isTrackpad ?? false);
    final move = event.scrollDelta * (note?.travelScale ?? 1);
    if (!_isTrackpad) {
      _turn.note(
        event.timeStamp,
        move,
        notches: note?.notches ?? _nativeNotchesOf(move),
      );
    } else if (hasTurned) {
      _dropWheel();
    }
    final phase = _phases.read(
      event.timeStamp,
      move,
      isMomentum: note?.isMomentum,
    );
    _wheelMove = _undecided + move;
    if (phase == MediaViewerWheelPhase.undecided) {
      _undecided = _wheelMove;
      _wheelMove = Offset.zero;
      return;
    }
    _undecided = Offset.zero;
    switch (phase) {
      case MediaViewerWheelPhase.newFlick:
        if (wasTrackpad) _liftWheel(hasMomentum: false);
        _wheel = _isTrackpad && hasTurned ? null : _WheelSwipe();
      case MediaViewerWheelPhase.momentum:
        if (_isTrackpad) _liftWheel(hasMomentum: true);
      case MediaViewerWheelPhase.fingers || MediaViewerWheelPhase.undecided:
    }
    if (_wheel case final wheel?) {
      wheel.axis.add(_wheelMove);
      _wasSideways = wheel.axis.isSideways;
    }
  }

  /// On the web the browser's note tells the notches, or nothing does.
  Offset _nativeNotchesOf(Offset move) => kIsWeb
      ? Offset.zero
      : nativeNotchesOf(
          move,
          platform: defaultTargetPlatform,
          pixelRatio: _view?.devicePixelRatio ?? 1,
        );

  /// Offers the wheel [event] to the swipe, which takes it unless a part under
  /// the pointer registered for it before.
  void _onWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    _readWheel(event);
    claim(event);
  }

  @override
  void claim(PointerScrollEvent event) {
    // Up and down is the page's, unless the wheel pages or zooms.
    if (!standsAlone && !_isZoomKeyDown && !isSideways(event)) return;
    GestureBinding.instance.pointerSignalResolver.register(event, _takeWheel);
  }

  void _takeWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    event.respond(allowPlatformDefault: false);
    if (_isZoomKeyDown || isHeld || !canPage()) {
      hold(event);
    } else if (_isTrackpad) {
      _followWheel(event);
    } else {
      _wheel?.flick.moveBy(-_wheelMove.dx, event.timeStamp);
      final step = _turn.takeStep(isRtl: _isRtl);
      if (step != 0 && pageBy(step)) _turn.markDone();
    }
  }

  void _followWheel(PointerScrollEvent event) {
    final wheel = _wheel;
    if (wheel == null || _wheelMove == Offset.zero) return;
    wheel.flick.moveBy(-_wheelMove.dx, event.timeStamp);
    final travel = wheel.axis.isSideways ? wheel.flick.travel : 0.0;
    if (!wheel.drag.follow(travel, pager)) {
      _dropWheel();
      return;
    }
    _liftTimer?.cancel();
    _liftTimer = Timer(
      mediaViewerTrackpadLiftGap,
      () => _liftWheel(hasMomentum: false),
    );
  }

  /// Settles the pager as the fingers of the wheel's swipe lift; what the wheel
  /// sends until the next touch then moves nothing.
  void _liftWheel({required bool hasMomentum}) {
    final wheel = _wheel;
    _dropWheel();
    if (wheel == null) return;
    // What came before the trackpad showed has not moved the pager yet.
    if (wheel.axis.isSideways) wheel.drag.follow(wheel.flick.travel, pager);
    if (!wheel.drag.hasStarted) return;
    final at = wheel.flick.lastAt;
    final way = wheel.axis.isSideways
        ? wheel.flick.wayAt(at, hasMomentum: hasMomentum)
        : 0;
    unawaited(pager.lift(way, wheel.flick.speedAt(at)));
  }

  /// Ends the wheel's swipe for a drag or a zoom that takes over; a turn of a
  /// mouse wheel has paged by itself.
  void _yieldWheel() =>
      _isTrackpad ? _liftWheel(hasMomentum: false) : _dropWheel();

  void _dropWheel() {
    _liftTimer?.cancel();
    _wheel = null;
  }

  @override
  bool isSideways(PointerScrollEvent event) {
    _readWheel(event);
    if (_isTrackpad) return _wasSideways;
    return HardwareKeyboard.instance.isShiftPressed || _turn.isSideways;
  }

  @override
  void hold(PointerScrollEvent event) {
    _readWheel(event);
    _turn.markDone();
    if (_wheel?.axis.isSettled ?? false) _yieldWheel();
  }

  static bool get _isZoomKeyDown {
    final keyboard = HardwareKeyboard.instance;
    return keyboard.isControlPressed || keyboard.isMetaPressed;
  }
}

/// How much of a swipe's travel the pager has followed.
class _Drag {
  double _followed = 0;

  /// Whether the pager has moved by the swipe.
  bool hasStarted = false;

  /// Moves [pager] to where the swipe has travelled [travel] px; false once a
  /// key, a button, or a thumbnail took the pager over, which ends the swipe.
  bool follow(double travel, MediaViewerPagerController pager) {
    if (hasStarted && !pager.isDragging) return false;
    if (travel == _followed) return true;
    pager.drag(travel - _followed);
    _followed = travel;
    hasStarted = pager.isDragging;
    return true;
  }
}

/// One swipe of a trackpad that a browser tells as wheel events.
class _WheelSwipe {
  final axis = MediaViewerWheelAxis();
  final flick = MediaViewerFlick.trackpad();
  final drag = _Drag();
}

/// One finger, mouse, or pan over the viewer, followed from its press on,
/// whoever has claimed it.
class _Finger {
  new({
    required this.kind,
    required this.transform,
    required this.slop,
    required this.pageTravel,
    required this.click,
    required this.isOnControl,
    required Offset place,
    required Duration at,
  }) : _from = place,
       _place = place,
       lastAt = at {
    flick.moveBy(0, at);
  }

  final PointerDeviceKind kind;

  /// Turns a global place into one of the area.
  final Matrix4? transform;

  /// The travel that tells a swipe from a press.
  final double slop;

  /// The travel at which the swipe pages, unless a trackpad makes it.
  final double pageTravel;

  /// The press of a mouse while it may still be a click, which moves no page.
  PointerDownEvent? click;

  /// Whether that click is a control's, so nothing may take it.
  final bool isOnControl;

  Offset _from;
  Offset _place;
  Duration lastAt;
  late MediaViewerFlick flick = _newFlick();
  _Drag drag = _Drag();

  /// The travel the pager does not follow, so it starts with no jump.
  double withheld = 0;

  /// Whether this touch has moved an item.
  bool hasPaged = false;

  /// Whether no other part wants the finger, and whether one claimed it.
  bool hasWon = false;
  bool isLost = false;

  bool get isMouse => kind == PointerDeviceKind.mouse;

  /// Leaves the slop out of the drag, and for a mouse the slip of a click.
  void withholdSlop() =>
      withheld = (isMouse ? kTouchSlop : slop) * flick.travel.sign;

  MediaViewerFlick _newFlick() => kind == PointerDeviceKind.trackpad
      ? MediaViewerFlick.trackpad()
      : MediaViewerFlick.drag(distance: pageTravel);

  bool get isSideways {
    final moved = _place - _from;
    return moved.dx.abs() > moved.dy.abs();
  }

  /// Whether the finger moved sideways further than a press may.
  bool get isSwipe {
    if (isOnControl && click != null) return false;
    return isSideways && (_place - _from).dx.abs() > slop;
  }

  int wayAt(Duration at) => flick.wayAt(at);

  void moveBy(Offset delta, Duration at) {
    flick.moveBy(delta.dx, at);
    _place += delta;
    lastAt = at;
  }

  /// Counts the travel from the [global] place, where a pinch left the finger.
  void countFrom(Offset global) {
    final from = PointerEvent.transformPosition(transform, global);
    if (from == _from) return;
    _from = from;
    flick = _newFlick()
      ..moveBy(0, lastAt)
      ..moveBy(_place.dx - from.dx, lastAt);
  }
}

/// Follows every pointer over the viewer, and wins one that swipes sideways
/// when no part under it does first.
///
/// It goes on following a pointer another part won, which may hand it over.
class _SwipeRecognizer extends OneSequenceGestureRecognizer {
  new(this._swipe)
    : super(
        debugOwner: _swipe,
        allowedButtonsFilter: (buttons) => buttons & kPrimaryButton != 0,
      );

  final MediaViewerSwipe _swipe;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    final isMouse = event.kind == PointerDeviceKind.mouse;
    final isOnControl = isMouse && _swipe._isOnControl;
    _land(
      event,
      event.localPosition,
      isOnControl ? kTouchSlop : computeHitSlop(event.kind, gestureSettings),
      click: isMouse ? event : null,
      isOnControl: isOnControl,
    );
  }

  @override
  void addAllowedPointerPanZoom(PointerPanZoomStartEvent event) {
    super.addAllowedPointerPanZoom(event);
    startTrackingPointer(event.pointer, event.transform);
    _land(
      event,
      event.localPosition,
      computeHitSlop(event.kind, gestureSettings),
    );
  }

  void _land(
    PointerEvent event,
    Offset place,
    double slop, {
    PointerDownEvent? click,
    bool isOnControl = false,
  }) => _swipe._land(
    event.pointer,
    _Finger(
      kind: event.kind,
      transform: event.transform,
      slop: slop,
      pageTravel: _swipe.pager.dragLimit,
      click: click,
      isOnControl: isOnControl,
      place: place,
      at: event.timeStamp,
    ),
  );

  /// A press of another button is none of the swipe's, and leaves the fingers
  /// that are down alone.
  @override
  void handleNonAllowedPointer(PointerDownEvent event) {}

  void settle(int pointer, GestureDisposition disposition) =>
      resolvePointer(pointer, disposition);

  @override
  void acceptGesture(int pointer) => _swipe._win(pointer);

  @override
  void rejectGesture(int pointer) => _swipe._lose(pointer);

  @override
  void handleEvent(PointerEvent event) {
    final pointer = event.pointer;
    switch (event) {
      case PointerMoveEvent():
        _swipe._move(
          pointer,
          event.localDelta,
          event.position,
          event.timeStamp,
        );
      case PointerPanZoomUpdateEvent():
        // Its `localPan` is moved by the area's own place too.
        _swipe._move(
          pointer,
          event.localPanDelta,
          event.position,
          event.timeStamp,
        );
      case PointerUpEvent() || PointerPanZoomEndEvent():
        _swipe._lift(pointer, event.timeStamp);
      case PointerCancelEvent():
        _swipe._cancel(pointer);
      default:
    }
    stopTrackingIfPointerNoLongerDown(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  String get debugDescription => 'media viewer swipe';
}

/// Gives [swipe] every pointer, pan, and wheel over [child].
class MediaViewerSwipeArea extends StatelessWidget {
  const new({super.key, required this.swipe, required this.child});

  /// The swipe of the area around [context]; null outside one.
  static MediaViewerHandOff? of(BuildContext context) =>
      context.findAncestorWidgetOfExactType<MediaViewerSwipeArea>()?.swipe;

  /// The owner of the swipe.
  final MediaViewerSwipe swipe;

  /// The pages and the controls above them.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    swipe._isRtl = Directionality.of(context) == TextDirection.rtl;
    swipe._view = View.of(context);
    swipe._recognizer.gestureSettings = MediaQuery.maybeGestureSettingsOf(
      context,
    );
    return Listener(
      onPointerDown: swipe._recognizer.addPointer,
      onPointerPanZoomStart: swipe._recognizer.addPointerPanZoom,
      onPointerSignal: swipe._onWheel,
      child: ClickWatch(
        onPress: ({required isOnControl}) => swipe._isOnControl = isOnControl,
        child: child,
      ),
    );
  }
}
