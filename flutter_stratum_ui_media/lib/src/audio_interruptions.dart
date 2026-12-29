import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';

/// How long one call of the session is waited for. A call the system never
/// answers then counts as failed and the next one runs: an ask reads as refused
/// and is given up. A late answer changes nothing here, though the system may
/// still carry the call out then, after a later one.
const _callLimit = Duration(seconds: 5);

/// Tells a controller on Android and iOS of a call, another app's sound, and
/// disconnected headphones, and holds the app's audio session for the players
/// of this package; on any other platform it does nothing.
///
/// Nothing is told when one of these ends, so nothing resumes by itself.
///
/// The session is given back, so that another app's sound goes on, when a
/// player ends and no other one plays. A paused player keeps it.
///
/// A muted clip, told by [silence], takes no session. iOS's player takes it by
/// itself as it plays, so the session then mixes with other apps' sound for as
/// long as no player with sound plays.
@internal
class AudioInterruptions {
  new({
    required this.onInterrupt,
    this.onYield,
    this.onStalled,
    this.isWeb = kIsWeb,
  });

  @visibleForTesting
  static Future<AudioSession> Function() session = () => AudioSession.instance;

  /// The session set up last, and that setup: the app shares one session.
  static AudioSession? _configured;
  static Future<void>? _configuration;

  /// The players asked to play with sound, and whether the session is taken
  /// for them; and the muted ones asked to play.
  static final Set<AudioInterruptions> _playing = {};
  static final Set<AudioInterruptions> _silent = {};
  static bool _isHeld = false;

  /// Whether iOS's session was last set to mix with other apps' sound.
  static bool _isMixing = false;

  /// The end of the last change asked of the session; null with none under way.
  static Future<void>? _last;

  @visibleForTesting
  static void reset() {
    _playing.clear();
    _silent.clear();
    _isHeld = false;
    _isMixing = false;
    _last = null;
  }

  final VoidCallback onInterrupt;

  /// Pauses a muted clip's engine before iOS's session is given back, which
  /// fails while anything sounds.
  final Future<void> Function()? onYield;

  /// Runs when a muted clip that still counts as playing may stand still: the
  /// session was given back, or an interruption ended.
  final VoidCallback? onStalled;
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

  /// Counts this player as playing with sound, from the moment it is asked to.
  void claim() {
    _hasPlayed = true;
    _isFinished = false;
    _silent.remove(this);
    _playing.add(this);
  }

  /// Counts this player as playing muted. One that played with sound until now
  /// gives the session back when no other player holds it.
  Future<void> silence() async {
    _silent.add(this);
    _playing.remove(this);
    // A pause before the mute already stopped counting it.
    if (!_hasPlayed || _isFinished) return;
    _isFinished = true;
    await _giveBack();
  }

  /// Stops counting a paused player; the session stays, as it may go on.
  void suspend() {
    _playing.remove(this);
    _silent.remove(this);
  }

  /// Whether iOS's session has to mix for a player that opens now, [isMuted] or
  /// not; the engine then sets it so.
  bool takesMix({required bool isMuted}) =>
      _isMixing = _playing.isEmpty && (isMuted || _silent.isNotEmpty);

  /// Ends this player's turn, at an end, a failure, a refused play, or its
  /// disposal, and gives the session back when no other player plays. It waits
  /// for [after], the engine's stop.
  void finish({Future<void>? after}) {
    suspend();
    if (!_hasPlayed) return;
    _isFinished = true;
    unawaited((after ?? Future<void>.value()).whenComplete(_giveBack));
  }

  /// Takes the audio focus before a play; false when the system refuses, as
  /// during a call. True with no session to ask, and for a muted player, which
  /// asks for none.
  Future<bool> activate() async {
    if (!_isPhone) return true;
    final shared = await _connect();
    if (shared == null) return true;
    // A muted clip waits for no call: it only needs the session to mix, which
    // follows in its turn.
    if (_silent.contains(this)) {
      unawaited(_inOrder(() => _applyMix(shared)));
      return true;
    }
    return _inOrder(() async {
      // Muted, paused, or gone while it waited its turn: it asks for nothing.
      if (!_playing.contains(this)) return true;
      await _applyMix(shared);
      return _ask(shared);
    });
  }

