import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_audio_platform.dart';

void main() {
  // Android's engine keeps a seek of a clip with no length to itself and never
  // answers it, so the call would end only at the engine's 30 s limit.
  for (final isLoaded in [false, true]) {
    testWidgets('on Android a clip with no length takes no seek, asked '
        '${isLoaded ? 'once it plays' : 'before the load'}', (tester) async {
      final engine = installFakes().engine..length = Duration.zero;
      final controller = AudioFileController(
        MediaSource.network(Uri.parse('https://a.test/live.mp3')),
      );
      if (!isLoaded) await controller.seek(const Duration(seconds: 8));
      await controller.play();
      await tester.pump();
      if (isLoaded) await controller.seek(const Duration(seconds: 8));

      expect(engine.calls, isNot(contains('seek:8')));
      expect(controller.value.position, Duration.zero);
      expect(controller.value.isPlaying, isTrue);
      controller.dispose();
      await closePlayers(tester);
    });
  }

  testWidgets('in a browser on an Android phone a clip with no length still '
      'takes a seek', (tester) async {
    await onPlatform(TargetPlatform.android, () async {
      final engine = installFakes().engine..length = Duration.zero;
      final controller = AudioFileController(
        MediaSource.network(Uri.parse('https://a.test/live.mp3')),
      )..isWeb = true;
      await controller.play();
      await tester.pump();

      await controller.seek(const Duration(seconds: 8));

      expect(engine.calls, contains('seek:8'));
      expect(controller.value.position, const Duration(seconds: 8));
      controller.dispose();
      await closePlayers(tester);
    });
  });

  for (final length in [
    Duration.zero,
    const Duration(milliseconds: -922337203685),
  ]) {
    testWidgets('audio with the length $length plays on, keeps its place at a '
        'pause, and ends at the completion', (tester) async {
      final engine = installFakes().engine..length = length;
      final controller = AudioFileController(
        MediaSource.network(Uri.parse('https://a.test/live.mp3')),
      );
      await controller.play();
      await tester.pump();

      engine
        ..position = 2000
        ..emit(const AudioEvent(eventType: AudioEventType.seekComplete));
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.value.duration, isNull);
      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.isEnded, isFalse);
      expect(controller.value.position, const Duration(seconds: 2));

      engine.position = 4000;
      await controller.pause();
      expect(controller.value.position, const Duration(seconds: 4));

      await controller.play();
      engine.complete();
      await tester.pump();
      expect(controller.value.isEnded, isTrue);
      controller.dispose();
      await closePlayers(tester);
    });
  }
}
