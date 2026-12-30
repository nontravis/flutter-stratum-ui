import 'dart:io';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:video_player/video_player.dart'
    show
        VideoPlayer,
        VideoPlayerController,
        VideoPlayerOptions,
        VideoPlayerValue;
import 'package:video_player_platform_interface/video_player_platform_interface.dart'
    show VideoPlayerPlatform;

/// Whether a video engine has registered itself; a Linux app adds its own.
@internal
bool hasVideoEngine() {
  try {
    // The interface's own placeholder throws `UnimplementedError`; an engine
    // answers, or fails on the number of no player.
    VideoPlayerPlatform.instance.videoEventsFor(-1);
  } on Object catch (error) {
    return error is! UnimplementedError;
  }
  return true;
}

/// One player of the video engine, for one source.
@internal
class VideoEngine {
  /// Takes [address] in place of the source's own for bytes, which the engine
  /// plays from a file or, in a browser, a blob address. [mixesWithOthers]
  /// leaves the audio focus alone.
  new(
    MediaSource source, {
    required String? address,
    required bool isWeb,
    required bool mixesWithOthers,
  }) : _player = _playerOf(
         source,
         address: address,
         isWeb: isWeb,
         options: VideoPlayerOptions(
           // Its own observer starts the clip again on return.
           allowBackgroundPlayback: true,
           mixWithOthers: mixesWithOthers,
         ),
       )..isLive = source is MediaNetworkSource && source.isLive;

  final _Player _player;

  bool get isReady => _player.value.isInitialized;
  bool get isPlaying => _player.value.isPlaying;
  bool get isBuffering => _player.value.isBuffering;
  bool get isCompleted => _player.value.isCompleted;

  /// Whether the clip states a length; a live stream states none, and some
  /// files. [duration] then says nothing.
  bool get hasLength => _player.hasLength;

  /// Why it failed; null while it has not.
  String? get error => _player.value.errorDescription;

  Duration get position => _player.value.position;
  Duration get duration => _player.value.duration;
  Size get size => _player.value.size;

  void addListener(VoidCallback listener) => _player.addListener(listener);

  Future<void> initialize() => _player.initialize();
  Future<void> play() => _player.play();
  Future<void> pause() => _player.pause();
  Future<void> seekTo(Duration position) => _player.seekTo(position);
  Future<void> setVolume(double volume) => _player.setVolume(volume);
  Future<void> setSpeed(double speed) => _player.setPlaybackSpeed(speed);

  /// Where the clip stands now; the value may be older.
  Future<Duration?> readPosition() => _player.position;

  Future<void> dispose() => _player.dispose();

  Widget buildView() => VideoPlayer(_player);

  static _Player _playerOf(
    MediaSource source, {
    required String? address,
    required bool isWeb,
    required VideoPlayerOptions options,
  }) => switch (source) {
    MediaNetworkSource(:final uri, :final headers) => _Player.networkUrl(
      uri,
      httpHeaders: headers,
      videoPlayerOptions: options,
    ),
    MediaFileSource(:final path) => _Player.file(
      File(path),
      videoPlayerOptions: options,
    ),
    // Its Windows engine reads the name alone.
    MediaAssetSource(:final name, :final package?)
        when !isWeb && defaultTargetPlatform == TargetPlatform.windows =>
      _Player.asset('packages/$package/$name', videoPlayerOptions: options),
    MediaAssetSource(:final name, :final package) => _Player.asset(
      name,
      package: package,
      videoPlayerOptions: options,
    ),
    MediaBytesSource() when isWeb => _Player.networkUrl(
      Uri.parse(address!),
      videoPlayerOptions: options,
    ),
    MediaBytesSource() => _Player.file(
      File(address!),
      videoPlayerOptions: options,
    ),
  };
}

/// A length no clip reaches, and that a browser's numbers still hold.
const _endless = Duration(days: 36500);

/// What a length the engine does not know turns into: the Apple one, for each
/// live stream, and the Android one send the least 64-bit number plus one as
/// milliseconds, which overflows to this. No clip is so short: a single frame
/// takes longer.
const _overflowedLength = Duration(milliseconds: 1);

/// The package takes the length as the end of every position, so a clip that
/// states none, and a live stream whatever it states, is given [_endless]. Its
/// position then moves, and it reads completed only when the engine says so.
class _Player extends VideoPlayerController {
  new networkUrl(super.url, {super.httpHeaders, super.videoPlayerOptions})
    : super.networkUrl();

  new file(super.file, {super.videoPlayerOptions}) : super.file();

  new asset(super.dataSource, {super.package, super.videoPlayerOptions})
    : super.asset();

  /// Whether the source is a live stream; set before the load.
  bool isLive = false;

  bool get hasLength =>
      value.duration > Duration.zero && value.duration != _endless;

  bool _isGone = false;

  /// The package reads a clip as completed once its position reaches the stated
  /// length, and a play then starts it over. A clip can hold more: a browser
  /// states a fragmented stream short, and a phone states the first window of a
  /// live one. So the length is kept ahead of the position, and only the
  /// engine's own end, or a seek to the length, completes the clip.
  @override
  Future<Duration?> get position async {
    final at = await super.position;
    if (!_isGone &&
        at != null &&
        value.isInitialized &&
        !value.isCompleted &&
        at >= value.duration) {
      value = value.copyWith(duration: at + const Duration(microseconds: 1));
    }
    return at;
  }

  @override
  Future<void> dispose() {
    _isGone = true;
    return super.dispose();
  }

  @override
  set value(VideoPlayerValue next) {
    super.value =
        next.isInitialized && (isLive || next.duration <= _overflowedLength)
        ? next.copyWith(duration: _endless)
        : next;
  }

  /// At a completion the package seeks to the length, and there is none to
  /// seek to.
  @override
  Future<void> seekTo(Duration position) =>
      position == _endless ? Future.value() : super.seekTo(position);
}
