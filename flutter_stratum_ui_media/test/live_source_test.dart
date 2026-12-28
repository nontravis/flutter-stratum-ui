import 'package:audioplayers_platform_interface/audioplayers_platform_interface.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'fake_audio_platform.dart';
import 'fake_video.dart';

final MediaSource _video = MediaSource.network(clipAddress, isLive: true);

final MediaSource _audio = MediaSource.network(
  Uri.parse('https://a.test/live.mp3'),
  isLive: true,
);

/// The window an engine states as the length of a stream.
const _window = Duration(seconds: 1);

void main() {
  for (final platform in TargetPlatform.values) {
    testWidgets('on ${platform.name} a live video states no length, takes no '
        'seek, plays past the length the engine states, and ends only at the '
        "engine's own end", (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final fakes = installVideoFakes();
      fakes.engine.length = _window;
      final controller = makeVideo(source: _video);
      expect(controller.value.isLive, isTrue);
      await controller.seek(const Duration(seconds: 8));
      expect(controller.value.position, Duration.zero);
      await controller.play();
      await tester.pump();

      fakes.engine.position = const Duration(seconds: 3);
      await tester.pump(const Duration(seconds: 1));
      await controller.seek(const Duration(seconds: 8));

      expect(controller.value.duration, isNull);
      expect(controller.value.position, const Duration(seconds: 3));
      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.isEnded, isFalse);
      expect(fakes.engine.calls.where((c) => c.startsWith('seek')), isEmpty);

      await controller.pause();
      fakes.engine.position = const Duration(seconds: 6);
      await controller.play();
      await tester.pump(const Duration(seconds: 1));
      expect(controller.value.position, const Duration(seconds: 6));
      expect(controller.value.isPlaying, isTrue);

      fakes.engine.emit(VideoEventType.completed);
      await tester.pump(const Duration(seconds: 1));

      expect(controller.value.isEnded, isTrue);
      expect(controller.value.isPlaying, isFalse);
      expect(fakes.engine.calls.where((c) => c.startsWith('seek')), isEmpty);
      await endVideo(tester, controller);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('on ${platform.name} live audio states no length, takes no '
        'seek, and plays past the length the engine states', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final engine = installFakes().engine..length = _window;
      final controller = AudioFileController(_audio);
      expect(controller.value.isLive, isTrue);
      await controller.seek(const Duration(seconds: 8));
      expect(controller.value.position, Duration.zero);
      await controller.play();
      await tester.pump();

      engine
        ..position = 3000
        ..emit(const AudioEvent(eventType: AudioEventType.seekComplete));
      await tester.pump(const Duration(milliseconds: 100));
      await controller.seek(const Duration(seconds: 8));
      // An engine may state a length again in mid play. The next tick of the
      // position would hide a jump, so each value is looked at.
      final places = <Duration>[];
      void note() => places.add(controller.value.position);
      controller.addListener(note);
      engine.emit(
        const AudioEvent(eventType: AudioEventType.duration, duration: _window),
      );
      await tester.pump();

      expect(controller.value.duration, isNull);
      expect(places, everyElement(const Duration(seconds: 3)));
      expect(controller.value.position, const Duration(seconds: 3));
      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.isEnded, isFalse);
      controller.removeListener(note);
      expect(engine.calls.where((c) => c.startsWith('seek')), isEmpty);

      await controller.pause();
      await controller.play();
      await tester.pump();
      expect(controller.value.position, const Duration(seconds: 3));

      engine.complete();
      await tester.pump();
      expect(controller.value.isEnded, isTrue);
      controller.dispose();
      await closePlayers(tester);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('a live video that failed loads again with no seek', (
    tester,
  ) async {
    final fakes = installVideoFakes();
    fakes.engine.length = _window;
    final controller = makeVideo(source: _video);
    await controller.play();
    await tester.pump();
    fakes.engine.position = const Duration(seconds: 3);
    await tester.pump(const Duration(seconds: 1));

    fakes.engine.fail(PlatformException(code: 'VideoError', message: 'gone'));
    await tester.pump();
    expect(controller.value.phase, MediaPlaybackPhase.failed);
    await controller.play();
    await tester.pump();

    expect(controller.value.phase, MediaPlaybackPhase.ready);
    expect(controller.value.position, Duration.zero);
    expect(fakes.engine.calls.where((c) => c.startsWith('seek')), isEmpty);
    tester.takeException();
    await endVideo(tester, controller);
  });

  testWidgets('live audio that failed loads again with no seek', (
    tester,
  ) async {
    final engine = installFakes().engine..length = _window;
    final controller = AudioFileController(_audio);
    await controller.play();
    await tester.pump();
    engine
      ..position = 3000
      ..emit(const AudioEvent(eventType: AudioEventType.seekComplete));
    await tester.pump(const Duration(milliseconds: 100));

    engine.fail(PlatformException(code: 'AudioError'));
    await tester.pump();
    expect(controller.value.phase, MediaPlaybackPhase.failed);
    await controller.play();
    await tester.pump();

    expect(controller.value.phase, MediaPlaybackPhase.ready);
    expect(engine.calls.where((c) => c.startsWith('seek')), isEmpty);
    tester.takeException();
    controller.dispose();
    await closePlayers(tester);
  });

  testWidgets('on Windows a live video with no length is played, not refused', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final fakes = installVideoFakes();
    fakes.engine.length = Duration.zero;
    final controller = makeVideo(source: _video);

    await controller.play();
    await tester.pump();

    expect(controller.value.phase, MediaPlaybackPhase.ready);
    await endVideo(tester, controller);
    debugDefaultTargetPlatformOverride = null;
  });
}
