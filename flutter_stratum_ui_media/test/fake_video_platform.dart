import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

/// The box the fake engine draws its picture as.
const videoViewKey = Key('fake video view');

/// Records what the video engine is asked and answers as a test sets it up.
/// It sends events as the native sources do: a play and a pause each report the
/// state, and an end reports only its completion.
class FakeVideoPlatform extends VideoPlayerPlatform {
  final List<String> calls = [];
  final Map<int, StreamController<VideoEvent>> _events = {};

  /// Each player ever made, in order, with what it was made of.
  final List<VideoCreationOptions> creations = [];
  final List<int> disposedPlayers = [];
  bool? mixWithOthers;

  Duration length = const Duration(seconds: 51);
  Size size = const Size(320, 180);

  /// The position the engine reports when asked.
  Duration position = Duration.zero;

  /// Holds each answer about the position until completed.
  Completer<void>? positionGate;

  /// Holds each player's readiness until a test calls [ready].
  bool holdsReady = false;

  /// Holds each creation until completed.
  Completer<void>? createGate;

  /// The player reports this in place of its readiness.
  PlatformException? loadError;

  /// The player reports this when it is asked to play, as a browser that
  /// refuses one does.
  PlatformException? playError;

  Exception? seekError;

  /// Holds the next seek until completed.
  Completer<void>? seekGate;

  /// Holds the next pause until completed.
  Completer<void>? pauseGate;

  /// Holds each play until completed.
  Completer<void>? playGate;

  int get created => creations.length;
  DataSource get source => creations.last.dataSource;
  VideoPlayerOptions get options => creations.last.videoPlayerOptions!;

  /// The number of the player made last.
  int get last => _events.keys.last;

  int count(String call) => calls.where((c) => c == call).length;

  void emit(VideoEventType type, {bool? isPlaying, int? player}) =>
      _events[player ?? last]?.add(
        VideoEvent(eventType: type, isPlaying: isPlaying),
      );

  void fail(PlatformException error) => _events[last]!.addError(error);

  void ready([int? player]) => _events[player ?? last]!.add(
    VideoEvent(
      eventType: VideoEventType.initialized,
      duration: length,
      size: size,
    ),
  );

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    creations.add(options);
    final player = creations.length;
    calls.add('create');
    await createGate?.future;
    final events = _events[player] = StreamController<VideoEvent>();
    if (loadError case final error?) {
      events.addError(error);
    } else if (!holdsReady) {
      ready(player);
    }
    return player;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events[playerId]!.stream;

  @override
  Future<void> dispose(int playerId) async {
    calls.add('dispose');
    disposedPlayers.add(playerId);
    _events.remove(playerId);
  }

  @override
  Future<void> play(int playerId) async {
    calls.add('play');
    await playGate?.future;
    emit(
      VideoEventType.isPlayingStateUpdate,
      isPlaying: true,
      player: playerId,
    );
    if (playError case final error?) _events[playerId]!.addError(error);
  }

  @override
  Future<void> pause(int playerId) async {
    calls.add('pause');
    final gate = pauseGate;
    pauseGate = null;
    await gate?.future;
    emit(
      VideoEventType.isPlayingStateUpdate,
      isPlaying: false,
      player: playerId,
    );
  }

  @override
  Future<void> seekTo(int playerId, Duration position) async {
    calls.add('seek:${position.inSeconds}');
    if (seekError case final error?) throw error;
    final gate = seekGate;
    seekGate = null;
    await gate?.future;
    this.position = position;
  }

  @override
  Future<Duration> getPosition(int playerId) async {
    await positionGate?.future;
    return position;
  }

  @override
  Future<void> setVolume(int playerId, double volume) async =>
      calls.add('volume:$volume');

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async =>
      calls.add('rate:$speed');

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async =>
      this.mixWithOthers = mixWithOthers;

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      SizedBox(key: videoViewKey, width: options.playerId.toDouble());
}

/// Records each switch of the screen lock.
class FakeWakelock extends WakelockPlusPlatformInterface {
  final List<bool> switches = [];

  bool get isOn => switches.lastOrNull ?? false;

  @override
  Future<void> toggle({required bool enable}) async => switches.add(enable);

  @override
  Future<bool> get enabled async => isOn;
}
