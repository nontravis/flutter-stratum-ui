import 'dart:async';

import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../display/image_knobs.dart';
import '../kit/accessibility_scenarios.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// The sound the Playground plays, 51 seconds of soft tones.
const sampleAudioSource = MediaSource.asset('assets/sample_audio.mp3');

/// The clip the video Playground plays, 20 seconds of a moving test picture
/// with a soft tone.
const sampleVideoSource = MediaSource.asset('assets/sample_clip.mp4');

/// The length of [sampleAudioSource], which the sample states take too.
const sampleLength = Duration(seconds: 51);

/// Where the design's sample stands.
const samplePosition = Duration(seconds: 25);

/// A clip that can play, standing where the design's sample does.
const sampleReady = MediaPlaybackValue(
  phase: MediaPlaybackPhase.ready,
  position: samplePosition,
  duration: sampleLength,
);

/// A live stream that plays, which states no length.
const _live = MediaPlaybackValue(
  phase: MediaPlaybackPhase.ready,
  position: samplePosition,
  isPlaying: true,
  isLive: true,
);

const _failed = MediaPlaybackValue(
  phase: MediaPlaybackPhase.failed,
  failure: MediaPlaybackFailure(canRetry: true),
);

const _englishCaptions = '''
WEBVTT

00:00.000 --> 00:05.000
A moving test picture with a soft tone.

00:05.000 --> 00:10.000
Captions follow the clip.

00:10.000 --> 00:15.000
Turn them off in the settings menu,
or press C.

00:15.000 --> 00:20.000
This line stays to the end.
''';

const _thaiCaptions = '''
WEBVTT

00:00.000 --> 00:05.000
ภาพทดสอบเคลื่อนไหวกับเสียงเบา ๆ

00:05.000 --> 00:10.000
คำบรรยายเดินตามคลิป

00:10.000 --> 00:15.000
ปิดได้ในเมนูตั้งค่า
หรือกดปุ่ม C

00:15.000 --> 00:20.000
บรรทัดนี้อยู่จนจบ
''';

/// The English and the Thai track of the sample clips.
final sampleCaptionTracks = <MediaCaptionTrack>[
  readCaptionTrack(
    _englishCaptions,
    label: 'English',
    language: const Locale('en'),
  ),
  readCaptionTrack(_thaiCaptions, label: 'ไทย', language: const Locale('th')),
];

/// A picture that never arrives, so its ThumbHash blur stays on screen. Its
/// key never comes, so no load of it stands in the image cache for the rest of
/// the process.
class NeverArrivingPicture extends ImageProvider<Object> {
  const NeverArrivingPicture();

  @override
  Future<Object> obtainKey(ImageConfiguration configuration) =>
      Completer<Object>().future;
}

/// The `labels` knob the media player pages offer.
final mediaLabelPresets = <Preset<MediaPlayerLabels>>[
  const Preset.none(),
  Preset(
    'Custom words',
    (context) => MediaPlayerLabels(
      play: const SampleText(
        th: 'ฟังบทความ',
        en: 'Listen to the article',
      ).of(context),
    ),
  ),
];

/// Builds a player that holds [value].
typedef MediaPlayerScene = Widget Function(
  MediaPlaybackValue value, {
  bool disabled,
});

/// The states the High contrast scenario names, with the cue that carries each
/// beside the color.
List<AccessibilityState> mediaPlaybackStates(MediaPlayerScene player) => [
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'วงหมุนแทนไอคอนเล่น',
      en: 'A spinner in place of the play icon',
    ),
    build: (context) => player(
      const MediaPlaybackValue(
        phase: MediaPlaybackPhase.loading,
        isPlaying: true,
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'เล่นไม่ได้', en: 'Failed'),
    cue: const SampleText(
      th: 'ข้อความ และปุ่มลองอีกครั้ง',
      en: 'A message and a Retry button',
    ),
    build: (context) => player(_failed),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ถ่ายทอดสด', en: 'Live stream'),
    cue: const SampleText(
      th: 'ไม่มีเวลา และรางว่างไม่มีปุ่มจับ',
      en: 'No times, and an empty rail with no handle',
    ),
    build: (context) => player(_live),
  ),
  AccessibilityState(
    name: const SampleText(th: 'เล่นจบ', en: 'Ended'),
    cue: const SampleText(th: 'ไอคอนเล่นซ้ำ', en: 'A replay icon'),
    build: (context) =>
        player(sampleReady.copyWith(isEnded: true, position: sampleLength)),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีจุดหยุดของ Tab',
      en: 'Half opacity and no Tab stop',
    ),
    build: (context) => player(sampleReady, disabled: true),
  ),
];

