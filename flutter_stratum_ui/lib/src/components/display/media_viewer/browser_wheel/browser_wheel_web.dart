import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_stratum_ui/src/components/display/media_viewer/browser_wheel/browser_wheel_note.dart';
import 'package:web/web.dart' as web;

const _wheelEvent = 'wheel';

/// How many times Flutter's own delta a wheel event told in lines counts: it
/// takes a line as 16 px, so a notch of 3 lines would fall short of the 50 px
/// that move an item.
const double _lineScale = 2;

/// The part of a wheel event the `web` package does not declare.
extension type _MomentumEvent(JSObject _) implements JSObject {
  /// Whether momentum moved the wheel; undefined in a browser with no such
  /// flag.
  external JSBoolean? get momentum;
}

/// Tells [onWheel] of each wheel event in the page, before Flutter sees it,
/// until the returned call stops it.
void Function() followBrowserWheel(
  void Function(BrowserWheelNote note) onWheel,
) {
  final isFirefox =
      ui_web.browser.browserEngine == ui_web.BrowserEngine.firefox;
  final onEvent = (web.WheelEvent event) {
    onWheel(readBrowserWheel(event, isFirefox: isFirefox));
  }.toJS;
  // Capture: the engine listens on its own view, which runs later.
  final options = web.AddEventListenerOptions(capture: true, passive: true);
  web.window.addEventListener(_wheelEvent, onEvent, options);
  return () => web.window.removeEventListener(_wheelEvent, onEvent, options);
}

/// Reads what [event] tells beyond Flutter's own event.
///
/// Flutter calls every wheel of Firefox a mouse. Firefox tells a trackpad in
/// pixels and a mouse wheel in lines, but only to a reader that asks for the
/// unit before the deltas; Flutter then reads lines too.
@visibleForTesting
BrowserWheelNote readBrowserWheel(
  web.WheelEvent event, {
  required bool isFirefox,
}) {
  final isInPixels =
      !isFirefox || event.deltaMode == web.WheelEvent.DOM_DELTA_PIXEL;
  return BrowserWheelNote(
    timeStamp: _toDuration(event.timeStamp),
    isMomentum: _MomentumEvent(event).momentum?.toDart,
    isTrackpad: isFirefox && isInPixels,
    travelScale: isInPixels ? 1 : _lineScale,
  );
}

/// [milliseconds] cut to whole microseconds, as the engine cuts the time stamp
/// of its own event.
Duration _toDuration(double milliseconds) {
  final whole = milliseconds.toInt();
  final micros = (milliseconds - whole) * Duration.microsecondsPerMillisecond;
  return Duration(milliseconds: whole, microseconds: micros.toInt());
}
