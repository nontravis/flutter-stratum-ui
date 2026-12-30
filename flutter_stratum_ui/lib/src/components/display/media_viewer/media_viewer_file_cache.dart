import 'dart:async';
import 'dart:typed_data' show Uint8List;

import 'package:desktop_drop/desktop_drop.dart' show XFile;
import 'package:flutter/foundation.dart'
    show
        ErrorDescription,
        FlutterError,
        FlutterErrorDetails,
        ValueChanged,
        ValueListenable,
        ValueNotifier,
        kIsWeb,
        visibleForTesting;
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

/// The file is over [kMediaViewerMaxPreviewBytes], so the cache holds none of
/// it for a page.
final class MediaViewerFileTooLarge extends MediaViewerFileState {
  const new();
}

/// The last load threw.
final class MediaViewerFileFailed extends MediaViewerFileState {
  const new();
}

/// One mounted page's hold on its item's file: while it stands, the cache
/// neither drops the file nor clears its holder.
class MediaViewerFileClaim {
  new _(this._cache, this._entry);

  final MediaViewerFileCache _cache;
  final _Entry _entry;
  bool _isGivenBack = false;

  /// Where the claimed file stands.
  ValueListenable<MediaViewerFileState> get state => _entry.state;

  /// The byte count the last load, or a look at the file's length, told, kept
  /// after the file is dropped; null before either.
  int? get loadedSize => _entry.loadedSize;

  /// Ends the claim; a second call does nothing. It notifies no listener
  /// before it returns, so a page may call it while it unmounts.
  void giveBack() {
    if (_isGivenBack) return;
    _isGivenBack = true;
    _cache._giveBack(_entry);
  }
}

/// The bytes of loaded files the viewer keeps, counting every kept file.
/// The item in view, one neighbor each side, and each file a page claims stay
/// kept even when they alone pass it; other files fill only the room left.
const int kMediaViewerFileCacheBytes = 64 * 1024 * 1024;

/// The most bytes of a file a page previews. A page reads no larger file, and
/// lets go of one that turns out larger; an action takes any size.
const int kMediaViewerMaxPreviewBytes = 100 * 1024 * 1024;

/// Loads each item's file when a page or an action first needs it, keeps the
/// bytes within [kMediaViewerFileCacheBytes], and tells each item's state.
///
/// An item is keyed by identity, never by value: comparing two files would
/// walk their bytes. A failed load runs again on the next request, so an
/// action's Retry and a page's Retry both start a fresh attempt. A file the
/// cache dropped goes back to idle and loads again on the next request.
/// Each failed load is reported once through [FlutterError.reportError], so
/// whoever asked for the bytes reports nothing.
/// After [dispose] it frees every kept file and reads from the source on each
/// request, so an action that outlives the viewer still gets its bytes.
class MediaViewerFileCache {
  final _entries = Map<MediaViewerItem, _Entry>.identity();
  final _window = Set<MediaViewerItem>.identity();
  int _views = 0;
  bool _isDisposed = false;

  /// Runs each time a page or an action has loaded an item's file.
  ValueChanged<MediaViewerItem>? onLoaded;

  /// Tells where [item]'s file stands.
  @visibleForTesting
  ValueListenable<MediaViewerFileState> stateOf(MediaViewerItem item) =>
      _entryOf(item).state;

  /// Loads [item]'s file for its page, unless it is loading, in memory, or over
  /// [kMediaViewerMaxPreviewBytes], by the size it declares or, for a file on
  /// the device, by its length.
  void preview(MediaViewerItem item) {
    if (_isDisposed) return;
    final entry = _entryOf(item);
    if (entry.state.value
        case MediaViewerFileIdle() || MediaViewerFileFailed()) {
      if (item.file case MediaViewerPathFile(:final path) when !kIsWeb) {
        _measure(entry, path).ignore();
      } else {
        _load(entry).ignore();
      }
    }
  }

