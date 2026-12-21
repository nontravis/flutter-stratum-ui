import 'dart:async';
import 'dart:typed_data' show Uint8List;

import 'package:desktop_drop/desktop_drop.dart' show XFile;
import 'package:flutter/foundation.dart'
    show ValueChanged, ValueListenable, ValueNotifier;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';

/// Where one item's file stands in a [MediaViewerFileCache].
sealed class MediaViewerFileState {
  const new();
}

/// The file is not requested yet.
final class MediaViewerFileIdle extends MediaViewerFileState {
  const new();
}

/// The file is loading; [progress] runs from 0 to 1, or is null when the
/// source reports none.
final class MediaViewerFileLoading extends MediaViewerFileState {
  const new(this.progress);

  final double? progress;
}

/// The file is in memory as [bytes].
final class MediaViewerFileReady extends MediaViewerFileState {
  const new(this.bytes);

  final Uint8List bytes;
}

/// The last load threw [error].
final class MediaViewerFileFailed extends MediaViewerFileState {
  const new(this.error);

  final Object error;
}

/// Loads each item's file when a page or an action first needs it, keeps the
/// bytes until the viewer closes, and tells each item's state.
///
/// An item is keyed by identity, never by value: comparing two files would
/// walk their bytes. A failed load runs again on the next request, so an
/// action's Retry and a page's Retry both start a fresh attempt. After
/// [dispose] it frees every kept file and reads from the source on each
/// request, so an action that outlives the viewer still gets its bytes.
class MediaViewerFileCache {
  final _entries = Map<MediaViewerItem, _Entry>.identity();
  bool _isDisposed = false;

  /// Tells where [item]'s file stands; a file already in memory is ready from
  /// the first read, so its page draws no spinner frame.
  ValueListenable<MediaViewerFileState> stateOf(MediaViewerItem item) =>
      _entryOf(item).state;

  /// Returns [item]'s bytes, loading them first when they are not in memory,
  /// and joins a load already running.
  Future<Uint8List> bytesOf(MediaViewerItem item) {
    if (_isDisposed) return _read(item.file, (_) {});
    return _load(_entryOf(item));
  }

  /// Loads [item]'s file again after a failure; any other state stays.
  void retry(MediaViewerItem item) {
    if (_isDisposed) return;
    final entry = _entryOf(item);
    if (entry.state.value is MediaViewerFileFailed) _load(entry).ignore();
  }

  /// Frees [item]'s kept file, as when the viewer removes the item; a later
  /// request loads it afresh.
  void release(MediaViewerItem item) => _entries.remove(item);

  /// Frees every kept file; a load in flight ends without a notification.
  void dispose() {
    _isDisposed = true;
    for (final entry in _entries.values) {
      entry.state.dispose();
    }
    _entries.clear();
  }

  _Entry _entryOf(MediaViewerItem item) => _entries.putIfAbsent(item, () {
    final file = item.file;
    return _Entry(item, switch (file) {
      MediaViewerBytesFile(:final bytes) => MediaViewerFileReady(bytes),
      _ => const MediaViewerFileIdle(),
    });
  });

  Future<Uint8List> _load(_Entry entry) {
    final state = entry.state.value;
    if (state is MediaViewerFileReady) return Future.syncValue(state.bytes);
    final running = entry.running;
    if (running != null) return running;
    final next = _run(entry);
    entry.running = next;
    // Clears after the future exists, even when it already failed.
    next.whenComplete(() {
      if (identical(entry.running, next)) entry.running = null;
    }).ignore();
    return next;
  }

  Future<Uint8List> _run(_Entry entry) async {
    entry.state.value = const MediaViewerFileLoading(null);
    try {
      final bytes = await _read(entry.item.file, (progress) {
        if (!_isDisposed && entry.state.value is MediaViewerFileLoading) {
          entry.state.value = MediaViewerFileLoading(progress);
        }
      });
      if (!_isDisposed) entry.state.value = MediaViewerFileReady(bytes);
      return bytes;
    } on Object catch (error) {
      if (!_isDisposed) entry.state.value = MediaViewerFileFailed(error);
      rethrow;
    }
  }

  /// Reads [file] from its own source: the bytes it holds, the file at its
  /// path, or the bytes its loader returns; fails with a [StateError] when
  /// there is no file.
  static Future<Uint8List> _read(
    MediaViewerFile? file,
    ValueChanged<double> onProgress,
  ) {
    if (file == null) {
      return Future.error(StateError('The item carries no file.'));
    }
    return switch (file) {
      MediaViewerBytesFile(:final bytes) => Future.syncValue(bytes),
      MediaViewerPathFile(:final path) => XFile.fileSystem(
        path: path,
      ).readAsBytes(),
      MediaViewerLoadedFile(:final load) => load(onProgress),
    };
  }
}

class _Entry {
  new(this.item, MediaViewerFileState initial) : state = ValueNotifier(initial);

  final MediaViewerItem item;
  final ValueNotifier<MediaViewerFileState> state;
  Future<Uint8List>? running;
}
