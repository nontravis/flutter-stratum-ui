import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_held_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_geometry.dart';

/// The small pictures the strip draws for file items with no cover, kept until
/// the viewer closes or the item goes.
///
/// It holds decoded pixels alone, never a file's bytes, so a picture outlives
/// the file the cache drops. Pictures are made one at a time, and none while
/// the route still opens. An image file gives its own picture and calls no
/// loader; any other file gives the one its previewer offers. A file that gives
/// none reports nothing, since its page reports it.
class MediaViewerStripPictures {
  /// Reads files from [files]; [shrink] wraps a picture to decode at the widest
  /// thumbnail's size under the page's own limits, and [boxOf] is that size in
  /// device pixels.
  new({
    required MediaViewerFileCache files,
    required this.shrink,
    required this.boxOf,
  }) : _files = files {
    files.onLoaded = _onLoaded;
  }

  final MediaViewerFileCache _files;
  final ImageProvider Function(ImageProvider picture) shrink;
  final ValueGetter<Size> boxOf;

  final _pictures = Map<MediaViewerItem, _StripPicture>.identity();
  late final _decodes = _Queue(_canRun);

  /// Apart from the decodes, so a previewer whose engine hangs holds up no
  /// image.
  late final _draws = _Queue(_canRun);
  ValueListenable<bool>? _isOpened;
  bool _isStripShown = false;
  bool _isDisposed = false;

  bool _canRun() =>
      !_isDisposed && _isStripShown && (_isOpened?.value ?? false);

  /// Holds every picture back until [isOpened] turns true, and makes none
  /// while no strip shows.
  void follow({
    required ValueListenable<bool> isOpened,
    required bool isStripShown,
  }) {
    if (!identical(isOpened, _isOpened)) {
      _isOpened?.removeListener(_run);
      _isOpened = isOpened..addListener(_run);
    }
    _isStripShown = isStripShown;
    _run();
  }

  /// The picture of [item]'s file; null while there is none.
  ValueListenable<ui.Image?> pictureOf(MediaViewerItem item) =>
      _entryOf(item).picture;

  /// Asks for the picture of [item], whose thumbnail shows.
  void want(MediaViewerItem item) {
    final entry = _entryOf(item);
    if (!entry.hasFailed) _decode(entry);
  }

  /// Takes [want] back once the thumbnail is gone, unless the file is one the
  /// cache may drop before the thumbnail returns.
  void unwant(MediaViewerItem item) {
    final entry = _pictures[item];
    if (entry == null) return;
    final canAskAgain =
        item.file is MediaViewerBytesFile || !_files.isLoaded(item);
    if (canAskAgain) _decodes.remove(entry);
  }

  /// Takes the picture a previewer can [draw] of [item]'s file.
  void offer(MediaViewerItem item, MediaViewerThumbnailDraw draw) {
    if (_isDisposed || !_isStripShown || item.picture != null) return;
    final entry = _entryOf(item);
    if (entry.picture.value != null) return;
    _draws.add(entry, () async {
      try {
        return await _trimmed(await draw(boxOf()));
      } on Object {
        // The previewer's page tells and reports a file that does not show.
        return null;
      }
    });
  }

  /// Drops the picture of [item], which the viewer removed.
  void release(MediaViewerItem item) {
    final entry = _pictures.remove(item);
    if (entry == null) return;
    _decodes.remove(entry);
    _draws.remove(entry);
    entry.letGo();
  }

  /// Drops every picture; one still in the making goes as it arrives.
  void dispose() {
    _isDisposed = true;
    _isOpened?.removeListener(_run);
    for (final entry in _pictures.values) {
      entry
        ..letGo()
        ..picture.dispose();
    }
    _pictures.clear();
  }

  _StripPicture _entryOf(MediaViewerItem item) =>
      _pictures.putIfAbsent(item, () => _StripPicture(item));

  void _run() {
    unawaited(_decodes.run());
    unawaited(_draws.run());
  }

