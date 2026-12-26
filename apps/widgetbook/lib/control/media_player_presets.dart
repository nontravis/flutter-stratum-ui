import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/accessibility_scenarios.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// The sound the Playground plays, 51 seconds of soft tones.
const sampleAudioSource = MediaSource.asset('assets/sample_audio.mp3');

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

const _failed = MediaPlaybackValue(
  phase: MediaPlaybackPhase.failed,
  failure: MediaPlaybackFailure(canRetry: true),
);

/// The `labels` knob both audio player pages offer.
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

/// A controller that plays nothing: it holds the value a story gives it and
/// answers each command by changing that value.
class SamplePlaybackController extends MediaPlaybackController {
  SamplePlaybackController(
    MediaPlaybackValue initial, {
    super.pausesOthers = false,
  }) : super(sampleAudioSource) {
    value = initial;
  }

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

/// Makes one controller per mounted story and disposes of it.
class SamplePlaybackHost extends StatefulWidget {
  const SamplePlaybackHost({
    super.key,
    required this.value,
    this.pausesOthers = false,
    required this.builder,
  });

  /// The state a [SamplePlaybackController] starts in; null plays
  /// [sampleAudioSource] through an [AudioFileController].
  final MediaPlaybackValue? value;

  final bool pausesOthers;

  final Widget Function(
    BuildContext context,
    MediaPlaybackController controller,
  )
  builder;

  @override
  State<SamplePlaybackHost> createState() => _SamplePlaybackHostState();
}

class _SamplePlaybackHostState extends State<SamplePlaybackHost> {
  late MediaPlaybackController _controller = _make();

  @override
  void didUpdateWidget(SamplePlaybackHost oldWidget) {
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

  MediaPlaybackController _make() => switch (widget.value) {
    final value? => SamplePlaybackController(
      value,
      pausesOthers: widget.pausesOthers,
    ),
    null => AudioFileController(
      sampleAudioSource,
      pausesOthers: widget.pausesOthers,
    ),
  };
}
