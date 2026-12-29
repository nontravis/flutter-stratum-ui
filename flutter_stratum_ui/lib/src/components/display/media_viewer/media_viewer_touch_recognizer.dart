import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:flutter/gestures.dart'
    show
        DeviceGestureSettings,
        GestureDisposition,
        PointerDownEvent,
        PointerEvent,
        PointerPanZoomStartEvent,
        kTouchSlop;
import 'package:flutter_stratum_ui/src/animations/shared_element/click_watch.dart';

/// Owns every finger on an item that scrolls, so no other recognizer can take
/// one finger of a pinch.
///
/// One finger wins at the distance a scroll view's drag does, along any axis;
/// a second finger wins both at once. A finger a long press has won still
/// counts for the pinch a second one starts.
class MediaViewerTouchRecognizer extends ClickScaleGestureRecognizer {
  new({super.debugOwner, super.supportedDevices});

  /// Whether a finger that comes down now may count after it is lost.
  bool Function(PointerDownEvent event)? canShare;

  /// Runs when a second finger starts a pinch with a lost one.
  VoidCallback? onSharedPinch;

  final _shareable = <int>{};
  final _lost = <int>{};

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    if (canShare?.call(event) ?? false) _shareable.add(event.pointer);
  }

  /// Goes on following a shareable finger, which alone starts nothing, since
  /// its arena is closed.
  @override
  void rejectGesture(int pointer) {
    if (_shareable.contains(pointer)) {
      _lost.add(pointer);
    } else {
      super.rejectGesture(pointer);
    }
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    super.didStopTrackingLastPointer(pointer);
    _shareable.clear();
    _lost.clear();
  }

  /// Sets the platform's [settings], halved, since a scale recognizer starts a
  /// one-finger pan at twice the touch slop.
  void useSettings(DeviceGestureSettings? settings) => gestureSettings =
      DeviceGestureSettings(touchSlop: (settings?.touchSlop ?? kTouchSlop) / 2);

  /// A trackpad's two-finger pan and pinch stay with the scroll view and the
  /// zoom.
  @override
  bool isPointerPanZoomAllowed(PointerPanZoomStartEvent event) => false;

  @override
  void handleEvent(PointerEvent event) {
    super.handleEvent(event);
    if (event is PointerDownEvent && pointerCount > 1) {
      if (_lost.isNotEmpty) onSharedPinch?.call();
      resolve(GestureDisposition.accepted);
    }
  }
}