  /// Runs [change] once the changes asked before it are done, so that a release
  /// and an activation never overlap, and each one reads who plays as it runs:
  /// the last wish wins.
  static Future<T> _inOrder<T>(Future<T> Function() change) {
    final before = _last;
    final done = Completer<void>();
    _last = done.future;
    return () async {
      if (before != null) await before;
      try {
        return await change();
      } finally {
        if (identical(_last, done.future)) _last = null;
        done.complete();
      }
    }();
  }

  /// Android refuses by false and iOS by an error.
  Future<bool> _ask(AudioSession shared) async {
    try {
      if (await shared.setActive(true).timeout(_callLimit)) {
        return _isHeld = true;
      }
    } on Object catch (error, stack) {
      _report(error, stack);
    }
    // Android keeps a refused request, and later answers true without asking.
    if (!_isHeld) {
      try {
        await shared.setActive(false).timeout(_callLimit);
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
        _isMixing = false;
        _configuration = shared.configure(_setup(mixes: false));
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
    if (!event.begin) {
      if (_silent.contains(this)) onStalled?.call();
      return;
    }
    // A muted player makes no sound that a call or another app's could meet.
    if (!_silent.contains(this)) onInterrupt();
    // While Android's request is held, the next `setActive(true)` answers true
    // without asking, even during a call.
    if (defaultTargetPlatform == TargetPlatform.android && _isHeld) {
      _isHeld = false;
      unawaited(
        _inOrder(
          () => shared
              .setActive(false)
              .timeout(_callLimit)
              .then((_) {}, onError: _report),
        ),
      );
    }
  }

  static AudioSessionConfiguration _setup({required bool mixes}) =>
      const AudioSessionConfiguration.music().copyWith(
        // Else Android lowers the sound itself for a duck and tells nobody.
        androidWillPauseWhenDucked: true,
        avAudioSessionCategoryOptions: mixes
            ? AVAudioSessionCategoryOptions.mixWithOthers
            : AVAudioSessionCategoryOptions.none,
      );

  /// Sets iOS's session to mix while muted clips alone play, and not to once
  /// one with sound does.
  Future<void> _applyMix(AudioSession shared) async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    final mixes = _playing.isEmpty && _silent.isNotEmpty;
    if (mixes == _isMixing) return;
    _isMixing = mixes;
    try {
      await shared.configure(_setup(mixes: mixes)).timeout(_callLimit);
    } on Object catch (error, stack) {
      _report(error, stack);
    }
  }

  Future<void> _giveBack() => _inOrder(_release);

  Future<void> _release() async {
    if (!_isHeld || _playing.isNotEmpty) return;
    // iOS stops what still sounds as the session goes, muted or not, so the
    // muted clips are paused first and started again after.
    final isApple = defaultTargetPlatform == TargetPlatform.iOS;
    final paused = isApple ? _silent.toList() : <AudioInterruptions>[];
    try {
      final shared = await session();
      // Before it is given back, so that a muted clip takes it again mixed.
      await _applyMix(shared);
      await Future.wait([for (final player in paused) ?player.onYield?.call()])
          .timeout(_callLimit);
      // One with sound may have started meanwhile.
      if (_playing.isEmpty) {
        _isHeld = false;
        await shared
            .setActive(
              false,
              // Tells the app that played before that it may go on.
              avAudioSessionSetActiveOptions:
                  AVAudioSessionSetActiveOptions.notifyOthersOnDeactivation,
            )
            .timeout(_callLimit);
      }
    } on Object catch (error, stack) {
      _report(error, stack);
    }
    // Also one muted while the session went.
    for (final player in {...paused, if (isApple) ..._silent}) {
      player.onStalled?.call();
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
