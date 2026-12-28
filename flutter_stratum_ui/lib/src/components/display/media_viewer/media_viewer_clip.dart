import 'dart:async' show unawaited;
import 'dart:typed_data' show Uint8List;

import 'package:flutter/foundation.dart'
    show
        ChangeNotifier,
        ErrorDescription,
        FlutterError,
        FlutterErrorDetails,
        ValueGetter,
        ValueListenable,
        ValueNotifier,
        kIsWeb;
import 'package:flutter/widgets.dart' show FocusNode;
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_factory.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_clip_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_failure_line.dart'
    show mediaFailureOf;
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_waiting_controller.dart';
import 'package:meta/meta.dart';

/// The playback of the one clip in view, from its arrival until the viewer
/// pages away, deletes it, or closes.
///
/// It asks the factory for the clip's controller at the first play alone, so a
/// clip that is only passed by costs no engine. Until then a controller of the
/// viewer's own stands in, and shows the load of a file as the players' own
/// loading and failure. It notifies when a part of the page comes or goes,
/// never for a position.
@internal
class MediaViewerClipSession extends ChangeNotifier {
  new({required this.item, required this.factoryOf, required this.files})
    : kind = item.clipKind!,
      _isTooLarge = isClipTooLarge(item, files) {
    _controller = _createWaiting()
      ..setCaption(item.initialCaptionTrack)
      ..addListener(_follow);
    if (_isFetched(item)) {
      _file = files.claim(item)..state.addListener(_followFile);
    }
  }

  // MARK: - Properties

  final MediaViewerItem item;

  /// Reads the app's factory as it is now; null when there is none.
  final ValueGetter<MediaPlaybackFactory?> factoryOf;

  final MediaViewerFileCache files;
  final MediaClipKind kind;

  /// The node of the control in play's place, which the badge and the bar's
  /// play button share, so the focus stays there as one gives way to the other.
  final FocusNode playNode = FocusNode(debugLabel: 'MediaViewerClipSession');

  late MediaPlaybackController _controller;

  /// The hold on a file the viewer gets first, which an action may load too.
  MediaViewerFileClaim? _file;
  VideoControlsVisibility? _barVisibility;
  final _playingBar = ValueNotifier<VideoControlsVisibility?>(null);
  bool _hasStarted = false;
  bool _showsBar = false;
  bool _isTooLarge;
  bool _isLeaving = false;
  Uint8List? _fetched;

  /// The clip's own controller once it [hasStarted], else the one that waits.
  MediaPlaybackController get controller => _controller;

  /// Whether the factory has made the clip's controller.
  bool get hasStarted => _hasStarted;

  /// Whether a video has its control bar: once the clip has moved, and to show
  /// a failure. Before that the badge stands.
  bool get showsBar => _showsBar;

  /// What shows and hides the bar; null until the bar first comes.
  VideoControlsVisibility? get barVisibility => _barVisibility;

  /// What shows and hides the bar while the video plays, which the viewer's
  /// chrome goes with; null while it does not play.
  ValueListenable<VideoControlsVisibility?> get playingBar => _playingBar;

  /// Whether the clip's file is over the limit of a preview.
  bool get isTooLarge => _isTooLarge;

  /// Whether the viewer closes.
  bool get isLeaving => _isLeaving;

  // MARK: - Public Methods

  /// Plays the clip, as a press of play does.
  Future<void> start() async {
    if (!_isTooLarge) await _controller.play();
  }

  /// Stops the clip where it is, and a load that waits from starting it.
  void pause() {
    if (!_hasStarted || _controller.value.isPlaying) {
      unawaited(_controller.pause());
    }
  }

  /// Stops the clip for a viewer that closes.
  void leave() {
    _isLeaving = true;
    pause();
    notifyListeners();
  }

  @override
  void dispose() {
    _file
      ?..state.removeListener(_followFile)
      ..giveBack();
    _controller
      ..removeListener(_follow)
      ..dispose();
    _playingBar.dispose();
    _barVisibility?.dispose();
    playNode.dispose();
    super.dispose();
  }

  // MARK: - Private Methods

  MediaPlaybackController _createWaiting() {
    final fetch = _isFetched(item) ? _fetch : null;
    return switch (kind) {
      MediaClipKind.video => MediaViewerWaitingController(
        fetch: fetch,
        onReady: _handOver,
      ),
      MediaClipKind.audio => MediaViewerWaitingAudioController(
        fetch: fetch,
        onReady: _handOver,
      ),
    };
  }

  Future<void> _fetch() async => _fetched = await files.bytesOf(item);

  /// Shows the card for a file that turns out over the limit, whether a play or
  /// an action loaded it.
  void _followFile() {
    if (_isTooLarge || !isClipTooLarge(item, files)) return;
    _isTooLarge = true;
    notifyListeners();
  }

