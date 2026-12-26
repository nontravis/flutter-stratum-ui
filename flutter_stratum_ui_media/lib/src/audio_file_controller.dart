import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/src/asset_cache.dart';
import 'package:flutter_stratum_ui_media/src/audio_interruptions.dart';
import 'package:flutter_stratum_ui_media/src/phone_background.dart';
import 'package:flutter_stratum_ui_media/src/temp_file.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui_media/src/temp_file_web.dart';
import 'package:flutter_stratum_ui_media/src/web_activation_stub.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui_media/src/web_activation_web.dart';
import 'package:flutter_stratum_ui_media/src/web_volume_stub.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui_media/src/web_volume_web.dart';

/// How long a play may take to start where the browser may refuse it, since a
/// refused one never answers. A browser refuses only a page nobody pressed, so
/// on a pressed one a start waits as long as it takes.
const _playLimit = Duration(seconds: 3);

/// Plays an audio [source] on all six platforms, from the first [load] or
/// [play] on.
///
/// It takes no request headers, and on the web no file path: it then fails
/// with no retry, so load the file in the app and pass [MediaSource.bytes].
/// A refused play leaves it ready and paused.
///
/// On Android and iOS it pauses when the app goes to the background, for a
/// call or another app's sound, and when headphones disconnect, and nothing
/// resumes by itself. Once none of this package's players plays, at an end, a
/// failure, or a disposal, it gives the audio back to the app that had it.
///
/// For a web address the engine's own log lines are dropped, since they print
/// the whole address, with any signature in it; a debug build reports why one
/// failed, with the address cut to its origin.
///
/// A file that loads is no proof that it plays: on Apple platforms broken
/// bytes may load and end at once.
class AudioFileController extends MediaPlaybackController {
  new(super.source, {super.pausesOthers});

  // MARK: - Properties

  @visibleForTesting
  bool isWeb = kIsWeb;

  @visibleForTesting
  Future<bool> Function() checkWebVolume = canSetWebVolume;

  @visibleForTesting
  bool? Function() pageActivation = hasPageActivation;

  bool _canSetVolume = true;
  AudioPlayer? _player;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  Future<void>? _loading;

  /// Ends at the disposal, since the engine may never answer after it.
  final Completer<void> _gone = Completer();

  /// Ends the wait for a start that was given up.
  Completer<void> _abandoned = Completer();

  /// The temporary file of this player's bytes.
  String? _bytesFile;
  late final _interruptions = AudioInterruptions(
    onInterrupt: _pauseFromSystem,
    isWeb: isWeb,
  );
  PhoneBackground? _background;

  /// Whether the engine holds the source, so that it takes a seek.
  bool _isPrepared = false;

  /// The position to send next, and the run that sends one seek at a time:
  /// the engine ends every waiting seek on the first one it completes. While it
  /// runs, the engine's positions are older than the value's.
  Duration? _wanted;
  Future<void>? _seeking;

  /// Rises with each start and stop, so that a late answer is dropped.
  int _attempt = 0;

  /// How many seeks were sent to the engine.
  int _sentSeeks = 0;

  /// Whether a seek was under way when the clip last ended, and so may land
  /// after the engine's own seek back to the start.
  bool _isSeekLate = false;

  @override
  bool get canSetVolume => _canSetVolume;

  // MARK: - Commands

  @override
  Future<void> load() {
    if (isDisposed || value.phase == MediaPlaybackPhase.ready) {
      return Future.value();
    }
    if (_loading case final loading?) return loading;
    final done = Completer<void>();
    // Set before the load tells anyone, so that a listener joins this one.
    final loading = _loading = Future.any([done.future, _gone.future]);
    unawaited(
      _load().whenComplete(() {
        if (identical(_loading, loading)) _loading = null;
        done.complete();
      }),
    );
    return loading;
  }

