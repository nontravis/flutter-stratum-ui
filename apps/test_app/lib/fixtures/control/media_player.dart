import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';

/// The clip the video player plays: 10 s, 640 by 360, with sound.
const mediaPlayerFixtureClip = MediaSource.asset('assets/media/clip.mp4');

/// The 10 s tone the audio players play.
const mediaPlayerFixtureTone = MediaSource.asset('assets/media/tone.mp3');

/// The names of the three players.
const mediaPlayerFixtureVideoLabel = 'Lesson clip';
const mediaPlayerFixtureInlineLabel = 'Lesson tone';
const mediaPlayerFixtureFloatedLabel = 'Lesson podcast';

/// The names of the buttons that drive the clip with no press on its picture.
const mediaPlayerFixtureStartLabel = 'Start clip';
const mediaPlayerFixtureStartSlowLabel = 'Start slow clip';
const mediaPlayerFixtureStopLabel = 'Stop clip';

/// Fixture for the media players with the engines of the opt-in package: a
/// video player on a clip, and the inline and floated audio players on one
/// tone.
///
/// Two lines echo the controllers, as `Clip playing at 1200 ms` and
/// `Tone idle at 0 ms`, and one the times the app went out of sight, as
/// `App hidden 0 times`, so that a leg outside the app can read them.
class MediaPlayerFixture extends StatefulWidget {
  const MediaPlayerFixture({super.key});

  @override
  State<MediaPlayerFixture> createState() => _MediaPlayerFixtureState();
}

class _MediaPlayerFixtureState extends State<MediaPlayerFixture> {
  final _video = VideoFileController(mediaPlayerFixtureClip);
  final _audio = AudioFileController(mediaPlayerFixtureTone);
  late final AppLifecycleListener _lifecycle;
  int _timesHidden = 0;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => setState(() => _timesHidden++),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _video.dispose();
    _audio.dispose();
    super.dispose();
  }

  Future<void> _start({required double speed}) async {
    await _video.setSpeed(speed);
    await _video.play();
  }

  @override
  Widget build(BuildContext context) {
    return HitOnlyRegion(
      child: SingleChildScrollView(
        child: Column(
          children: [
            StratumVideoPlayer(
              controller: _video,
              semanticLabel: mediaPlayerFixtureVideoLabel,
              ratio: StratumMediaRatio.r16x9,
            ),
            Semantics(
              container: true,
              identifier: 'control.media_player.app',
              child: Text('App hidden $_timesHidden times'),
            ),
            _EchoLine(
              identifier: 'control.media_player.video',
              name: 'Clip',
              controller: _video,
            ),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => _start(speed: 1),
                  child: const Text(mediaPlayerFixtureStartLabel),
                ),
                TextButton(
                  onPressed: () => _start(speed: 0.25),
                  child: const Text(mediaPlayerFixtureStartSlowLabel),
                ),
                TextButton(
                  onPressed: _video.pause,
                  child: const Text(mediaPlayerFixtureStopLabel),
                ),
              ],
            ),
            StratumInlineAudioPlayer(
              controller: _audio,
              semanticLabel: mediaPlayerFixtureInlineLabel,
            ),
            _EchoLine(
              identifier: 'control.media_player.audio',
              name: 'Tone',
              controller: _audio,
            ),
            StratumFloatedAudioPlayer(
              controller: _audio,
              semanticLabel: mediaPlayerFixtureFloatedLabel,
              track: 'Design tokens',
              artist: 'Changelog',
            ),
          ],
        ),
      ),
    );
  }
}

class _EchoLine extends StatelessWidget {
  const _EchoLine({
    required this.identifier,
    required this.name,
    required this.controller,
  });

  final String identifier;
  final String name;
  final MediaPlaybackController controller;

  static String _stateOf(MediaPlaybackValue value) {
    if (value.phase != MediaPlaybackPhase.ready) {
      return value.isPlaying ? 'starting' : value.phase.name;
    }
    if (value.isEnded) return 'ended';
    return value.isPlaying ? 'playing' : 'paused';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => Semantics(
        container: true,
        identifier: identifier,
        child: Text(
          '$name ${_stateOf(value)} at ${value.position.inMilliseconds} ms',
        ),
      ),
    );
  }
}
