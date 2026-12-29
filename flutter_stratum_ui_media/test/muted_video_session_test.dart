import 'dart:async';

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

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('an unmute on $platform while the audio is being given back '
        'waits for it, then takes it, and the clip plays', (tester) async {
      await onPlatform(platform, () async {
        final controller = await playingVideo(tester);
        session
          ..log = engine.calls
          ..releaseGate = Completer();
        engine.calls.clear();

        unawaited(controller.setMuted(true));
        await tester.pump();
        if (platform == TargetPlatform.iOS) {
          expect(engine.calls, containsAllInOrder(['pause', 'active:false']));
        }
        unawaited(controller.setMuted(false));
        await tester.pump();
        expect(session.activations, [true, false]);

        session.releaseGate!.complete();
        await tester.pump();

        expect(session.activations, [true, false, true]);
        expect(controller.value.isPlaying, isTrue);
        if (platform == TargetPlatform.iOS) {
          expect(
            engine.calls.lastIndexOf('play'),
            greaterThan(engine.calls.lastIndexOf('pause')),
          );
          expect(mixes(), isFalse);
        }
        await endVideo(tester, controller);
      });
    });

    testWidgets('a release asked for on $platform while another is under way '
        'still gives the audio back', (tester) async {
      await onPlatform(platform, () async {
        final first = await playingVideo(tester);
        session.releaseGate = Completer();
        unawaited(first.setMuted(true));
        await tester.pump();
        final second = makeVideo();
        unawaited(second.play());
        await tester.pump();
        session.releaseGate!.complete();
        await tester.pump();

        second.dispose();
        await tester.pump();

        expect(session.activations, [true, false, true, false]);
        // A muted video takes no part in the turn.
        expect(first.value.isPlaying, isTrue);
        await endVideo(tester, first);
      });
    });

    for (final (name, stop) in <(String, void Function(VideoFileController))>[
      ('paused', (c) => unawaited(c.pause())),
      ('disposed of', (c) => c.dispose()),
    ]) {
      testWidgets('a clip $name on $platform while its ask waits for a release '
          'takes no audio', (tester) async {
        await onPlatform(platform, () async {
          final first = await playingVideo(tester);
          session.releaseGate = Completer();
          unawaited(first.setMuted(true));
          await tester.pump();
          final second = makeVideo();
          unawaited(second.play());
          await tester.pump();

          stop(second);
          await tester.pump();
          session.releaseGate!.complete();
          await tester.pump();

          expect(session.activations, [true, false]);
          await endVideo(tester, first, second);
        });
      });
    }

    testWidgets('a release on $platform the system never answers holds a muted '
        'clip not at all, and one with sound for 5 s', (tester) async {
      await onPlatform(platform, () async {
        final first = await playingVideo(tester);
        session.releaseGate = Completer();
        unawaited(first.setMuted(true));
        await tester.pump();
        engine.calls.clear();

        final muted = makeVideo(pausesOthers: false);
        unawaited(muted.setMuted(true));
        unawaited(muted.play());
        await tester.pump();
        expect(engine.count('play'), 1);

        final sounding = makeVideo(pausesOthers: false);
        unawaited(sounding.play());
        await tester.pump(const Duration(seconds: 4));
        expect(engine.count('play'), 1);
        await tester.pump(const Duration(seconds: 1));

        // The muted clips paused for the release start again beside it.
        expect(engine.count('play'), greaterThan(1));
        expect(session.activations.last, isTrue);
        expect(sounding.value.isPlaying, isTrue);
        expect('${tester.takeException()}', contains('TimeoutException'));
        session.releaseGate = null;
        await endVideo(tester, first, sounding);
        await endVideo(tester, muted);
      });
    });

    testWidgets('an ask on $platform the system never answers ends as refused '
        'after 5 s, and holds no muted clip', (tester) async {
      await onPlatform(platform, () async {
        session.activeGate = Completer();
        final asking = makeVideo();
        unawaited(asking.play());
        await tester.pump();

        final muted = makeVideo(pausesOthers: false);
        unawaited(muted.setMuted(true));
        unawaited(muted.play());
        await tester.pump();
        expect(engine.count('play'), 1);

        await tester.pump(const Duration(seconds: 5));

        expect(asking.value.isPlaying, isFalse);
        expect(muted.value.isPlaying, isTrue);
        // A request Android keeps is given up.
        expect(session.activations, [true, false]);
        expect('${tester.takeException()}', contains('TimeoutException'));
        session.activeGate = null;
        await endVideo(tester, asking, muted);
      });
    });

    testWidgets('a mute on $platform while the audio is being asked for gives '
        'it back once it comes', (tester) async {
      await onPlatform(platform, () async {
        session.activeGate = Completer();
        final controller = makeVideo();
        unawaited(controller.play());
        await tester.pump();
        unawaited(controller.setMuted(true));
        await tester.pump();

        session.activeGate!.complete();
        await tester.pump();

        expect(session.activations, [true, false]);
        expect(controller.value.isPlaying, isTrue);
        await endVideo(tester, controller);
      });
    });

    testWidgets('a clip muted on $platform while its ask, then refused, is out '
        'plays on', (tester) async {
      await onPlatform(platform, () async {
        session
          ..activeGate = Completer()
          ..grants = false;
        final controller = makeVideo();
        unawaited(controller.play());
        await tester.pump();
        unawaited(controller.setMuted(true));
        await tester.pump();

        session.activeGate!.complete();
        await tester.pump();

        tester.takeException();
        expect(controller.value.isPlaying, isTrue);
        expect(engine.count('play'), 1);
        await endVideo(tester, controller);
      });
    });

    testWidgets('sound, pause, mute, play on $platform gives the audio back', (
      tester,
    ) async {
      await onPlatform(platform, () async {
        final controller = await playingVideo(tester);
        await controller.pause();
        await controller.setMuted(true);
        await controller.play();
        await tester.pump();

        expect(session.activations, [true, false]);
        expect(controller.value.isPlaying, isTrue);
        await endVideo(tester, controller);
      });
    });
  }

  testWidgets('on iOS a clip with sound that loads beside a muted one stops '
      'the mixing', (tester) async {
    await onPlatform(TargetPlatform.iOS, () async {
      final muted = await mutedPlaying(tester, pausesOthers: false);
      final sounding = await playingVideo(tester, pausesOthers: false);

      expect(engine.mixWithOthers, isFalse);
      await endVideo(tester, muted, sounding);
    });
  });

  testWidgets('on iOS a paused muted clip no longer makes the next one mix', (
    tester,
  ) async {
    await onPlatform(TargetPlatform.iOS, () async {
      final muted = await mutedPlaying(tester);
      await muted.pause();

      final loaded = makeVideo();
      await loaded.load();

      expect(engine.mixWithOthers, isFalse);
      await endVideo(tester, muted, loaded);
    });
  });

  testWidgets('on iOS a clip with sound that only loads beside a muted one '
      'leaves the mixing on', (tester) async {
    await onPlatform(TargetPlatform.iOS, () async {
      final muted = await mutedPlaying(tester);

      final loaded = makeVideo();
      await loaded.load();

      expect(engine.mixWithOthers, isTrue);
      await endVideo(tester, muted, loaded);
    });
  });
}
