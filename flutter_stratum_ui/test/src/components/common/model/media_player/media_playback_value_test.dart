import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_cue.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_test/flutter_test.dart';

MediaCaptionCue _cue(int start, int end, String text) {
  return MediaCaptionCue(
    start: Duration(seconds: start),
    end: Duration(seconds: end),
    text: text,
  );
}

String? _captionAt(int seconds, List<MediaCaptionCue> cues) {
  return MediaPlaybackValue(
    position: Duration(seconds: seconds),
    captionTrack: MediaCaptionTrack(
      label: 'English',
      language: const Locale('en'),
      cues: cues,
    ),
  ).caption;
}

void main() {
  test('the caption is the cue at the position, and none between two cues', () {
    final cues = [_cue(1, 3, 'first'), _cue(5, 7, 'second')];

    expect(_captionAt(0, cues), isNull);
    expect(_captionAt(1, cues), 'first');
    expect(_captionAt(3, cues), isNull);
    expect(_captionAt(4, cues), isNull);
    expect(_captionAt(6, cues), 'second');
    expect(_captionAt(7, cues), isNull);
  });

  test('with no track on there is no caption', () {
    expect(const MediaPlaybackValue().caption, isNull);
  });

  test('overlapping cues give the later one', () {
    final early = _cue(1, 9, 'early');
    final late = _cue(4, 6, 'late');

    expect(_captionAt(5, [early, late]), 'late');
    expect(_captionAt(5, [late, early]), 'late');
    expect(_captionAt(5, [early, _cue(1, 9, 'same start')]), 'same start');
    expect(_captionAt(7, [early, late]), 'early');
  });

  test('a value with no duration keeps it empty', () {
    const known = MediaPlaybackValue(duration: Duration(minutes: 1));

    expect(const MediaPlaybackValue().duration, isNull);
    expect(
      const MediaPlaybackValue()
          .copyWith(phase: MediaPlaybackPhase.ready, isPlaying: true)
          .duration,
      isNull,
    );
    expect(known.copyWith(duration: null).duration, isNull);
  });
}