/// The motion of a jump in the clip.
MotionTrigger mediaPositionTrigger(MediaPlayerScene player) => MotionTrigger(
  label: const SampleText(th: 'ข้ามไปที่ 40 วินาที', en: 'Jump to 40 seconds'),
  build: (context, triggered) => player(
    sampleReady.copyWith(
      position: triggered ? const Duration(seconds: 40) : samplePosition,
    ),
  ),
);

/// The drags of an audio player, each with its other way.
const mediaGestureAlternatives = [
  GestureAlternative(
    gesture: SampleText(th: 'ลากแถบเวลา', en: 'Drag the track'),
    alternative: SampleText(
      th: 'แตะราง หรือกดปุ่มลูกศร',
      en: 'Tap the track, or press an arrow key',
    ),
  ),
  GestureAlternative(
    gesture: SampleText(th: 'ลากแถบเสียง', en: 'Drag the volume'),
    alternative: SampleText(
      th: 'แตะราง หรือกดปุ่มขึ้นและลง',
      en: 'Tap the track, or press Up or Down',
    ),
  ),
];

/// The `controller` knob: the real sample file, which builds no value, then a
/// sample controller held in one state.
final playbackStatePresets = <Preset<MediaPlaybackValue>>[
  Preset('Real file', (context) => null),
  _state('Idle', const MediaPlaybackValue()),
  _state(
    'Loading',
    const MediaPlaybackValue(
      phase: MediaPlaybackPhase.loading,
      isPlaying: true,
    ),
  ),
  _state('Playing', sampleReady.copyWith(isPlaying: true)),
  _state('Paused', sampleReady),
  _state('Stalled', sampleReady.copyWith(isPlaying: true, isBuffering: true)),
  _state('Muted', sampleReady.copyWith(isMuted: true)),
  _state('Ended', sampleReady.copyWith(isEnded: true, position: sampleLength)),
  _state('Failed, retry', _failed),
  _state(
    'Failed for good',
    _failed.copyWith(failure: const MediaPlaybackFailure(canRetry: false)),
  ),
  _state('No length', sampleReady.copyWith(duration: null)),
  _state('Live stream', _live),
  _state(
    'Over an hour',
    sampleReady.copyWith(
      position: const Duration(minutes: 25),
      duration: const Duration(hours: 1, minutes: 2, seconds: 3),
    ),
  ),
];

Preset<MediaPlaybackValue> _state(String name, MediaPlaybackValue value) =>
    Preset(name, (context) => value);

