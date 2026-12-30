import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';
import 'package:meta/meta.dart';

/// What a controller that waits takes for a clip with no source of its own.
/// Nothing plays it: the live mark of a source is all that is read of it.
const MediaSource _noSource = MediaSource.asset('');

/// Stands in for a clip's own controller until its first load or play, with no
/// engine: it runs the clip's fetch as the players' own loading and failure,
/// then hands over.
///
/// It keeps the volume and the mute set meanwhile, for the controller that
/// follows. One with no handover stands for a clip that is not
/// in view and plays nothing.
@internal
mixin MediaViewerWaiting on MediaPlaybackController {
  /// Gets what the clip plays from; null when that is at hand.
  Future<void> Function()? get fetch;

  /// Runs once the clip can have its own controller, told whether it still is
  /// to play.
  Future<void> Function({required bool plays})? get onReady;

  Future<void>? _running;

  /// Whether a pause came after the last load or play, so a fetch that ends
  /// hands nothing over: its clip was stopped, or its page left.
  bool _isCancelled = false;

  @override
  bool get canSetVolume => true;

  @override
  Future<void> load() {
    _isCancelled = false;
    return _running ?? _start(plays: false);
  }

  @override
  Future<void> play() {
    _isCancelled = false;
    final running = _running;
    if (running == null) return _start(plays: true);
    value = value.copyWith(isPlaying: true);
    return running;
  }

  /// The fetch goes on for the next play, which then finds the file at hand.
  @override
  Future<void> pause() async {
    _isCancelled = true;
    value = value.copyWith(isPlaying: false);
  }

  /// Shows that the clip got no controller of its own; a new try can help.
  void fail() => value = value.copyWith(
    phase: MediaPlaybackPhase.failed,
    failure: const MediaPlaybackFailure(canRetry: true),
    isPlaying: false,
  );

  /// A clip with no length yet has no place to seek to.
  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> setVolume(double volume) async =>
      value = value.copyWith(volume: volume);

  @override
  Future<void> setMuted(bool isMuted) async =>
      value = value.copyWith(isMuted: isMuted);

  /// The viewer offers no speed before the clip has its own controller.
  @override
  Future<void> setSpeed(double speed) async {}

  Future<void> _start({required bool plays}) {
    final fetch = this.fetch;
    final onReady = this.onReady;
    if (isDisposed || onReady == null) return Future.value();
    if (fetch == null) return onReady(plays: plays);
    value = value.copyWith(
      phase: MediaPlaybackPhase.loading,
      failure: null,
      isPlaying: plays,
    );
    return _running = _run(fetch, onReady);
  }

  Future<void> _run(
    Future<void> Function() fetch,
    Future<void> Function({required bool plays}) onReady,
  ) async {
    try {
      await fetch();
    } on Object {
      // The file cache has reported it.
      _running = null;
      return fail();
    }
    _running = null;
    if (isDisposed) return;
    final plays = value.isPlaying;
    value = value.copyWith(phase: MediaPlaybackPhase.idle, isPlaying: false);
    if (!_isCancelled) await onReady(plays: plays);
  }
}

/// The [MediaViewerWaiting] of a video.
@internal
class MediaViewerWaitingController extends VideoPlaybackController
    with MediaViewerWaiting {
  new({MediaSource? source, this.fetch, this.onReady})
    : super(source ?? _noSource);

  @override
  final Future<void> Function()? fetch;

  @override
  final Future<void> Function({required bool plays})? onReady;

  @override
  Size? get pictureSize => null;

  @override
  Widget buildView(BuildContext context) => const SizedBox.shrink();
}

/// The [MediaViewerWaiting] of a sound, whose player words a failure as a
/// sound's.
@internal
class MediaViewerWaitingAudioController extends MediaPlaybackController
    with MediaViewerWaiting {
  new({MediaSource? source, this.fetch, this.onReady})
    : super(source ?? _noSource);

  @override
  final Future<void> Function()? fetch;

  @override
  final Future<void> Function({required bool plays})? onReady;
}
