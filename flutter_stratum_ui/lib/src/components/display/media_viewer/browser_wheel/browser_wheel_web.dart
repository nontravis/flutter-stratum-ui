import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui' show Offset;
import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_stratum_ui/src/components/display/media_viewer/browser_wheel/browser_wheel_device.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/browser_wheel/browser_wheel_note.dart';
import 'package:web/web.dart' as web;

const _wheelEvent = 'wheel';

/// The legacy delta of one notch of a mouse wheel, in every browser that has
/// one.
const double _legacyNotch = 120;

/// The CSS px Firefox gives a line of its default 16 px font.
const double _lineHeight = 19;

/// The parts of a wheel event the `web` package does not declare.
extension type _WheelEvent(JSObject _) implements JSObject {
  /// Whether momentum moved the wheel; undefined in a browser with no such
  /// flag.
  external JSBoolean? get momentum;
  external JSNumber? get wheelDeltaX;
  external JSNumber? get wheelDeltaY;
}

/// Tells [onWheel] of each wheel event in the page, before Flutter sees it,
/// until the returned call stops it.
void Function() followBrowserWheel(
  void Function(BrowserWheelNote note) onWheel,
) {
  final reader = BrowserWheelReader(
    engine: ui_web.browser.browserEngine,
    system: ui_web.browser.operatingSystem,
  );
  final onEvent = (web.WheelEvent event) {
    onWheel(reader.read(event));
  }.toJS;
  // Capture: the engine listens on its own view, which runs later.
  final options = web.AddEventListenerOptions(capture: true, passive: true);
  web.window.addEventListener(_wheelEvent, onEvent, options);
  return () => web.window.removeEventListener(_wheelEvent, onEvent, options);
}

/// Reads what the wheel events of one browser tell beyond Flutter's own.
@visibleForTesting
class BrowserWheelReader {
  new({required this.engine, required this.system});

  final ui_web.BrowserEngine engine;
  final ui_web.OperatingSystem system;

  late final _device = BrowserWheelDevice(switch ((engine, system)) {
    (ui_web.BrowserEngine.blink, ui_web.OperatingSystem.windows) =>
      BrowserWheelMaker.chromiumOnWindows,
    (ui_web.BrowserEngine.blink, ui_web.OperatingSystem.linux) =>
      BrowserWheelMaker.chromiumOnLinux,
    _ => BrowserWheelMaker.other,
  });

  BrowserWheelNote read(web.WheelEvent event) =>
      engine == ui_web.BrowserEngine.firefox
      ? _readFirefox(event)
      : _readLegacy(event);

  /// How many times Flutter's own delta a delta in CSS px is: off macOS
  /// Flutter takes those for physical px.
  double get _pixelScale =>
      system == ui_web.OperatingSystem.macOs ? 1 : web.window.devicePixelRatio;

  BrowserWheelNote _readLegacy(web.WheelEvent event) {
    final wheel = _WheelEvent(event);
    final legacy = Offset(
      wheel.wheelDeltaX?.toDartDouble ?? 0,
      wheel.wheelDeltaY?.toDartDouble ?? 0,
    );
    final timeStamp = _toDuration(event.timeStamp);
    final isMomentum = wheel.momentum?.toDart;
    final isInPixels = event.deltaMode == web.WheelEvent.DOM_DELTA_PIXEL;
    return BrowserWheelNote(
      timeStamp: timeStamp,
      isMomentum: isMomentum,
      isTrackpad:
          isInPixels &&
          _device.isTrackpad(
            timeStamp,
            delta: Offset(event.deltaX, event.deltaY),
            legacy: legacy,
            isMomentum: isMomentum,
          ),
      travelScale: isInPixels ? _pixelScale : 1,
      notches: legacy / _legacyNotch,
    );
  }

  /// Flutter calls every wheel of Firefox a mouse. Firefox tells a trackpad in
  /// pixels and a mouse wheel in lines or screens, but only to a reader that
  /// asks for the unit before the deltas, and every later reader then gets
  /// lines too.
  BrowserWheelNote _readFirefox(web.WheelEvent event) {
    final unit = event.deltaMode;
    final isTrackpad = unit == web.WheelEvent.DOM_DELTA_PIXEL;
    // Lines, or screens where the person set a notch to scroll one.
    final turned = Offset(event.deltaX, event.deltaY);
    final isInLines = unit == web.WheelEvent.DOM_DELTA_LINE;
    if (isInLines) _tellInPixels(event, turned * _lineHeight);
    return BrowserWheelNote(
      timeStamp: _toDuration(event.timeStamp),
      isTrackpad: isTrackpad,
      travelScale: isTrackpad || isInLines ? _pixelScale : 1,
      // A notch is one line or one screen at the least.
      notches: isTrackpad ? Offset.zero : turned,
    );
  }

  /// Gives [event] the pixels its later readers, Flutter's own scrolling among
  /// them, would have got had nothing asked for the unit.
  static void _tellInPixels(web.WheelEvent event, Offset delta) {
    _define(event, 'deltaMode', web.WheelEvent.DOM_DELTA_PIXEL);
    _define(event, 'deltaX', delta.dx);
    _define(event, 'deltaY', delta.dy);
  }

  static void _define(web.WheelEvent event, String name, num value) {
    final descriptor = JSObject()..setProperty('value'.toJS, value.toJS);
    (globalContext['Object']! as JSObject).callMethod<JSAny?>(
      'defineProperty'.toJS,
      event,
      name.toJS,
      descriptor,
    );
  }
}

/// [milliseconds] cut to whole microseconds, as the engine cuts the time stamp
/// of its own event.
Duration _toDuration(double milliseconds) {
  final whole = milliseconds.toInt();
  final micros = (milliseconds - whole) * Duration.microsecondsPerMillisecond;
  return Duration(milliseconds: whole, microseconds: micros.toInt());
}
