@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui'
    show Offset, PlatformDispatcher, PointerData, PointerSignalKind;
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_stratum_ui/src/components/display/media_viewer/browser_wheel/browser_wheel_note.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/browser_wheel/browser_wheel_web.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

web.WheelEvent _wheel({
  double deltaX = 0,
  double deltaY = 0,
  double wheelDeltaY = 0,
  int deltaMode = web.WheelEvent.DOM_DELTA_PIXEL,
}) {
  final init = web.WheelEventInit(
    deltaX: deltaX,
    deltaY: deltaY,
    deltaMode: deltaMode,
    bubbles: true,
    cancelable: true,
    composed: true,
  );
  (init as JSObject).setProperty('wheelDeltaY'.toJS, wheelDeltaY.toJS);
  return web.WheelEvent('wheel', init);
}

BrowserWheelReader _reader(
  ui_web.BrowserEngine engine,
  ui_web.OperatingSystem system,
) => BrowserWheelReader(engine: engine, system: system);

/// Gives [event] the momentum flag [value], which no script may pass to a new
/// event.
void _flag(web.WheelEvent event, JSAny? value) {
  final descriptor = JSObject()..setProperty('value'.toJS, value);
  (globalContext['Object']! as JSObject).callMethod(
    'defineProperty'.toJS,
    event,
    'momentum'.toJS,
    descriptor,
  );
}

void main() {
  test('tells the momentum flag of the browser, and null where it has '
      'none', () {
    final reader = _reader(
      ui_web.BrowserEngine.blink,
      ui_web.OperatingSystem.macOs,
    );
    for (final isMomentum in [true, false, null]) {
      final event = _wheel(deltaX: 3);
      _flag(event, isMomentum?.toJS);

      expect(reader.read(event).isMomentum, isMomentum);
    }
  });

  test('on Windows tells a trackpad from a mouse, whose turn it tells in '
      'notches', () {
    final reader = _reader(
      ui_web.BrowserEngine.blink,
      ui_web.OperatingSystem.windows,
    );

    final trackpad = reader.read(_wheel(deltaY: 40, wheelDeltaY: -40));
    final mouse = reader.read(_wheel(deltaY: 100, wheelDeltaY: -120));

    expect(trackpad.isTrackpad, isTrue);
    expect(mouse.isTrackpad, isFalse);
    expect(mouse.notches, const Offset(0, -1));
  });

  test('in Firefox a wheel told in lines is a mouse of a notch or more, and '
      'every later reader gets px', () {
    final reader = _reader(
      ui_web.BrowserEngine.firefox,
      ui_web.OperatingSystem.macOs,
    );
    final lines = _wheel(deltaY: 3, deltaMode: web.WheelEvent.DOM_DELTA_LINE);

    expect(reader.read(_wheel(deltaX: 3)).isTrackpad, isTrue);
    final mouse = reader.read(lines);

    expect(mouse.isTrackpad, isFalse);
    expect(mouse.notches, const Offset(0, 3));
    expect(lines.deltaMode, web.WheelEvent.DOM_DELTA_PIXEL);
    expect(lines.deltaY, 57);
  });

  test('in Firefox a wheel told in screens is a mouse of a notch or more', () {
    final event = _wheel(deltaY: 1, deltaMode: web.WheelEvent.DOM_DELTA_PAGE);

    final note = _reader(
      ui_web.BrowserEngine.firefox,
      ui_web.OperatingSystem.windows,
    ).read(event);

    expect(note.isTrackpad, isFalse);
    expect(note.notches, const Offset(0, 1));
    expect(event.deltaMode, web.WheelEvent.DOM_DELTA_PAGE);
  });

  testWidgets('tells of a wheel event before Flutter does, with the time stamp '
      'and the travel of its event, until it stops', (tester) async {
    await tester.pumpWidget(const SizedBox());
    final heard = <Object>[];
    final dispatcher = PlatformDispatcher.instance;
    final before = dispatcher.onPointerDataPacket;
    addTearDown(() => dispatcher.onPointerDataPacket = before);
    dispatcher.onPointerDataPacket = (packet) => heard.addAll([
      for (final data in packet.data)
        if (data.signalKind == PointerSignalKind.scroll) data,
    ]);
    final stop = followBrowserWheel(heard.add);
    final view = web.document.querySelector('flutter-view')!
      ..dispatchEvent(_wheel(deltaX: 30));

    expect(heard, [isA<BrowserWheelNote>(), isA<PointerData>()]);
    final note = heard.first as BrowserWheelNote;
    final data = heard.last as PointerData;
    expect(note.timeStamp, data.timeStamp);
    // What the note makes of Flutter's logical px is what the browser said.
    final ratio = tester.view.devicePixelRatio;
    expect(data.scrollDeltaX / ratio * note.travelScale, closeTo(30, 0.01));

    stop();
    view.dispatchEvent(_wheel());
    expect(heard.skip(2), [isA<PointerData>()]);
  });
}
