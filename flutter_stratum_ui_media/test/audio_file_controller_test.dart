import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_stratum_ui_media/src/asset_cache.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_audio_platform.dart';

final Uri _url = Uri.parse('https://a.test/clip.mp3');

/// Records the asset key asked for and answers a path with no file work.
class _FakeAssets extends AudioCache {
  new() : super(prefix: '');

  final List<String> asked = [];

  @override
  Future<String> loadPath(String fileName) async {
    asked.add(fileName);
    return '/cache/$fileName';
  }
}

void main() {
  late FakeAudioPlatform engine;
  late FakeAudioSession session;

  setUp(() => (:engine, :session) = installFakes());

  AudioFileController make([MediaSource? source]) =>
      AudioFileController(source ?? MediaSource.network(_url));

  /// Ends a test's controller, so that no frame callback is left behind.
  Future<void> end(WidgetTester tester, AudioFileController controller) async {
    controller.dispose();
    await tester.pump();
  }

  Future<AudioFileController> ready(WidgetTester tester) async {
    final controller = make();
    await controller.load();
    return controller;
  }

  group('opening', () {
    testWidgets('making a controller creates no player', (tester) async {
      final controller = make();
      await tester.pump();

      expect(engine.created, 0);
      expect(controller.value.phase, MediaPlaybackPhase.idle);

      await controller.load();

      expect(engine.created, 1);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      await end(tester, controller);
    });

    testWidgets('two quick plays before the load ends open one player', (
      tester,
    ) async {
      engine.sourceGate = Completer();
      final controller = make();

      unawaited(controller.play());
      unawaited(controller.play());
      await tester.pump();

      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.phase, MediaPlaybackPhase.loading);

      engine.sourceGate!.complete();
      await tester.pump();

      expect(engine.created, 1);
      expect(engine.count('resume'), 1);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      expect(controller.value.isPlaying, isTrue);
      await end(tester, controller);
    });

    testWidgets('a load or a play during a load opens no second player', (
      tester,
    ) async {
      engine.sourceGate = Completer();
      final controller = make();

      unawaited(controller.load());
      unawaited(controller.load());
      unawaited(controller.play());
      await tester.pump();
      engine.sourceGate!.complete();
      await tester.pump();

      expect(engine.created, 1);
      expect(engine.count('resume'), 1);
      await end(tester, controller);
    });

    testWidgets('a pause during the load leaves no late start', (tester) async {
      engine.sourceGate = Completer();
      final controller = make();
      unawaited(controller.play());
      await tester.pump();

      await controller.pause();
      engine.sourceGate!.complete();
      await tester.pump();

      expect(engine.count('resume'), 0);
      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      await end(tester, controller);
    });

    testWidgets('a dispose during a load leaves no player behind', (
      tester,
    ) async {
      engine.sourceGate = Completer();
      final controller = make();
      final played = controller.play();
      await tester.pump();

      controller.dispose();
      engine.sourceGate!.complete();
      await tester.pump();
      await played;
      await closePlayers(tester);

      expect(engine.created, 1);
      expect(engine.disposed, 1);
      expect(engine.count('resume'), 0);
    });

    testWidgets('a command after dispose does nothing', (tester) async {
      await onPlatform(TargetPlatform.iOS, () async {
        final controller = make()..dispose();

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
  });

  group('each kind of source reaches the engine', () {
    testWidgets('a web address', (tester) async {
      final controller = await ready(tester);

      expect(engine.calls, contains('setSourceUrl:remote'));
      expect(engine.source, _url.toString());
      await end(tester, controller);
    });

    testWidgets('a file', (tester) async {
      final controller = make(const MediaSource.file('/a/clip.mp3'));
      await controller.load();

      expect(engine.calls, contains('setSourceUrl:local'));
      expect(engine.source, '/a/clip.mp3');
      await end(tester, controller);
    });

    testWidgets('an asset, of the app or of a package', (tester) async {
      final assets = _FakeAssets();
      assetCache = assets;
      final own = make(const MediaSource.asset('audio/a.mp3'));
      final packaged = make(
        const MediaSource.asset('audio/b.mp3', package: 'kit'),
      );

      await own.load();
      await packaged.load();

      expect(assets.asked, ['audio/a.mp3', 'packages/kit/audio/b.mp3']);
      expect(engine.source, '/cache/packages/kit/audio/b.mp3');
      await end(tester, own);
      await end(tester, packaged);
    });

    testWidgets('bytes', (tester) async {
      final controller = make(
        MediaSource.bytes(Uint8List(3), mimeType: 'audio/mpeg'),
      );
      await controller.load();

      expect(engine.calls, contains('setSourceBytes'));
      expect(engine.source, '3 audio/mpeg');
      await end(tester, controller);
    });
  });

  group('a source the engine cannot take', () {
    testWidgets(
      'request headers fail with no retry, and a debug build reports why',
      (tester) async {
        final controller = make(
          MediaSource.network(_url, headers: const {'Authorization': 'secret'}),
        );

        await controller.load();

        expect(controller.value.phase, MediaPlaybackPhase.failed);
        expect(
          controller.value.failure,
          const MediaPlaybackFailure(canRetry: false),
        );
        expect(engine.created, 0);
        final reason = '${tester.takeException()}';
        expect(reason, contains('headers'));
        expect(reason, isNot(contains('secret')));
        await end(tester, controller);
      },
    );

    testWidgets('a path on the web fails the same way', (tester) async {
      final controller = make(const MediaSource.file('/a/clip.mp3'))
        ..isWeb = true;

      await controller.play();

      expect(controller.value.isPlaying, isFalse);
      expect(
        controller.value.failure,
        const MediaPlaybackFailure(canRetry: false),
      );
      expect(engine.created, 0);
      expect('${tester.takeException()}', contains('path'));
      await end(tester, controller);
    });

    testWidgets('a broken source fails with a retry, and another load tries '
        'again', (tester) async {
      engine.sourceError = PlatformException(code: 'DarwinAudioError');
      final controller = make();

      await controller.play();
      await tester.pump();
      // A web address: a debug build reports why.
      expect(tester.takeException(), isNotNull);

      expect(controller.value.phase, MediaPlaybackPhase.failed);
      expect(controller.value.isPlaying, isFalse);
      expect(
        controller.value.failure,
        const MediaPlaybackFailure(canRetry: true),
      );
      await closePlayers(tester);
      expect(engine.disposed, 1);

      engine.sourceError = null;
      await controller.load();

      expect(engine.created, 2);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      expect(controller.value.failure, isNull);
      await end(tester, controller);
    });

    testWidgets('an engine error during playback fails with a retry', (
      tester,
    ) async {
      final controller = await ready(tester);
      await controller.play();

      engine.fail(PlatformException(code: 'WebAudioError'));
      await tester.pump();
      // A web address: a debug build reports why.
      expect(tester.takeException(), isNotNull);

      expect(controller.value.phase, MediaPlaybackPhase.failed);
      expect(controller.value.isPlaying, isFalse);
      expect(
        controller.value.failure,
        const MediaPlaybackFailure(canRetry: true),
      );
      await closePlayers(tester);
      expect(engine.disposed, 1);
      await end(tester, controller);
    });
  });

  group('a failure during the first play', () {
    testWidgets('a load right after it tries again', (tester) async {
      engine.resumeGate = Completer();
      final controller = make();
      unawaited(controller.play());
      await tester.pump();
      engine.fail(PlatformException(code: 'WebAudioError'));
      await tester.pump();
      // A web address: a debug build reports why.
      expect(tester.takeException(), isNotNull);
      expect(controller.value.phase, MediaPlaybackPhase.failed);

      unawaited(controller.load());
      await tester.pump();

      expect(engine.created, 2);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      engine.resumeGate!.complete();
      // Past the time limit of the first play.
      await tester.pump(const Duration(seconds: 3));
      await end(tester, controller);
    });
  });

  group('the address of a web source', () {
    const secret = 'token=s3cret';
    final signed = Uri.parse('https://a.test/clip.mp3?$secret');

    /// Runs [run] with the engine's logger at its fullest, and gives back
    /// what was printed or reported.
    Future<String> written(
      WidgetTester tester,
      Future<void> Function() run,
    ) async {
      AudioLogger.logLevel = AudioLogLevel.info;
      final lines = <String>[];
      await runZoned(
        run,
        zoneSpecification: ZoneSpecification(
          print: (_, _, _, line) => lines.add(line),
        ),
      );
      await tester.pump();
      AudioLogger.logLevel = AudioLogLevel.none;
      final reported = tester.takeException();
      return '${lines.join()}${reported ?? ''}';
    }

    testWidgets('is in no log when its load fails', (tester) async {
      engine.sourceError = PlatformException(code: 'DarwinAudioError');
      final controller = make(MediaSource.network(signed));

      final text = await written(tester, controller.load);

      expect(controller.value.phase, MediaPlaybackPhase.failed);
      expect(text, isNot(contains(secret)));
      await end(tester, controller);
    });

    testWidgets('is in no report of a command the engine fails', (
      tester,
    ) async {
      final controller = make(MediaSource.network(signed));
      await controller.load();
      engine.seekError = PlatformException(
        code: 'DarwinAudioError',
        details: 'Failed to open $signed',
      );

      final text = await written(tester, () async {
        unawaited(controller.seek(const Duration(seconds: 4)));
        // The engine waits this long for a seek that never completes.
        await tester.pump(const Duration(seconds: 30));
      });

      expect(text, contains('DarwinAudioError'));
      expect(text, isNot(contains(secret)));
      await end(tester, controller);
    });
  });

  group('the state', () {
    testWidgets("the engine's length, position, and end reach the value", (
      tester,
    ) async {
      final controller = await ready(tester);
      expect(controller.value.duration, const Duration(seconds: 51));

      await controller.play();
      engine.position = 4000;
      await tester.pump();
      await tester.pump();

      expect(controller.value.position, const Duration(seconds: 4));

      engine
        ..position = 0
        ..complete();
      await tester.pump();

      expect(controller.value.isEnded, isTrue);
      await end(tester, controller);
    });

    testWidgets('a length the engine does not know stays empty', (
      tester,
    ) async {
      engine.length = Duration.zero;
      final controller = await ready(tester);

      expect(controller.value.duration, isNull);
      await end(tester, controller);
    });

    testWidgets('the end stops playing, and a play starts again from the '
        'beginning', (tester) async {
      final controller = await ready(tester);
      await controller.play();
      engine.position = 4000;
      await tester.pump();
      await tester.pump();

      engine.complete();
      await tester.pump();

      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.isEnded, isTrue);

      await controller.play();

      expect(controller.value.isEnded, isFalse);
      expect(controller.value.position, Duration.zero);
      expect(engine.count('resume'), 2);
      await end(tester, controller);
    });

    testWidgets('a seek after the end stays paused', (tester) async {
      final controller = await ready(tester);
      await controller.play();
      engine.complete();
      await tester.pump();

      unawaited(controller.seek(const Duration(seconds: 10)));
      await tester.pump();

      expect(controller.value.position, const Duration(seconds: 10));
      expect(controller.value.isEnded, isFalse);
      expect(controller.value.isPlaying, isFalse);
      expect(engine.count('resume'), 1);
      expect(engine.calls, contains('seek:10'));
      await end(tester, controller);
    });

    testWidgets('a seek shows its position at once and ignores older ones', (
      tester,
    ) async {
      final controller = await ready(tester);
      await controller.play();
      engine
        ..holdsSeeks = true
        ..position = 2000;

      unawaited(controller.seek(const Duration(seconds: 30)));
      expect(controller.value.position, const Duration(seconds: 30));
      await tester.pump();
      await tester.pump();

      expect(controller.value.position, const Duration(seconds: 30));

      engine
        ..position = 30000
        ..endSeeks();
      await tester.pump();
      engine.position = 31000;
      await tester.pump();
      await tester.pump();

      expect(controller.value.position, const Duration(seconds: 31));
      await end(tester, controller);
    });

    testWidgets('a seek past the length stops at the length', (tester) async {
      final controller = await ready(tester);

      unawaited(controller.seek(const Duration(seconds: 90)));
      await tester.pump();

      expect(controller.value.position, const Duration(seconds: 51));
      await end(tester, controller);
    });

    testWidgets('a seek, a volume, a mute, and a speed sent before the load '
        'apply before it plays', (tester) async {
      final controller = make();
      await controller.seek(const Duration(seconds: 7));
      await controller.setVolume(0.4);
      await controller.setSpeed(1.5);
      await controller.setMuted(true);

      expect(engine.created, 0);

      unawaited(controller.play());
      await tester.pump();

      final resumed = engine.calls.indexOf('resume');
      expect(engine.calls, isNot(contains('volume:0.4')));
      for (final call in ['volume:0.0', 'rate:1.5', 'seek:7']) {
        expect(
          engine.calls.indexOf(call),
          inInclusiveRange(0, resumed),
          reason: '$call in ${engine.calls}',
        );
      }
      await end(tester, controller);
    });

    testWidgets('a mute silences the engine and keeps the volume', (
      tester,
    ) async {
      final controller = await ready(tester);
      await controller.setVolume(2);
      await controller.setVolume(0.3);
      await controller.setMuted(true);

      expect(controller.value.volume, 0.3);
      expect(engine.calls.last, 'volume:0.0');

      await controller.setMuted(false);

      expect(engine.calls, contains('volume:1.0'));
      expect(engine.calls.last, 'volume:0.3');
      await end(tester, controller);
    });

    testWidgets('no buffering is ever reported', (tester) async {
      engine.sourceGate = Completer();
      final controller = make();
      final buffering = <bool>[];
      controller.addListener(() => buffering.add(controller.value.isBuffering));

      unawaited(controller.play());
      await tester.pump();
      engine.sourceGate!.complete();
      await tester.pump();
      unawaited(controller.seek(const Duration(seconds: 5)));
      await tester.pump();

      expect(buffering, everyElement(isFalse));
      await end(tester, controller);
    });

    testWidgets('a refused play leaves it ready and paused', (tester) async {
      engine.resumeGate = Completer();
      final controller = await ready(tester);
      unawaited(controller.play());
      await tester.pump();
      expect(controller.value.isPlaying, isTrue);

      await tester.pump(const Duration(seconds: 3));

      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.phase, MediaPlaybackPhase.ready);
      expect(engine.calls.last, isNot('resume'));
      final pauses = engine.count('pause');

      // The browser may start the old play after a later click.
      engine.resumeGate!.complete();
      await tester.pump();

      expect(engine.count('pause'), greaterThan(pauses));
      expect(controller.value.isPlaying, isFalse);
      await end(tester, controller);
    });
  });

  group('the engine setup', () {
    testWidgets('the end keeps the clip in the engine', (tester) async {
      final controller = await ready(tester);

      expect(engine.calls, contains('releaseMode:stop'));
      await end(tester, controller);
    });

    testWidgets('on Android the engine takes no audio focus of its own', (
      tester,
    ) async {
      await onPlatform(TargetPlatform.android, () async {
        final controller = await ready(tester);

        expect(engine.context?.android.audioFocus, AndroidAudioFocus.none);
        expect(
          engine.calls.indexOf('context'),
          lessThan(engine.calls.indexOf('setSourceUrl:remote')),
        );
        await end(tester, controller);
      });
    });

    testWidgets("on Android no player ever starts with the engine's focus on", (
      tester,
    ) async {
      await onPlatform(TargetPlatform.android, () async {
        final controller = make();
        await controller.play();
        await tester.pump();
        engine.complete();
        await tester.pump();
        await controller.play();
        // A failure gives the player up, so the next play opens a new one.
        engine.fail(PlatformException(code: 'AndroidAudioError'));
        await tester.pump();
        // A web address: a debug build reports why.
        expect(tester.takeException(), isNotNull);
        await controller.play();
        await tester.pump();
        final other = make(const MediaSource.file('/a/clip.mp3'));
        await other.play();
        await tester.pump();

        expect(engine.created, 3);
        expect(engine.focusAtResume, hasLength(4));
        expect(engine.focusAtResume, everyElement(AndroidAudioFocus.none));
        await end(tester, controller);
        await end(tester, other);
      });
    });

    testWidgets('on iOS the engine leaves the session as it is', (
      tester,
    ) async {
      await onPlatform(TargetPlatform.iOS, () async {
        final controller = await ready(tester);

        expect(engine.context, isNull);
        await end(tester, controller);
      });
    });

    testWidgets('on the web it asks once whether the volume can be set, '
        'before it is ready', (tester) async {
      final controller = make()
        ..isWeb = true
        ..checkWebVolume = () async => false;
      final canSetAtReady = <bool>[];
      controller.addListener(() {
        if (controller.value.phase == MediaPlaybackPhase.ready) {
          canSetAtReady.add(controller.canSetVolume);
        }
      });

      await controller.load();

      expect(canSetAtReady.first, isFalse);
      await end(tester, controller);
    });

    testWidgets('off the web the volume can be set', (tester) async {
      final controller = await ready(tester);

      expect(controller.canSetVolume, isTrue);
      await end(tester, controller);
    });
  });
}
