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
/// the file the cache drops. Images decode one at a time, and beside them the
/// previewers draw one at a time; nothing runs while the route still opens. An
/// image file gives its own picture and calls no loader; any other file gives
/// the one its previewer offers. A file that gives none reports nothing, since
/// its page reports it.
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
  late final _decodes = _Queue(_canRun, () => _box);

  /// Apart from the decodes, so a previewer whose engine hangs holds up no
  /// image.
  late final _draws = _Queue(_canRun, () => _box);
  ValueListenable<bool>? _isOpened;
  Size _box = Size.zero;
  bool _isStripShown = false;
  bool _isDisposed = false;

  bool _canRun() =>
      !_isDisposed && _isStripShown && (_isOpened?.value ?? false);

  /// Holds every picture back until [isOpened] turns true, and makes none
  /// while no strip shows. Reads the thumbnail's size again, and makes the
  /// pictures in reach again once it has grown.
  void follow({
    required ValueListenable<bool> isOpened,
    required bool isStripShown,
  }) {
    if (!identical(isOpened, _isOpened)) {
      _isOpened?.removeListener(_run);
      _isOpened = isOpened..addListener(_run);
    }
    _isStripShown = isStripShown;
    _box = boxOf();
    for (final entry in _pictures.values) {
      if (entry.picture.value == null || !entry.isShortOf(_box)) continue;
      if (entry.wants > 0 && !entry.hasFailed) _decode(entry);
      _draw(entry);
    }
    _run();
  }

  /// The picture of [item]'s file; null while there is none.
  ValueListenable<ui.Image?> pictureOf(MediaViewerItem item) =>
      _entryOf(item).picture;

  /// Asks for the picture of [item], whose thumbnail shows.
  void want(MediaViewerItem item) {
    final entry = _entryOf(item)..wants += 1;
    if (!entry.hasFailed) _decode(entry);
  }

  /// Takes one [want] back as its thumbnail goes. The last one stops a decode
  /// that waits, unless the cache may drop the file before a thumbnail returns.
  void unwant(MediaViewerItem item) {
    final entry = _pictures[item];
    if (entry == null) return;
    entry.wants -= 1;
    if (entry.wants > 0) return;
    final canAskAgain =
        item.file is MediaViewerBytesFile || !_files.isLoaded(item);
    if (canAskAgain) _decodes.remove(entry);
  }

  /// Takes the picture a previewer can [draw] of [item]'s file, while the page
  /// [by] is mounted.
  void offer(
    MediaViewerItem item,
    MediaViewerThumbnailDraw draw, {
    required Object by,
  }) {
    if (_isDisposed || !_isStripShown || item.picture != null) return;
    final entry = _entryOf(item)
      ..offered = draw
      ..offeredBy = by;
    _draw(entry);
  }

  /// Lets go of the offer of [by], and of the file its draw may hold, even
  /// when that draw never ends.
  void withdraw(MediaViewerItem item, {required Object by}) {
    final entry = _pictures[item];
    if (entry == null || !identical(entry.offeredBy, by)) return;
    entry
      ..offered = null
      ..offeredBy = null;
    _draws.abandon(entry);
  }

  void _draw(_StripPicture entry) {
    final draw = entry.offered;
    if (draw == null || !entry.isShortOf(_box)) return;
    _draws.add(entry, (box) async {
      try {
        final given = await draw(box);
        // A copy, so a picture the app uses again or disposes breaks nothing.
        final own = given?.clone();
        given?.dispose();
        return await _trimmed(own, box);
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
    _draws.abandon(entry);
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
        !entry.isShortOf(_box) ||
        item.picture != null ||
        file == null ||
        previewKindOf(file) != MediaViewerPreviewKind.image) {
      return;
    }
    _decodes.add(entry, (box) async {
      try {
        return await _files.lend(item, (held) async {
          final image = await _trimmed(await _decoded(held), box);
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

  /// [image] cut about its middle to the shapes a thumbnail draws, and shrunk
  /// to cover [box]. So no more stays than a thumbnail shows, whatever a
  /// decoder or an app gives.
  static Future<ui.Image?> _trimmed(ui.Image? image, Size box) async {
    if (image == null) return null;
    final whole = Size(image.width.toDouble(), image.height.toDouble());
    final kept = Size(
      math.min(whole.width, (whole.height * stripMaxAspect).ceilToDouble()),
      math.min(
        whole.height,
        (whole.width / stripThumbnailAspect).ceilToDouble(),
      ),
    );
    final scale = math.max(
      box.width.ceilToDouble() / kept.width,
      box.height.ceilToDouble() / kept.height,
    );
    final drawn = scale < 1
        ? Size(
            math.max(1, (kept.width * scale).roundToDouble()),
            math.max(1, (kept.height * scale).roundToDouble()),
          )
        : kept;
    if (drawn == whole) return image;
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawImageRect(
      image,
      Alignment.center.inscribe(kept, Offset.zero & whole),
      Offset.zero & drawn,
      Paint()..filterQuality = FilterQuality.medium,
    );
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(drawn.width.toInt(), drawn.height.toInt());
    } finally {
      picture.dispose();
      image.dispose();
    }
  }
}

/// Makes a picture that covers `box` device pixels; null for none. Never fails.
typedef _Make = Future<ui.Image?> Function(Size box);

/// One item's small picture.
class _StripPicture {
  new(this.item);

  final MediaViewerItem item;
  final picture = ValueNotifier<ui.Image?>(null);

  /// The box the picture was made to cover.
  Size _madeFor = Size.zero;

  /// How many thumbnails of the item are mounted.
  int wants = 0;

  /// What the previewer's page offers, and that page; null while it is gone.
  MediaViewerThumbnailDraw? offered;
  Object? offeredBy;

  /// Whether the file was read and gave no picture.
  bool hasFailed = false;
  bool _isGone = false;

  /// Whether there is no picture yet that covers [box].
  bool isShortOf(Size box) =>
      picture.value == null ||
      _madeFor.width < box.width ||
      _madeFor.height < box.height;

  /// Shows [image], made to cover [box], or drops it when the item is gone.
  void take(ui.Image? image, Size box) {
    if (image == null) return;
    if (_isGone || !isShortOf(box)) {
      image.dispose();
      return;
    }
    final old = picture.value;
    _madeFor = box;
    picture.value = image;
    old?.dispose();
  }

  void letGo() {
    _isGone = true;
    final image = picture.value;
    picture.value = null;
    image?.dispose();
  }
}

/// Makes pictures one after another, at the size [boxOf] tells, while [canRun]
/// holds.
class _Queue {
  new(this.canRun, this.boxOf);

  final ValueGetter<bool> canRun;
  final ValueGetter<Size> boxOf;
  final _waiting = <_StripPicture, _Make>{};
  bool _isRunning = false;

  /// The picture in the making, and what ends the wait for it.
  _StripPicture? _current;
  Completer<ui.Image?>? _left;

  void add(_StripPicture entry, _Make make) {
    _waiting[entry] = make;
    unawaited(run());
  }

  void remove(_StripPicture entry) => _waiting.remove(entry);

  /// Drops the work for [entry], and goes on without it when it runs now.
  void abandon(_StripPicture entry) {
    remove(entry);
    final left = _left;
    if (identical(_current, entry) && left != null && !left.isCompleted) {
      left.complete(null);
    }
  }

  Future<void> run() async {
    if (_isRunning) return;
    _isRunning = true;
    // A build may ask, and a picture that arrives rebuilds.
    await Future<void>.value();
    while (canRun() && _waiting.isNotEmpty) {
      final MapEntry(key: entry, value: make) = _waiting.entries.first;
      _waiting.remove(entry);
      final box = boxOf();
      if (!entry.isShortOf(box)) continue;
      entry.take(await _made(entry, make(box)), box);
    }
    _isRunning = false;
  }

  /// What [making] gives, or null once [abandon] leaves it; a picture that
  /// comes after that is disposed.
  Future<ui.Image?> _made(_StripPicture entry, Future<ui.Image?> making) {
    final left = _left = Completer<ui.Image?>();
    _current = entry;
    unawaited(
      making.then((image) {
        left.isCompleted ? image?.dispose() : left.complete(image);
      }),
    );
    return left.future;
  }
}
