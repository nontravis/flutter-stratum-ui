@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui' show PlatformDispatcher, PointerSignalKind;

import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_stratum_ui/src/components/display/media_viewer/browser_wheel/browser_wheel_note.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/browser_wheel/browser_wheel_web.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

web.WheelEvent _wheel({int deltaMode = 0}) => web.WheelEvent(
  'wheel',
  web.WheelEventInit(
    deltaX: 3,
    deltaMode: deltaMode,
    bubbles: true,
    cancelable: true,
    composed: true,
  ),
);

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
  test(
    'tells the momentum flag of the browser, and null where it has none',
    () {
      for (final isMomentum in [true, false, null]) {
        final event = _wheel();
        _flag(event, isMomentum?.toJS);

        final note = readBrowserWheel(event, isFirefox: false);

        expect(note.isMomentum, isMomentum);
        expect(note.isTrackpad, isFalse);
        expect(note.travelScale, 1);
      }
    },
  );

  test('in Firefox a wheel told in pixels is a trackpad, and one told in lines '
      'a mouse whose notch of 3 lines moves an item', () {
    final trackpad = readBrowserWheel(_wheel(), isFirefox: true);
    final mouse = readBrowserWheel(
      _wheel(deltaMode: web.WheelEvent.DOM_DELTA_LINE),
      isFirefox: true,
    );

    expect(trackpad.isTrackpad, isTrue);
    expect(trackpad.travelScale, 1);
    expect(mouse.isTrackpad, isFalse);
    // Flutter takes a line as 16 px.
    expect(3 * 16 * mouse.travelScale, greaterThan(50));
  });

  testWidgets('tells of a wheel event before Flutter does, with the time stamp '
      'of its event, until it stops', (tester) async {
    await tester.pumpWidget(const SizedBox());
    final heard = <Object>[];
    final dispatcher = PlatformDispatcher.instance;
    final before = dispatcher.onPointerDataPacket;
    addTearDown(() => dispatcher.onPointerDataPacket = before);
    dispatcher.onPointerDataPacket = (packet) => heard.addAll([
      for (final data in packet.data)
        if (data.signalKind == PointerSignalKind.scroll) data.timeStamp,
    ]);
    final stop = followBrowserWheel(heard.add);
    final view = web.document.querySelector('flutter-view')!
      ..dispatchEvent(_wheel());

    expect(heard, [isA<BrowserWheelNote>(), isA<Duration>()]);
    expect((heard.first as BrowserWheelNote).timeStamp, heard.last);

    stop();
    view.dispatchEvent(_wheel());
    expect(heard.skip(2), [isA<Duration>()]);
  });
}