  @override
  Future<void> play() async {
    if (isDisposed) return;
    if (value.isPlaying) return _loading ?? Future.value();
    final phase = value.phase;
    final wasEnded = value.isEnded;
    // Before the value, whose telling may pause or dispose of it again.
    _interruptions.claim();
    value = value.copyWith(
      isPlaying: true,
      isEnded: false,
      // The engine keeps the clip at its start after the end.
      position: value.isEnded ? Duration.zero : value.position,
      phase: phase == MediaPlaybackPhase.failed
          ? MediaPlaybackPhase.loading
          : phase,
      failure: null,
    );
    if (isDisposed || !value.isPlaying) return;
    if (phase != MediaPlaybackPhase.ready) return load();
    if (_player case final player?) {
      // Each engine seeks back by itself at an end, but a seek under way then
      // may land after that. With no known length, Android seeks nowhere and
      // answers no seek.
      if (wasEnded && _isSeekLate && value.duration != null) {
        unawaited(_seek(player, Duration.zero));
      }
      _interruptions.retry();
      await Future.any([_start(player), _gone.future]);
    }
  }

  @override
  Future<void> pause() async {
    if (isDisposed) return;
    final wasPlaying = value.isPlaying;
    _attempt++;
    _abandon();
    _interruptions.suspend();
    value = value.copyWith(isPlaying: false);
    // A listener may have played it again.
    if (isDisposed || value.isPlaying) return;
    final player = _player;
    if (player == null || !_isPrepared) return;
    final attempt = _attempt;
    final sentSeeks = _sentSeeks;
    await _run(player.pause);
    if (!wasPlaying) return;
    // Positions come once per frame, and a hidden window runs none, so the
    // value may be far behind the place the clip plays on from.
    final places = <Duration?>[];
    await _run(() async => places.add(await player.getCurrentPosition()));
    if (attempt != _attempt || !_isCurrent(player)) return;
    if (_seeking != null || sentSeeks != _sentSeeks) return;
    if (places.firstOrNull case final place?) {
      value = value.copyWith(position: place);
    }
  }

  @override
  Future<void> seek(Duration position) async {
    if (isDisposed) return;
    final length = value.duration;
    var target = position.isNegative ? Duration.zero : position;
    if (length != null && target > length) target = length;
    value = value.copyWith(position: target, isEnded: false);
    final player = _player;
    // A listener may have sought again, and the newest one wins.
    if (player != null && _isPrepared) await _seek(player, value.position);
  }

  @override
  Future<void> setVolume(double volume) async {
    if (isDisposed) return;
    value = value.copyWith(volume: volume.clamp(0, 1));
    await _sendVolume();
  }

  @override
  Future<void> setMuted(bool isMuted) async {
    if (isDisposed) return;
    value = value.copyWith(isMuted: isMuted);
    await _sendVolume();
  }

  @override
  Future<void> setSpeed(double speed) async {
    if (isDisposed) return;
    value = value.copyWith(speed: speed);
    if (_player case final player?) {
      await _run(() => player.setPlaybackRate(speed));
    }
  }

  // MARK: - Lifecycle

  @override
  void dispose() {
    if (isDisposed) return;
    _attempt++;
    _gone.complete();
    _background?.dispose();
    _interruptions.dispose(after: _release());
    super.dispose();
  }

  // MARK: - Private Methods

  Future<void> _load() async {
    if (_refusal() case final reason?) return _refuse(reason);
    value = value.copyWith(
      phase: MediaPlaybackPhase.loading,
      isEnded: false,
      failure: null,
    );
    // A listener may have disposed of it.
    if (isDisposed) return;
    AudioPlayer? player;
    try {
      _background ??= PhoneBackground(onLeave: _pauseFromSystem, isWeb: isWeb);
      final webVolume = isWeb ? checkWebVolume() : null;
      await _interruptions.prepare();
      if (isDisposed) return;
      player = _open();
      await player.setReleaseMode(ReleaseMode.stop);
      // `AudioInterruptions` holds the focus. An engine that holds it too
      // starts again by itself after a short loss.
      if (!isWeb && defaultTargetPlatform == TargetPlatform.android) {
        await player.setAudioContext(
          AudioContext(
            android: const AudioContextAndroid(
              audioFocus: AndroidAudioFocus.none,
            ),
          ),
        );
      }
      if (!_isCurrent(player)) return;
      await _setSource(player);
      if (webVolume != null) _canSetVolume = await webVolume;
      if (!_isCurrent(player)) return;
      _isPrepared = true;
      // Sent before the value reads ready, so that each comes before a play.
      await player.setVolume(_engineVolume);
      if (value.speed != 1) await player.setPlaybackRate(value.speed);
      if (value.position > Duration.zero) await _seek(player, value.position);
      if (!_isCurrent(player)) return;
      value = value.copyWith(phase: MediaPlaybackPhase.ready);
      // Not awaited, so that a failure meanwhile can be loaded again at once.
      if (value.isPlaying) unawaited(_start(player));
    } on Object catch (error, stack) {
      // A newer load, or a disposal, gave this player up.
      if (player != null && !_isCurrent(player)) return;
      // The engine logs the error itself, except for a web address.
      _reportWebFailure(error, stack);
      _fail(canRetry: true);
    }
  }

