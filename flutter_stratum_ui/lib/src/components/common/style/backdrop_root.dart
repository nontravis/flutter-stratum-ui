import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Keeps every backdrop blur drawn inside [child] from reading past it.
///
/// A blur reads the backdrop of the nearest save layer, so near an edge it
/// pulls in what sits outside. While a [BackdropReader] below draws, [child]
/// paints in its own unclipped save layer, which holds nothing past what
/// [child] paints, so a focus ring outside its box still shows; with none,
/// it pushes no layer and costs nothing.
@internal
class BackdropRoot extends SingleChildRenderObjectWidget {
  const new({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBackdropRoot();
}

/// Marks [child] as a backdrop blur, so the nearest [BackdropRoot] above
/// contains what it reads while it is in the tree.
@internal
class BackdropReader extends SingleChildRenderObjectWidget {
  const new({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBackdropReader();
}

class _RenderBackdropRoot extends RenderProxyBox {
  /// Leaves every color as it is: the layer exists only to start a new
  /// backdrop for the blurs inside it.
  static const ColorFilter _identity = ColorFilter.matrix(<double>[
    1, 0, 0, 0, 0, //
    0, 1, 0, 0, 0, //
    0, 0, 1, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  final LayerHandle<ColorFilterLayer> _layer = LayerHandle<ColorFilterLayer>();
  int _readers = 0;

  bool get _contains => _readers > 0;

  void _addReader() {
    _readers++;
    if (_readers == 1) _repaint();
  }

  void _removeReader() {
    _readers--;
    if (_readers == 0) _repaint();
  }

  void _repaint() {
    if (attached) markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || !_contains) {
      _layer.layer = null;
      super.paint(context, offset);
      return;
    }
    _layer.layer = context.pushColorFilter(
      offset,
      _identity,
      super.paint,
      oldLayer: _layer.layer,
    );
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }
}

class _RenderBackdropReader extends RenderProxyBox {
  _RenderBackdropRoot? _root;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _root = _nearestRoot()?.._addReader();
  }

  @override
  void detach() {
    _root?._removeReader();
    _root = null;
    super.detach();
  }

  _RenderBackdropRoot? _nearestRoot() {
    for (var node = parent; node != null; node = node.parent) {
      if (node is _RenderBackdropRoot) return node;
    }
    return null;
  }
}
