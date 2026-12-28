import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_wheel_phase.dart';
import 'package:flutter_test/flutter_test.dart';

import 'recorded_flick_streams.dart';
import 'recorded_trackpad_streams.dart';

/// The phase of each event of [stream], read with the browser's flag when
/// [isFlagged].
List<MediaViewerWheelPhase> _phasesOf(
  RecordedWheelStream stream, {
  bool isFlagged = false,
}) {
  final phases = MediaViewerWheelPhases();
  return [
    for (var i = 0; i < stream.deltas.length; i++)
      phases.read(
        _at(stream.timeStamps[i]),
        Offset(stream.deltas[i], stream.crossDeltaAt(i)),
        isMomentum: isFlagged ? stream.isMomentumAt(i) : null,
      ),
  ];
}

Duration _at(double milliseconds) =>
    Duration(microseconds: (milliseconds * 1000).round());

/// A wheel event [gap] ms after the one before, of [dx] px.
class _Event {
  const new(this.gap, this.dx);

  final double gap;
  final double dx;
}

List<MediaViewerWheelPhase> _read(List<_Event> events, {bool? flag}) {
  final phases = MediaViewerWheelPhases();
  var now = 0.0;
  return [
    for (final event in events)
      phases.read(_at(now += event.gap), Offset(event.dx, 0), isMomentum: flag),
  ];
}

int _flicksIn(List<MediaViewerWheelPhase> phases) =>
    phases.where((phase) => phase == MediaViewerWheelPhase.newFlick).length;

/// Fingers that move at a steady 30 px a frame for 200 ms.
final List<_Event> _steady = List.filled(12, const _Event(17, 30));

void main() {
  for (final (name, stream) in const [
    ('fast', recordedFastFlicksInChrome),
    ('normal', recordedNormalFlicksInChrome),
    ('light', recordedLightFlicksInChrome),
    ('back and forth', recordedBackAndForthFlicksInChrome),
    ('hard', recordedHardFlickInChrome),
  ]) {
    test('with the flag of the browser, the $name recording starts a flick at '
        'each touch and lifts it at the first event of momentum', () {
      final phases = _phasesOf(stream, isFlagged: true);

      for (var i = 0; i < phases.length; i++) {
        final isMomentum = stream.isMomentumAt(i)!;
        expect(
          phases[i] == MediaViewerWheelPhase.momentum,
          isMomentum,
          reason: 'event $i',
        );
        if (i > 0 && stream.isMomentumAt(i - 1)! && !isMomentum) {
          expect(phases[i], MediaViewerWheelPhase.newFlick, reason: '$i');
        }
      }
    });
  }

  test('with no flag, a pause after which the wheel moves well slower starts a '
      'flick', () {
    final phases = _read([
      ..._steady,
      const _Event(28, 5),
      const _Event(17, 20),
    ]);

    // The event after the pause tells it from one held up.
    expect(phases[12], MediaViewerWheelPhase.undecided);
    expect(phases[13], MediaViewerWheelPhase.newFlick);
  });

  test('with no flag, a late event that carries the travel of three starts no '
      'flick', () {
    expect(
      _flicksIn(
        _read([..._steady, const _Event(51, 90), const _Event(17, 30)]),
      ),
      1,
    );
  });

  test('with no flag, events held up and then sent at once start no flick, and '
      'go on as the ones before them', () {
    final phases = _read([
      ..._steady,
      const _Event(60, 30),
      const _Event(1, 30),
      const _Event(1, 30),
      const _Event(1, 30),
      const _Event(17, 30),
    ]);

    expect(_flicksIn(phases), 1);
    expect(phases.last, MediaViewerWheelPhase.fingers);
  });

  test('with no flag, a pause no longer than others of the stream starts no '
      'flick', () {
    expect(
      _flicksIn(
        _read([
          for (var i = 0; i < 6; i++) ...const [_Event(30, 90), _Event(5, 10)],
          const _Event(28, 10),
          const _Event(17, 20),
        ]),
      ),
      1,
    );
  });

  test('the uneven events of one hard flick in Safari start one flick', () {
    expect(_flicksIn(_phasesOf(recordedHardFlickInSafari)), 1);
  });

  test('with no flag, momentum that turns back starts a flick with no '
      'pause', () {
    final phases = _phasesOf(recordedSwipeLeft);
    final momentum = phases.indexOf(MediaViewerWheelPhase.momentum);
    final reader = MediaViewerWheelPhases();
    for (var i = 0; i <= momentum; i++) {
      reader.read(
        _at(recordedSwipeLeft.timeStamps[i]),
        Offset(recordedSwipeLeft.deltas[i], 0),
      );
    }

    final next = _at(recordedSwipeLeft.timeStamps[momentum] + 17);
    expect(
      reader.read(next, const Offset(-20, 0)),
      MediaViewerWheelPhase.newFlick,
    );
  });

  test('with no flag, fingers that turn back with no pause go on', () {
    expect(
      _flicksIn(
        _read([..._steady, const _Event(17, -30), const _Event(17, -30)]),
      ),
      1,
    );
  });

  test('150 ms of silence starts a flick, with a flag and without', () {
    for (final flag in [null, false]) {
      expect(
        _flicksIn(_read([..._steady, const _Event(151, 30)], flag: flag)),
        2,
        reason: 'flag $flag',
      );
    }
  });

  test('a flag that never told of momentum leaves a short pause to the '
      'fingers, and a long one starts a flick', () {
    expect(
      _flicksIn(
        _read([
          ..._steady,
          const _Event(28, 5),
          const _Event(17, 5),
        ], flag: false),
      ),
      1,
    );
    expect(
      _flicksIn(
        _read([
          ..._steady,
          const _Event(96, 5),
          const _Event(17, 5),
        ], flag: false),
      ),
      2,
    );
  });

  test(
    'with no flag, the momentum of a flick is told while it runs, and a slow '
    'drag that slows down is never called momentum',
    () {
      final flick = _phasesOf(recordedSwipeLeft);
      expect(flick, contains(MediaViewerWheelPhase.momentum));
      for (final drag in [recordedSlowDragRight, ...recordedSlowSwipes]) {
        expect(
          _phasesOf(drag),
          isNot(contains(MediaViewerWheelPhase.momentum)),
        );
      }
    },
  );
}