  /// Tells a debug build why a web address failed, since the engine's own log
  /// lines are dropped for one.
  void _reportWebFailure(Object error, [StackTrace? stack]) {
    if (source is! MediaNetworkSource) return;
    assert(() {
      _report(_withoutAddress(error), stack, 'while playing a web address');
      return true;
    }(), '');
  }

  void _report(Object error, StackTrace? stack, String doing) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'flutter_stratum_ui_media',
        context: ErrorDescription(doing),
      ),
    );
  }

  /// Why the engine cannot take [source]; null when it can.
  String? _refusal() => switch (source) {
    MediaNetworkSource(:final headers) when headers.isNotEmpty =>
      'The audio engine sends no request headers.',
    MediaFileSource() when isWeb => 'A browser plays no file path.',
    _ => null,
  };

  void _refuse(String reason) {
    assert(() {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: UnsupportedError(
            '$reason Load the file in the app and pass MediaSource.bytes. '
            '$source',
          ),
          library: 'flutter_stratum_ui_media',
          context: ErrorDescription('while loading an audio source'),
        ),
      );
      return true;
    }(), '');
    _fail(canRetry: false);
  }

  AudioPlayer _open() {
    final player = _player = _create();
    _subscriptions.addAll([
      player.eventStream.listen(
        (event) {
          if (event.eventType != AudioEventType.duration) return;
          final length = event.duration;
          if (length != null && length > Duration.zero) {
            // A seek kept from before the load may be past the end.
            final position = value.position;
            value = value.copyWith(
              duration: length,
              position: position > length ? length : position,
            );
          }
        },
        onError: (Object error) {
          // A load reports its own failure; this is one during playback.
          if (value.phase != MediaPlaybackPhase.ready) return;
          _reportWebFailure(error);
          _fail(canRetry: true);
        },
      ),
      player.onPlayerComplete.listen((_) {
        _attempt++;
        _isSeekLate = _seeking != null;
        // A seek still waiting would move the ended clip.
        _wanted = null;
        _interruptions.finish();
        value = value.copyWith(isPlaying: false, isEnded: true);
      }, onError: (Object _) {}),
      player.onPositionChanged.listen((position) {
        // A clip that does not play does not move, so the value holds its
        // place: the engine still reports the place before a seek or a load.
        if (_seeking != null || !value.isPlaying) return;
        if (value.phase != MediaPlaybackPhase.ready) return;
        value = value.copyWith(position: position);
      }),
    ]);
    return player;
  }

  /// The engine prints a failed source in full, from the zone that made the
  /// player.
  AudioPlayer _create() {
    if (source is! MediaNetworkSource) return AudioPlayer();
    // The engine listens to its global log from the zone of the first call,
    // which must not be the silent one.
    unawaited(AudioPlayer.global.ensureInitialized().catchError((Object _) {}));
    return runZoned(
      AudioPlayer.new,
      zoneSpecification: ZoneSpecification(print: (_, _, _, _) {}),
    );
  }

  Future<void> _setSource(AudioPlayer player) async {
    switch (source) {
      case MediaNetworkSource(:final uri):
        await player.setSourceUrl('$uri');
      case MediaFileSource(:final path):
        await player.setSourceDeviceFile(path);
      case MediaAssetSource(:final name, :final package):
        player.audioCache = assetCache;
        await player.setSourceAsset(
          package == null ? name : 'packages/$package/$name',
        );
      // Here the engine would write a file named by the bytes alone, which two
      // players of one clip then share.
      case MediaBytesSource(:final bytes, :final mimeType) when _needsFile:
        final path = await writeTempFile(bytes);
        if (!_isCurrent(player)) return deleteTempFile(path);
        _bytesFile = path;
        await player.setSourceDeviceFile(path, mimeType: mimeType);
      case MediaBytesSource(:final bytes, :final mimeType):
        await player.setSourceBytes(bytes, mimeType: mimeType);
    }
  }

  bool get _needsFile =>
      !isWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.linux);

  Future<void> _start(AudioPlayer player) async {
    final attempt = ++_attempt;
    final isGranted = await _interruptions.activate();
    if (attempt != _attempt || !_isCurrent(player)) return;
    if (!isGranted) {
      _interruptions.finish();
      value = value.copyWith(isPlaying: false);
      return;
    }
    final isPressed = pageActivation() ?? false;
    final abandoned = _abandoned.future;
    final resumed = player.resume();
    // A play that answers after it was given up would sound with a paused
    // value.
    unawaited(
      resumed
          .then((_) async {
            if (_isCurrent(player) && !value.isPlaying) await player.pause();
          })
          .catchError((Object _) {}),
    );
    try {
      await (isPressed
          ? Future.any([resumed, abandoned])
          : resumed.timeout(_playLimit));
    } on Object {
      if (attempt != _attempt || !_isCurrent(player)) return;
      final paused = _run(player.pause);
      // Before the value, whose telling may play it again.
      _interruptions.finish(after: paused);
      value = value.copyWith(isPlaying: false);
      await paused;
    }
  }

  Future<void> _seek(AudioPlayer player, Duration position) {
    _wanted = position;
    return _seeking ??= _sendSeeks(player);
  }

  Future<void> _sendSeeks(AudioPlayer player) async {
    while (_isCurrent(player)) {
      final position = _wanted;
      if (position == null) break;
      _wanted = null;
      _sentSeeks++;
      await _run(() => player.seek(position));
    }
    if (identical(player, _player)) _seeking = null;
  }

  double get _engineVolume => value.isMuted ? 0 : value.volume;

  Future<void> _sendVolume() async {
    if (_player case final player?) {
      await _run(() => player.setVolume(_engineVolume));
    }
  }

  void _pauseFromSystem() => unawaited(pause());

  bool _isCurrent(AudioPlayer player) =>
      !isDisposed && identical(player, _player);

  void _fail({required bool canRetry}) {
    if (isDisposed) return;
    _attempt++;
    _loading = null;
    _interruptions.finish(after: _release());
    value = value.copyWith(
      phase: MediaPlaybackPhase.failed,
      isPlaying: false,
      failure: MediaPlaybackFailure(canRetry: canRetry),
    );
  }

  void _abandon() {
    _abandoned.complete();
    _abandoned = Completer();
  }

  /// Gives the engine's player back; a later load opens a new one.
  /// Its future ends once the engine is silent.
  Future<void> _release() {
    final player = _player;
    _player = null;
    _isPrepared = false;
    _wanted = null;
    _seeking = null;
    _abandon();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    if (player == null) return Future.value();
    final stopped = player.stop().catchError((Object _) {});
    // Nothing waits on a player that is going, and it may not have opened.
    unawaited(player.dispose().catchError((Object _) {}));
    if (_bytesFile case final path?) {
      _bytesFile = null;
      unawaited(stopped.whenComplete(() => deleteTempFile(path)));
    }
    return stopped;
  }

  /// Runs an engine command, so that a command's future never throws.
  Future<void> _run(Future<void> Function() command) async {
    try {
      await command();
    } on Object catch (error, stack) {
      if (isDisposed) return;
      _report(
        source is MediaNetworkSource ? _withoutAddress(error) : error,
        stack,
        'while commanding the audio engine',
      );
    }
  }

  /// An engine error may quote the address it failed on.
  String _withoutAddress(Object error) {
    final kind = error is PlatformException
        ? 'PlatformException(${error.code})'
        : '${error.runtimeType}';
    return '$kind on $source';
  }
}
