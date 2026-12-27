import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_stratum_ui_media/src/video_wakelock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

import 'fake_audio_platform.dart';
import 'fake_video_platform.dart';

final Uri clipAddress = Uri.parse('https://a.test/clip.mp4?sig=secret');

/// Puts fresh fakes in place of the video engine, the audio session, and the
/// screen lock.
({FakeVideoPlatform engine, FakeAudioSession session, FakeWakelock lock})
installVideoFakes() {
  final session = installFakes().session;
  final engine = FakeVideoPlatform();
  final lock = FakeWakelock();
  VideoPlayerPlatform.instance = engine;
  WakelockPlusPlatformInterface.instance = lock;
  VideoWakelock.reset();
  return (engine: engine, session: session, lock: lock);
}

VideoFileController makeVideo({
  MediaSource? source,
  bool isWeb = false,
  bool pausesOthers = true,
}) =>
    VideoFileController(
        source ?? MediaSource.network(clipAddress),
        pausesOthers: pausesOthers,
      )
      ..isWeb = isWeb
      ..checkWebVolume = () async => true;

Future<VideoFileController> playingVideo(
  WidgetTester tester, {
  MediaSource? source,
  bool isWeb = false,
  bool pausesOthers = true,
}) async {
  final controller = makeVideo(
    source: source,
    isWeb: isWeb,
    pausesOthers: pausesOthers,
  );
  await controller.play();
  await tester.pump();
  expect(controller.value.isPlaying, isTrue);
  return controller;
}

/// Ends a test's controllers, and lets the engine's players go: a dispose
/// awaits stream cancels that complete outside the test's fake time.
Future<void> endVideo(
  WidgetTester tester, [
  VideoFileController? controller,
  VideoFileController? other,
]) async {
  controller?.dispose();
  other?.dispose();
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
}

/// Goes to the background and returns.
Future<void> leaveAndReturn(WidgetTester tester) async {
  [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ].forEach(tester.binding.handleAppLifecycleStateChanged);
  await tester.pump();
}
