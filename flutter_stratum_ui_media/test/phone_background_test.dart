import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_audio_platform.dart';

void main() {
  late FakeAudioPlatform engine;
  late FakeAudioSession session;

  setUp(() => (:engine, :session) = installFakes());

  Future<AudioFileController> playing(
    WidgetTester tester, {
    bool isWeb = false,
    bool pausesOthers = true,
  }) async {
    final controller =
        AudioFileController(
            MediaSource.network(Uri.parse('https://a.test/clip.mp3')),
            pausesOthers: pausesOthers,
          )
          ..isWeb = isWeb
          ..checkWebVolume = () async => true;
    await controller.play();
    await tester.pump();
    expect(controller.value.isPlaying, isTrue);
    return controller;
  }

  Future<void> leaveAndReturn(WidgetTester tester) async {
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pump();
  }

  Future<void> end(WidgetTester tester, AudioFileController controller) async {
    controller.dispose();
    await tester.pump();
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets(
      'the background pauses it on $platform, and nothing resumes it on return',
      (tester) async {
        await onPlatform(platform, () async {
          final controller = await playing(tester);

          await leaveAndReturn(tester);

          expect(controller.value.isPlaying, isFalse);
          expect(engine.count('pause'), 1);
          expect(engine.count('resume'), 1);
          await end(tester, controller);
        });
      },
    );
  }

  testWidgets('on macOS it plays on', (tester) async {
    await onPlatform(TargetPlatform.macOS, () async {
      final controller = await playing(tester);

      await leaveAndReturn(tester);

      expect(controller.value.isPlaying, isTrue);
      await end(tester, controller);
    });
  });

  testWidgets('on the web it plays on', (tester) async {
    await onPlatform(TargetPlatform.android, () async {
      final controller = await playing(tester, isWeb: true);

      await leaveAndReturn(tester);

      expect(controller.value.isPlaying, isTrue);
      await end(tester, controller);
    });
  });

  testWidgets('the session is set up for music once and taken before each '
      'play', (tester) async {
    await onPlatform(TargetPlatform.iOS, () async {
      final controller = await playing(tester);
      await controller.pause();
      await controller.play();
      final other = await playing(tester);

      expect(session.configurations, hasLength(1));
      expect(session.activations, [true, true, true]);
      await end(tester, controller);
      await end(tester, other);
    });
  });

  testWidgets('a session that could not be set up is set up again by the next '
      'controller', (tester) async {
    await onPlatform(TargetPlatform.iOS, () async {
      session.configureError = PlatformException(code: 'busy');
      final first = await playing(tester);
      expect(tester.takeException(), isA<PlatformException>());
      session.configureError = null;

      final second = await playing(tester);
      session.interrupt();
      await tester.pump();

      expect(second.value.isPlaying, isFalse);
      expect(session.configurations, hasLength(1));

      // The first one listens too, once it loads again.
      await first.play();
      await first.load();
      await tester.pump();
      expect(session.interruptions.hasListener, isTrue);
      await end(tester, first);
      await end(tester, second);
    });
  });

  testWidgets('a ready controller whose session setup failed sets it up at its '
      'next play, and hears an interruption', (tester) async {
    await onPlatform(TargetPlatform.iOS, () async {
      session.configureError = PlatformException(code: 'busy');
      final controller = await playing(tester, pausesOthers: false);
      expect(tester.takeException(), isA<PlatformException>());
      session.configureError = null;
      await controller.pause();

      await controller.play();
      await tester.pump();
      session.interrupt();
      await tester.pump();

      expect(controller.value.isPlaying, isFalse);
      await end(tester, controller);
    });
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('a session refused on $platform leaves it paused, again and '
        'again, with nothing left requested', (tester) async {
      await onPlatform(platform, () async {
        session.grants = false;
        final controller = AudioFileController(
          const MediaSource.file('/a/clip.mp3'),
        );

        for (var press = 0; press < 2; press++) {
          await controller.play();
          await tester.pump();
          // iOS refuses by an error, which is reported.
          tester.takeException();

          expect(controller.value.isPlaying, isFalse);
          expect(controller.value.phase, MediaPlaybackPhase.ready);
          expect(session.hasRequest, isFalse);
        }
        expect(engine.count('resume'), 0);

        session.grants = true;
        await controller.play();
        await tester.pump();

        expect(session.hasFocus, isTrue);
        expect(engine.count('resume'), 1);
        await end(tester, controller);
      });
    });
  }

  testWidgets('two starts while the system has yet to refuse both stay '
      'paused', (tester) async {
    await onPlatform(TargetPlatform.android, () async {
      session
        ..grants = false
        ..activeGate = Completer();
      final controller = AudioFileController(
        const MediaSource.file('/a/clip.mp3'),
      );
      await controller.load();
      unawaited(controller.play());
      await tester.pump();
      await controller.pause();
      unawaited(controller.play());
      await tester.pump();

      session.activeGate!.complete();
      await tester.pump();

      expect(controller.value.isPlaying, isFalse);
      expect(engine.count('resume'), 0);
      await end(tester, controller);
    });
  });

  for (final pausesOthers in [true, false]) {
    testWidgets('an interruption pauses it and nothing resumes it, with '
        'pausesOthers $pausesOthers', (tester) async {
      await onPlatform(TargetPlatform.iOS, () async {
        final controller = await playing(tester, pausesOthers: pausesOthers);

        session.interrupt();
        await tester.pump();
        session.interrupt(begin: false, type: AudioInterruptionType.pause);
        await tester.pump();

        expect(controller.value.isPlaying, isFalse);
        expect(engine.count('resume'), 1);
        await end(tester, controller);
      });
    });
  }

  testWidgets('the end of an interruption leaves a play asked for since', (
    tester,
  ) async {
    await onPlatform(TargetPlatform.iOS, () async {
      final controller = await playing(tester);
      session.interrupt();
      await tester.pump();
      await controller.play();

      session.interrupt(begin: false, type: AudioInterruptionType.pause);
      await tester.pump();

      expect(controller.value.isPlaying, isTrue);
      await end(tester, controller);
    });
  });

  // A short loss, a loss for good, and another app that only asks for a duck.
  for (final type in AudioInterruptionType.values) {
    testWidgets('on Android a $type interruption pauses it, and its end '
        'resumes nothing', (tester) async {
      await onPlatform(TargetPlatform.android, () async {
        final controller = await playing(tester);

        session.interrupt(type: type);
        await tester.pump();
        session.interrupt(begin: false, type: type);
        await tester.pump();

        expect(controller.value.isPlaying, isFalse);
        expect(engine.count('pause'), 1);
        expect(engine.count('resume'), 1);
        await end(tester, controller);
      });
    });
  }

  testWidgets('Android is asked to tell of a duck, not to lower the sound '
      'itself', (tester) async {
    await onPlatform(TargetPlatform.android, () async {
      final controller = await playing(tester);

      expect(session.configurations.single.androidWillPauseWhenDucked, isTrue);
      await end(tester, controller);
    });
  });

  testWidgets('on Android an interruption gives the focus back, so the next '
      'play asks again', (tester) async {
    await onPlatform(TargetPlatform.android, () async {
      final controller = await playing(tester);

      session.interrupt(type: AudioInterruptionType.pause);
      await tester.pump();

      expect(session.activations, [true, false]);
      await end(tester, controller);
    });
  });

  testWidgets('disconnected headphones pause it', (tester) async {
    await onPlatform(TargetPlatform.android, () async {
      final controller = await playing(tester);

      session.noisy.add(null);
      await tester.pump();

      expect(controller.value.isPlaying, isFalse);
      await end(tester, controller);
    });
  });

  testWidgets('a disposed controller hears nothing more', (tester) async {
    await onPlatform(TargetPlatform.android, () async {
      final controller = await playing(tester);
      await end(tester, controller);

      expect(session.interruptions.hasListener, isFalse);
      expect(session.noisy.hasListener, isFalse);
    });
  });
}
