import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_audio_platform.dart';

void main() {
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