  /// Returns [item]'s bytes, loading them first when they are not in memory,
  /// and joins a load already running.
  Future<Uint8List> bytesOf(MediaViewerItem item) {
    if (_isDisposed) return _readOrReport(item.file, (_) {});
    return _load(_entryOf(item));
  }

  /// Whether [item]'s bytes are in memory.
  bool isLoaded(MediaViewerItem item) =>
      _entries[item]?.state.value is MediaViewerFileReady;

  /// Whether [item]'s file is over [kMediaViewerMaxPreviewBytes], by the size
  /// it declares, the bytes it holds, or what a load returned.
  bool isTooLarge(MediaViewerItem item) =>
      _entryOf(item).state.value is MediaViewerFileTooLarge;

  /// The byte count a load of [item]'s file told; null before one.
  int? loadedSizeOf(MediaViewerItem item) => _entryOf(item).loadedSize;

  /// Runs [use] on [item]'s bytes: the ones in memory, else a read of a file on
  /// the device that nothing has loaded, which the cache does not keep. Returns
  /// null when there are none to lend now.
  ///
  /// It calls no loader and changes no state, and a read that fails throws here
  /// with no report.
  Future<T?> lend<T extends Object>(
    MediaViewerItem item,
    Future<T?> Function(MediaViewerHeldBytes held) use,
  ) async {
    if (_isDisposed) return null;
    final state = _entryOf(item).state.value;
    if (state is MediaViewerFileReady) {
      final hold = claim(item);
      try {
        return await use(state.held);
      } finally {
        hold.giveBack();
      }
    }
    final file = item.file;
    if (file is! MediaViewerPathFile || state is! MediaViewerFileIdle) {
      return null;
    }
    final source = XFile.fileSystem(path: file.path);
    final length = kIsWeb ? null : await source.length();
    if (length != null && _isTooLarge(length)) return null;
    final bytes = await source.readAsBytes();
    if (_isTooLarge(bytes.length)) return null;
    final held = MediaViewerHeldBytes(bytes);
    try {
      return await use(held);
    } finally {
      held.clear();
    }
  }

  /// Holds [item]'s file for a mounted page until the claim is given back.
  MediaViewerFileClaim claim(MediaViewerItem item) {
    final entry = _entryOf(item)..claims += 1;
    return MediaViewerFileClaim._(this, entry);
  }

  /// Loads [item]'s file again after a failure; any other state stays.
  void retry(MediaViewerItem item) {
    if (_isDisposed) return;
    final entry = _entryOf(item);
    if (entry.state.value is MediaViewerFileFailed) preview(item);
  }

  /// Marks [items] as in view or beside it: they are most recently viewed and
  /// never dropped. Then drops the least recently viewed other unclaimed
  /// loaded files until the total of every kept file is within the cap, or
  /// only the window and the claimed files are left.
  void keep(Iterable<MediaViewerItem> items) {
    if (_isDisposed) return;
    _window
      ..clear()
      ..addAll(items);
    _views++;
    for (final item in _window) {
      _entryOf(item).lastViewed = _views;
    }
    _trim();
  }

  /// Frees [item]'s kept file, as when the viewer removes the item; a later
  /// request loads it afresh. A claimed file is freed once its last claim is
  /// given back.
  void release(MediaViewerItem item) {
    final entry = _entries.remove(item);
    _window.remove(item);
    if (entry == null) return;
    entry.isReleased = true;
    if (entry.claims == 0) entry.letGo();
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
  }

  void _giveBack(_Entry entry) {
    entry.claims -= 1;
    if (entry.claims > 0) return;
    if (entry.isReleased) {
      entry.letGo();
    } else if (!_isDisposed) {
      // A trim notifies, which a build or an unmount under way must not hear.
      scheduleMicrotask(() {
        if (!_isDisposed) _trim();
      });
    }
  }

