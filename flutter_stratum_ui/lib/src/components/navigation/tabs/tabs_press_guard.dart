import 'dart:async';

import 'package:flutter/gestures.dart';

/// Drops a second press at the spot of a press that selected a tab, within the
/// double-click time: the bar has scrolled another tab or close button there.
///
/// It takes a dropped press from every button and every scroll of the bar by
/// winning the press on release, so a drag from that spot still scrolls.
///
/// Library-internal: the barrel never exports it.
class TabsPressGuard extends OneSequenceGestureRecognizer {
  Offset _spot = Offset.zero;
  double _slop = 0;
  Timer? _window;
  bool _hasSelected = false;

  /// Reports that the latest press selected a tab.
  void tabSelected() => _hasSelected = true;

  @override
  bool isPointerAllowed(PointerDownEvent event) {
    if (!super.isPointerAllowed(event)) return false;
    final isRepeat =
        _hasSelected &&
        (_window?.isActive ?? false) &&
        (event.position - _spot).distance <= _slop;
    if (isRepeat) return true;
    _spot = event.position;
    _slop = computeHitSlop(event.kind, gestureSettings);
    _hasSelected = false;
    _window?.cancel();
    _window = Timer(kDoubleTapTimeout, () {});
    return false;
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerUpEvent) resolve(GestureDisposition.accepted);
    stopTrackingIfPointerNoLongerDown(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  String get debugDescription => 'repeated press on a tab bar';

  @override
  void dispose() {
    _window?.cancel();
    super.dispose();
  }
}
