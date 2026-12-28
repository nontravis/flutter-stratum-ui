import 'dart:async';

import 'package:flutter/gestures.dart';

/// Drops another press at the spot of a press that selected a tab, within the
/// double-click time of the last one: the bar has scrolled another tab or close
/// button there. A bar that cannot scroll moves nothing, so it keeps every
/// press.
///
/// It takes a dropped press from every button and every scroll of the bar by
/// winning the press on release, so a drag from that spot still scrolls.
///
/// Library-internal: the barrel never exports it.
class TabsPressGuard extends OneSequenceGestureRecognizer {
  new({required this.canScroll});

  /// Whether the bar has tabs out of view to scroll to.
  final bool Function() canScroll;

  Offset _spot = Offset.zero;
  Timer? _window;
  bool _hasSelected = false;

  /// Reports that the latest press selected a tab.
  void tabSelected() => _hasSelected = true;

  @override
  bool isPointerAllowed(PointerDownEvent event) {
    if (!super.isPointerAllowed(event)) return false;
    final isRepeat =
        canScroll() &&
        _hasSelected &&
        (_window?.isActive ?? false) &&
        // A mouse drifts past its 1 px hit slop within a double click.
        (event.position - _spot).distance <= kTouchSlop;
    if (!isRepeat) {
      _spot = event.position;
      _hasSelected = false;
    }
    _window?.cancel();
    _window = Timer(kDoubleTapTimeout, () {});
    return isRepeat;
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
