import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';

/// An audio controller with no engine: it records each command and answers it
/// at once, and a test sets any [value] itself.
class FakePlaybackController extends MediaPlaybackController
    with _FakePlayback {
  new({
    MediaSource source = const MediaSource.asset('clip.mp3'),
    super.pausesOthers,
    super.captionTrack,
    super.onCaptionChanged,
    this.canSetVolume = true,
  }) : super(source);

  @override
  final bool canSetVolume;
}

/// A [FakePlaybackController] for a video; its view is an empty box that has
/// [viewKey].
class FakeVideoPlaybackController extends VideoPlaybackController
    with _FakePlayback {
  new({
    MediaSource source = const MediaSource.asset('clip.mp4'),
    super.pausesOthers,
    super.captionTrack,
    super.onCaptionChanged,
    this.canSetVolume = true,
    this.pictureSize,
  }) : super(source);

  static const viewKey = Key('fake video view');

  @override
  final bool canSetVolume;

  @override
  Size? pictureSize;

  /// Whether the clip played before the test began.
  bool wasPlayedBefore = false;

  @override
  bool get wasPlayAsked => wasPlayedBefore || super.wasPlayAsked;

  @override
  bool get hasPlayed => wasPlayedBefore || super.hasPlayed;

  @override
  Widget buildView(BuildContext context) => const SizedBox(key: viewKey);
}

mixin _FakePlayback on MediaPlaybackController {
  /// Each command the controller took, in order, such as `play` or
  /// `seek 0:00:05.000000`.
  final List<String> commands = [];

  /// How many times a load opened the engine.
  int openCount = 0;

  /// The failure the next load ends in; null lets it succeed.
  MediaPlaybackFailure? nextLoadFailure;

  /// Holds each load open until it completes; null lets a load end at once.
  Completer<void>? loadGate;

  /// Whether the platform refuses each play, as a browser does.
  bool refusesPlay = false;

  /// Holds the engine's answer to each seek until it completes; null lets a
  /// seek end at once.
  Completer<void>? seekGate;

  Future<void>? _loading;
  int _pendingSeeks = 0;

  /// A position the engine reports, which the controller drops while a seek
  /// waits, as it may be an older one.
  void reportPosition(Duration position) {
    if (_pendingSeeks == 0) value = value.copyWith(position: position);
  }

  @override
  set value(MediaPlaybackValue next) => super.value = next;

  @override
  Future<void> load() {
    commands.add('load');
    return _loading ??= _open(isPlaying: false);
  }

  @override
  Future<void> play() async {
    commands.add('play');
    if (value.phase != MediaPlaybackPhase.ready && _loading == null) {
      _loading = _open(isPlaying: true);
    } else {
      value = value.copyWith(
        isPlaying: true,
        isEnded: false,
        position: value.isEnded ? Duration.zero : value.position,
      );
    }
    await _loading;
    if (refusesPlay) value = value.copyWith(isPlaying: false);
  }

  @override
  Future<void> pause() async {
    commands.add('pause');
    value = value.copyWith(isPlaying: false);
  }

  @override
  Future<void> seek(Duration position) async {
    commands.add('seek $position');
    value = value.copyWith(position: position, isEnded: false);
    if (seekGate case final gate?) {
      _pendingSeeks++;
      await gate.future;
      _pendingSeeks--;
    }
  }

  @override
  Future<void> setVolume(double volume) async {
    commands.add('setVolume $volume');
    value = value.copyWith(volume: volume);
  }

  @override
  Future<void> setMuted(bool isMuted) async {
    commands.add('setMuted $isMuted');
    value = value.copyWith(isMuted: isMuted);
  }

  @override
  Future<void> setSpeed(double speed) async {
    commands.add('setSpeed $speed');
    value = value.copyWith(speed: speed);
  }

  Future<void> _open({required bool isPlaying}) async {
    openCount++;
    value = value.copyWith(
      phase: MediaPlaybackPhase.loading,
      failure: null,
      isPlaying: isPlaying,
    );
    await (loadGate?.future ?? Future<void>.value());
    _loading = null;
    final failure = nextLoadFailure;
    nextLoadFailure = null;
    value = failure == null
        ? value.copyWith(phase: MediaPlaybackPhase.ready)
        : value.copyWith(
            phase: MediaPlaybackPhase.failed,
            failure: failure,
            isPlaying: false,
          );
  }
}
