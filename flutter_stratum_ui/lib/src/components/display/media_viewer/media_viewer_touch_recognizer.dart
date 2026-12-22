import 'package:flutter/gestures.dart'
    show
        DeviceGestureSettings,
        GestureDisposition,
        PointerDownEvent,
        PointerEvent,
        PointerPanZoomStartEvent,
        ScaleGestureRecognizer,
        kTouchSlop;

/// Owns every finger on an item that scrolls, so no other recognizer can take
/// one finger of a pinch.
///
/// One finger wins at the distance a scroll view's drag does, along any axis;
/// a second finger wins both at once.
class MediaViewerTouchRecognizer extends ScaleGestureRecognizer {
  new({super.debugOwner, super.supportedDevices});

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
      resolve(GestureDisposition.accepted);
    }
  }
}
