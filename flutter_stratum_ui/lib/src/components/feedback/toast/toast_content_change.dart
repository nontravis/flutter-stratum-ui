import 'dart:math' as math;
import 'dart:ui' as ui show Image;
import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_stack.dart'
    show ToastContentOpacity;

/// Tells the look whether its content is changing, and by which progress.
///
/// Package-internal: the host puts it above its own Figma look alone.
class ToastChangeScope extends InheritedWidget {
  const new({
    super.key,
    required this.progress,
    required this.starts,
    required this.isChanging,
    required this.duration,
    required super.child,
  });

  /// 0 old, 1 new, already curved.
  final Animation<double> progress;

  /// Notifies as a change begins, while the old content is still on screen
  /// and [progress] still holds its last value.
  final Listenable starts;

  final bool isChanging;

  /// The time of one change.
  final Duration duration;

  static ToastChangeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ToastChangeScope>();

  @override
  bool updateShouldNotify(ToastChangeScope oldWidget) =>
      progress != oldWidget.progress ||
      starts != oldWidget.starts ||
      isChanging != oldWidget.isChanging ||
      duration != oldWidget.duration;
}

/// Fades [child] in over a picture of what it painted before.
///
/// The picture is taken as the [ToastChangeScope] above starts a change, and
/// takes no part in layout, hits, or semantics. Content that paints nothing
/// at that moment only fades in. A change that starts while the last one runs
/// takes none and drops it: [child] shows at once, so words that keep coming
/// stay readable.
class ToastContentDissolve extends StatefulWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  State<ToastContentDissolve> createState() => ToastContentDissolveState();
}

/// The state of [ToastContentDissolve].
class ToastContentDissolveState extends State<ToastContentDissolve> {
  Listenable? _starts;

  _RenderDissolve get _render => context.findRenderObject()! as _RenderDissolve;

  /// Whether a picture of earlier content is still fading out.
  @visibleForTesting
  bool get hasPicture => _render._picture != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final starts = ToastChangeScope.maybeOf(context)?.starts;
    if (identical(starts, _starts)) return;
    _starts?.removeListener(capture);
    _starts = starts?..addListener(capture);
  }

  @override
  void dispose() {
    _starts?.removeListener(capture);
    super.dispose();
  }

  /// Takes the picture, before the content changes.
  void capture() => _render.startChange(
    View.of(context).devicePixelRatio,
    isHidden: ToastContentOpacity.maybeOf(context)?.value == 0,
  );

  @override
  Widget build(BuildContext context) => _Dissolve(
    progress:
        ToastChangeScope.maybeOf(context)?.progress ?? kAlwaysCompleteAnimation,
    textDirection: Directionality.of(context),
    child: widget.child,
  );
}

class _Dissolve extends SingleChildRenderObjectWidget {
  const new({
    required this.progress,
    required this.textDirection,
    required Widget super.child,
  });

  final Animation<double> progress;
  final TextDirection textDirection;

  @override
  _RenderDissolve createRenderObject(BuildContext context) =>
      _RenderDissolve(progress, textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderDissolve renderObject) {
    renderObject
      ..progress = progress
      ..textDirection = textDirection;
  }
}

/// Its own repaint boundary, so the picture it takes holds the content alone.
class _RenderDissolve extends RenderProxyBox {
  new(this._progress, this._textDirection);

  Animation<double> _progress;
  set progress(Animation<double> value) {
    if (identical(value, _progress)) return;
    if (attached) {
      _progress.removeListener(_follow);
      value.addListener(_follow);
    }
    _progress = value;
    _follow();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsPaint();
  }

  ui.Image? _picture;
  Size _pictureSize = Size.zero;

  /// Whether the running change shows the content at once.
  bool _isAtOnce = false;

  final LayerHandle<OpacityLayer> _fade = LayerHandle<OpacityLayer>();

  @override
  bool get isRepaintBoundary => true;

  /// The box of [extent] from the top start of the content.
  Rect _fromTopStart(Size extent) =>
      Offset(
        _textDirection == TextDirection.rtl ? size.width - extent.width : 0,
        0,
      ) &
      extent;

  /// Keeps what the boundary painted last, unless a change still runs or
  /// [isHidden]. Reads the retained layer, so a queued paint does not block
  /// it.
  void startChange(double pixelRatio, {required bool isHidden}) {
    _isAtOnce = _progress.value < 1;
    _drop();
    markNeedsPaint();
    final layer = this.layer;
    if (_isAtOnce || isHidden || layer is! OffsetLayer || !hasSize) return;
    _picture = layer.toImageSync(Offset.zero & size, pixelRatio: pixelRatio);
    _pictureSize = size;
  }

  void _drop() {
    _picture?.dispose();
    _picture = null;
  }

  void _follow() {
    if (_progress.value >= 1) _drop();
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(_follow);
  }

  @override
  void detach() {
    _progress.removeListener(_follow);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final t = _progress.value;
    if (t >= 1 || _isAtOnce) {
      _fade.layer = null;
      super.paint(context, offset);
      return;
    }
    _fade.layer = context.pushOpacity(
      offset,
      Color.getAlphaFromOpacity(t),
      super.paint,
      oldLayer: _fade.layer,
    );
    final picture = _picture;
    if (picture == null) return;
    // Cut where the card's edge is: its height eases on the same progress.
    final shown = lerpDouble(_pictureSize.height, size.height, t)!;
    final clip = Size(math.max(size.width, _pictureSize.width), shown);
    context.canvas
      ..save()
      ..clipRect(_fromTopStart(clip).shift(offset))
      ..drawImageRect(
        picture,
        Offset.zero & Size(picture.width.toDouble(), picture.height.toDouble()),
        _fromTopStart(_pictureSize).shift(offset),
        Paint()..color = Color.fromRGBO(0, 0, 0, 1 - t),
      )
      ..restore();
  }

  @override
  void dispose() {
    _fade.layer = null;
    _drop();
    super.dispose();
  }
}

/// Eases [child]'s height from where it is while [progress] runs: a change
/// starts as [progress] falls back, and at 1 [child] takes its own height.
class ToastHeightEase extends SingleChildRenderObjectWidget {
  const new({super.key, required this.progress, required Widget super.child});

  final Animation<double> progress;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightEase(progress);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderHeightEase).progress = progress;
}

class _RenderHeightEase extends RenderProxyBox {
  new(this._progress) : _last = _progress.value;

  Animation<double> _progress;
  set progress(Animation<double> value) {
    if (identical(value, _progress)) return;
    if (attached) {
      _progress.removeListener(_follow);
      value.addListener(_follow);
    }
    _progress = value;
    _follow();
  }

  double _last;

  /// The height the running change started at; null at rest.
  double? _from;

  void _follow() {
    final t = _progress.value;
    if (t < _last && hasSize) _from = size.height;
    _last = t;
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(_follow);
    _follow();
  }

  @override
  void detach() {
    _progress.removeListener(_follow);
    super.detach();
  }

  @override
  void performLayout() {
    final child = this.child!..layout(constraints, parentUsesSize: true);
    final t = _progress.value;
    if (t >= 1) _from = null;
    final from = _from;
    if (from != null) {
      final height = lerpDouble(from, child.size.height, t)!;
      child.layout(
        constraints.tighten(height: constraints.constrainHeight(height)),
        parentUsesSize: true,
      );
    }
    size = child.size;
  }
}
