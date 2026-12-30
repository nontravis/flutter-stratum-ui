import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// Reports an error of an engine, which no command's future throws.
@internal
void reportEngineError(Object error, StackTrace? stack, String doing) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stack,
      library: 'flutter_stratum_ui_media',
      context: ErrorDescription(doing),
    ),
  );
}

/// What a report may say of an engine error on [source]: the error may quote
/// the address it failed on.
@internal
String redactedError(Object error, MediaSource source) {
  final kind = switch (error) {
    PlatformException(:final code) => 'PlatformException($code)',
    // The text of an engine's own error, which may hold the address.
    String() => 'A playback error',
    _ => '${error.runtimeType}',
  };
  return '$kind on $source';
}

/// Why no engine is given [source], for the scheme of its web address; null
/// when it may. Another scheme can reach a file share, or whatever else an
/// engine opens by name. A browser resolves an address with no scheme against
/// the page. [alsoTakes] are the ones this engine plays besides.
///
/// It names the scheme alone, since the rest may hold a secret.
@internal
String? refusedScheme(
  MediaSource source, {
  required bool isWeb,
  Set<String> alsoTakes = const {},
}) {
  if (source is! MediaNetworkSource) return null;
  final scheme = source.uri.scheme;
  if (const {'http', 'https', 'data', 'blob'}.contains(scheme) ||
      alsoTakes.contains(scheme) ||
      (isWeb && scheme.isEmpty)) {
    return null;
  }
  final found = scheme.isEmpty ? 'an address with no scheme' : '"$scheme"';
  return 'A network source plays over http, https, data, or blob, not $found. '
      'Pass a file as MediaSource.file, or load it in the app and pass '
      'MediaSource.bytes.';
}

/// One load at a time, which everyone who asks for one waits on, and which ends
/// at a disposal, since the engine may never answer after it.
@internal
class SharedLoad {
  final Completer<void> _gone = Completer();
  Future<void>? _pending;

  /// The load under way; null with none.
  Future<void>? get pending => _pending;

  /// Ends at [close].
  Future<void> get gone => _gone.future;

  Future<void> run(Future<void> Function() load) {
    if (_pending case final pending?) return pending;
    final done = Completer<void>();
    // Set before the load tells anyone, so that a listener joins this one.
    final pending = _pending = Future.any([done.future, gone]);
    unawaited(
      load().whenComplete(() {
        if (identical(_pending, pending)) _pending = null;
        done.complete();
      }),
    );
    return pending;
  }

  /// Lets the next [run] load again, though one is still under way.
  void forget() => _pending = null;

  void close() => _gone.complete();
}

/// The position to send next, and the run that sends one seek at a time, since
/// an engine may end every waiting seek on the first one it completes. While it
/// runs, the engine's positions are older than the value's.
@internal
class SeekQueue {
  Duration? _wanted;
  Future<void>? _running;
  int _sent = 0;
  int _generation = 0;

  bool get isRunning => _running != null;

  /// Ends with the run under way.
  Future<void> get settled => _running ?? Future.value();

  /// How many seeks were sent.
  int get sent => _sent;

  /// Drops the seek that waits.
  void drop() => _wanted = null;

  /// Forgets the run, whose player is gone.
  void reset() {
    _wanted = null;
    _running = null;
    _generation++;
  }

  /// Sends [position], or the newest one asked for meanwhile, while [isCurrent]
  /// holds for the player [send] works.
  Future<void> request(
    Duration position, {
    required Future<void> Function(Duration) send,
    required bool Function() isCurrent,
  }) {
    _wanted = position;
    return _running ??= _send(send, isCurrent);
  }

  Future<void> _send(
    Future<void> Function(Duration) send,
    bool Function() isCurrent,
  ) async {
    final generation = _generation;
    while (isCurrent()) {
      final position = _wanted;
      if (position == null) break;
      _wanted = null;
      _sent++;
      await send(position);
    }
    if (generation == _generation) _running = null;
  }
}
