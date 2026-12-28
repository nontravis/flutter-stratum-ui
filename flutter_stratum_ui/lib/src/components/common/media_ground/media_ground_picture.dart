import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';

/// The longer side of a reading, in pixels: two for each cell a tone is
/// worked out from.
const _readingSide = 128;

/// Ties one [MediaGroundPicture] to the scope that reads it. The State of the
/// widget that places both holds it.
///
/// Internal: not exported.
class MediaGroundPictureLink {
  RenderMediaGroundPicture? _picture;

  /// Null while no [MediaGroundPicture] with this link is in the tree.
  RenderMediaGroundPicture? get picture => _picture;

  /// How many snapshots started.
  @visibleForTesting
  int readCount = 0;

  /// Whether a snapshot is under way.
  @visibleForTesting
  bool get isReading => _readsUnderWay > 0;
  int _readsUnderWay = 0;

  /// Reads the picture as it is drawn now; null when it cannot be read.
  Future<MediaPixelGrid?> read() async {
    final picture = _picture;
    if (picture == null || picture.size.isEmpty) return null;
    readCount++;
    _readsUnderWay++;
    try {
      final image = await picture.toImage(
        pixelRatio: _readingSide / picture.size.longestSide,
      );
      try {
        final pixels = await image.toByteData();
        if (pixels == null) return null;
        return MediaPixelGrid(
          width: image.width,
          height: image.height,
          rgba: Uint8List.sublistView(pixels),
        );
      } finally {
        image.dispose();
      }
    } on Object {
      // An engine refuses pixels in ways of its own, such as a browser with a
      // picture from another origin.
      return null;
    } finally {
      _readsUnderWay--;
    }
  }
}

/// Starts the reads of all grounds, at most one a frame and none while
/// something animates.
///
/// Internal: not exported.
abstract final class MediaReadQueue {
  static final _waiting = <VoidCallback>[];
  static bool _isFrameAwaited = false;

  @visibleForTesting
  static bool get isWaiting => _waiting.isNotEmpty;

  static void add(VoidCallback start) {
    _waiting.add(start);
    _awaitFrame();
  }

  static void remove(VoidCallback start) => _waiting.remove(start);

  static void _awaitFrame() {
    if (_isFrameAwaited) return;
    _isFrameAwaited = true;
    SchedulerBinding.instance
      ..addPostFrameCallback(_startNext)
      ..scheduleFrame();
  }

  // Not `scheduleTask` at idle priority: it polls with zero timers while a
  // ticker runs, so a `tester.pump` beside one never returns.
  static void _startNext(Duration _) {
    _isFrameAwaited = false;
    if (_waiting.isEmpty) return;
    // An animation has asked for its next frame by now. Not the count of frame
    // callbacks: an open tooltip keeps one with nothing in motion.
    if (!SchedulerBinding.instance.hasScheduledFrame) {
      _waiting.removeAt(0)();
    }
    if (_waiting.isNotEmpty) _awaitFrame();
  }
}

/// The part of a ground that is read: [child] as drawn.
///
/// Internal: not exported.
class MediaGroundPicture extends SingleChildRenderObjectWidget {
  const new({super.key, required this.link, super.child});

  final MediaGroundPictureLink link;

  @override
  RenderMediaGroundPicture createRenderObject(BuildContext context) =>
      RenderMediaGroundPicture(link);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMediaGroundPicture renderObject,
  ) => renderObject.link = link;
}

/// Internal: not exported.
class RenderMediaGroundPicture extends RenderRepaintBoundary {
  new(MediaGroundPictureLink link) : _link = link;

  MediaGroundPictureLink _link;
  set link(MediaGroundPictureLink value) {
    if (identical(value, _link)) return;
    if (attached) _leave();
    _link = value;
    if (attached) _link._picture = this;
  }

