import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'fake_audio_platform.dart';
import 'fake_video.dart';

/// Takes no method over, as the platform interface's own placeholder.
class _NoEngine extends VideoPlayerPlatform;

void main() {
  testWidgets('on Linux with no engine a controller is failed with no retry '
      'before any load', (tester) async {
    installVideoFakes();
    VideoPlayerPlatform.instance = _NoEngine();

    await onPlatform(TargetPlatform.linux, () async {
      final controller = makeVideo();

      expect(controller.value.phase, MediaPlaybackPhase.failed);
      expect(
        controller.value.failure,
        const MediaPlaybackFailure(canRetry: false),
      );

      await controller.load();
      await controller.play();
      await tester.pump();

      expect(controller.value.phase, MediaPlaybackPhase.failed);
      expect(controller.value.isPlaying, isFalse);
      expect(
        controller.value.failure,
        const MediaPlaybackFailure(canRetry: false),
      );
      tester.takeException();
      await endVideo(tester, controller);
    });
  });

  testWidgets('on Linux with an engine registered it is idle and makes no '
      'player', (tester) async {
    final engine = installVideoFakes().engine;

    await onPlatform(TargetPlatform.linux, () async {
      final controller = makeVideo();

      expect(controller.value.phase, MediaPlaybackPhase.idle);
      expect(engine.created, 0);
      await endVideo(tester, controller);
    });
  });

  testWidgets('off Linux a controller is idle whatever is registered', (
    tester,
  ) async {
    installVideoFakes();
    VideoPlayerPlatform.instance = _NoEngine();

    final controller = VideoFileController(const MediaSource.asset('a.mp4'));

    expect(controller.value.phase, MediaPlaybackPhase.idle);
    await endVideo(tester, controller);
  });
}
