import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_audio_platform.dart';

void main() {
  late FakeAudioPlatform engine;
  late FakeAudioSession session;

  setUp(() {
    (:engine, :session) = installFakes();
    session.log = engine.calls;
  });

  AudioFileController make({bool pausesOthers = true}) => AudioFileController(
    const MediaSource.file('/a/clip.mp3'),
    pausesOthers: pausesOthers,
  );

  Future<AudioFileController> playing(
    WidgetTester tester, {
    bool pausesOthers = true,
  }) async {
    final controller = make(pausesOthers: pausesOthers);
    await controller.play();
    await tester.pump();
    return controller;
  }

  Future<void> end(
    WidgetTester tester,
    List<AudioFileController> controllers,
  ) async {
    for (final controller in controllers) {
      controller.dispose();
    }
    await tester.pump();
  }

  int released() => session.activations.where((active) => !active).length;

  Future<void> onPhone(Future<void> Function() run) =>
      onPlatform(TargetPlatform.iOS, run);

  testWidgets('a pause keeps the session, and the end gives it back so that '
      'other apps go on', (tester) async {
    await onPhone(() async {
      final controller = await playing(tester);

      await controller.pause();
      await tester.pump();
      expect(released(), 0);

      await controller.play();
      engine.complete();
      await tester.pump();

      expect(released(), 1);
      expect(session.releaseOptions, [
        AVAudioSessionSetActiveOptions.notifyOthersOnDeactivation,
      ]);

      await controller.play();
      await tester.pump();
      expect(session.activations, [true, true, false, true]);
      await end(tester, [controller]);
      expect(released(), 2);
    });
  });

  testWidgets('a player that takes over keeps the session', (tester) async {
    await onPhone(() async {
      final first = await playing(tester);
      final second = await playing(tester);
      expect(first.value.isPlaying, isFalse);

      await end(tester, [first]);
      expect(released(), 0);

      engine.complete();
      await tester.pump();
      expect(released(), 1);
      await end(tester, [second]);
      expect(released(), 1);
    });
  });

  testWidgets('of two that play at once, the last one gives the session back', (
    tester,
  ) async {
    await onPhone(() async {
      final first = await playing(tester, pausesOthers: false);
      final second = await playing(tester, pausesOthers: false);

      engine.completeOne(0);
      await tester.pump();
      expect(second.value.isPlaying, isTrue);
      expect(released(), 0);

      engine.completeOne(1);
      await tester.pump();
      expect(released(), 1);
      await end(tester, [first, second]);
    });
  });

  testWidgets('a dispose while it plays gives the session back, after the '
      'engine stopped', (tester) async {
    await onPhone(() async {
      final controller = await playing(tester);

      await end(tester, [controller]);

      expect(released(), 1);
      expect(
        engine.calls.indexOf('active:false'),
        greaterThan(engine.calls.indexOf('stop')),
      );
    });
  });

  testWidgets('a dispose while the session is being taken gives it back', (
    tester,
  ) async {
    await onPhone(() async {
      session.activeGate = Completer();
      final controller = await playing(tester);

      controller.dispose();
      await tester.pump();
      session.activeGate!.complete();
      await tester.pump();

      expect(session.activations.last, isFalse);
    });
  });

  testWidgets('a failure during playback gives the session back', (
    tester,
  ) async {
    await onPhone(() async {
      final controller = await playing(tester);

      engine.fail(Exception('broken'));
      await tester.pump();

      expect(released(), 1);
      await end(tester, [controller]);
      expect(released(), 1);
    });
  });

  testWidgets('a load that fails after it took over gives the session back', (
    tester,
  ) async {
    await onPhone(() async {
      final first = await playing(tester);
      engine.sourceError = Exception('broken');

      final second = await playing(tester);

      expect(second.value.phase, MediaPlaybackPhase.failed);
      expect(released(), 1);
      await end(tester, [first, second]);
    });
  });

  testWidgets('a controller that never played leaves the session of a paused '
      'one alone', (tester) async {
    await onPhone(() async {
      final paused = await playing(tester);
      await paused.pause();

      final loaded = make();
      await loaded.load();
      engine.sourceError = Exception('broken');
      final broken = make();
      await broken.load();
      await end(tester, [loaded, broken]);

      expect(released(), 0);
      await end(tester, [paused]);
      expect(released(), 1);
    });
  });

  testWidgets('a play the engine never answers gives the session back', (
    tester,
  ) async {
    await onPhone(() async {
      engine.resumeGate = Completer();
      final controller = make();
      unawaited(controller.play());
      await tester.pump();

      await tester.pump(const Duration(seconds: 3));

      expect(released(), 1);
      engine.resumeGate!.complete();
      await tester.pump();
      await end(tester, [controller]);
      expect(released(), 1);
    });
  });
}
