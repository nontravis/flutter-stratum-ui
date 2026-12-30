import 'dart:math';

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

/// The name of the button that starts the clip of the feed's row.
const mediaPlayerFeedStartLabel = 'Start row clip';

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

/// A lazy feed with one wide clip in its middle, whose row makes its own
/// controller and disposes of it, so that a row the list drops loses its
/// place in the clip.
///
/// Above the feed, one line echoes the row's controller as `Clip playing at
/// 1200 ms`, or reads `Clip gone`; one counts the rows that were made, as
/// `Rows made 1`; one the times the clip's place went back, as `Clip went back
/// 0 times`; and one the times the app went out of sight. `Start row clip`
/// plays at a quarter of the speed, so 40 s.
class MediaPlayerFeedFixture extends StatefulWidget {
  const MediaPlayerFeedFixture({super.key});

  @override
  State<MediaPlayerFeedFixture> createState() => _MediaPlayerFeedFixtureState();
}

class _MediaPlayerFeedFixtureState extends State<MediaPlayerFeedFixture> {
  /// The place of the clip's row: the rows above it grow with the width, so a
  /// window that turns pushes it out of the range a lazy list keeps.
  static const _clipRow = 6;
  static const _spaceUnderRow = 48.0;

  /// A place read at a pause may lie this far before the last tick's.
  static const _placeSlack = Duration(milliseconds: 100);

  VideoFileController? _clip;
  ScrollController? _scroll;
  int _rowsMade = 0;
  int _timesWentBack = 0;
  int _timesHidden = 0;
  late final AppLifecycleListener _lifecycle;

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
    _scroll?.dispose();
    super.dispose();
  }

  /// A row builds and goes during a layout, so the lines change after it.
  void _afterFrame(VoidCallback change) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(change);
    });
  }

  void _rowMade(VideoFileController clip) {
    _watchPlace(clip);
    _afterFrame(() {
      _clip = clip;
      _rowsMade++;
    });
  }

  /// Counts each report of an earlier place than the one before it; the row's
  /// dispose of [clip] ends the watch.
  void _watchPlace(VideoFileController clip) {
    var last = clip.value.position;
    clip.addListener(() {
      final next = clip.value.position;
      if (next < last - _placeSlack) _afterFrame(() => _timesWentBack++);
      last = next;
    });
  }

  void _rowGone(VideoFileController clip) => _afterFrame(() {
    if (_clip == clip) _clip = null;
  });

  Future<void> _start() async {
    await _clip?.setSpeed(0.25);
    await _clip?.play();
  }

  @override
  Widget build(BuildContext context) {
    final clip = _clip;
    return HitOnlyRegion(
      child: Column(
        children: [
          // Side by side where there is room, so that a turned phone keeps
          // most of its height for the feed.
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                container: true,
                identifier: 'control.media_player.app',
                child: Text('App hidden $_timesHidden times'),
              ),
              Semantics(
                container: true,
                identifier: 'control.media_player.rows',
                child: Text('Rows made $_rowsMade'),
              ),
              Semantics(
                container: true,
                identifier: 'control.media_player.backs',
                child: Text('Clip went back $_timesWentBack times'),
              ),
              if (clip == null)
                Semantics(
                  container: true,
                  identifier: 'control.media_player.video',
                  child: const Text('Clip gone'),
                )
              else
                _EchoLine(
                  identifier: 'control.media_player.video',
                  name: 'Clip',
                  controller: clip,
                ),
              TextButton(
                onPressed: _start,
                child: const Text(mediaPlayerFeedStartLabel),
              ),
            ],
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => ListView.builder(
                // The clip's row ends a little above the feed's end, so that
                // its whole bar shows also once the lines above have grown.
                controller: _scroll ??= ScrollController(
                  initialScrollOffset: max(
                    0,
                    constraints.maxWidth * 0.75 * (_clipRow + 1) -
                        constraints.maxHeight +
                        _spaceUnderRow,
                  ),
                ),
                itemCount: 40,
                itemBuilder: (context, index) => index == _clipRow
                    ? _ClipRow(onMade: _rowMade, onGone: _rowGone)
                    : AspectRatio(
                        aspectRatio: 4 / 3,
                        child: Center(child: Text('Row $index')),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The feed's row with the clip.
class _ClipRow extends StatefulWidget {
  const _ClipRow({required this.onMade, required this.onGone});

  final ValueChanged<VideoFileController> onMade;
  final ValueChanged<VideoFileController> onGone;

  @override
  State<_ClipRow> createState() => _ClipRowState();
}

class _ClipRowState extends State<_ClipRow> {
  final _video = VideoFileController(mediaPlayerFixtureClip);

  @override
  void initState() {
    super.initState();
    widget.onMade(_video);
  }

  @override
  void dispose() {
    widget.onGone(_video);
    _video.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StratumVideoPlayer(
    controller: _video,
    semanticLabel: mediaPlayerFixtureVideoLabel,
  );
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