  /// Gives the clip its own controller, with what was set on the one that
  /// waited; or none, for a file over the limit, or a factory that fails.
  Future<void> _handOver({required bool plays}) {
    final factory = factoryOf();
    if (_isTooLarge || factory == null) {
      _fetched = null;
      return Future.value();
    }
    final waiting = _controller;
    final kept = waiting.value;
    final next = _create(factory, _source);
    _fetched = null;
    if (next == null) {
      (waiting as MediaViewerWaiting).fail();
      return Future.value();
    }
    next.setCaption(kept.captionTrack);
    if (kept.volume != 1) unawaited(next.setVolume(kept.volume));
    if (kept.isMuted) unawaited(next.setMuted(true));
    if (kept.speed != 1) unawaited(next.setSpeed(kept.speed));
    _controller = next..addListener(_follow);
    _hasStarted = true;
    // One that failed before it came tells nothing more.
    _follow();
    notifyListeners();
    // It goes first, or the start of the next one would pause it.
    waiting
      ..removeListener(_follow)
      ..dispose();
    return plays ? next.play() : next.load();
  }

  /// The controller [factory] makes for [source]; null when it throws, which is
  /// reported.
  MediaPlaybackController? _create(
    MediaPlaybackFactory factory,
    MediaSource source,
  ) {
    try {
      return switch (kind) {
        MediaClipKind.video => factory.createVideo(source),
        MediaClipKind.audio => factory.createAudio(source),
      };
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'flutter_stratum_ui',
          context: ErrorDescription('while making a media viewer controller'),
          // The app's factory failed, so a crash reporter may skip it.
          silent: true,
        ),
      );
      return null;
    }
  }

  MediaSource get _source {
    final source = item.source;
    if (source != null) return source;
    final file = item.file!;
    return switch (file) {
      MediaViewerPathFile(:final path) when !kIsWeb => MediaSource.file(path),
      MediaViewerBytesFile(:final bytes) => MediaSource.bytes(
        bytes,
        mimeType: clipMimeTypeOf(file, kind),
      ),
      _ => MediaSource.bytes(_fetched!, mimeType: clipMimeTypeOf(file, kind)),
    };
  }

  void _follow() {
    if (kind == MediaClipKind.audio) return;
    final showsBar =
        _controller.hasPlayed || mediaFailureOf(_controller.value) != null;
    if (showsBar != _showsBar) {
      _showsBar = showsBar;
      if (showsBar) (_barVisibility ??= VideoControlsVisibility()).noteUse();
      notifyListeners();
    }
    _playingBar.value = showsBar && _controller.value.isPlaying
        ? _barVisibility
        : null;
  }
}

/// Whether the clip of [item] plays from a file the viewer must get first: one
/// behind a loader, or on the web one at a path, which no engine opens there.
bool _isFetched(MediaViewerItem item) =>
    item.source == null &&
    switch (item.file) {
      MediaViewerLoadedFile() => true,
      MediaViewerPathFile() => kIsWeb,
      MediaViewerBytesFile() || null => false,
    };

/// Whether the clip of [item] is a file over the limit of a preview, as far as
/// [files] knows. A clip with a source has none, nor one on a path off the web,
/// which the engine reads from the disk as it plays.
@internal
bool isClipTooLarge(MediaViewerItem item, MediaViewerFileCache files) =>
    item.source == null &&
    (_isFetched(item) || item.file is MediaViewerBytesFile) &&
    files.isTooLarge(item);

/// The type an engine is told for the clip in [file]: the one it declares when
/// that names a clip, else the one of its extension, else the common one of
/// [kind].
@internal
String clipMimeTypeOf(MediaViewerFile file, MediaClipKind kind) {
  final declared = file.mimeType?.split(';').first.trim().toLowerCase() ?? '';
  if (declared.startsWith('video/') || declared.startsWith('audio/')) {
    return declared;
  }
  final name = file.name.toLowerCase();
  return _mimeTypes[name.substring(name.lastIndexOf('.') + 1)] ??
      switch (kind) {
        MediaClipKind.video => 'video/mp4',
        MediaClipKind.audio => 'audio/mpeg',
      };
}

/// The types of the extensions the viewer takes for a clip.
const Map<String, String> _mimeTypes = {
  'mp4': 'video/mp4',
  'mov': 'video/quicktime',
  'm4v': 'video/x-m4v',
  'webm': 'video/webm',
  'mkv': 'video/x-matroska',
  'avi': 'video/x-msvideo',
  'mp3': 'audio/mpeg',
  'm4a': 'audio/mp4',
  'aac': 'audio/aac',
  'wav': 'audio/wav',
  'ogg': 'audio/ogg',
  'opus': 'audio/opus',
  'flac': 'audio/flac',
};