  _Entry _entryOf(MediaViewerItem item) => _entries.putIfAbsent(item, () {
    final file = item.file;
    return _Entry(item, switch (file) {
      MediaViewerBytesFile(:final bytes) when !_isTooLarge(bytes.length) =>
        MediaViewerFileReady(bytes),
      MediaViewerBytesFile() => const MediaViewerFileTooLarge(),
      MediaViewerFile(:final byteSize?) when _isTooLarge(byteSize) =>
        const MediaViewerFileTooLarge(),
      _ => const MediaViewerFileIdle(),
    });
  });

  static bool _isTooLarge(int length) => length > kMediaViewerMaxPreviewBytes;

  /// Reads the file at [path] for a page once its length fits.
  Future<void> _measure(_Entry entry, String path) async {
    entry.state.value = const MediaViewerFileLoading(null);
    int? length;
    try {
      length = await XFile.fileSystem(path: path).length();
    } on Object {
      // The read below fails the same way and reports it.
    }
    // An action's own load may have run meanwhile, or the item gone.
    if (_isDisposed ||
        !_isHeld(entry) ||
        entry.running != null ||
        entry.state.value is! MediaViewerFileLoading) {
      return;
    }
    if (length != null && _isTooLarge(length)) {
      entry
        ..loadedSize = length
        ..state.value = const MediaViewerFileTooLarge();
      return;
    }
    await _load(entry);
  }

  /// Whether [entry] is still its item's; a released item's is gone.
  bool _isHeld(_Entry entry) => identical(_entries[entry.item], entry);

  Future<Uint8List> _load(_Entry entry) {
    // A request counts as a view, so a file asked for outside the window is
    // not the first one dropped.
    entry.lastViewed = _views;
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
    // A page never shows a file this large, so an action's load of it changes
    // nothing there.
    final isTooLarge = entry.state.value is MediaViewerFileTooLarge;
    if (!isTooLarge) entry.state.value = const MediaViewerFileLoading(null);
    try {
      final bytes = await _readOrReport(entry.item.file, (progress) {
        if (!_isDisposed && entry.state.value is MediaViewerFileLoading) {
          entry.state.value = MediaViewerFileLoading(progress);
        }
      });
      // Nothing would let the bytes of a released item go.
      if (!_isDisposed && _isHeld(entry)) {
        entry
          ..loadedSize = bytes.length
          ..state.value = isTooLarge || _isTooLarge(bytes.length)
              ? const MediaViewerFileTooLarge()
              : MediaViewerFileReady(bytes);
        _trim();
        if (entry.state.value is MediaViewerFileReady) {
          onLoaded?.call(entry.item);
        }
      }
      return bytes;
    } on Object {
      if (!_isDisposed && !isTooLarge) {
        entry.state.value = const MediaViewerFileFailed();
      }
      rethrow;
    }
  }

  /// Drops the least recently viewed unclaimed loaded files outside the window
  /// until the kept total fits the cap, or none of them is left.
  void _trim() {
    final kept = [
      for (final entry in _entries.values)
        if (entry.isCounted) entry,
    ];
    var total = kept.fold(0, (sum, entry) => sum + entry.size);
    final droppable = [
      for (final entry in kept)
        if (entry.claims == 0 && !_window.contains(entry.item)) entry,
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

  static Future<Uint8List> _readOrReport(
    MediaViewerFile? file,
    ValueChanged<double> onProgress,
  ) async {
    try {
      return await _read(file, onProgress);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          // The system's own text for a file at a path holds that path.
          exception: file is MediaViewerPathFile
              ? StateError('The file could not be read: ${error.runtimeType}')
              : error,
          stack: stack,
          library: 'flutter_stratum_ui',
          context: ErrorDescription('while loading a media viewer file'),
          // The app's loader or file failed, so a crash reporter may skip it.
          silent: true,
        ),
      );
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

  /// See [MediaViewerFileClaim.loadedSize].
  int? loadedSize;

  /// The view counter when the item was last named by
  /// [MediaViewerFileCache.keep] or its file last requested.
  int lastViewed = 0;

  /// How many mounted pages claim the file.
  int claims = 0;

  /// Whether the viewer removed the item while pages still claimed it.
  bool isReleased = false;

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
