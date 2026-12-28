import 'package:audio_session/audio_session.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_audio_platform.dart';
import 'fake_video.dart';
import 'fake_video_platform.dart';

void main() {
  late FakeVideoPlatform engine;
  late FakeAudioSession session;

  setUp(() {
    final fakes = installVideoFakes();
    engine = fakes.engine;
    session = fakes.session;
  });

  Future<VideoFileController> mutedPlaying(
    WidgetTester tester, {
    bool pausesOthers = true,
  }) async {
    final controller = makeVideo(pausesOthers: pausesOthers);
    await controller.setMuted(true);
    await controller.play();
    await tester.pump();
    return controller;
  }

  bool mixes() =>
      session.configurations.last.avAudioSessionCategoryOptions ==
      AVAudioSessionCategoryOptions.mixWithOthers;

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('a muted start on $platform takes no audio from another app, '
        'and no call or other sound pauses it', (tester) async {
      await onPlatform(platform, () async {
        session.grants = false;
        final controller = await mutedPlaying(tester);

        session.interrupt();
        await tester.pump();

        expect(session.activations, isEmpty);
        expect(controller.value.isPlaying, isTrue);
        expect(engine.count('play'), 1);
        expect(engine.mixWithOthers, isTrue);
        await endVideo(tester, controller);
        expect(session.activations, isEmpty);
      });
    });

    testWidgets('an unmute on $platform takes the audio while it plays', (
      tester,
    ) async {
      await onPlatform(platform, () async {
        final controller = await mutedPlaying(tester);

        await controller.setMuted(false);
        await tester.pump();

        expect(session.activations, [true]);
        expect(controller.value.isPlaying, isTrue);
        session.interrupt();
        await tester.pump();
        expect(controller.value.isPlaying, isFalse);
        await endVideo(tester, controller);
      });
    });

    testWidgets('an unmute on $platform that is refused pauses it, with no '
        'sound sent first', (tester) async {
      await onPlatform(platform, () async {
        final controller = await mutedPlaying(tester);
        session.grants = false;
        engine.calls.clear();

        await controller.setMuted(false);
        await tester.pump();

        // iOS refuses by an error, which is reported.
        expect(
          tester.takeException(),
          platform == TargetPlatform.iOS ? isNotNull : isNull,
        );
        expect(controller.value.isPlaying, isFalse);
        expect(
          engine.calls.indexOf('pause'),
          lessThan(engine.calls.indexOf('volume:1.0')),
        );
        await endVideo(tester, controller);
      });
    });

    testWidgets('a mute on $platform gives the audio back, and the clip plays '
        'on', (tester) async {
      await onPlatform(platform, () async {
        final controller = await playingVideo(tester);

        await controller.setMuted(true);
        await tester.pump();

        expect(session.activations, [true, false]);
        expect(controller.value.isPlaying, isTrue);
        await endVideo(tester, controller);
        expect(session.activations, [true, false]);
      });
    });
  }

  testWidgets('disconnected headphones pause a muted clip too, as iOS does', (
    tester,
  ) async {
    await onPlatform(TargetPlatform.iOS, () async {
      final controller = await mutedPlaying(tester);

      session.noisy.add(null);
      await tester.pump();

      expect(controller.value.isPlaying, isFalse);
      await endVideo(tester, controller);
    });
  });

  testWidgets('a mute keeps the audio that another player sounds with', (
    tester,
  ) async {
    await onPlatform(TargetPlatform.iOS, () async {
      final first = await playingVideo(tester, pausesOthers: false);
      final second = await playingVideo(tester, pausesOthers: false);

      await first.setMuted(true);
      await tester.pump();

      expect(session.activations, isNot(contains(false)));
      await endVideo(tester, first, second);
    });
  });

  testWidgets('iOS mixes for a muted clip alone, and stops mixing for one with '
      'sound', (tester) async {
    await onPlatform(TargetPlatform.iOS, () async {
      final controller = await playingVideo(tester);
      expect(engine.mixWithOthers, isFalse);

      await controller.setMuted(true);
      await tester.pump();
      expect(mixes(), isTrue);

      await controller.setMuted(false);
      await tester.pump();
      expect(mixes(), isFalse);
      await endVideo(tester, controller);
    });
  });

  testWidgets('a muted clip plays on when iOS gives the audio back under it, '
      'or ends an interruption', (tester) async {
    await onPlatform(TargetPlatform.iOS, () async {
      final muted = await mutedPlaying(tester);
      final sounding = await playingVideo(tester);
      engine.calls.clear();

      await sounding.pause();
      sounding.dispose();
      await tester.pump();

      expect(mixes(), isTrue);
      expect(engine.calls, containsAllInOrder(['pause', 'play']));
      expect(engine.count('play'), 1);

      session.interrupt(begin: false);
      await tester.pump();
      expect(engine.count('play'), 2);
      expect(muted.value.isPlaying, isTrue);
      await endVideo(tester, muted);
    });
  });
}
