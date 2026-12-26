import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';

/// Tells a controller on Android and iOS of a call, another app's sound, and
/// disconnected headphones, and holds the app's audio session for the players
/// of this package; on any other platform it does nothing.
///
/// Nothing is told when one of these ends, so nothing resumes by itself.
///
/// The session is given back, so that another app's sound goes on, when a
/// player ends and no other one plays. A paused player keeps it.
@internal
class AudioInterruptions {
  new({required this.onInterrupt, this.isWeb = kIsWeb});

  @visibleForTesting
  static Future<AudioSession> Function() session = () => AudioSession.instance;

  /// The session set up last, and that setup: the app shares one session.
  static AudioSession? _configured;
  static Future<void>? _configuration;

  /// The players asked to play, and whether the session is taken for them.
  static final Set<AudioInterruptions> _playing = {};
  static bool _isHeld = false;

  /// The activation under way. Players asking at once share its answer, since
  /// Android answers a second one true while it still keeps a refused request.
  static Future<bool>? _asking;

  @visibleForTesting
  static void reset() {
    _playing.clear();
    _isHeld = false;
    _asking = null;
  }

  final VoidCallback onInterrupt;
  final bool isWeb;

  final List<StreamSubscription<Object?>> _subscriptions = [];
  Future<AudioSession?>? _listening;
  bool _hasFailed = false;
  bool _isDisposed = false;

  /// Whether this player asked to play at least once, and whether that is over.
  bool _hasPlayed = false;
  bool _isFinished = false;

  bool get _isPhone =>
      !isWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Sets the session up for music and starts to listen, once.
  Future<void> prepare() async {
    retry();
    if (_isPhone) await _connect();
  }

  /// Lets the next activation try a failed setup again; a load and a play call
  /// it, so that no player goes on for good without hearing of a call.
  void retry() {
    if (!_hasFailed) return;
    _hasFailed = false;
    _listening = null;
  }

  /// Counts this player as playing, from the moment it is asked to.
  void claim() {
    _hasPlayed = true;
    _isFinished = false;
    _playing.add(this);
  }

  /// Stops counting a paused player; the session stays, as it may go on.
  void suspend() => _playing.remove(this);

  /// Ends this player's turn, at an end, a failure, a refused play, or its
  /// disposal, and gives the session back when no other player plays. It waits
  /// for [after], the engine's stop.
  void finish({Future<void>? after}) {
    _playing.remove(this);
    if (!_hasPlayed) return;
    _isFinished = true;
    unawaited((after ?? Future<void>.value()).whenComplete(_giveBack));
  }

  /// Takes the audio focus before a play; false when the system refuses, as
  /// during a call. True with no session to ask.
  Future<bool> activate() async {
    if (!_isPhone) return true;
    final shared = await _connect();
    if (shared == null) return true;
    final isGranted = await (_asking ??= _ask(shared)
        .whenComplete(() => _asking = null));
    // It may have finished while the system answered.
    if (_isFinished) unawaited(_giveBack());
    return isGranted;
  }

  /// Android refuses by false and iOS by an error.
  Future<bool> _ask(AudioSession shared) async {
    try {
      if (await shared.setActive(true)) return _isHeld = true;
    } on Object catch (error, stack) {
      _report(error, stack);
    }
    // Android keeps a refused request, and later answers true without asking.
    if (!_isHeld) {
      try {
        await shared.setActive(false);
      } on Object catch (error, stack) {
        _report(error, stack);
      }
    }
    return false;
  }

  void dispose({Future<void>? after}) {
    finish(after: after);
    _isDisposed = true;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
  }

  Future<AudioSession?> _connect() => _listening ??= _listen();

  /// Null when the session cannot be reached; playback then goes on without it.
  Future<AudioSession?> _listen() async {
    try {
      final shared = await session();
      if (!identical(shared, _configured)) {
        _configured = shared;
        _configuration = shared.configure(
          // Else Android lowers the sound itself for a duck and tells nobody.
          const AudioSessionConfiguration.music().copyWith(
            androidWillPauseWhenDucked: true,
          ),
        );
      }
      await _configuration;
      if (_isDisposed) return shared;
      _subscriptions
        ..add(
          shared.interruptionEventStream.listen(
            (event) => _interrupted(shared, event),
          ),
        )
        ..add(shared.becomingNoisyEventStream.listen((_) => onInterrupt()));
      return shared;
    } on Object catch (error, stack) {
      // The next try sets the session up again.
      _configured = null;
      _hasFailed = true;
      _report(error, stack);
      return null;
    }
  }

  void _interrupted(AudioSession shared, AudioInterruptionEvent event) {
    // A duck too: another app's sound pauses a player.
    if (!event.begin) return;
    onInterrupt();
    // While Android's request is held, the next `setActive(true)` answers true
    // without asking, even during a call.
    if (defaultTargetPlatform == TargetPlatform.android && _isHeld) {
      _isHeld = false;
      unawaited(shared.setActive(false).then((_) {}, onError: _report));
    }
  }

  Future<void> _giveBack() async {
    if (!_isHeld || _playing.isNotEmpty) return;
    _isHeld = false;
    try {
      final shared = await session();
      await shared.setActive(
        false,
        // Tells the app that played before that it may go on.
        avAudioSessionSetActiveOptions:
            AVAudioSessionSetActiveOptions.notifyOthersOnDeactivation,
      );
    } on Object catch (error, stack) {
      _report(error, stack);
    }
  }

  void _report(Object error, StackTrace stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'flutter_stratum_ui_media',
        context: ErrorDescription('while using the audio session'),
      ),
    );
  }
}
