import 'dart:async';
import 'dart:typed_data' show Uint8List;

import 'package:desktop_drop/desktop_drop.dart' show XFile;
import 'package:flutter/foundation.dart'
    show Listenable, ValueChanged, ValueListenable, ValueNotifier;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_held_image.dart';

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
  new(this.bytes) : held = MediaViewerHeldBytes(bytes);

  final Uint8List bytes;

  /// The holder a picture decodes [bytes] from; the cache clears it when it
  /// lets the file go.
  final MediaViewerHeldBytes held;
}

/// The last load threw [error].
final class MediaViewerFileFailed extends MediaViewerFileState {
  const new(this.error);

  final Object error;
}

/// The bytes of loaded files the viewer keeps, counting every kept file.
/// The item in view and one neighbor each side stay kept even when they
/// alone pass it; other files fill only the room left.
const int kMediaViewerFileCacheBytes = 64 * 1024 * 1024;

/// Loads each item's file when a page or an action first needs it, keeps the
/// bytes within [kMediaViewerFileCacheBytes], and tells each item's state.
///
/// An item is keyed by identity, never by value: comparing two files would
/// walk their bytes. A failed load runs again on the next request, so an
/// action's Retry and a page's Retry both start a fresh attempt. A file the
/// cache dropped goes back to idle and loads again on the next request.
/// After [dispose] it frees every kept file and reads from the source on each
/// request, so an action that outlives the viewer still gets its bytes.
class MediaViewerFileCache {
  final _entries = Map<MediaViewerItem, _Entry>.identity();
  final _window = Set<MediaViewerItem>.identity();
  final _views = ValueNotifier<int>(0);
  bool _isDisposed = false;

  /// Notifies after each [keep], so a page beside the item in view can load a
  /// file the cache dropped while the item stood outside the window.
  Listenable get windowChanges => _views;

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

  /// Marks [items] as in view or beside it: they are most recently viewed and
  /// never dropped. Then drops the least recently viewed other loaded files
  /// until the total of every kept file, the window's included, is within the
  /// cap, or only the window is left.
  void keep(Iterable<MediaViewerItem> items) {
    if (_isDisposed) return;
    _window
      ..clear()
      ..addAll(items);
    final view = _views.value + 1;
    for (final item in _window) {
      _entryOf(item).lastViewed = view;
    }
    _trim();
    _views.value = view;
  }

  /// Whether [item] is in view or beside it, so the cache never drops its
  /// file; a page loads a dropped file again only then, or the cache would
  /// drop what the page just loaded.
  bool isInWindow(MediaViewerItem item) => _window.contains(item);

  /// Frees [item]'s kept file, as when the viewer removes the item; a later
  /// request loads it afresh.
  void release(MediaViewerItem item) {
    _entries.remove(item)?.letGo();
    _window.remove(item);
  }

  /// Frees every kept file; a load in flight ends without a notification.
  void dispose() {
    _isDisposed = true;
    for (final entry in _entries.values) {
      entry
        ..letGo()
        ..state.dispose();
    }
    _entries.clear();
    _window.clear();
    _views.dispose();
  }

  _Entry _entryOf(MediaViewerItem item) => _entries.putIfAbsent(item, () {
    final file = item.file;
    return _Entry(item, switch (file) {
      MediaViewerBytesFile(:final bytes) => MediaViewerFileReady(bytes),
      _ => const MediaViewerFileIdle(),
    });
  });

  Future<Uint8List> _load(_Entry entry) {
    // A request counts as a view, so a file asked for outside the window is
    // not the first one dropped.
    entry.lastViewed = _views.value;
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
      // A released item's entry is gone, so nothing would let its bytes go.
      if (!_isDisposed && identical(_entries[entry.item], entry)) {
        entry.state.value = MediaViewerFileReady(bytes);
        _trim();
      }
      return bytes;
    } on Object catch (error) {
      if (!_isDisposed) entry.state.value = MediaViewerFileFailed(error);
      rethrow;
    }
  }

  /// Drops the least recently viewed loaded files outside the window until
  /// the kept total fits the cap, or only the window is left.
  void _trim() {
    final kept = [
      for (final entry in _entries.values)
        if (entry.isCounted) entry,
    ];
    var total = kept.fold(0, (sum, entry) => sum + entry.size);
    final droppable = [
      for (final entry in kept)
        if (!_window.contains(entry.item)) entry,
    ]..sort((a, b) => a.lastViewed.compareTo(b.lastViewed));
    for (final entry in droppable) {
      if (total <= kMediaViewerFileCacheBytes) return;
      total -= entry.size;
      entry
        ..running = null
        ..letGo();
      entry.state.value = const MediaViewerFileIdle();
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

  /// The view counter when the item was last named by
  /// [MediaViewerFileCache.keep] or its file last requested.
  int lastViewed = 0;

  /// Clears the holder of the file the entry has ready.
  void letGo() {
    if (state.value case MediaViewerFileReady(:final held)) held.clear();
  }

  /// Whether the cache loaded the file it holds; bytes the app passed in stay
  /// uncounted, since dropping them would free nothing.
  bool get isCounted =>
      state.value is MediaViewerFileReady && item.file is! MediaViewerBytesFile;

  int get size => switch (state.value) {
    MediaViewerFileReady(:final bytes) => bytes.lengthInBytes,
    _ => 0,
  };
}
