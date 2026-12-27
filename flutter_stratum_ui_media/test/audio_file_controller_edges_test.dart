import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_stratum_ui_media/src/asset_cache.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_audio_platform.dart';

/// Answers an asset's path with no file work.
class _FakeAssets extends AudioCache {
  new() : super(prefix: '');

  @override
  Future<String> loadPath(String fileName) async => '/cache/$fileName';
}

void main() {
  late FakeAudioPlatform engine;
  late FakeAudioSession session;

  setUp(() => (:engine, :session) = installFakes());

  AudioFileController make([MediaSource? source]) =>
      AudioFileController(source ?? const MediaSource.file('/a/clip.mp3'));

  int released() => session.activations.where((active) => !active).length;

  Future<void> end(
    WidgetTester tester,
    List<AudioFileController> controllers,
  ) async {
    for (final controller in controllers) {
      controller.dispose();
    }
    await tester.pump();
  }

  for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
    testWidgets('a dispose ends a load and a play that $platform never '
        'answers', (tester) async {
      await onPlatform(platform, () async {
        engine.sourceGate = Completer();
        final controller = make();
        var ended = 0;
        unawaited(controller.load().whenComplete(() => ended++));
        unawaited(controller.play().whenComplete(() => ended++));
        await tester.pump();

        controller.dispose();
        await closePlayers(tester);
        engine.sourceGate!.complete();
        await tester.pump();

        expect(ended, 2);
      });
    });
  }

  testWidgets('a dispose ends a play the engine has not answered', (
    tester,
  ) async {
    engine.resumeGate = Completer();
    final controller = make();
    await controller.load();
    var isEnded = false;
    unawaited(controller.play().whenComplete(() => isEnded = true));
    await tester.pump();

    controller.dispose();
    await tester.pump();

    expect(isEnded, isTrue);
    // Past the time limit of the play.
    await tester.pump(const Duration(seconds: 3));
  });

  List<String> seeks() =>
      engine.calls.where((call) => call.startsWith('seek')).toList();

  Future<AudioFileController> playing(WidgetTester tester) async {
    final controller = make();
    await controller.play();
    await tester.pump();
    return controller;
  }

  testWidgets('a seek still waiting at an end is not sent', (tester) async {
    final controller = await playing(tester);
    engine.holdsSeeks = true;
    unawaited(controller.seek(const Duration(seconds: 45)));
    unawaited(controller.seek(const Duration(seconds: 40)));
    await tester.pump();

    engine.complete();
    await tester.pump();
    engine.endSeeks();
    await tester.pump();

    expect(seeks(), ['seek:45']);
    await end(tester, [controller]);
  });

  testWidgets('a replay starts at the beginning, also when a seek lands after '
      'the end', (tester) async {
    final controller = await playing(tester);
    engine.holdsSeeks = true;
    unawaited(controller.seek(const Duration(seconds: 45)));
    await tester.pump();
    engine.complete();
    await tester.pump();
    engine.endSeeks();
    await tester.pump();
    expect(engine.position, 45000);

    await controller.play();
    await tester.pump();
    await tester.pump();

    expect(engine.position, 0);
    expect(controller.value.position, Duration.zero);
    await end(tester, [controller]);
  });

  for (final (cause, platform, stop) in [
    (
      'the person',
      TargetPlatform.macOS,
      (WidgetTester tester, AudioFileController controller) =>
          controller.pause(),
    ),
    (
      'an interruption',
      TargetPlatform.iOS,
      (WidgetTester tester, AudioFileController controller) async =>
          session.interrupt(),
    ),
    (
      "the phone's background",
      TargetPlatform.android,
      (WidgetTester tester, AudioFileController controller) async => tester
          .binding
          .handleAppLifecycleStateChanged(AppLifecycleState.paused),
    ),
  ]) {
    testWidgets('a pause by $cause with no frame running shows the place the '
        'clip plays on from', (tester) async {
      await onPlatform(platform, () async {
        final controller = await playing(tester);
        engine.position = 2000;
        await tester.pump();
        await tester.pump();
        [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
        ].forEach(tester.binding.handleAppLifecycleStateChanged);
        engine.position = 40000;

        await stop(tester, controller);
        await tester.pump();

        expect(controller.value.isPlaying, isFalse);
        expect(controller.value.position, const Duration(seconds: 40));
        [
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ].forEach(tester.binding.handleAppLifecycleStateChanged);
        await end(tester, [controller]);
      });
    });
  }

  testWidgets('a seek sent while a pause is under way keeps its own position', (
    tester,
  ) async {
    final controller = await playing(tester);
    engine.position = 2000;

    final paused = controller.pause();
    engine.holdsSeeks = true;
    unawaited(controller.seek(const Duration(seconds: 30)));
    await paused;
    await tester.pump();

    expect(controller.value.position, const Duration(seconds: 30));
    engine.endSeeks();
    await tester.pump();
    await end(tester, [controller]);
  });

  testWidgets('a second pause keeps the position of a seek made while paused', (
    tester,
  ) async {
    final controller = await playing(tester);
    await controller.pause();
    await controller.seek(const Duration(seconds: 30));
    await tester.pump();
    // The engine's own seek at an end can leave it elsewhere.
    engine.position = 0;

    await controller.pause();
    await tester.pump();

    expect(controller.value.position, const Duration(seconds: 30));
    await end(tester, [controller]);
  });

  testWidgets('a replay sends no seek the engine might never answer', (
    tester,
  ) async {
    engine.length = Duration.zero;
    final controller = await playing(tester);
    engine.complete();
    await tester.pump();
    engine.holdsSeeks = true;

    await controller.play();
    engine.position = 9000;
    await tester.pump();
    await tester.pump();

    expect(controller.value.position, const Duration(seconds: 9));
    expect(seeks(), isEmpty);
    await end(tester, [controller]);
  });

  testWidgets('a replay of a clip of unknown length sends no seek, also when '
      'one was under way at the end', (tester) async {
    // Android sends no seek at all to a clip with no length.
    await onPlatform(TargetPlatform.iOS, () async {
      engine.length = Duration.zero;
      final controller = await playing(tester);
      engine.holdsSeeks = true;
      unawaited(controller.seek(const Duration(seconds: 45)));
      await tester.pump();
      engine.complete();
      await tester.pump();

      await controller.play();
      await tester.pump();

      expect(seeks(), ['seek:45']);
      engine.endSeeks();
      await tester.pump();
      await end(tester, [controller]);
    });
  });

  testWidgets('a seek right after an end shows its own position while paused', (
    tester,
  ) async {
    final controller = await playing(tester);
    engine.complete();
    await tester.pump();
    engine.holdsSeeks = true;
    unawaited(controller.seek(const Duration(seconds: 20)));
    await tester.pump();

    // The event of the seek the engine made at its end.
    engine.emit(const AudioEvent(eventType: AudioEventType.seekComplete));
    await tester.pump();
    await tester.pump();

    expect(controller.value.position, const Duration(seconds: 20));
    engine.endSeeks();
    await tester.pump();
    await end(tester, [controller]);
  });

  testWidgets('of a seek and a seek by its listener, the newest wins', (
    tester,
  ) async {
    final controller = await playing(tester);
    var once = false;
    controller.addListener(() {
      if (once || controller.value.position != const Duration(seconds: 10)) {
        return;
      }
      once = true;
      unawaited(controller.seek(const Duration(seconds: 30)));
    });
    engine.holdsSeeks = true;

    unawaited(controller.seek(const Duration(seconds: 10)));
    engine.endSeeks();
    await tester.pump();
    await tester.pump();

    expect(engine.position, 30000);
    expect(controller.value.position, const Duration(seconds: 30));
    await end(tester, [controller]);
  });

  Future<AudioFileController> askedToPlayOnWeb(
    WidgetTester tester, {
    required bool? activation,
  }) async {
    engine.resumeGate = Completer();
    final controller = make(const MediaSource.asset('a.mp3'))
      ..isWeb = true
      ..checkWebVolume = (() async => true)
      ..pageActivation = () => activation;
    assetCache = _FakeAssets();
    await controller.load();
    unawaited(controller.play());
    await tester.pump();
    return controller;
  }

  for (final activation in [false, null]) {
    testWidgets('a start with no answer, on a page with activation '
        '$activation, is a refusal after the limit', (tester) async {
      final controller = await askedToPlayOnWeb(tester, activation: activation);

      await tester.pump(const Duration(seconds: 3));

      expect(controller.value.isPlaying, isFalse);
      engine.resumeGate!.complete();
      await tester.pump();
      await end(tester, [controller]);
    });
  }

  testWidgets('on a page that was pressed, a slow start keeps playing', (
    tester,
  ) async {
    final controller = await askedToPlayOnWeb(tester, activation: true);

    await tester.pump(const Duration(seconds: 20));

    expect(controller.value.isPlaying, isTrue);
    engine.resumeGate!.complete();
    await tester.pump();
    expect(controller.value.isPlaying, isTrue);
    await end(tester, [controller]);
  });

  testWidgets('a pause ends a play that still waits for its start', (
    tester,
  ) async {
    engine.resumeGate = Completer();
    assetCache = _FakeAssets();
    final ready = make(const MediaSource.asset('a.mp3'))
      ..isWeb = true
      ..checkWebVolume = (() async => true)
      ..pageActivation = () => true;
    await ready.load();
    var isEnded = false;
    unawaited(ready.play().whenComplete(() => isEnded = true));
    await tester.pump();

    await ready.pause();
    await tester.pump();

    expect(isEnded, isTrue);
    await end(tester, [ready]);
  });

  testWidgets('a pause by a listener of the play holds', (tester) async {
    await onPlatform(TargetPlatform.iOS, () async {
      final controller = make();
      await controller.load();
      var once = false;
      controller.addListener(() {
        if (once || !controller.value.isPlaying) return;
        once = true;
        unawaited(controller.pause());
      });

      await controller.play();
      await tester.pump();

      expect(engine.count('resume'), 0);
      final other = make();
      await other.play();
      await tester.pump();
      engine.completeOne(1);
      await tester.pump();

      expect(released(), 1);
      await end(tester, [controller, other]);
    });
  });

  testWidgets('a dispose by a listener of the controller a play paused leaves '
      'nothing counted', (tester) async {
    await onPlatform(TargetPlatform.iOS, () async {
      final first = make();
      await first.play();
      await tester.pump();
      final second = make();
      first.addListener(() {
        if (!first.value.isPlaying) second.dispose();
      });

      await second.play();
      await tester.pump();

      // Nothing plays now, so the session is given back once.
      expect(released(), 1);
      await first.play();
      await tester.pump();
      engine.complete();
      await tester.pump();

      expect(released(), 2);
      await end(tester, [first]);
    });
  });

  testWidgets('a play by a listener of a pause is not paused after it', (
    tester,
  ) async {
    final controller = make();
    await controller.play();
    await tester.pump();
    var once = false;
    controller.addListener(() {
      if (once || controller.value.isPlaying) return;
      once = true;
      unawaited(controller.play());
    });
    final pauses = engine.count('pause');

    await controller.pause();
    await tester.pump();

    expect(controller.value.isPlaying, isTrue);
    expect(engine.count('pause'), pauses);
    await end(tester, [controller]);
  });

  testWidgets('a load by a listener of the loading value opens no second '
      'player', (tester) async {
    final controller = make();
    var once = false;
    controller.addListener(() {
      if (once || controller.value.phase != MediaPlaybackPhase.loading) return;
      once = true;
      unawaited(controller.load());
    });

    await controller.load();
    await tester.pump();

    expect(engine.created, 1);
    await end(tester, [controller]);
  });

  testWidgets('a load by a listener of the failed value tries again', (
    tester,
  ) async {
    engine.sourceError = PlatformException(code: 'X');
    final controller = make();
    var once = false;
    controller.addListener(() {
      if (once || controller.value.phase != MediaPlaybackPhase.failed) return;
      once = true;
      engine.sourceError = null;
      unawaited(controller.load());
    });

    await controller.load();
    await tester.pump();

    expect(controller.value.phase, MediaPlaybackPhase.ready);
    expect(engine.created, 2);
    await end(tester, [controller]);
  });

  testWidgets('a dispose by a listener of the loading value leaves no '
      'observer', (tester) async {
    await onPlatform(TargetPlatform.iOS, () async {
      final controller = make();
      controller.addListener(() {
        if (!controller.isDisposed) controller.dispose();
      });

      await controller.load();
      await tester.pump();
      // Flutter asserts against a dispose during a notification, and goes on.
      expect(tester.takeException(), isNotNull);

      expect(engine.created, 0);
      expect(session.configurations, isEmpty);
    });
  });

  testWidgets('a held arrow key sends one seek at a time, the newest next, '
      'and no older position comes back', (tester) async {
    final controller = make();
    await controller.play();
    await tester.pump();
    engine
      ..holdsSeeks = true
      ..position = 2000;

    for (final seconds in [10, 20, 30]) {
      unawaited(controller.seek(Duration(seconds: seconds)));
      await tester.pump();
    }
    expect(engine.heldSeeks, hasLength(1));
    engine.heldSeeks.removeAt(0)();
    await tester.pump();
    await tester.pump();

    expect(controller.value.position, const Duration(seconds: 30));
    expect(engine.calls.where((call) => call.startsWith('seek')), [
      'seek:10',
      'seek:30',
    ]);
    engine.endSeeks();
    await tester.pump();
    engine.position = 31000;
    await tester.pump();
    await tester.pump();

    expect(controller.value.position, const Duration(seconds: 31));
    await end(tester, [controller]);
  });

  testWidgets('a seek kept past the length stops at the length', (
    tester,
  ) async {
    final controller = make();
    await controller.seek(const Duration(seconds: 90));

    await controller.load();
    await tester.pump();

    expect(controller.value.position, const Duration(seconds: 51));
    expect(engine.calls, contains('seek:51'));
    await end(tester, [controller]);
  });

  for (final playing in [false, true]) {
    testWidgets('a web address that fails, playing $playing, tells a '
        'developer why, without the address', (tester) async {
      final controller = make(
        MediaSource.network(Uri.parse('https://a.test/x.mp3?token=s3cret')),
      );
      final error = PlatformException(
        code: 'DarwinAudioError',
        message: '404 for https://a.test/x.mp3?token=s3cret',
      );
      if (playing) {
        await controller.play();
        await tester.pump();
        engine.fail(error);
      } else {
        engine.sourceError = error;
        await controller.load();
      }
      await tester.pump();

      final reported = '${tester.takeException()}';
      expect(reported, contains('DarwinAudioError'));
      expect(reported, isNot(contains('s3cret')));
      await end(tester, [controller]);
    });
  }
}
