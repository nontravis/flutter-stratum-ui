import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_audio_platform.dart';
import 'fake_video.dart';
import 'fake_video_platform.dart';

void main() {
  late FakeVideoPlatform video;
  late FakeAudioPlatform audio;

  setUp(() {
    video = installVideoFakes().engine;
    audio = installFakes().engine;
  });

  AudioFileController sound(Uri uri, {bool isWeb = false}) =>
      AudioFileController(MediaSource.network(uri))
        ..isWeb = isWeb
        ..checkWebVolume = () async => true;

  VideoFileController picture(Uri uri, {bool isWeb = false}) =>
      makeVideo(source: MediaSource.network(uri), isWeb: isWeb);

  Future<void> end(
    WidgetTester tester,
    MediaPlaybackController controller,
  ) async {
    controller.dispose();
    await closePlayers(tester);
  }

  for (final (address, isWeb) in [
    ('file://secret-host/share/a.mp4', false),
    ('rtsp://secret-host/a.mp4', false),
    ('//secret-host/share/a.mp4', false),
    ('file://secret-host/share/a.mp4', true),
  ]) {
    testWidgets('a network source at $address on the '
        '${isWeb ? 'web' : 'device'} fails with no retry, and the report names '
        'its scheme and not its address', (tester) async {
      for (final make in [sound, picture]) {
        final controller = make(Uri.parse(address), isWeb: isWeb);
        await controller.load();
        await tester.pump();

        expect(
          controller.value.failure,
          const MediaPlaybackFailure(canRetry: false),
        );
        final report = '${tester.takeException()}';
        final scheme = Uri.parse(address).scheme;
        expect(report, contains(scheme.isEmpty ? 'no scheme' : '"$scheme"'));
        expect(report, contains('MediaSource.file'));
        expect(report, contains('MediaSource.bytes'));
        expect(report, isNot(contains('secret-host')));
        await end(tester, controller);
      }
      expect([video.created, audio.created], [0, 0]);
    });
  }

  for (final (address, isWeb) in [
    ('http://a.test/a.mp4', false),
    ('HTTPS://a.test/a.mp4', false),
    ('data:video/mp4;base64,AAAA', true),
    ('blob:https://a.test/1234', true),
    // A web app's own address beside the page.
    ('media/a.mp4', true),
  ]) {
    testWidgets('a network source at $address on the '
        '${isWeb ? 'web' : 'device'} reaches both engines', (tester) async {
      for (final make in [sound, picture]) {
        final controller = make(Uri.parse(address), isWeb: isWeb);
        await controller.load();
        await tester.pump();

        expect(controller.value.phase, MediaPlaybackPhase.ready);
        await end(tester, controller);
      }
    });
  }

  for (final address in ['content://media/video/7', 'rtsp://camera.test/1']) {
    testWidgets('on Android a video takes $address, and audio does not', (
      tester,
    ) async {
      await onPlatform(TargetPlatform.android, () async {
        final shown = picture(Uri.parse(address));
        await shown.load();
        expect(shown.value.phase, MediaPlaybackPhase.ready);
        expect(video.source.uri, address);
        await end(tester, shown);

        final heard = sound(Uri.parse(address));
        await heard.load();
        await tester.pump();
        expect(heard.value.phase, MediaPlaybackPhase.failed);
        tester.takeException();
        await end(tester, heard);
      });
    });

    testWidgets('on iOS a video refuses $address', (tester) async {
      await onPlatform(TargetPlatform.iOS, () async {
        final shown = picture(Uri.parse(address));
        await shown.load();
        await tester.pump();
        expect(shown.value.phase, MediaPlaybackPhase.failed);
        tester.takeException();
        await end(tester, shown);
      });
    });
  }
}
