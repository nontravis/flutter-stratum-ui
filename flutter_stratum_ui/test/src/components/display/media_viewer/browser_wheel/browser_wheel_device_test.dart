import 'package:flutter_stratum_ui/src/components/display/media_viewer/browser_wheel/browser_wheel_device.dart';
import 'package:flutter_test/flutter_test.dart';

/// A wheel event as Chromium makes it.
class _Wheel {
  const new(this.delta, this.legacy, {this.gap = 16, this.isMomentum = false});

  final Offset delta;
  final Offset legacy;
  final int gap;
  final bool isMomentum;
}

List<bool> _read(BrowserWheelMaker maker, List<_Wheel> events) {
  final device = BrowserWheelDevice(maker);
  var now = Duration.zero;
  return [
    for (final event in events)
      device.isTrackpad(
        now += Duration(milliseconds: event.gap),
        delta: event.delta,
        legacy: event.legacy,
        isMomentum: event.isMomentum,
      ),
  ];
}

void main() {
  test('on Windows a trackpad tells its px as they are, at any page zoom', () {
    expect(
      _read(BrowserWheelMaker.chromiumOnWindows, const [
        _Wheel(Offset(1, -1), Offset(-1, 1)),
        _Wheel(Offset(2, 0), Offset(-2, 0)),
        _Wheel(Offset(-240, 0), Offset(240, 0), gap: 300),
        // 37 px at a zoom of 110%, and of 150%.
        _Wheel(Offset(33.636364, 0), Offset(-33, 0)),
        _Wheel(Offset(24.666667, 0), Offset(-24, 0)),
      ]),
      everyElement(isTrue),
    );
  });

  test('on Windows a step too short to tell goes to the mouse until its stream '
      'shows a trackpad', () {
    expect(
      _read(BrowserWheelMaker.chromiumOnWindows, const [
        _Wheel(Offset(5, 0), Offset(-5, 0)),
        _Wheel(Offset(11, 0), Offset(-11, 0)),
        _Wheel(Offset(5, 0), Offset(-5, 0)),
      ]),
      [false, true, true],
    );
  });

  test('on Windows a mouse wheel stays one, whatever its resolution, the lines '
      'the person set, or the page zoom', () {
    expect(
      _read(BrowserWheelMaker.chromiumOnWindows, const [
        _Wheel(Offset(0, 100), Offset(0, -120)),
        // An eighth of a notch, up, down, and of a tilt wheel.
        _Wheel(Offset(0, 12.5), Offset(0, -15)),
        _Wheel(Offset(0, -12.5), Offset(0, 15)),
        _Wheel(Offset(12.5, 0), Offset(-15, 0)),
        // One, four, and ten lines a notch.
        _Wheel(Offset(0, 33.333332), Offset(0, -120)),
        _Wheel(Offset(0, 133.33333), Offset(0, -120)),
        _Wheel(Offset(0, 16.666666), Offset(0, -15)),
        _Wheel(Offset(0, 333.33334), Offset(0, -120)),
        // The smallest steps told apart worst: 9 of 120 at four lines a notch,
        // and 8 and 15 at three lines and a zoom of 80%, their legacy delta
        // scaled by the zoom or not.
        _Wheel(Offset(0, 10), Offset(0, -9)),
        _Wheel(Offset(0, 8.888889), Offset(0, -8)),
        _Wheel(Offset(0, 8.333333), Offset(0, -10)),
        _Wheel(Offset(0, 8.333333), Offset(0, -8)),
        _Wheel(Offset(0, 15.625), Offset(0, -18)),
        _Wheel(Offset(0, 15.625), Offset(0, -15)),
        // One notch at a zoom of 150%.
        _Wheel(Offset(0, 66.666667), Offset(0, -80)),
      ]),
      everyElement(isFalse),
    );
  });

  test('on Linux a fraction of a px, two axes at once, or momentum shows a '
      'trackpad, and its stream stays one', () {
    for (final proof in const [
      _Wheel(Offset(7.35, 0), Offset(-7, 0)),
      _Wheel(Offset(6, 1), Offset(-6, -1)),
      _Wheel(Offset(14, 0), Offset.zero),
      _Wheel(Offset(14, 0), Offset(-14, 0), isMomentum: true),
    ]) {
      expect(
        _read(BrowserWheelMaker.chromiumOnLinux, [
          const _Wheel(Offset(5, 0), Offset(-5, 0)),
          proof,
          const _Wheel(Offset(5, 0), Offset(-5, 0)),
          const _Wheel(Offset(5, 0), Offset(-5, 0), gap: 201),
        ]),
        [false, true, true, false],
        reason: '${proof.delta} ${proof.legacy}',
      );
    }
  });

  test('on Linux a mouse wheel stays one, whatever its resolution or the page '
      'zoom', () {
    expect(
      _read(BrowserWheelMaker.chromiumOnLinux, const [
        _Wheel(Offset(0, 120), Offset(0, -120)),
        _Wheel(Offset(0, 15), Offset(0, -15)),
        _Wheel(Offset(-15, 0), Offset(15, 0)),
        // One notch at a zoom of 110%, 67%, and 175%.
        _Wheel(Offset(0, 109.09091), Offset(0, -109)),
        _Wheel(Offset(0, 180), Offset(0, -180)),
        _Wheel(Offset(0, 68.571429), Offset(0, -68)),
      ]),
      everyElement(isFalse),
    );
  });

  test('elsewhere only momentum shows a trackpad Flutter took for a mouse, so '
      'an accelerated mouse wheel on macOS stays one', () {
    expect(
      _read(BrowserWheelMaker.other, const [
        _Wheel(Offset(0, 4), Offset(0, -120)),
        _Wheel(Offset(0, 120), Offset(0, -120)),
        _Wheel(Offset(0, 37.25), Offset(0, -360)),
        _Wheel(Offset(20, 0), Offset(-60, 0), isMomentum: true),
      ]),
      [false, false, false, true],
    );
  });
}