/// The commands of a controller that plays nothing: it holds the value a story
/// gives it and answers each command by changing that value.
mixin _SampleCommands on MediaPlaybackController {
  @override
  bool get canSetVolume => true;

  @override
  Future<void> load() async {
    if (value.phase == MediaPlaybackPhase.ready) return;
    value = value.copyWith(
      phase: MediaPlaybackPhase.ready,
      failure: null,
      duration: value.duration ?? sampleLength,
    );
  }

  /// Says it plays in the value it sets at once, so that a [pause] that
  /// follows cancels the play.
  @override
  Future<void> play() async {
    // A loading clip keeps loading, so that its spinner stays.
    final isLoading = value.phase == MediaPlaybackPhase.loading;
    value = value.copyWith(
      phase: isLoading ? value.phase : MediaPlaybackPhase.ready,
      failure: null,
      duration: isLoading || value.phase == MediaPlaybackPhase.ready
          ? value.duration
          : value.duration ?? sampleLength,
      isPlaying: true,
      isEnded: false,
      position: value.isEnded ? Duration.zero : value.position,
    );
  }

  @override
  Future<void> pause() async =>
      value = value.copyWith(isPlaying: false, isBuffering: false);

  @override
  Future<void> seek(Duration position) async {
    if (value.isLive) return;
    final length = value.duration;
    var next = position.isNegative ? Duration.zero : position;
    if (length != null && next > length) next = length;
    value = value.copyWith(position: next, isEnded: false);
  }

  @override
  Future<void> setVolume(double volume) async =>
      value = value.copyWith(volume: volume.clamp(0, 1));

  @override
  Future<void> setMuted(bool isMuted) async =>
      value = value.copyWith(isMuted: isMuted);

  @override
  Future<void> setSpeed(double speed) async =>
      value = value.copyWith(speed: speed);
}

/// A sample audio controller.
class SamplePlaybackController extends MediaPlaybackController
    with _SampleCommands {
  SamplePlaybackController(
    MediaPlaybackValue initial, {
    super.pausesOthers = false,
  }) : super(sampleAudioSource) {
    value = initial;
  }
}

/// A sample video controller, whose picture is a still.
class SampleVideoController extends VideoPlaybackController
    with _SampleCommands {
  SampleVideoController(
    MediaPlaybackValue initial, {
    super.pausesOthers = false,
    super.captionTrack,
  }) : super(sampleVideoSource) {
    value = initial;
  }

  @override
  Size? get pictureSize => const Size(480, 360);

  @override
  Widget buildView(BuildContext context) => const Image(
    image: AssetImage(sampleSunsetPath),
    fit: BoxFit.cover,
    excludeFromSemantics: true,
  );
}

/// A sample video controller of a clip that failed, and fails at each Retry.
class SampleFailingVideoController extends SampleVideoController {
  SampleFailingVideoController() : super(_failed);

  @override
  Future<void> load() async => value = _failed;

  @override
  Future<void> play() async => value = _failed;
}

/// The controller of an audio page: the sample file, or a sample held in
/// [value].
MediaPlaybackController makeSampleAudio(
  MediaPlaybackValue? value, {
  required bool pausesOthers,
}) => value == null
    ? AudioFileController(sampleAudioSource, pausesOthers: pausesOthers)
    : SamplePlaybackController(value, pausesOthers: pausesOthers);

/// The controller of the video page: the sample clip, or a sample held in
/// [value].
VideoPlaybackController makeSampleVideo(
  MediaPlaybackValue? value, {
  required bool pausesOthers,
}) => value == null
    ? VideoFileController(sampleVideoSource, pausesOthers: pausesOthers)
    : SampleVideoController(value, pausesOthers: pausesOthers);

/// Makes one controller per mounted story and disposes of it.
class SamplePlaybackHost<C extends MediaPlaybackController>
    extends StatefulWidget {
  const SamplePlaybackHost({
    super.key,
    required this.value,
    this.pausesOthers = false,
    required this.create,
    required this.builder,
  });

  /// The state a sample controller starts in; null plays the sample file.
  final MediaPlaybackValue? value;

  final bool pausesOthers;

  final C Function(MediaPlaybackValue? value, {required bool pausesOthers})
  create;

  final Widget Function(BuildContext context, C controller) builder;

  @override
  State<SamplePlaybackHost<C>> createState() => _SamplePlaybackHostState<C>();
}

class _SamplePlaybackHostState<C extends MediaPlaybackController>
    extends State<SamplePlaybackHost<C>> {
  late C _controller = _make();

  @override
  void didUpdateWidget(SamplePlaybackHost<C> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value &&
        oldWidget.pausesOthers == widget.pausesOthers) {
      return;
    }
    _controller.dispose();
    _controller = _make();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);

  C _make() => widget.create(widget.value, pausesOthers: widget.pausesOthers);
}
