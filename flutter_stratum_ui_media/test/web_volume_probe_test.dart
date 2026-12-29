import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_audio_platform.dart';
import 'fake_video.dart';
import 'fake_video_platform.dart';

void main() {
  late FakeVideoPlatform video;

  setUp(() => video = installVideoFakes().engine);

  for (final canSet in [true, false]) {
    testWidgets(
      'a video plays before the browser has said whether it keeps a '
      'volume, and a $canSet then ${canSet ? 'changes nothing' : 'is told'}',
      (tester) async {
        final answer = Completer<bool>();
        final controller = makeVideo(isWeb: true)
          ..checkWebVolume = () => answer.future;

        await controller.play();
        await tester.pump();

        expect(video.count('play'), 1);
        expect(controller.canSetVolume, isTrue);
        var told = 0;
        controller.addListener(() => told++);
        answer.complete(canSet);
        await tester.pump();

        expect(controller.canSetVolume, canSet);
        expect(told, canSet ? 0 : 1);
        await endVideo(tester, controller);
      },
    );
  }

  testWidgets('audio plays before the browser has said whether it keeps a '
      'volume, and a no is then told', (tester) async {
    final audio = installFakes().engine;
    final answer = Completer<bool>();
    final controller =
        AudioFileController(
            MediaSource.network(Uri.parse('https://a.test/x.mp3')),
          )
          ..isWeb = true
          ..pageActivation = (() => true)
          ..checkWebVolume = () => answer.future;

    await controller.play();
    await tester.pump();

    expect(audio.count('resume'), 1);
    expect(controller.value.phase, MediaPlaybackPhase.ready);
    var told = 0;
    controller.addListener(() => told++);
    answer.complete(false);
    await tester.pump();

    expect(controller.canSetVolume, isFalse);
    expect(told, 1);
    controller.dispose();
    await closePlayers(tester);
  });
}
