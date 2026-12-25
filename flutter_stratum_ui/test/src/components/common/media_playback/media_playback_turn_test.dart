import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_playback_controller.dart';

Future<T> _loaded<T extends MediaPlaybackController>(T controller) async {
  addTearDown(controller.dispose);
  await controller.load();
  return controller;
}

void main() {
  test('starting one pauses the one that plays', () async {
    final first = await _loaded(FakePlaybackController());
    final second = await _loaded(FakeVideoPlaybackController());

    await first.play();
    await second.play();

    expect(first.value.isPlaying, isFalse);
    expect(second.value.isPlaying, isTrue);

    await first.play();

    expect(first.value.isPlaying, isTrue);
    expect(second.value.isPlaying, isFalse);
  });

  test('a muted audio player still pauses the others', () async {
    final first = await _loaded(FakePlaybackController());
    final muted = await _loaded(FakePlaybackController());
    await muted.setMuted(true);

    await first.play();
    await muted.play();

    expect(first.value.isPlaying, isFalse);
  });

  test('a controller that opted out neither pauses nor is paused', () async {
    final other = await _loaded(FakePlaybackController());
    final optedOut = await _loaded(FakePlaybackController(pausesOthers: false));

    await other.play();
    await optedOut.play();
    expect(other.value.isPlaying, isTrue);

    await other.pause();
    await other.play();
    expect(optedOut.value.isPlaying, isTrue);
  });

  test('a muted video leaves the others playing', () async {
    final audio = await _loaded(FakePlaybackController());
    final video = await _loaded(FakeVideoPlaybackController());
    await video.setMuted(true);

    await audio.play();
    await video.play();
    expect(audio.value.isPlaying, isTrue);

    await audio.pause();
    await audio.play();
    expect(video.value.isPlaying, isTrue);
  });

  test('unmuting a playing video pauses the others', () async {
    final audio = await _loaded(FakePlaybackController());
    final video = await _loaded(FakeVideoPlaybackController());
    await video.setMuted(true);
    await audio.play();
    await video.play();

    await video.setMuted(false);

    expect(audio.value.isPlaying, isFalse);
    expect(video.value.isPlaying, isTrue);
  });

  test('a disposed controller leaves the turn', () async {
    final gone = await _loaded(FakePlaybackController());
    final next = await _loaded(FakePlaybackController());
    await gone.play();
    gone.dispose();

    await next.play();

    expect(gone.commands, isNot(contains('pause')));
    expect(next.value.isPlaying, isTrue);
  });

  test('two starts in one frame leave one playing', () async {
    final first = await _loaded(FakePlaybackController());
    final second = await _loaded(FakePlaybackController());

    await Future.wait([first.play(), second.play()]);

    expect(first.value.isPlaying, isFalse);
    expect(second.value.isPlaying, isTrue);
  });

  for (final firstLoadsFirst in [true, false]) {
    test('of two clips that load, the one asked last plays when the '
        '${firstLoadsFirst ? 'first' : 'last'} one is ready first', () async {
      final first = FakePlaybackController()..loadGate = Completer<void>();
      final last = FakePlaybackController()..loadGate = Completer<void>();
      addTearDown(first.dispose);
      addTearDown(last.dispose);
      unawaited(first.play());
      unawaited(last.play());

      for (final clip in firstLoadsFirst ? [first, last] : [last, first]) {
        clip.loadGate!.complete();
        await pumpEventQueue();
      }

      expect(first.value.isPlaying, isFalse);
      expect(last.value.isPlaying, isTrue);
    });
  }

  test('a pause that throws is reported, and the other clip starts', () async {
    final errors = <FlutterErrorDetails>[];
    final reportError = FlutterError.onError;
    addTearDown(() => FlutterError.onError = reportError);
    FlutterError.onError = errors.add;
    final broken = await _loaded(_BrokenPauseController());
    final next = await _loaded(FakePlaybackController());
    await broken.play();
    var calls = 0;
    next.addListener(() => calls++);

    await next.play();

    expect(next.value.isPlaying, isTrue);
    expect(calls, 1);
    expect(errors.map((details) => details.exception), [isStateError]);
    expect(broken.pause, throwsStateError);
    expect(errors, hasLength(1));
  });

  test('a clip disposed by the listener of the one it pauses ends '
      'quietly', () async {
    final playing = await _loaded(FakePlaybackController());
    final starting = await _loaded(FakePlaybackController());
    await playing.play();
    playing.addListener(starting.dispose);

    await starting.play();

    expect(starting.isDisposed, isTrue);
    expect(starting.value.isPlaying, isFalse);
  });

  test('a paused player that still reports its position does not take the turn '
      'back', () async {
    final slow = await _loaded(_SlowPauseController());
    final next = await _loaded(FakePlaybackController());
    await slow.play();
    await next.play();

    slow.value = slow.value.copyWith(position: const Duration(seconds: 3));

    expect(slow.commands, contains('pause'));
    expect(next.value.isPlaying, isTrue);
  });
}

/// Takes a pause, and goes on reporting that it plays, as an engine does
/// until it has stopped.
class _SlowPauseController extends FakePlaybackController {
  @override
  Future<void> pause() async => commands.add('pause');
}

class _BrokenPauseController extends FakePlaybackController {
  @override
  Future<void> pause() => throw StateError('The engine is gone.');
}
