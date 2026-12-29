import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/src/audio_interruptions.dart';
import 'package:flutter_stratum_ui_media/src/engine_support.dart';
import 'package:flutter_stratum_ui_media/src/phone_background.dart';
import 'package:flutter_stratum_ui_media/src/video_bytes_native.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui_media/src/video_bytes_web.dart';
import 'package:flutter_stratum_ui_media/src/video_engine.dart';
import 'package:flutter_stratum_ui_media/src/video_wakelock.dart';
import 'package:flutter_stratum_ui_media/src/web_volume_stub.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui_media/src/web_volume_web.dart';

/// How long a browser's own pause waits to be taken back, as an end or a
/// rebuffer does at once.
const _settle = Duration(milliseconds: 100);

/// How long after a view came to the page a browser's pause is taken for its
/// move's. Nothing else tells the two apart: the engine passes only the pause,
/// and by then the element is back on the page. So a media key pressed within
/// this time is undone too.
const _moveWindow = Duration(milliseconds: 500);

/// Plays a video [source] on Android, iOS, macOS, Windows, and the web, from
/// the first [load] or [play] on.
///
/// On the web it takes no request headers and no file path: it then fails with
/// no retry, so load the file in the app and pass [MediaSource.bytes]. Bytes
/// become a temporary file, or in a browser a blob address, that goes when the
/// controller does. A web address plays over `http`, `https`, `data`, or
/// `blob`, and on Android also `content` or `rtsp`; it fails the same way with
/// any other scheme. On Windows it
/// takes request headers only for an `https` address on port 443: its engine
/// sends them there whatever the address says, so any other one fails the same
/// way.
///
/// A live stream, marked so on its source, and a clip with no known length have
/// no duration and take no seek; after the end, a play loads it again. Where
/// the engine states a length shorter than the clip, as for an unmarked live
/// stream on an Android phone, a seek to that length can end it early, and the
/// next play starts it over.
///
/// Linux has no video engine here: with none added by the app, a controller is
/// failed with no retry from the start. A play that a browser refuses leaves it
/// ready and paused.
///
/// On Android and iOS it pauses when the app goes to the background, for a call
/// or another app's sound, and when headphones disconnect, and nothing resumes
/// by itself. On Android and the web it keeps the screen on while it plays; the
/// engines do on iOS, macOS, and Windows.
///
/// A debug build reports why a load or a playback failed, with a web address
/// cut to its origin. A failure during playback of a web address names no
/// cause: the engine passes only a text, which may hold the address.
class VideoFileController extends VideoPlaybackController {
  new(
    super.source, {
    super.pausesOthers,
    super.captionTrack,
    super.onCaptionChanged,
  }) {
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.linux &&
        !hasVideoEngine()) {
      _isEngineMissing = true;
      value = value.copyWith(
        phase: MediaPlaybackPhase.failed,
        failure: const MediaPlaybackFailure(canRetry: false),
      );
    }
    // Added first, so that the screen follows the value before any player does.
    addListener(_holdScreen);
  }

  // MARK: - Properties

  @visibleForTesting
  bool isWeb = kIsWeb;

  @visibleForTesting
  Future<bool> Function() checkWebVolume = canSetWebVolume;

  @visibleForTesting
  Future<String> Function(Uint8List, String) writeBytes = createVideoAddress;

  @visibleForTesting
  Future<void> Function(String) deleteBytes = revokeVideoAddress;

  bool _isEngineMissing = false;
  bool _canSetVolume = true;
  VideoEngine? _engine;
  final SharedLoad _loading = SharedLoad();
  final SeekQueue _seeks = SeekQueue();

  /// The file or blob address of this player's bytes.
  String? _address;
  late final _interruptions = AudioInterruptions(
    onInterrupt: _pauseFromSystem,
    onYield: _holdEngine,
    onStalled: _restart,
    isWeb: isWeb,
  );
  PhoneBackground? _background;

  /// Whether the engine is ready, so that it takes a seek.
  bool _isPrepared = false;

  /// Rises with each start and stop, so that a late answer is dropped.
  int _attempt = 0;

  /// What the engine last reported, to see it change.
  bool _wasPlaying = false;
  bool _wasCompleted = false;

  /// Where the clip stood when the engine was asked to play, until it moves on:
  /// a browser's refusal comes in that time.
  Duration? _startingFrom;

  /// The first start the engine was asked for since the clip last moved; a
  /// later start or stop makes [_attempt] differ from it.
  int? _unanswered;

  /// Whether the engine stopped unasked, and has not played since.
  bool _isStopped = false;

  /// Waits to see whether a browser's own pause lasts.
  Timer? _browserPause;

  /// Runs while a view that just came to the page may still be paused for it.
  Timer? _viewMove;

  /// Whether the last stop came in that time.
  bool _isStoppedByMove = false;

  /// How many views of the clip are on the page.
  int _views = 0;

  @override
  bool get canSetVolume => _canSetVolume;

  @override
  Size? get pictureSize => _isPrepared ? _engine?.size : null;

  @override
  Widget buildView(BuildContext context) => switch (_engine) {
    null => const SizedBox.shrink(),
    final engine when isWeb => _ViewArrival(
      key: ObjectKey(this),
      onArrive: _onViewArrived,
      onLeave: () => _views--,
      child: engine.buildView(),
    ),
    final engine => engine.buildView(),
  };

  // MARK: - Commands

  @override
  Future<void> load() {
    if (isDisposed || value.phase == MediaPlaybackPhase.ready) {
      return Future.value();
    }
    return _loading.run(_load);
  }

  @override
  Future<void> play() async {
    if (isDisposed) return;
    if (value.isPlaying) return _loading.pending ?? Future.value();
    final phase = value.phase;
    final wasEnded = value.isEnded;
    // With no length there is no seek back to the start. It may have completed
    // while paused, which ends nothing.
    if (value.duration == null &&
        _isPrepared &&
        (wasEnded || (_engine?.isCompleted ?? false))) {
      unawaited(_release(keepsBytes: true));
      value = value.copyWith(phase: MediaPlaybackPhase.idle);
      if (isDisposed) return;
      return play();
    }
    // Before the value, whose telling may pause or dispose of it again.
    if (value.isMuted) {
      unawaited(_interruptions.silence());
    } else {
      _interruptions.claim();
    }
    value = value.copyWith(
      isPlaying: true,
      isEnded: false,
      position: wasEnded ? Duration.zero : value.position,
      phase: phase == MediaPlaybackPhase.failed
          ? MediaPlaybackPhase.loading
          : phase,
      failure: null,
    );
    if (isDisposed || !value.isPlaying) return;
    final engine = _engine;
    if (phase != MediaPlaybackPhase.ready || engine == null) return load();
    _interruptions.retry();
    await Future.any([_start(engine), _loading.gone]);
  }

  @override
  Future<void> pause() async {
    if (isDisposed) return;
    final wasPlaying = value.isPlaying;
    _attempt++;
    _interruptions.suspend();
    value = value.copyWith(isPlaying: false, isBuffering: false);
    // A listener may have played it again.
    if (isDisposed || value.isPlaying) return;
    final engine = _engine;
    if (engine == null || !_isPrepared) return;
    await Future.any([_halt(engine, readsPlace: wasPlaying), _loading.gone]);
  }

  @override
  Future<void> seek(Duration position) async {
    if (isDisposed) return;
    // A live stream takes none, and so does a ready clip with no length.
    if (value.isLive || (_isPrepared && value.duration == null)) return;
    // A seek during a start is not the clip moving.
    if (_startingFrom != null) _startingFrom = _within(position);
    value = value.copyWith(position: _within(position), isEnded: false);
    final engine = _engine;
    // A listener may have sought again, and the newest one wins.
    if (engine != null && _isPrepared) await _seek(engine, value.position);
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
    final wasMuted = value.isMuted;
    value = value.copyWith(isMuted: isMuted);
    // A listener may have paused it, or disposed of it.
    if (isDisposed || !value.isPlaying || value.isMuted == wasMuted) {
      return _sendVolume();
    }
    if (!value.isMuted) return _takeSound();
    final sent = _sendVolume();
    await Future.wait([sent, _interruptions.silence()]);
  }

  @override
  Future<void> setSpeed(double speed) async {
    if (isDisposed) return;
    value = value.copyWith(speed: speed);
    if (_engine case final engine?) await _run(() => engine.setSpeed(speed));
  }

  // MARK: - Lifecycle

  @override
  void dispose() {
    if (isDisposed) return;
    _attempt++;
    _loading.close();
    _background?.dispose();
    _viewMove?.cancel();
    _interruptions.dispose(after: _release());
    super.dispose();
  }

  // MARK: - Private Methods

  Future<void> _load() async {
    // Android's engine has a player of its own for `rtsp`, and reads `content`
    // as the system's providers give it.
    final isAndroid = !isWeb && defaultTargetPlatform == TargetPlatform.android;
    if (refusedScheme(
          source,
          isWeb: isWeb,
          alsoTakes: isAndroid ? const {'content', 'rtsp'} : const {},
        )
        case final reason?) {
      return _refuse(reason);
    }
    if (_refusal() case final reason?) return _refuse('$reason $source');
    value = value.copyWith(
      phase: MediaPlaybackPhase.loading,
      isEnded: false,
      failure: null,
    );
    // A listener may have disposed of it.
    if (isDisposed) return;
    VideoEngine? engine;
    try {
      _background ??= PhoneBackground(onLeave: _pauseFromSystem, isWeb: isWeb);
      if (isWeb) unawaited(_askWebVolume());
      await _interruptions.prepare();
      await _writeBytes();
      if (isDisposed) return;
      engine = _open();
      await Future.any([engine.initialize(), _loading.gone]);
      if (!_isCurrent(engine)) return;
      // Windows reads a file it cannot play as one with no length, which a
      // live stream has in any case.
      final isUnplayable =
          !engine.isReady ||
          (!isWeb &&
              !value.isLive &&
              defaultTargetPlatform == TargetPlatform.windows &&
              !engine.hasLength);
      if (isUnplayable) {
        _report(
          UnsupportedError('The engine read no video with a length.'),
          null,
          'while loading a video',
        );
        return _fail(canRetry: true);
      }
      _isPrepared = true;
      final length = engine.hasLength ? engine.duration : null;
      final kept = value.position;
      final position = length == null
          ? Duration.zero
          : (kept > length ? length : kept);
      value = value.copyWith(duration: length, position: position);
      if (position > Duration.zero) await _seek(engine, position);
      if (!_isCurrent(engine)) return;
      value = value.copyWith(phase: MediaPlaybackPhase.ready);
      // Not awaited, so that a failure meanwhile can be loaded again at once.
      if (value.isPlaying) unawaited(_start(engine));
    } on Object catch (error, stack) {
      // A newer load, or a disposal, gave this player up.
      if (engine != null && !_isCurrent(engine)) return;
      _report(error, stack, 'while loading a video');
      _fail(canRetry: true);
    }
  }

  /// Asks the browser whether it keeps a volume, which takes a second. The load
  /// goes on meanwhile, since a browser may refuse a play that comes long after
  /// the press; a no is told to the players when it comes.
  Future<void> _askWebVolume() async {
    try {
      final canSet = await checkWebVolume();
      if (isDisposed || canSet == _canSetVolume) return;
      _canSetVolume = canSet;
      notifyListeners();
    } on Object catch (error, stack) {
      if (isDisposed) return;
      _report(error, stack, 'while asking the browser about its volume');
    }
  }

  /// Why the engine cannot take [source]; null when it can.
  String? _refusal() {
    if (_isEngineMissing) return 'No video engine is registered.';
    return switch (source) {
      MediaNetworkSource(:final headers) when isWeb && headers.isNotEmpty =>
        'A browser sends no request headers for a video. Load the file in the '
            'app and pass MediaSource.bytes.',
      // Its reader of headers asks port 443 over TLS, whatever the address
      // says.
      MediaNetworkSource(:final uri, :final headers)
          when !isWeb &&
              defaultTargetPlatform == TargetPlatform.windows &&
              headers.isNotEmpty &&
              (!uri.isScheme('https') || uri.port != 443) =>
        'Windows sends request headers over https to port 443 alone. Load the '
            'file in the app and pass MediaSource.bytes.',
      MediaFileSource() when isWeb =>
        'A browser plays no file path. Load the file in the app and pass '
            'MediaSource.bytes.',
      _ => null,
    };
  }

  void _refuse(String reason) {
    assert(() {
      reportEngineError(
        UnsupportedError(reason),
        null,
        'while loading a video source',
      );
      return true;
    }(), '');
    _fail(canRetry: false);
  }

  Future<void> _writeBytes() async {
    if (source case MediaBytesSource(:final bytes, :final mimeType)
        when _address == null && !isDisposed) {
      final address = await writeBytes(bytes, mimeType);
      if (isDisposed) return deleteBytes(address);
      _address = address;
    }
  }

  VideoEngine _open() {
    final engine = _engine = VideoEngine(
      source,
      address: _address,
      isWeb: isWeb,
      // `AudioInterruptions` holds the focus. An Android engine that holds it
      // too pauses this app's own player at every start. iOS's mixes only for a
      // muted clip.
      mixesWithOthers:
          !isWeb &&
          switch (defaultTargetPlatform) {
            TargetPlatform.android => true,
            TargetPlatform.iOS => _interruptions.takesMix(
              isMuted: value.isMuted,
            ),
            _ => false,
          },
    )..addListener(_onEngine);
    // Kept by the engine, and applied once it is ready.
    unawaited(_run(() => engine.setVolume(_engineVolume)));
    return engine;
  }

  void _onEngine() {
    final engine = _engine;
    if (engine == null || isDisposed) return;
    if (engine.error case final error?) {
      // One during the load fails the load itself.
      if (_isPrepared) _onError(error);
      return;
    }
    final hasStarted = engine.isPlaying && !_wasPlaying;
    final hasStopped = !engine.isPlaying && _wasPlaying;
    // A replay asked for before the engine's own seek lands would be
    // overwritten by it.
    final isAtEnd = _isAtEnd(engine);
    final hasCompleted = isAtEnd && !_wasCompleted;
    _wasPlaying = engine.isPlaying;
    _wasCompleted = isAtEnd;
    if (engine.isPlaying) _isStopped = false;
    if (hasStopped) {
      _isStopped = true;
      // Now, since a seek or a rebuffer may hold the answer past the move.
      _isStoppedByMove = _viewMove?.isActive ?? false;
    }
    // iOS starts a picture again by itself on return to the app.
    if (engine.isPlaying && !value.isPlaying) {
      unawaited(_run(engine.pause));
      return;
    }
    // A clip that does not play does not move, so the value holds its place.
    if (!value.isPlaying || value.phase != MediaPlaybackPhase.ready) return;
    if (hasCompleted) return _end();
    _awaitBrowserPause(engine);
    // The engine takes no speed while it reads as not playing.
    if (hasStarted && value.speed != 1) {
      unawaited(_run(() => engine.setSpeed(value.speed)));
    }
    // Until a replay's seek lands, the engine still stands at the end.
    final place = _seeks.isRunning || isAtEnd
        ? value.position
        : engine.position;
    // Before the value holds it within the stated length, which a clip can
    // play past.
    if (_startingFrom case final from? when place > from) {
      _startingFrom = null;
      _unanswered = null;
    }
    // A phone's live window moves on, and a position can then lie before it.
    value = value.copyWith(
      position: _within(place),
      isBuffering: engine.isBuffering,
    );
  }

  /// With a length, the engine then seeks to the last frame by itself.
  ///
  /// A seek to the length reads completed too, while the clip still plays: the
  /// engine's own end pauses it first.
  bool _isAtEnd(VideoEngine engine) =>
      engine.isCompleted &&
      !engine.isPlaying &&
      (!engine.hasLength || engine.position >= engine.duration);

  void _end() {
    _attempt++;
    _startingFrom = null;
    // A seek still waiting would move the ended clip.
    _seeks.drop();
    _interruptions.finish();
    value = value.copyWith(
      isPlaying: false,
      isEnded: true,
      isBuffering: false,
      position: value.duration ?? value.position,
    );
  }

  /// A media key, or a browser that stops a video itself, pauses it unasked;
  /// an end is not that, and a stop during a seek or a rebuffer is looked at
  /// once those are over.
  void _awaitBrowserPause(VideoEngine engine) {
    bool isUndecided() => !_isStopped || _seeks.isRunning || engine.isBuffering;
    if (!isWeb || isUndecided() || (_browserPause?.isActive ?? false)) return;
    _browserPause = Timer(_settle, () {
      if (!value.isPlaying || isUndecided() || engine.isCompleted) return;
      // With no view left, a clip started again would sound unseen.
      if (!_isStoppedByMove || _views == 0) return _pauseFromSystem();
      unawaited(_start(engine));
    });
  }

  /// A browser pauses a video element that leaves the page, as it does on the
  /// way from one view to another, such as into and out of full screen. The
  /// element is moved when the frame is drawn, so the wait starts after it.
  void _onViewArrived() {
    _views++;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isDisposed) return;
      _viewMove?.cancel();
      _viewMove = Timer(_moveWindow, () {});
    });
  }

  /// A browser reports a play it refuses, or one cut off before it started, as
  /// an error that empties the player, so the clip is loaded again. It stays
  /// playing only where a newer play may still be good, and that one alone.
  void _onError(String error) {
    if (!isWeb || _startingFrom == null) {
      _report(error, null, 'while playing a video');
      return _fail(canRetry: true);
    }
    final keepsPlaying = value.isPlaying && _attempt != _unanswered;
    _attempt++;
    _loading.forget();
    // A browser has no audio session to give back.
    unawaited(_release(keepsBytes: true));
    value = value.copyWith(
      phase: MediaPlaybackPhase.loading,
      isPlaying: keepsPlaying,
      isBuffering: false,
    );
    unawaited(load());
  }

  Future<void> _start(VideoEngine engine) async {
    final attempt = ++_attempt;
    final isGranted = await _interruptions.activate();
    if (attempt != _attempt || !_isCurrent(engine)) return;
    // One muted meanwhile needs no focus.
    if (!isGranted && !value.isMuted) {
      _interruptions.finish();
      value = value.copyWith(isPlaying: false);
      return;
    }
    // The engine's own play starts over while it still reads the end.
    if (_seeks.isRunning) {
      await _seeks.settled;
      if (attempt != _attempt || !_isCurrent(engine)) return;
    }
    _startingFrom = value.position;
    _unanswered ??= attempt;
    try {
      await engine.play();
    } on Object catch (error, stack) {
      if (attempt != _attempt || !_isCurrent(engine)) return;
      _report(error, stack, 'while starting a video');
      _interruptions.finish();
      value = value.copyWith(isPlaying: false);
    }
  }

  /// Takes the audio for a clip unmuted while it plays, and pauses it where
  /// the system refuses, before a sound comes out.
  Future<void> _takeSound() async {
    _interruptions.claim();
    final engine = _engine;
    // A load under way takes it as the clip starts.
    if (engine != null && value.phase == MediaPlaybackPhase.ready) {
      _interruptions.retry();
      final isGranted = await _interruptions.activate();
      if (!_isCurrent(engine)) return;
      if (!isGranted && value.isPlaying && !value.isMuted) {
        _interruptions.finish();
        await pause();
      }
    }
    await _sendVolume();
  }

  Duration _within(Duration position) {
    final length = value.duration;
    if (position.isNegative) return Duration.zero;
    return length != null && position > length ? length : position;
  }

  /// Pauses the engine, and then takes the place the clip stands at, since the
  /// last position came a tick ago.
  Future<void> _halt(VideoEngine engine, {required bool readsPlace}) async {
    final attempt = _attempt;
    final sentSeeks = _seeks.sent;
    await _run(engine.pause);
    if (!readsPlace) return;
    final places = <Duration?>[];
    await _run(() async => places.add(await engine.readPosition()));
    if (attempt != _attempt || !_isCurrent(engine)) return;
    if (_seeks.isRunning || sentSeeks != _seeks.sent) return;
    if (places.firstOrNull case final place?) {
      value = value.copyWith(position: _within(place));
    }
  }

  Future<void> _seek(VideoEngine engine, Duration position) async {
    await Future.any([
      _seeks.request(
        position,
        send: (target) => _run(() => engine.seekTo(target)),
        isCurrent: () => _isCurrent(engine),
      ),
      _loading.gone,
    ]);
    if (_isCurrent(engine) && value.isPlaying) _awaitBrowserPause(engine);
  }

  double get _engineVolume => value.isMuted ? 0 : value.volume;

  Future<void> _sendVolume() async {
    if (_engine case final engine?) {
      await _run(() => engine.setVolume(_engineVolume));
    }
  }

  void _holdScreen() =>
      VideoWakelock.hold(this, isPlaying: value.isPlaying, isWeb: isWeb);

  void _pauseFromSystem() => unawaited(pause());

  /// Pauses the engine of a clip that goes on counting as playing.
  Future<void> _holdEngine() async {
    if (_engine case final engine? when _isPrepared) await _run(engine.pause);
  }

  void _restart() {
    final engine = _engine;
    if (engine == null || !_isPrepared) return;
    if (value.isPlaying) unawaited(_run(engine.play));
  }

  bool _isCurrent(VideoEngine engine) =>
      !isDisposed && identical(engine, _engine);

  void _fail({required bool canRetry}) {
    if (isDisposed) return;
    _attempt++;
    _loading.forget();
    _interruptions.finish(after: _release());
    value = value.copyWith(
      phase: MediaPlaybackPhase.failed,
      isPlaying: false,
      isBuffering: false,
      failure: MediaPlaybackFailure(canRetry: canRetry),
    );
  }

  /// Gives the engine's player back; a later load makes a new one.
  /// Its future ends once the engine is silent.
  ///
  /// The bytes' file or address goes too, unless [keepsBytes]: at once, since a
  /// player that never opened does not answer, and once more when the player is
  /// closed, for Windows holds an open file.
  Future<void> _release({bool keepsBytes = false}) {
    final engine = _engine;
    final address = keepsBytes ? null : _address;
    if (!keepsBytes) _address = null;
    _engine = null;
    _isPrepared = false;
    _wasPlaying = false;
    _wasCompleted = false;
    _startingFrom = null;
    _unanswered = null;
    _isStopped = false;
    _browserPause?.cancel();
    _seeks.reset();
    if (address != null) unawaited(deleteBytes(address));
    if (engine == null) return Future.value();
    final stopped = engine.pause().catchError((Object _) {});
    // Nothing waits on a player that is going, and it may not have opened.
    final closed = engine.dispose().catchError((Object _) {});
    if (address != null) {
      unawaited(closed.whenComplete(() => deleteBytes(address)));
    }
    return stopped;
  }

  /// Runs an engine command, so that a command's future never throws.
  Future<void> _run(Future<void> Function() command) async {
    try {
      await command();
    } on Object catch (error, stack) {
      if (isDisposed) return;
      _report(error, stack, 'while commanding the video engine');
    }
  }

  void _report(Object error, StackTrace? stack, String doing) {
    assert(() {
      reportEngineError(
        source is MediaNetworkSource ? redactedError(error, source) : error,
        stack,
        doing,
      );
      return true;
    }(), '');
  }
}

/// Tells each time [child] comes to the tree anew, and each time it leaves.
class _ViewArrival extends StatefulWidget {
  const new({
    super.key,
    required this.onArrive,
    required this.onLeave,
    required this.child,
  });

  final VoidCallback onArrive;
  final VoidCallback onLeave;
  final Widget child;

  @override
  State<_ViewArrival> createState() => _ViewArrivalState();
}

class _ViewArrivalState extends State<_ViewArrival> {
  @override
  void initState() {
    super.initState();
    widget.onArrive();
  }

  @override
  void dispose() {
    widget.onLeave();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