  /// Returns what the last paint left, equal for as long as nothing under
  /// this boundary paints, moves, or changes size, opacity, filter, or clip.
  ///
  /// Null before the first paint, over a [MediaGroundHold], and over a texture
  /// or a platform view, whose pixels change with no paint.
  List<Object?>? paintSignature() {
    final root = layer;
    if (root == null) return null;
    // The offset of [root] stays out: a list that scrolls moves it.
    final signature = <Object?>[size];
    return _walk(root, signature) ? signature : null;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _link._picture = this;
  }

  @override
  void detach() {
    _leave();
    super.detach();
  }

  void _leave() {
    if (identical(_link._picture, this)) _link._picture = null;
  }

  bool _walk(ContainerLayer parent, List<Object?> signature) {
    for (
      var child = parent.firstChild;
      child != null;
      child = child.nextSibling
    ) {
      if (child is TextureLayer || child is PlatformViewLayer) return false;
      if (child is _HoldLayer && child.holds) return false;
      _addLook(child, signature);
      if (child is ContainerLayer && !_walk(child, signature)) return false;
    }
    return true;
  }

  /// Adds what [layer] itself draws or does to the layers below it.
  void _addLook(Layer layer, List<Object?> signature) {
    if (layer is OffsetLayer) signature.add(layer.offset);
    switch (layer) {
      case PictureLayer():
        signature.add(layer.picture);
      case OpacityLayer():
        signature.add(layer.alpha);
      case TransformLayer():
        signature.add(layer.transform?.clone());
      case LeaderLayer():
        signature.add(layer.offset);
      case FollowerLayer():
        signature.addAll([
          layer.getLastTransform(),
          layer.unlinkedOffset,
          layer.link.leader != null || (layer.showWhenUnlinked ?? true),
        ]);
      case ColorFilterLayer():
        signature.add(layer.colorFilter);
      case ImageFilterLayer():
        signature.add(layer.imageFilter);
      case BackdropFilterLayer():
        signature.addAll([layer.filter, layer.blendMode]);
      case ShaderMaskLayer():
        signature.addAll([layer.shader, layer.maskRect, layer.blendMode]);
      case ClipRectLayer():
        signature.add(layer.clipRect);
      case ClipRRectLayer():
        signature.add(layer.clipRRect);
      case ClipRSuperellipseLayer():
        signature.add(layer.clipRSuperellipse);
      case ClipPathLayer():
        signature.add(layer.clipPath);
    }
  }
}

/// Marks what stands in for a picture, such as a preview or a failed look:
/// while [child] is drawn, no [MediaGroundPicture] around it is read.
///
/// Internal: not exported.
class MediaGroundHold extends SingleChildRenderObjectWidget {
  const new({super.key, this.onlyWhileEmpty = false, super.child});

  /// Whether the hold ends once [child] has painted something.
  final bool onlyWhileEmpty;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMediaGroundHold(onlyWhileEmpty: onlyWhileEmpty);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderMediaGroundHold).onlyWhileEmpty = onlyWhileEmpty;
}

class _RenderMediaGroundHold extends RenderProxyBox {
  new({required bool onlyWhileEmpty}) : _onlyWhileEmpty = onlyWhileEmpty;

  bool _onlyWhileEmpty;
  set onlyWhileEmpty(bool value) {
    if (value == _onlyWhileEmpty) return;
    _onlyWhileEmpty = value;
    markNeedsPaint();
  }

  // The layer is the mark, so it is always there.
  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final mark = (layer as _HoldLayer? ?? _HoldLayer())
      ..onlyWhileEmpty = _onlyWhileEmpty;
    context.pushLayer(mark, super.paint, offset);
    layer = mark;
  }
}

class _HoldLayer extends ContainerLayer {
  bool onlyWhileEmpty = false;

  bool get holds => !onlyWhileEmpty || !_hasPicture(this);

  static bool _hasPicture(ContainerLayer parent) {
    for (
      var child = parent.firstChild;
      child != null;
      child = child.nextSibling
    ) {
      if (child is PictureLayer) return true;
      if (child is ContainerLayer && _hasPicture(child)) return true;
    }
    return false;
  }
}
