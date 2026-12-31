import 'dart:async';

import 'package:audio_session/audio_session.dart' show AudioInterruptionType;
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_stratum_ui_media/src/phone_background.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'fake_audio_platform.dart';
import 'fake_video.dart';
import 'fake_video_platform.dart';

const _tick = Duration(milliseconds: 150);

void main() {
  late FakeVideoPlatform engine;
  late FakeAudioSession session;
  late FakeWakelock lock;

  setUp(
    () => (engine: engine, session: session, lock: lock) = installVideoFakes(),
  );

  Future<VideoFileController> ready(
    WidgetTester tester, {
    MediaSource? source,
    bool isWeb = false,
  }) async {
    final controller = makeVideo(source: source, isWeb: isWeb);
    await controller.load();
    await tester.pump();
    return controller;
  }

  group('opening', () {
    testWidgets('making a controller creates no engine player', (tester) async {
      final controller = makeVideo();
      await tester.pump();

      expect(engine.created, 0);
      expect(controller.value.phase, MediaPlaybackPhase.idle);

      await controller.load();

      expect(engine.created, 1);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      expect(controller.value.duration, engine.length);
      await endVideo(tester, controller);
    });

    testWidgets('a load or a play during a load opens no second player', (
      tester,
    ) async {
      engine.holdsReady = true;
      final controller = makeVideo();

      unawaited(controller.load());
      unawaited(controller.load());
      unawaited(controller.play());
      unawaited(controller.play());
      await tester.pump();

      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.phase, MediaPlaybackPhase.loading);
      expect(engine.count('play'), 0);

      engine.ready();
      await tester.pump();

      expect(engine.created, 1);
      expect(engine.count('play'), 1);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      expect(controller.value.isPlaying, isTrue);
      await endVideo(tester, controller);
    });

    testWidgets('a pause during the load leaves no late start', (tester) async {
      engine.holdsReady = true;
      final controller = makeVideo();
      unawaited(controller.play());
      await tester.pump();

      await controller.pause();
      expect(controller.value.isPlaying, isFalse);
      engine.ready();
      await tester.pump();

      expect(engine.count('play'), 0);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      await endVideo(tester, controller);
    });

    testWidgets('a dispose during a load leaves nothing behind', (
      tester,
    ) async {
      engine.holdsReady = true;
      final controller = makeVideo();
      var hasEnded = false;
      unawaited(controller.play().then((_) => hasEnded = true));
      await tester.pump();

      await endVideo(tester, controller);

      expect(engine.created, 1);
      expect(engine.disposedPlayers, [1]);
      expect(engine.count('play'), 0);
      expect(hasEnded, isTrue);
    });

    testWidgets('a dispose while the player is made releases it', (
      tester,
    ) async {
      engine.createGate = Completer();
      final controller = makeVideo();
      var hasEnded = false;
      unawaited(controller.load().then((_) => hasEnded = true));
      await tester.pump();

      controller.dispose();
      await tester.pump();
      engine.createGate!.complete();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();

      expect(engine.disposedPlayers, [1]);
      expect(hasEnded, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a dispose before the player is made makes none', (
      tester,
    ) async {
      final controller = makeVideo();
      unawaited(controller.load());

      await endVideo(tester, controller);

      expect(engine.created, 0);
    });

    testWidgets('a dispose ends a play the engine never answers', (
      tester,
    ) async {
      final controller = await ready(tester);
      engine.playGate = Completer();
      var hasEnded = false;
      unawaited(controller.play().then((_) => hasEnded = true));
      await tester.pump();

      await endVideo(tester, controller);

      expect(hasEnded, isTrue);
    });

    testWidgets('a command after dispose does nothing', (tester) async {
      final controller = makeVideo()..dispose();

      await controller.load();
      await controller.play();
      await controller.pause();
      await controller.seek(const Duration(seconds: 1));
      await controller.setVolume(0.5);
      await controller.setMuted(true);
      await controller.setSpeed(2);
      await tester.pump();

      expect(engine.created, 0);
      expect(session.configurations, isEmpty);
    });
  });

  group('each kind of source reaches the engine', () {
    testWidgets('a web address', (tester) async {
      final controller = await ready(tester);

      expect(engine.source.sourceType, DataSourceType.network);
      expect(engine.source.uri, clipAddress.toString());
      await endVideo(tester, controller);
    });

    testWidgets('a file', (tester) async {
      final controller = await ready(
        tester,
        source: const MediaSource.file('/a/clip.mp4'),
      );

      expect(engine.source.sourceType, DataSourceType.file);
      expect(engine.source.uri, 'file:///a/clip.mp4');
      await endVideo(tester, controller);
    });

    testWidgets('an asset, of the app or of a package', (tester) async {
      final own = await ready(
        tester,
        source: const MediaSource.asset('video/a.mp4'),
      );
      final packaged = await ready(
        tester,
        source: const MediaSource.asset('video/b.mp4', package: 'kit'),
      );

      final [first, second] = [for (final c in engine.creations) c.dataSource];
      expect(first.sourceType, DataSourceType.asset);
      expect((first.asset, first.package), ('video/a.mp4', null));
      expect((second.asset, second.package), ('video/b.mp4', 'kit'));
      await endVideo(tester, own, packaged);
    });
  });

  group('headers and paths', () {
    final withHeaders = MediaSource.network(
      clipAddress,
      headers: const {'Authorization': 'Bearer token'},
    );

    testWidgets('headers reach it off the web', (tester) async {
      final controller = await ready(tester, source: withHeaders);

      expect(engine.source.httpHeaders, {'Authorization': 'Bearer token'});
      await endVideo(tester, controller);
    });

    testWidgets('on Windows headers reach it over https on port 443', (
      tester,
    ) async {
      await onPlatform(TargetPlatform.windows, () async {
        final controller = await ready(tester, source: withHeaders);

        expect(engine.source.httpHeaders, {'Authorization': 'Bearer token'});
        await endVideo(tester, controller);
      });
    });

    for (final (name, address) in [
      ('another port', 'https://a.test:8443/clip.mp4?sig=secret'),
      ('plain http', 'http://a.test:443/clip.mp4?sig=secret'),
    ]) {
      testWidgets('on Windows headers with $name fail with no retry, since the '
          'engine would send them to port 443', (tester) async {
        await onPlatform(TargetPlatform.windows, () async {
          final controller = await ready(
            tester,
            source: MediaSource.network(
              Uri.parse(address),
              headers: const {'Authorization': 'Bearer token'},
            ),
          );

          expect(
            controller.value.failure,
            const MediaPlaybackFailure(canRetry: false),
          );
          expect(engine.created, 0);
          final report = '${tester.takeException()}';
          expect(report, contains('MediaSource.bytes'));
          expect(report, isNot(contains('secret')));
          expect(report, isNot(contains('Bearer')));
          await endVideo(tester, controller);
        });
      });
    }

    for (final (name, source) in [
      ('headers', withHeaders),
      ('a path', const MediaSource.file('/a/clip.mp4')),
    ]) {
      testWidgets('on the web $name fails with no retry, with a debug report', (
        tester,
      ) async {
        final controller = await ready(tester, source: source, isWeb: true);

        expect(controller.value.phase, MediaPlaybackPhase.failed);
        expect(
          controller.value.failure,
          const MediaPlaybackFailure(canRetry: false),
        );
        expect(engine.created, 0);
        final report = '${tester.takeException()}';
        expect(report, contains('MediaSource.bytes'));
        expect(report, isNot(contains('secret')));
        expect(report, isNot(contains('Bearer')));
        await endVideo(tester, controller);
      });
    }
  });

  testWidgets("the picture's size and view come once ready", (tester) async {
    engine.holdsReady = true;
    final controller = makeVideo();
    unawaited(controller.load());
    await tester.pump();

    expect(controller.pictureSize, isNull);

    Size? sizeWhenReady;
    controller.addListener(() {
      if (controller.value.phase == MediaPlaybackPhase.ready) {
        sizeWhenReady ??= controller.pictureSize;
      }
    });
    engine.ready();
    await tester.pump();

    expect(sizeWhenReady, const Size(320, 180));
    await tester.pumpWidget(Builder(builder: controller.buildView));
    expect(find.byKey(videoViewKey), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await endVideo(tester, controller);
  });

  testWidgets(
    'the position comes a few times a second while it plays and not while '
    'paused',
    (tester) async {
      final controller = await playingVideo(tester);

      for (final seconds in [2, 3]) {
        engine.position = Duration(seconds: seconds);
        await tester.pump(_tick);
        expect(controller.value.position, Duration(seconds: seconds));
      }

      await controller.pause();
      engine.position = const Duration(seconds: 9);
      await tester.pump(const Duration(seconds: 1));

      expect(controller.value.position, const Duration(seconds: 3));
      await endVideo(tester, controller);
    },
  );

  testWidgets('a pause takes the place the clip stands at', (tester) async {
    final controller = await playingVideo(tester);
    engine.position = const Duration(seconds: 40);

    await controller.pause();
    await tester.pump();

    expect(controller.value.position, const Duration(seconds: 40));
    await endVideo(tester, controller);
  });

  testWidgets('a stall and its end reach the value', (tester) async {
    final controller = await playingVideo(tester);

    engine.emit(VideoEventType.bufferingStart);
    await tester.pump();
    expect(controller.value.isBuffering, isTrue);

    engine.emit(VideoEventType.bufferingEnd);
    await tester.pump();
    expect(controller.value.isBuffering, isFalse);
    expect(controller.value.isPlaying, isTrue);
    await endVideo(tester, controller);
  });

  testWidgets('a pause during a stall ends the stall', (tester) async {
    final controller = await playingVideo(tester);
    engine.emit(VideoEventType.bufferingStart);
    await tester.pump();

    await controller.pause();
    await tester.pump();

    expect(controller.value.isBuffering, isFalse);
    await endVideo(tester, controller);
  });

  testWidgets('a rebuffer after a seek is no interruption', (tester) async {
    final controller = await playingVideo(tester);
    await controller.seek(const Duration(seconds: 20));
    // The engine pauses once by itself when it becomes ready.
    engine.calls.clear();

    engine
      ..emit(VideoEventType.bufferingStart)
      ..emit(VideoEventType.isPlayingStateUpdate, isPlaying: false)
      ..emit(VideoEventType.isPlayingStateUpdate, isPlaying: true)
      ..emit(VideoEventType.bufferingEnd);
    await tester.pump();

    expect(controller.value.isPlaying, isTrue);
    expect(engine.count('pause'), 0);
    await endVideo(tester, controller);
  });

  testWidgets('a speed set during a rebuffer reaches the engine once it plays '
      'again', (tester) async {
    final controller = await playingVideo(tester);
    engine.emit(VideoEventType.isPlayingStateUpdate, isPlaying: false);
    await tester.pump();

    await controller.setSpeed(2);
    engine.calls.clear();
    engine.emit(VideoEventType.isPlayingStateUpdate, isPlaying: true);
    await tester.pump();

    expect(engine.calls, contains('rate:2.0'));
    await endVideo(tester, controller);
  });

  group('at the end', () {
    testWidgets('it reads ended, at its end, and gives the audio back', (
      tester,
    ) async {
      final controller = await playingVideo(tester);

      engine.emit(VideoEventType.completed);
      await tester.pump();

      expect(controller.value.isEnded, isTrue);
      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.position, engine.length);
      expect(session.activations, [true, false]);
      await endVideo(tester, controller);
    });

    // A browser reads a fragmented stream's length short, and it grows while
    // the clip plays.
    testWidgets('a clip that plays past its stated length ends only when the '
        'engine says so', (tester) async {
      final controller = await playingVideo(tester);

      engine.position = engine.length + const Duration(seconds: 1);
      await tester.pump(_tick);

      expect(controller.value.isEnded, isFalse);
      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.position, engine.length);

      engine.emit(VideoEventType.completed);
      await tester.pump();

      expect(controller.value.isEnded, isTrue);
      expect(controller.value.isPlaying, isFalse);
      await endVideo(tester, controller);
    });

    // A phone states a live stream's first window as its length, so the clip
    // reads completed while it plays on, and a rebuffer then stops it.
    testWidgets('a rebuffer at the stated length is no end', (tester) async {
      final controller = await playingVideo(tester);
      engine.position = engine.length;
      await tester.pump(_tick);

      engine
        ..emit(VideoEventType.bufferingStart)
        ..emit(VideoEventType.isPlayingStateUpdate, isPlaying: false);
      await tester.pump();

      expect(controller.value.isEnded, isFalse);
      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.isBuffering, isTrue);
      await endVideo(tester, controller);
    });

    for (final isWeb in [false, true]) {
      testWidgets('a play after a pause past the stated length goes on from '
          'there, isWeb $isWeb', (tester) async {
        final controller = await playingVideo(tester, isWeb: isWeb);
        engine.position = engine.length + const Duration(seconds: 1);
        await tester.pump(_tick);
        await controller.pause();
        await tester.pump(_tick);
        engine.calls.clear();

        await controller.play();
        await tester.pump(_tick);

        expect(engine.calls, contains('play'));
        expect(engine.calls, isNot(contains('seek:0')));
        expect(controller.value.isPlaying, isTrue);

        // Its end is a real one, so the play after it starts over.
        engine.emit(VideoEventType.completed);
        await tester.pump(_tick);
        engine.calls.clear();
        await controller.play();
        await tester.pump(_tick);

        expect(engine.calls, containsAllInOrder(['seek:0', 'play']));
        await endVideo(tester, controller);
      });
    }

    testWidgets('an error after a play that went on past the stated length is '
        'a failure, not a refused play', (tester) async {
      final controller = await playingVideo(tester, isWeb: true);
      engine.position = engine.length + const Duration(seconds: 1);
      await tester.pump(_tick);
      await controller.pause();
      await controller.play();
      await tester.pump(_tick);

      engine.fail(PlatformException(code: 'MEDIA_ERR_NETWORK', message: 'x'));
      await tester.pump(_tick);

      expect(controller.value.phase, MediaPlaybackPhase.failed);
      tester.takeException();
      await endVideo(tester, controller);
    });

    // A phone counts a live position from the start of a window that moves on.
    testWidgets("a position before the engine's window reads as the start", (
      tester,
    ) async {
      final controller = await playingVideo(tester);

      engine.position = const Duration(seconds: -7);
      await tester.pump(_tick);

      expect(controller.value.position, Duration.zero);
      expect(controller.value.isPlaying, isTrue);

      await controller.pause();
      expect(controller.value.position, Duration.zero);
      await endVideo(tester, controller);
    });

    testWidgets("a seek to the end while it plays ends at the engine's end", (
      tester,
    ) async {
      final controller = await playingVideo(tester);

      await controller.seek(engine.length);
      await tester.pump(_tick);

      expect(controller.value.isEnded, isFalse);
      expect(controller.value.isPlaying, isTrue);

      engine.emit(VideoEventType.completed);
      await tester.pump();
      expect(controller.value.isEnded, isTrue);
      await endVideo(tester, controller);
    });

    // With a length stated too short, the clip holds more past it, so the
    // engine has to fetch there and reports no end of its own.
    testWidgets('a seek to a stated length too short stalls, then reads as '
        'ended', (tester) async {
      final controller = await playingVideo(tester);

      await controller.seek(engine.length);
      await tester.pump(_tick);
      engine
        ..emit(VideoEventType.bufferingStart)
        ..emit(VideoEventType.isPlayingStateUpdate, isPlaying: false);
      await tester.pump();

      expect(controller.value.isEnded, isTrue);
      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.isBuffering, isFalse);
      expect(controller.value.position, engine.length);
      await endVideo(tester, controller);
    });

    testWidgets('an end with a buffering event last still reads as ended', (
      tester,
    ) async {
      final controller = await playingVideo(tester);

      engine
        ..emit(VideoEventType.completed)
        ..emit(VideoEventType.bufferingStart);
      await tester.pump();

      expect(controller.value.isEnded, isTrue);
      expect(controller.value.isBuffering, isFalse);
      await endVideo(tester, controller);
    });

    testWidgets('a replay starts from the beginning and can end again', (
      tester,
    ) async {
      final controller = await playingVideo(tester);
      engine.emit(VideoEventType.completed);
      await tester.pump();
      engine.calls.clear();

      await controller.play();
      await tester.pump(_tick);

      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.isEnded, isFalse);
      expect(controller.value.position, Duration.zero);
      expect(engine.calls, containsAllInOrder(['seek:0', 'play']));

      engine.emit(VideoEventType.completed);
      await tester.pump();
      expect(controller.value.isEnded, isTrue);
      await endVideo(tester, controller);
    });

    testWidgets('a replay from a listener at the end starts at the beginning', (
      tester,
    ) async {
      final controller = await playingVideo(tester);
      var once = false;
      controller.addListener(() {
        if (once || !controller.value.isEnded) return;
        once = true;
        unawaited(controller.play());
      });

      engine.emit(VideoEventType.completed);
      await tester.pump();
      await tester.pump(_tick);

      expect(engine.position, Duration.zero);
      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.position, Duration.zero);
      await endVideo(tester, controller);
    });

    testWidgets('a seek still waiting is dropped', (tester) async {
      final controller = await playingVideo(tester);
      final gate = engine.seekGate = Completer();
      unawaited(controller.seek(const Duration(seconds: 30)));
      unawaited(controller.seek(const Duration(seconds: 40)));
      await tester.pump();

      engine
        ..position = engine.length
        ..emit(VideoEventType.completed);
      await tester.pump();
      gate.complete();
      await tester.pump(_tick);

      expect(controller.value.isEnded, isTrue);
      expect(engine.calls, isNot(contains('seek:40')));
      await endVideo(tester, controller);
    });

    testWidgets('a seek after it stays paused', (tester) async {
      final controller = await playingVideo(tester);
      engine.emit(VideoEventType.completed);
      await tester.pump();

      await controller.seek(const Duration(seconds: 4));
      await tester.pump(_tick);

      expect(controller.value.isEnded, isFalse);
      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.position, const Duration(seconds: 4));
      await endVideo(tester, controller);
    });
  });

  testWidgets('a file that comes ready with no length on Windows reads as '
      'failed', (tester) async {
    await onPlatform(TargetPlatform.windows, () async {
      engine.length = Duration.zero;
      final controller = await ready(
        tester,
        source: const MediaSource.file('C:/a.mp4'),
      );

      expect(controller.value.phase, MediaPlaybackPhase.failed);
      expect(
        controller.value.failure,
        const MediaPlaybackFailure(canRetry: true),
      );
      tester.takeException();
      await endVideo(tester, controller);
    });
  });

  testWidgets('elsewhere a clip with no length is ready with no duration', (
    tester,
  ) async {
    engine.length = Duration.zero;
    final controller = await ready(tester);

    expect(controller.value.phase, MediaPlaybackPhase.ready);
    expect(controller.value.duration, isNull);
    await endVideo(tester, controller);
  });

  group('a failure', () {
    final error = PlatformException(
      code: 'VideoError',
      message: 'cannot open $clipAddress',
    );

    testWidgets('a load that fails can be tried again, and its report holds '
        'no signature', (tester) async {
      engine.loadError = error;
      final controller = await ready(tester);

      expect(controller.value.phase, MediaPlaybackPhase.failed);
      expect(
        controller.value.failure,
        const MediaPlaybackFailure(canRetry: true),
      );
      final report = '${tester.takeException()}';
      expect(report, contains('https://a.test'));
      expect(report, isNot(contains('secret')));

      engine.loadError = null;
      await controller.load();
      await tester.pump();

      expect(controller.value.phase, MediaPlaybackPhase.ready);
      expect(engine.created, 2);
      await endVideo(tester, controller);
    });

    testWidgets('a listener that loads again at once gets a new player', (
      tester,
    ) async {
      await onPlatform(TargetPlatform.windows, () async {
        engine.length = Duration.zero;
        final controller = makeVideo();
        var once = false;
        controller.addListener(() {
          final phase = controller.value.phase;
          if (once || phase != MediaPlaybackPhase.failed) return;
          once = true;
          engine.length = const Duration(seconds: 9);
          unawaited(controller.load());
        });

        await controller.load();
        await tester.pump();

        expect(controller.value.phase, MediaPlaybackPhase.ready);
        expect(engine.created, 2);
        tester.takeException();
        await endVideo(tester, controller);
      });
    });

    testWidgets('a play after it loads again and plays', (tester) async {
      engine.loadError = error;
      final controller = await ready(tester);
      tester.takeException();
      engine.loadError = null;

      await controller.play();
      await tester.pump();

      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.failure, isNull);
      expect(engine.count('play'), 1);
      await endVideo(tester, controller);
    });

    testWidgets('one during playback ends it, with a retry', (tester) async {
      final controller = await playingVideo(tester);

      engine.fail(error);
      await tester.pump();

      expect(controller.value.phase, MediaPlaybackPhase.failed);
      expect(controller.value.isPlaying, isFalse);
      expect('${tester.takeException()}', isNot(contains('secret')));
      expect(session.activations, [true, false]);
      await endVideo(tester, controller);
    });
  });

  group('a refused play in a browser', () {
    final refusal = PlatformException(
      code: 'NotAllowedError',
      message: 'play() failed',
    );
    final aborted = PlatformException(code: 'AbortError', message: 'aborted');

    testWidgets('leaves it ready and paused at its place, not failed, and a '
        'later play plays', (tester) async {
      engine.playError = refusal;
      final controller = makeVideo(isWeb: true);
      await controller.seek(const Duration(seconds: 7));

      await controller.play();
      await tester.pump();
      await tester.pump();

      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      expect(controller.value.failure, isNull);
      expect(controller.value.position, const Duration(seconds: 7));
      expect(engine.created, 2);
      expect(tester.takeException(), isNull);

      engine.playError = null;
      await controller.play();
      await tester.pump();

      expect(controller.value.isPlaying, isTrue);
      await endVideo(tester, controller);
    });

    testWidgets('a clip that is broken fails in the one load after it', (
      tester,
    ) async {
      final controller = makeVideo(isWeb: true);
      await controller.load();
      await controller.play();
      final broken = PlatformException(code: 'MEDIA_ERR_NETWORK', message: 'x');

      engine
        ..loadError = broken
        ..fail(broken);
      await tester.pump();
      await tester.pump();

      expect(controller.value.phase, MediaPlaybackPhase.failed);
      expect(
        controller.value.failure,
        const MediaPlaybackFailure(canRetry: true),
      );
      expect(engine.created, 2);
      tester.takeException();
      await endVideo(tester, controller);
    });

    testWidgets('play, pause, play during one start ends playing', (
      tester,
    ) async {
      final controller = makeVideo(isWeb: true);
      await controller.load();
      await controller.play();
      await controller.pause();
      await controller.play();

      engine.fail(aborted);
      await tester.pump();
      await tester.pump();

      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      expect(engine.created, 2);
      expect(engine.count('play'), 3);
      await endVideo(tester, controller);
    });

    testWidgets('a kept play that is refused too ends paused, with no third '
        'play', (tester) async {
      final controller = makeVideo(isWeb: true);
      await controller.load();
      await controller.play();
      await controller.pause();
      await controller.play();

      engine
        ..playError = refusal
        ..fail(aborted);
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }

      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      expect(engine.created, 3);
      await endVideo(tester, controller);
    });

    testWidgets('a newer play still waiting for its seek is kept', (
      tester,
    ) async {
      final controller = makeVideo(isWeb: true);
      await controller.load();
      await controller.play();
      await controller.pause();
      engine.seekGate = Completer();
      unawaited(controller.seek(const Duration(seconds: 3)));
      unawaited(controller.play());
      await tester.pump();

      engine.fail(aborted);
      await tester.pump();
      await tester.pump();

      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      await endVideo(tester, controller);
    });

    testWidgets('a refusal of a play after the clip had moved ends paused', (
      tester,
    ) async {
      final controller = await playingVideo(tester, isWeb: true);
      engine.position = const Duration(seconds: 3);
      await tester.pump(_tick);
      await controller.pause();
      await tester.pump();
      engine.playError = refusal;

      await controller.play();
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }

      // The clip had played on this element, so this is a failure no more
      // than the first refusal: it loads again, paused.
      expect(controller.value.isPlaying, isFalse);
      expect(engine.created, 2);
      await endVideo(tester, controller);
    });

    testWidgets('a start cut off by a pause is no failure', (tester) async {
      final controller = makeVideo(isWeb: true);
      await controller.play();
      await controller.pause();

      engine.fail(aborted);
      await tester.pump();
      await tester.pump();

      expect(controller.value.phase, MediaPlaybackPhase.ready);
      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.failure, isNull);
      await endVideo(tester, controller);
    });

    testWidgets('a replay refused while the engine seeks back is no failure', (
      tester,
    ) async {
      final controller = await playingVideo(tester, isWeb: true);
      engine.emit(VideoEventType.completed);
      await tester.pump();
      final gate = engine.seekGate = Completer();

      unawaited(controller.play());
      await tester.pump();
      engine.emit(VideoEventType.bufferingStart);
      await tester.pump();
      expect(controller.value.position, Duration.zero);
      engine.playError = refusal;
      gate.complete();
      await tester.pump();
      await tester.pump();

      expect(controller.value.phase, MediaPlaybackPhase.ready);
      expect(controller.value.failure, isNull);
      await endVideo(tester, controller);
    });

    testWidgets('a seek during a start is not the clip moving', (tester) async {
      final controller = makeVideo(isWeb: true);
      await controller.load();
      await controller.play();
      await controller.seek(const Duration(seconds: 20));
      await tester.pump(_tick);

      engine.fail(refusal);
      await tester.pump();
      await tester.pump();

      expect(controller.value.phase, MediaPlaybackPhase.ready);
      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.position, const Duration(seconds: 20));
      await endVideo(tester, controller);
    });

    testWidgets('an error after the clip moved on is a failure', (
      tester,
    ) async {
      final controller = await playingVideo(tester, isWeb: true);
      engine.position = const Duration(seconds: 3);
      await tester.pump(_tick);
      await controller.pause();

      engine.fail(PlatformException(code: 'MEDIA_ERR_NETWORK', message: 'x'));
      await tester.pump();

      expect(controller.value.phase, MediaPlaybackPhase.failed);
      tester.takeException();
      await endVideo(tester, controller);
    });
  });

  group('a pause the browser makes by itself', () {
    const settled = Duration(milliseconds: 300);

    Future<VideoFileController> moving(WidgetTester tester) async {
      final controller = await playingVideo(tester, isWeb: true);
      engine.position = const Duration(seconds: 5);
      await tester.pump(_tick);
      return controller;
    }

    void stop() =>
        engine.emit(VideoEventType.isPlayingStateUpdate, isPlaying: false);

    testWidgets('pauses it and lets the screen go', (tester) async {
      final controller = await moving(tester);

      stop();
      await tester.pump(settled);

      expect(controller.value.isPlaying, isFalse);
      expect(lock.isOn, isFalse);
      await endVideo(tester, controller);
    });

    testWidgets('one just before an end is no pause, also while the engine '
        'still seeks to the end', (tester) async {
      final controller = await moving(tester);
      final gate = engine.seekGate = Completer();

      stop();
      engine.emit(VideoEventType.completed);
      await tester.pump(settled);
      gate.complete();
      await tester.pump(_tick);

      expect(controller.value.isEnded, isTrue);
      await endVideo(tester, controller);
    });

    // A browser pauses a video element that leaves the page, as one does on
    // its way into and out of full screen.
    group('of a view that moved', () {
      /// Puts the view on the page anew, as a move to another place does.
      Future<void> arrive(
        WidgetTester tester,
        VideoFileController controller, [
        int place = 0,
      ]) => tester.pumpWidget(
        KeyedSubtree(
          key: ValueKey(place),
          child: Builder(builder: controller.buildView),
        ),
      );

      Future<VideoFileController> moved(WidgetTester tester) async {
        final controller = await moving(tester);
        await arrive(tester, controller);
        engine.calls.clear();
        return controller;
      }

      testWidgets('plays on', (tester) async {
        final controller = await moved(tester);
        await tester.pump(const Duration(milliseconds: 400));

        stop();
        await tester.pump(settled);

        expect(controller.value.isPlaying, isTrue);
        expect(engine.calls, contains('play'));
        await endVideo(tester, controller);
      });

      testWidgets('a stop long after the move pauses it', (tester) async {
        final controller = await moved(tester);
        await tester.pump(const Duration(milliseconds: 700));

        stop();
        await tester.pump(settled);

        expect(controller.value.isPlaying, isFalse);
        expect(engine.calls, isNot(contains('play')));
        await endVideo(tester, controller);
      });

      testWidgets('plays on at a later move too, as out of full screen', (
        tester,
      ) async {
        final controller = await moved(tester);
        await tester.pump(const Duration(seconds: 2));
        await arrive(tester, controller, 1);

        stop();
        await tester.pump(settled);

        expect(controller.value.isPlaying, isTrue);
        await endVideo(tester, controller);
      });

      testWidgets('counts its time from the drawn frame', (tester) async {
        final controller = await moving(tester);
        // A frame that takes long to build, after the view came into it.
        await tester.pumpWidget(
          Column(
            textDirection: TextDirection.ltr,
            children: [
              Expanded(child: Builder(builder: controller.buildView)),
              Builder(
                builder: (context) {
                  (tester.binding as AutomatedTestWidgetsFlutterBinding)
                      .elapseBlocking(const Duration(milliseconds: 600));
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        );
        await tester.pump(const Duration(milliseconds: 1));

        stop();
        await tester.pump(settled);

        expect(controller.value.isPlaying, isTrue);
        await endVideo(tester, controller);
      });

      for (final (name, start, end)
          in <
            (
              String,
              void Function(VideoFileController),
              void Function(Completer<void>),
            )
          >[
            (
              'a buffering',
              (_) => engine.emit(VideoEventType.bufferingStart),
              (_) => engine.emit(VideoEventType.bufferingEnd),
            ),
            (
              'a seek',
              (c) => unawaited(c.seek(const Duration(seconds: 20))),
              (gate) => gate.complete(),
            ),
          ]) {
        testWidgets('plays on also where $name holds the answer for long', (
          tester,
        ) async {
          final controller = await moved(tester);
          final gate = engine.seekGate = Completer();
          start(controller);
          await tester.pump();
          stop();
          await tester.pump(const Duration(seconds: 1));
          engine.calls.clear();

          end(gate);
          await tester.pump(settled);

          expect(controller.value.isPlaying, isTrue);
          expect(engine.calls, contains('play'));
          await endVideo(tester, controller);
        });
      }

      testWidgets('that the app paused meanwhile stays paused', (tester) async {
        final controller = await moved(tester);
        stop();
        await tester.pump();
        await controller.pause();
        engine.calls.clear();

        await tester.pump(settled);

        expect(controller.value.isPlaying, isFalse);
        expect(engine.calls, isNot(contains('play')));
        // No start waits for an answer, so a later error is a failure.
        engine.fail(PlatformException(code: 'MEDIA_ERR_NETWORK', message: 'x'));
        await tester.pump();
        expect(controller.value.phase, MediaPlaybackPhase.failed);
        tester.takeException();
        await endVideo(tester, controller);
      });

      testWidgets('and left the page with no new one starts nothing', (
        tester,
      ) async {
        final controller = await moved(tester);
        await tester.pumpWidget(const SizedBox.shrink());

        stop();
        await tester.pump(settled);

        expect(controller.value.isPlaying, isFalse);
        expect(engine.calls, isNot(contains('play')));
        await endVideo(tester, controller);
      });

      testWidgets('whose play the browser refuses is left ready and paused', (
        tester,
      ) async {
        final controller = await moved(tester);
        engine.playError = PlatformException(
          code: 'NotAllowedError',
          message: 'no',
        );

        stop();
        await tester.pump(settled);
        await tester.pump();
        await tester.pump();

        expect(controller.value.phase, MediaPlaybackPhase.ready);
        expect(controller.value.isPlaying, isFalse);
        expect(controller.value.failure, isNull);
        await endVideo(tester, controller);
      });

      testWidgets('plays on in a view that took another controller', (
        tester,
      ) async {
        final first = await moved(tester);
        await tester.pump(const Duration(seconds: 2));
        final second = await moving(tester);
        // The same place on the page, now with the second clip.
        await arrive(tester, second);
        engine.calls.clear();

        stop();
        await tester.pump(settled);

        expect(second.value.isPlaying, isTrue);
        expect(engine.calls, contains('play'));
        await endVideo(tester, first, second);
      });

      testWidgets('asks once, and not again while the engine is silent', (
        tester,
      ) async {
        final controller = await moved(tester);
        stop();
        await tester.pump(settled);
        engine.position = const Duration(seconds: 6);
        await tester.pump(_tick);
        await tester.pump(settled);
        await tester.pump(_tick);
        await tester.pump(settled);

        expect(engine.calls.where((call) => call == 'play'), hasLength(1));
        await endVideo(tester, controller);
      });
    });

    for (final (name, start) in <(String, void Function(VideoFileController))>[
      (
        'a seek',
        (c) {
          engine.seekGate = Completer();
          unawaited(c.seek(const Duration(seconds: 20)));
        },
      ),
      ('a buffering', (_) => engine.emit(VideoEventType.bufferingStart)),
    ]) {
      testWidgets('the one of $name is no pause', (tester) async {
        final controller = await moving(tester);

        start(controller);
        await tester.pump();
        stop();
        await tester.pump(settled);

        expect(controller.value.isPlaying, isTrue);
        await endVideo(tester, controller);
      });
    }

    testWidgets('one that plays again at once is no pause', (tester) async {
      final controller = await moving(tester);

      stop();
      await tester.pump();
      engine.emit(VideoEventType.isPlayingStateUpdate, isPlaying: true);
      await tester.pump(settled);

      expect(controller.value.isPlaying, isTrue);
      await endVideo(tester, controller);
    });

    for (final (name, start, end)
        in <(String, void Function(), void Function())>[
          (
            'a buffering',
            () => engine.emit(VideoEventType.bufferingStart),
            () => engine.emit(VideoEventType.bufferingEnd),
          ),
        ]) {
      testWidgets('one during $name is taken once that ends', (tester) async {
        final controller = await moving(tester);
        start();
        await tester.pump();
        stop();
        await tester.pump(settled);

        end();
        await tester.pump(settled);

        expect(controller.value.isPlaying, isFalse);
        expect(lock.isOn, isFalse);
        await endVideo(tester, controller);
      });
    }

    testWidgets('one during a seek is taken once that ends', (tester) async {
      final controller = await moving(tester);
      final gate = engine.seekGate = Completer();
      unawaited(controller.seek(const Duration(seconds: 20)));
      await tester.pump();
      stop();
      await tester.pump(settled);

      gate.complete();
      await tester.pump(settled);

      expect(controller.value.isPlaying, isFalse);
      expect(lock.isOn, isFalse);
      await endVideo(tester, controller);
    });

    testWidgets('a buffering that starts while the check waits holds it off', (
      tester,
    ) async {
      final controller = await moving(tester);
      stop();
      await tester.pump();
      engine.emit(VideoEventType.bufferingStart);
      await tester.pump(settled);

      expect(controller.value.isPlaying, isTrue);
      await endVideo(tester, controller);
    });

    testWidgets('a stop before a new play does not pause that play', (
      tester,
    ) async {
      final controller = await moving(tester);
      stop();
      await tester.pump();
      await controller.pause();
      final gate = session.activeGate = Completer();
      unawaited(controller.play());
      await tester.pump(settled);

      expect(controller.value.isPlaying, isTrue);
      gate.complete();
      await endVideo(tester, controller);
    });

    testWidgets('a dispose leaves no check behind', (tester) async {
      final controller = await moving(tester);

      stop();
      await tester.pump();
      await endVideo(tester, controller);
      // A timer still pending fails the test by itself.
    });

    testWidgets('off the web an unasked stop changes nothing', (tester) async {
      final controller = await playingVideo(tester);

      stop();
      await tester.pump(settled);

      expect(controller.value.isPlaying, isTrue);
      await endVideo(tester, controller);
    });
  });

  group('commands kept before the load', () {
    testWidgets('reach the engine before it plays', (tester) async {
      final controller = makeVideo();
      await controller.seek(const Duration(seconds: 12));
      await controller.setVolume(0.4);
      await controller.setMuted(true);
      await controller.setSpeed(2);

      await controller.play();
      await tester.pump();

      final calls = engine.calls;
      final played = calls.indexOf('play');
      // The engine takes a speed at the play itself, never the normal one.
      expect(calls.firstWhere((c) => c.startsWith('rate')), 'rate:2.0');
      expect(calls.indexOf('volume:0.0'), lessThan(played));
      expect(calls.indexOf('seek:12'), inExclusiveRange(-1, played));
      expect(calls, contains('rate:2.0'));
      expect(calls, isNot(contains('volume:1.0')));
      await endVideo(tester, controller);
    });

    testWidgets('a kept seek past the end stops at the end', (tester) async {
      final controller = makeVideo();
      await controller.seek(const Duration(minutes: 5));

      await controller.load();
      await tester.pump();

      expect(controller.value.position, engine.length);
      await endVideo(tester, controller);
    });
  });

  group('seek and volume', () {
    testWidgets('older positions are ignored while a seek is under way', (
      tester,
    ) async {
      final controller = await playingVideo(tester);
      final gate = engine.seekGate = Completer();
      unawaited(controller.seek(const Duration(seconds: 30)));

      engine.position = const Duration(seconds: 2);
      await tester.pump(_tick);

      expect(controller.value.position, const Duration(seconds: 30));
      gate.complete();
      await endVideo(tester, controller);
    });

    testWidgets('a seek shows its position at once, and a newer one wins', (
      tester,
    ) async {
      final controller = await playingVideo(tester);
      engine.position = const Duration(seconds: 2);

      final first = controller.seek(const Duration(seconds: 30));
      final second = controller.seek(const Duration(seconds: 40));
      expect(controller.value.position, const Duration(seconds: 40));
      await first;
      await second;
      await tester.pump(_tick);

      expect(engine.position, const Duration(seconds: 40));
      expect(controller.value.position, const Duration(seconds: 40));
      await endVideo(tester, controller);
    });

    testWidgets('a seek is held within the clip', (tester) async {
      final controller = await ready(tester);

      await controller.seek(const Duration(seconds: -3));
      expect(controller.value.position, Duration.zero);
      await controller.seek(const Duration(minutes: 9));
      expect(controller.value.position, engine.length);
      await endVideo(tester, controller);
    });

    testWidgets('a volume and a mute show at once and reach the engine', (
      tester,
    ) async {
      final controller = await ready(tester);

      await controller.setVolume(3);
      expect(controller.value.volume, 1);
      await controller.setVolume(0.3);
      await controller.setMuted(true);
      await controller.setMuted(false);

      expect(
        engine.calls
            .where((c) => c.startsWith('volume'))
            .toList()
            .reversed
            .take(3)
            .toList()
            .reversed,
        ['volume:0.3', 'volume:0.0', 'volume:0.3'],
      );
      await endVideo(tester, controller);
    });

    testWidgets('a seek the engine refuses ends with no throw', (tester) async {
      final controller = await ready(tester);
      engine.seekError = Exception('no $clipAddress');

      await controller.seek(const Duration(seconds: 3));

      expect('${tester.takeException()}', isNot(contains('secret')));
      await endVideo(tester, controller);
    });

    for (final canSet in [true, false]) {
      testWidgets('on the web canSetVolume is $canSet before ready', (
        tester,
      ) async {
        final controller = makeVideo(isWeb: true)
          ..checkWebVolume = () async => canSet;
        bool? seen;
        controller.addListener(() {
          if (controller.value.phase == MediaPlaybackPhase.ready) {
            seen ??= controller.canSetVolume;
          }
        });

        await controller.load();

        expect(seen, canSet);
        await endVideo(tester, controller);
      });
    }
  });

  group("the engine's options", () {
    testWidgets('it plays on behind, so the package pauses it itself', (
      tester,
    ) async {
      final controller = await ready(tester);

      expect(engine.options.allowBackgroundPlayback, isTrue);
      expect(engine.options.mixWithOthers, isTrue);
      await endVideo(tester, controller);
    });

    testWidgets('off Android the engine keeps its own audio mixing', (
      tester,
    ) async {
      await onPlatform(TargetPlatform.iOS, () async {
        final controller = await ready(tester);

        expect(engine.options.mixWithOthers, isFalse);
        await endVideo(tester, controller);
      });
    });
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets(
      'the background pauses it on $platform and nothing starts it on return',
      (tester) async {
        await onPlatform(platform, () async {
          final controller = await playingVideo(tester);
          engine.calls.clear();

          await leaveAndReturn(tester);
          // iOS starts the picture again by itself on return.
          engine.emit(VideoEventType.isPlayingStateUpdate, isPlaying: true);
          await tester.pump();

          expect(controller.value.isPlaying, isFalse);
          expect(engine.count('play'), 0);
          expect(engine.count('pause'), 2);
          await endVideo(tester, controller);
        });
      },
    );
  }

  testWidgets('on macOS it plays on', (tester) async {
    await onPlatform(TargetPlatform.macOS, () async {
      final controller = await playingVideo(tester);

      await leaveAndReturn(tester);

      expect(controller.value.isPlaying, isTrue);
      await endVideo(tester, controller);
    });
  });

  group('interruptions', () {
    for (final (name, interrupt) in <(String, void Function(FakeAudioSession))>[
      ('a call or another sound', (s) => s.interrupt()),
      ('a duck', (s) => s.interrupt(type: AudioInterruptionType.duck)),
      ('headphones that go', (s) => s.noisy.add(null)),
    ]) {
      testWidgets('$name pauses it and nothing resumes it', (tester) async {
        final controller = await playingVideo(tester);
        engine.calls.clear();

        interrupt(session);
        await tester.pump();
        session.interrupt(begin: false);
        engine.emit(VideoEventType.isPlayingStateUpdate, isPlaying: true);
        await tester.pump();

        expect(controller.value.isPlaying, isFalse);
        expect(engine.count('play'), 0);
        expect(engine.count('pause'), 2);
        await endVideo(tester, controller);
      });
    }

    testWidgets('a refused audio focus leaves it paused', (tester) async {
      session.grants = false;
      final controller = makeVideo();

      await controller.play();
      await tester.pump();

      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      expect(engine.count('play'), 0);
      await endVideo(tester, controller);
    });

    testWidgets('a load after a failure tries a failed session setup again', (
      tester,
    ) async {
      session.configureError = Exception('busy');
      final controller = await playingVideo(tester);
      tester.takeException();
      session.configureError = null;
      engine.fail(PlatformException(code: 'e', message: 'bad'));
      await tester.pump();
      tester.takeException();

      await controller.play();
      await tester.pump();
      session.interrupt();
      await tester.pump();

      expect(controller.value.isPlaying, isFalse);
      await endVideo(tester, controller);
    });

    testWidgets('each play tries a failed session setup again', (tester) async {
      session.configureError = Exception('busy');
      final controller = await playingVideo(tester);
      expect('${tester.takeException()}', contains('busy'));
      session.configureError = null;
      await controller.pause();

      await controller.play();
      await tester.pump();
      session.interrupt();
      await tester.pump();

      expect(controller.value.isPlaying, isFalse);
      await endVideo(tester, controller);
    });
  });

  testWidgets('a start of one player pauses the other', (tester) async {
    final first = await playingVideo(tester);
    final second = await playingVideo(tester);

    expect(first.value.isPlaying, isFalse);
    expect(second.value.isPlaying, isTrue);
    await endVideo(tester, first, second);
  });

  testWidgets('a pause by a listener of its own play holds', (tester) async {
    final controller = await ready(tester);
    var once = false;
    controller.addListener(() {
      if (once || !controller.value.isPlaying) return;
      once = true;
      unawaited(controller.pause());
    });

    await controller.play();
    await tester.pump();

    expect(engine.count('play'), 0);
    expect(controller.value.isPlaying, isFalse);
    await endVideo(tester, controller);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    testWidgets('a seek and a play after the end wait for the seek on '
        '$platform', (tester) async {
      await onPlatform(platform, () async {
        final controller = await playingVideo(tester);
        engine.emit(VideoEventType.completed);
        await tester.pump();
        engine.calls.clear();
        final gate = engine.seekGate = Completer();

        unawaited(controller.seek(const Duration(seconds: 30)));
        unawaited(controller.play());
        await tester.pump();
        expect(engine.count('play'), 0);
        gate.complete();
        await tester.pump(_tick);

        expect(engine.calls, containsAllInOrder(['seek:30', 'play']));
        expect(engine.calls, isNot(contains('seek:0')));
        expect(controller.value.position, const Duration(seconds: 30));
        await endVideo(tester, controller);
      });
    });
  }

  testWidgets('a pause while a play waits for its seek starts nothing', (
    tester,
  ) async {
    final controller = await ready(tester);
    final gate = engine.seekGate = Completer();
    unawaited(controller.seek(const Duration(seconds: 3)));
    unawaited(controller.play());
    await tester.pump();

    await controller.pause();
    engine.calls.clear();
    gate.complete();
    await tester.pump();

    expect(engine.calls, isEmpty);
    await endVideo(tester, controller);
  });

  testWidgets('on Windows an asset of a package goes by its whole key', (
    tester,
  ) async {
    await onPlatform(TargetPlatform.windows, () async {
      final own = await ready(
        tester,
        source: const MediaSource.asset('video/a.mp4'),
      );
      final packaged = await ready(
        tester,
        source: const MediaSource.asset('video/b.mp4', package: 'kit'),
      );

      final [first, second] = [for (final c in engine.creations) c.dataSource];
      expect((first.asset, first.package), ('video/a.mp4', null));
      expect(
        (second.asset, second.package),
        ('packages/kit/video/b.mp4', null),
      );
      await endVideo(tester, own, packaged);
    });
  });

  group('what a controller lets go', () {
    testWidgets('a dispose gives the audio back and stops listening, after the '
        'engine is silent', (tester) async {
      session.log = engine.calls;
      final controller = await playingVideo(tester);
      engine.calls.clear();

      await endVideo(tester, controller);

      expect(engine.calls, containsAllInOrder(['pause', 'active:false']));
      expect(session.interruptions.hasListener, isFalse);
      expect(session.noisy.hasListener, isFalse);
    });

    testWidgets('a dispose stops watching the background', (tester) async {
      final before = PhoneBackground.watching;
      final controller = await ready(tester);
      expect(PhoneBackground.watching, before + 1);

      await endVideo(tester, controller);

      expect(PhoneBackground.watching, before);
    });

    testWidgets('a paused player and a refused one do not hold the audio', (
      tester,
    ) async {
      session.grants = false;
      final refused = makeVideo();
      await refused.play();
      await tester.pump();
      session.grants = true;
      final paused = await playingVideo(tester);
      await paused.pause();

      final last = await playingVideo(tester);
      engine.emit(VideoEventType.completed);
      await tester.pump();

      expect(session.activations.last, isFalse);
      await endVideo(tester, refused, paused);
      await endVideo(tester, last);
    });

    testWidgets('a play the engine throws at is paused', (tester) async {
      final controller = await ready(tester);
      final gate = engine.playGate = Completer();
      unawaited(controller.play());
      await tester.pump();

      gate.completeError(Exception('no'));
      await tester.pump();

      expect(controller.value.isPlaying, isFalse);
      expect(session.activations.last, isFalse);
      tester.takeException();
      await endVideo(tester, controller);
    });

    testWidgets('a pause while the focus is asked for starts nothing', (
      tester,
    ) async {
      final controller = await ready(tester);
      final gate = session.activeGate = Completer();
      unawaited(controller.play());
      await tester.pump();

      await controller.pause();
      engine.calls.clear();
      gate.complete();
      await tester.pump();

      expect(engine.calls, isEmpty);
      await endVideo(tester, controller);
    });

    testWidgets('a seek during a pause is not overwritten by the late place', (
      tester,
    ) async {
      final controller = await playingVideo(tester);
      final gate = engine.pauseGate = Completer();
      final paused = controller.pause();
      await controller.seek(const Duration(seconds: 30));
      engine.position = const Duration(seconds: 5);

      gate.complete();
      await paused;

      expect(controller.value.position, const Duration(seconds: 30));
      await endVideo(tester, controller);
    });

    testWidgets('a play during a pause is not overwritten by the late place', (
      tester,
    ) async {
      final controller = await playingVideo(tester);
      final gate = engine.pauseGate = Completer();
      final paused = controller.pause();
      unawaited(controller.play());
      await tester.pump();
      engine.position = const Duration(seconds: 5);

      gate.complete();
      await paused;

      expect(controller.value.position, Duration.zero);
      await endVideo(tester, controller);
    });

    testWidgets('a seek the engine never answers holds no later player', (
      tester,
    ) async {
      final controller = await playingVideo(tester);
      engine.seekGate = Completer();
      unawaited(controller.seek(const Duration(seconds: 3)));
      await tester.pump();
      engine.fail(PlatformException(code: 'e', message: 'bad'));
      await tester.pump();
      tester.takeException();
      await controller.load();
      engine.calls.clear();

      await controller.seek(const Duration(seconds: 10));

      expect(engine.calls, contains('seek:10'));
      await endVideo(tester, controller);
    });

    testWidgets('a load that errs after the dispose reports nothing', (
      tester,
    ) async {
      final volume = Completer<bool>();
      final controller = makeVideo(isWeb: true)
        ..checkWebVolume = () => volume.future;
      unawaited(controller.load());
      await tester.pump();

      controller.dispose();
      volume.completeError(Exception('late'));
      await tester.pump();

      expect(tester.takeException(), isNull);
      await endVideo(tester);
    });

    for (final (name, hold, command)
        in <
          (String, void Function(), Future<void> Function(VideoFileController))
        >[
          (
            'seek',
            () => engine.seekGate = Completer(),
            (c) => c.seek(const Duration(seconds: 3)),
          ),
          ('pause', () => engine.pauseGate = Completer(), (c) => c.pause()),
        ]) {
      testWidgets('a $name the engine never answers ends at a dispose', (
        tester,
      ) async {
        final controller = await playingVideo(tester);
        hold();
        var hasEnded = false;
        unawaited(command(controller).then((_) => hasEnded = true));
        await tester.pump();

        await endVideo(tester, controller);

        expect(hasEnded, isTrue);
      });
    }

    testWidgets('a Windows file with no length is reported to a debug build', (
      tester,
    ) async {
      await onPlatform(TargetPlatform.windows, () async {
        engine.length = Duration.zero;
        final controller = await ready(tester);

        expect('${tester.takeException()}', contains('https://a.test'));
        await endVideo(tester, controller);
      });
    });
  });

  // A live stream, or a file that states no length.
  for (final length in [
    Duration.zero,
    // As the Apple and Android engines send for one; it overflows to 1 ms.
    const Duration(milliseconds: -0x7FFFFFFFFFFFFFFF),
    // As a browser's engine sends for one.
    const Duration(milliseconds: -9007199254740990),
  ]) {
    group('a clip with the length $length', () {
      setUp(() => engine.length = length);

      Future<VideoFileController> moved(
        WidgetTester tester, {
        bool isWeb = false,
      }) async {
        final controller = await playingVideo(tester, isWeb: isWeb);
        engine.position = const Duration(seconds: 2);
        await tester.pump(_tick);
        await tester.pump(_tick);
        return controller;
      }

      testWidgets('plays on with no length and a place that moves', (
        tester,
      ) async {
        final controller = await moved(tester);

        expect(controller.value.duration, isNull);
        expect(controller.value.isEnded, isFalse);
        expect(controller.value.isPlaying, isTrue);
        expect(controller.value.position, const Duration(seconds: 2));
        engine.position = const Duration(seconds: 3);
        await tester.pump(_tick);
        expect(controller.value.position, const Duration(seconds: 3));
        await endVideo(tester, controller);
      });

      testWidgets('a resume never shows another place', (tester) async {
        final controller = await moved(tester);
        await controller.pause();
        final places = <Duration>{};
        controller.addListener(() => places.add(controller.value.position));

        await controller.play();
        await tester.pump(_tick);

        expect(places, {const Duration(seconds: 2)});
        await endVideo(tester, controller);
      });

      testWidgets('a pause keeps the place, and a play goes on from it', (
        tester,
      ) async {
        final controller = await moved(tester);
        engine.position = const Duration(seconds: 4);

        await controller.pause();
        await tester.pump(const Duration(seconds: 1));
        expect(controller.value.position, const Duration(seconds: 4));
        engine.calls.clear();
        await controller.play();
        await tester.pump(_tick);

        expect(controller.value.isPlaying, isTrue);
        expect(engine.calls.where((c) => c.startsWith('seek')), isEmpty);
        expect(controller.value.position, const Duration(seconds: 4));
        await endVideo(tester, controller);
      });

      testWidgets("the engine's completion ends it, and a replay loads it "
          'again', (tester) async {
        final controller = await moved(tester);

        engine.emit(VideoEventType.completed);
        await tester.pump();
        await tester.pump();

        expect(controller.value.isEnded, isTrue);
        expect(controller.value.isPlaying, isFalse);
        expect(controller.value.position, const Duration(seconds: 2));
        engine.position = Duration.zero;
        await controller.play();
        await tester.pump(_tick);

        expect(controller.value.isPlaying, isTrue);
        expect(controller.value.isEnded, isFalse);
        expect(controller.value.position, Duration.zero);
        expect(engine.created, 2);
        await endVideo(tester, controller);
      });

      testWidgets('a seek changes nothing', (tester) async {
        final controller = await moved(tester);
        engine.calls.clear();

        await controller.seek(const Duration(seconds: 30));

        expect(controller.value.position, const Duration(seconds: 2));
        expect(engine.calls, isEmpty);
        await endVideo(tester, controller);
      });

      testWidgets("a browser's own pause pauses it", (tester) async {
        final controller = await moved(tester, isWeb: true);

        engine.emit(VideoEventType.isPlayingStateUpdate, isPlaying: false);
        await tester.pump(const Duration(milliseconds: 300));

        expect(controller.value.isPlaying, isFalse);
        await endVideo(tester, controller);
      });

      testWidgets('a refusal before it moves is a reload, paused', (
        tester,
      ) async {
        engine.playError = PlatformException(
          code: 'NotAllowedError',
          message: 'no',
        );
        final controller = makeVideo(isWeb: true);

        await controller.play();
        await tester.pump();
        await tester.pump();

        expect(controller.value.phase, MediaPlaybackPhase.ready);
        expect(controller.value.isPlaying, isFalse);
        await endVideo(tester, controller);
      });
    });
  }

  const noLengths = [Duration.zero, Duration(milliseconds: -922337203685)];

  for (final length in [const Duration(seconds: 51), ...noLengths]) {
    testWidgets('an old player whose completion still waits does not end the '
        'new one, with the length $length', (tester) async {
      engine.length = length;
      final controller = await playingVideo(tester);
      engine.position = const Duration(seconds: 5);
      await tester.pump(_tick);
      final gate = engine.pauseGate = Completer();
      engine.emit(VideoEventType.completed);
      await tester.pump();
      engine.fail(PlatformException(code: 'e', message: 'bad'));
      await tester.pump();
      tester.takeException();
      await controller.play();
      await tester.pump(_tick);

      gate.complete();
      await tester.pump(_tick);

      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.isEnded, isFalse);
      await endVideo(tester, controller);
    });
  }

  for (final length in noLengths) {
    testWidgets('with the length $length, a pause between the completion and '
        "the package's seek keeps the end", (tester) async {
      engine.length = length;
      final controller = await playingVideo(tester);
      final gate = engine.pauseGate = Completer();
      engine.emit(VideoEventType.completed);
      await tester.pump();
      unawaited(controller.pause());
      await tester.pump();
      gate.complete();
      await tester.pump(_tick);

      expect(controller.value.isEnded, isTrue);
      await controller.play();
      await tester.pump(_tick);

      expect(controller.value.isPlaying, isTrue);
      expect(engine.created, 2);
      await endVideo(tester, controller);
    });

    testWidgets(
      'with the length $length, a play of a clip that completed after '
      'a pause loads it again',
      (tester) async {
        engine.length = length;
        final controller = await playingVideo(tester);
        await controller.pause();
        engine.emit(VideoEventType.completed);
        await tester.pump(_tick);

        await controller.play();
        await tester.pump(_tick);

        expect(controller.value.isPlaying, isTrue);
        expect(engine.created, 2);
        await endVideo(tester, controller);
      },
    );
  }

  testWidgets(
    "a clip is not over until the engine's own seek to its end lands",
    (tester) async {
      final controller = await playingVideo(tester);
      final gate = engine.pauseGate = Completer();

      engine.emit(VideoEventType.completed);
      await tester.pump();
      expect(controller.value.isEnded, isFalse);
      gate.complete();
      await tester.pump(_tick);

      expect(controller.value.isEnded, isTrue);
      await endVideo(tester, controller);
    },
  );

  testWidgets('an ended clip with no length loads again, though a late playing '
      'cleared its completion', (tester) async {
    engine.length = Duration.zero;
    final controller = await playingVideo(tester);
    engine.emit(VideoEventType.completed);
    await tester.pump();
    // iOS starts a picture again by itself on return to the app.
    engine.emit(VideoEventType.isPlayingStateUpdate, isPlaying: true);
    await tester.pump();

    await controller.play();
    await tester.pump(_tick);

    expect(controller.value.isPlaying, isTrue);
    expect(engine.created, 2);
    await endVideo(tester, controller);
  });
}
