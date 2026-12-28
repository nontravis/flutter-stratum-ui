import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_audio_platform.dart';
import 'fake_video.dart';

void main() {
  testWidgets('it makes a video and an audio controller for the source it is '
      'given, and opens nothing', (tester) async {
    final (:engine, session: _, lock: _) = installVideoFakes();
    final audio = installFakes().engine;
    final source = MediaSource.network(
      Uri.parse('https://a.test/clip.mp4'),
      headers: const {'Authorization': 'Bearer sample'},
    );
    const MediaPlaybackFactory factory = MediaFilePlaybackFactory();

    final video = factory.createVideo(source);
    final sound = factory.createAudio(source);
    final another = (
      video: factory.createVideo(source),
      sound: factory.createAudio(source),
    );
    await tester.pump();

    expect(video, isA<VideoFileController>());
    expect(sound, isA<AudioFileController>());
    expect([video.source, sound.source], [source, source]);
    expect([engine.created, audio.created], [0, 0]);
    expect([
      video.value.phase,
      sound.value.phase,
    ], everyElement(MediaPlaybackPhase.idle));
    expect(another.video, isNot(same(video)));
    expect(another.sound, isNot(same(sound)));
    video.dispose();
    sound.dispose();
    another.video.dispose();
    another.sound.dispose();
    await tester.pump();
  });
}