  /// A file loaded again may hold other bytes, so an earlier failure is moot.
  void _onLoaded(MediaViewerItem item) {
    if (_isStripShown) _decode(_entryOf(item));
  }

  void _decode(_StripPicture entry) {
    final item = entry.item;
    final file = item.file;
    if (_isDisposed ||
        entry.picture.value != null ||
        item.picture != null ||
        file == null ||
        previewKindOf(file) != MediaViewerPreviewKind.image) {
      return;
    }
    _decodes.add(entry, () async {
      try {
        return await _files.lend(item, (held) async {
          final image = await _trimmed(await _decoded(held));
          entry.hasFailed = image == null;
          return image;
        });
      } on Object {
        // Its page reads the file again, and reports what fails.
        entry.hasFailed = true;
        return null;
      }
    });
  }

  /// The first frame of the picture in [held]; null when it does not decode.
  Future<ui.Image?> _decoded(MediaViewerHeldBytes held) async {
    final provider = shrink(MediaViewerHeldImage(held));
    final decoded = Completer<ui.Image?>();
    final stream = provider.resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener(
      (info, _) =>
          decoded.isCompleted ? info.dispose() : decoded.complete(info.image),
      onError: (_, _) {
        if (!decoded.isCompleted) decoded.complete(null);
      },
    );
    stream.addListener(listener);
    final image = await decoded.future;
    stream.removeListener(listener);
    // The strip keeps the picture itself, for longer than the image cache may.
    unawaited(provider.evict());
    return image;
  }

  /// [image] cut about its middle to the shapes a thumbnail draws, which show
  /// no more of it, so a picture long as a ribbon keeps few pixels.
  static Future<ui.Image?> _trimmed(ui.Image? image) async {
    if (image == null) return null;
    final whole = Size(image.width.toDouble(), image.height.toDouble());
    final kept = Size(
      math.min(whole.width, (whole.height * stripMaxAspect).ceilToDouble()),
      math.min(
        whole.height,
        (whole.width / stripThumbnailAspect).ceilToDouble(),
      ),
    );
    if (kept == whole) return image;
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawImageRect(
      image,
      Alignment.center.inscribe(kept, Offset.zero & whole),
      Offset.zero & kept,
      Paint(),
    );
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(kept.width.toInt(), kept.height.toInt());
    } finally {
      picture.dispose();
      image.dispose();
    }
  }
}

typedef _Make = Future<ui.Image?> Function();

/// One item's small picture.
class _StripPicture {
  new(this.item);

  final MediaViewerItem item;
  final picture = ValueNotifier<ui.Image?>(null);

  /// Whether the file was read and gave no picture.
  bool hasFailed = false;
  bool _isGone = false;

  /// Shows [image], or drops it when the item is gone.
  void take(ui.Image? image) {
    if (_isGone || picture.value != null) {
      image?.dispose();
    } else if (image != null) {
      picture.value = image;
    }
  }

  void letGo() {
    _isGone = true;
    final image = picture.value;
    picture.value = null;
    image?.dispose();
  }
}

/// Makes pictures one after another while [canRun] holds.
class _Queue {
  new(this.canRun);

  final ValueGetter<bool> canRun;
  final _waiting = <_StripPicture, _Make>{};
  bool _isRunning = false;

  void add(_StripPicture entry, _Make make) {
    _waiting[entry] = make;
    unawaited(run());
  }

  void remove(_StripPicture entry) => _waiting.remove(entry);

  Future<void> run() async {
    if (_isRunning) return;
    _isRunning = true;
    // A build may ask, and a picture that arrives rebuilds.
    await Future<void>.value();
    while (canRun() && _waiting.isNotEmpty) {
      final MapEntry(key: entry, value: make) = _waiting.entries.first;
      _waiting.remove(entry);
      if (entry.picture.value != null) continue;
      entry.take(await make());
    }
    _isRunning = false;
  }
}
