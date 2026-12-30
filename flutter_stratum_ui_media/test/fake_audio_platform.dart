import 'dart:async';

import 'package:audio_session/audio_session.dart' hide AndroidAudioFocus;
import 'package:audioplayers/audioplayers.dart';
import 'package:audioplayers_platform_interface/audioplayers_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui_media/src/audio_interruptions.dart';
import 'package:flutter_test/flutter_test.dart';

bool get _isApple =>
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.macOS;

/// Records what the engine is asked and answers as a test sets it up.
class FakeAudioPlatform extends AudioplayersPlatformInterface {
  final List<String> calls = [];
  final Map<String, StreamController<AudioEvent>> _events = {};

  /// How many players were opened and not yet disposed of.
  int created = 0;
  int disposed = 0;

  /// The position in milliseconds the engine reports when asked.
  int position = 0;
  Duration length = const Duration(seconds: 51);

  /// Holds each source load until completed.
  Completer<void>? sourceGate;

  /// Holds each resume until completed; a refused web play never completes.
  Completer<void>? resumeGate;

  /// Whether a seek waits for the test to end it, through [heldSeeks].
  bool holdsSeeks = false;

  /// Ends one held seek each, in any order, as each native seek sends its own
  /// `seekComplete`.
  final List<void Function()> heldSeeks = [];

  void endSeeks() {
    holdsSeeks = false;
    for (final end in heldSeeks) {
      end();
    }
    heldSeeks.clear();
  }

  Exception? sourceError;
  Exception? seekError;
  AudioContext? context;

  /// The Android focus each player held at each of its starts; a player with no
  /// context of its own holds the engine's `gain`.
  final List<AndroidAudioFocus> focusAtResume = [];
  final Map<String, AudioContext> _contexts = {};
  String? source;

  int count(String call) => calls.where((c) => c == call).length;

  void emit(AudioEvent event) {
    for (final events in _events.values) {
      events.add(event);
    }
  }

  void fail(Object error) {
    for (final events in _events.values) {
      events.addError(error);
    }
  }

  /// Ends the clip of the [index]th player still open, and of no other.
  void completeOne(int index) => _end(_events.values.elementAt(index));

  void complete() => _events.values.forEach(_end);

  /// Android and Apple then seek back to the start, with a `seekComplete`
  /// nobody asked for.
  void _end(StreamController<AudioEvent> events) {
    events.add(const AudioEvent(eventType: AudioEventType.complete));
    position = 0;
    events.add(const AudioEvent(eventType: AudioEventType.seekComplete));
  }

  @override
  Future<void> create(String playerId) async {
    created++;
    calls.add('create');
    _events[playerId] = StreamController<AudioEvent>.broadcast();
  }

  @override
  Future<void> dispose(String playerId) async {
    disposed++;
    calls.add('dispose');
    _events.remove(playerId);
  }

  @override
  Stream<AudioEvent> getEventStream(String playerId) =>
      _events[playerId]!.stream;

  Future<void> _load(String playerId, String call, String loaded) async {
    calls.add(call);
    source = loaded;
    await sourceGate?.future;
    // Apple drops the answer of a source call whose player was disposed of.
    if (_isApple && !_events.containsKey(playerId)) {
      await Completer<void>().future;
    }
    // A real engine reports a clip it cannot load on the event stream, and
    // the call itself ends well.
    if (sourceError case final error?) {
      _events[playerId]?.addError(error);
      return;
    }
    _events[playerId]
      ?..add(AudioEvent(eventType: AudioEventType.duration, duration: length))
      ..add(
        const AudioEvent(eventType: AudioEventType.prepared, isPrepared: true),
      );
  }

  @override
  Future<void> setSourceUrl(
    String playerId,
    String url, {
    bool? isLocal,
    String? mimeType,
  }) => _load(
    playerId,
    (isLocal ?? false) ? 'setSourceUrl:local' : 'setSourceUrl:remote',
    url,
  );

  @override
  Future<void> setSourceBytes(
    String playerId,
    Uint8List bytes, {
    String? mimeType,
  }) => _load(playerId, 'setSourceBytes', '${bytes.length} $mimeType');

  @override
  Future<void> resume(String playerId) async {
    calls.add('resume');
    focusAtResume.add(
      _contexts[playerId]?.android.audioFocus ?? AndroidAudioFocus.gain,
    );
    await resumeGate?.future;
  }

  @override
  Future<void> pause(String playerId) async => calls.add('pause');

  @override
  Future<void> stop(String playerId) async => calls.add('stop');

  @override
  Future<void> release(String playerId) async => calls.add('release');

  @override
  Future<void> seek(String playerId, Duration position) async {
    calls.add('seek:${position.inSeconds}');
    if (seekError case final error?) throw error;
    final events = _events[playerId];
    final target = position.inMilliseconds;
    void end() {
      this.position = target;
      events?.add(const AudioEvent(eventType: AudioEventType.seekComplete));
    }

    if (holdsSeeks) {
      heldSeeks.add(end);
    } else {
      // A timer here would still be pending when a test ends.
      scheduleMicrotask(end);
    }
  }

  @override
  Future<int?> getCurrentPosition(String playerId) async => position;

  @override
  Future<int?> getDuration(String playerId) async => length.inMilliseconds;

  @override
  Future<void> setVolume(String playerId, double volume) async =>
      calls.add('volume:$volume');

  @override
  Future<void> setPlaybackRate(String playerId, double playbackRate) async =>
      calls.add('rate:$playbackRate');

  @override
  Future<void> setReleaseMode(String playerId, ReleaseMode releaseMode) async =>
      calls.add('releaseMode:${releaseMode.name}');

  @override
  Future<void> setAudioContext(
    String playerId,
    AudioContext audioContext,
  ) async {
    context = audioContext;
    _contexts[playerId] = audioContext;
    calls.add('context');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeGlobalAudioPlatform extends Fake
    implements GlobalAudioplayersPlatformInterface {
  @override
  Future<void> init() async {}

  @override
  Stream<GlobalAudioEvent> getGlobalEventStream() => const Stream.empty();
}

class FakeAudioSession extends Fake implements AudioSession {
  final interruptions = StreamController<AudioInterruptionEvent>.broadcast();
  final noisy = StreamController<void>.broadcast();
  final List<bool> activations = [];
  final List<AVAudioSessionSetActiveOptions?> releaseOptions = [];

  /// Holds each activation until completed.
  Completer<void>? activeGate;

  /// Holds each release until completed.
  Completer<void>? releaseGate;

  /// Also takes a line per activation, to order it among the engine's calls.
  List<String>? log;
  final List<AudioSessionConfiguration> configurations = [];

  /// Whether the system gives the focus. Android keeps a refused request and
  /// then answers true without asking; iOS refuses by an error.
  bool grants = true;
  bool hasRequest = false;
  bool hasFocus = false;
  Exception? configureError;

  void interrupt({
    bool begin = true,
    AudioInterruptionType type = AudioInterruptionType.unknown,
  }) => interruptions.add(AudioInterruptionEvent(begin, type));

  @override
  Stream<AudioInterruptionEvent> get interruptionEventStream =>
      interruptions.stream;

  @override
  Stream<void> get becomingNoisyEventStream => noisy.stream;

  @override
  Future<void> configure(AudioSessionConfiguration configuration) async {
    if (configureError case final error?) throw error;
    configurations.add(configuration);
  }

  @override
  Future<bool> setActive(
    bool active, {
    AVAudioSessionSetActiveOptions? avAudioSessionSetActiveOptions,
    AndroidAudioFocusGainType? androidAudioFocusGainType,
    AndroidAudioAttributes? androidAudioAttributes,
    bool? androidWillPauseWhenDucked,
    AudioSessionConfiguration fallbackConfiguration =
        const AudioSessionConfiguration.music(),
  }) async {
    activations.add(active);
    log?.add('active:$active');
    if (!active) releaseOptions.add(avAudioSessionSetActiveOptions);
    if (!active) {
      await releaseGate?.future;
      hasRequest = hasFocus = false;
      return true;
    }
    // The system decides as the request arrives; only its answer is late.
    final isRefusedByError =
        defaultTargetPlatform == TargetPlatform.iOS && !grants;
    final bool answer;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      answer = hasRequest = hasFocus = grants;
    } else if (hasRequest) {
      answer = true;
    } else {
      hasRequest = true;
      answer = hasFocus = grants;
    }
    await activeGate?.future;
    if (isRefusedByError) throw PlatformException(code: '561017449');
    return answer;
  }
}

/// Puts fresh fakes in place of the engine and the audio session.
({FakeAudioPlatform engine, FakeAudioSession session}) installFakes() {
  final engine = FakeAudioPlatform();
  final session = FakeAudioSession();
  AudioLogger.logLevel = AudioLogLevel.none;
  AudioInterruptions.reset();
  AudioplayersPlatformInterface.instance = engine;
  GlobalAudioplayersPlatformInterface.instance = FakeGlobalAudioPlatform();
  AudioInterruptions.session = () async => session;
  return (engine: engine, session: session);
}

/// Lets a player the controller gave up reach the engine: its `dispose` awaits
/// stream cancels that complete outside the test's fake time.
Future<void> closePlayers(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
}

/// Runs [run] as on [platform].
Future<void> onPlatform(
  TargetPlatform platform,
  Future<void> Function() run,
) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await run();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}
