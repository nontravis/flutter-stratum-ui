import 'dart:math' as math;
import 'dart:ui' as ui show Image;
import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_moving_ease.dart';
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
    this.curve = Curves.easeInOutSine,
    required super.child,
  });

  /// 0 old, 1 new, already curved: how far the old content has dissolved.
  final Animation<double> progress;

  /// Notifies as a dissolve begins, while the old content is still on screen.
  final Listenable starts;

  /// Whether the last change came less than [duration] ago, so a new fill,
  /// border, radius, or bar eases.
  final bool isChanging;

  /// The time of one change.
  final Duration duration;

  /// The curve of the surface's ease; another one starts the ease again.
  final Curve curve;

  static ToastChangeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ToastChangeScope>();

  @override
  bool updateShouldNotify(ToastChangeScope oldWidget) =>
      progress != oldWidget.progress ||
      starts != oldWidget.starts ||
      isChanging != oldWidget.isChanging ||
      duration != oldWidget.duration ||
      curve != oldWidget.curve;
}

/// Fades [child] in over a picture of what it painted before.
///
/// The picture is taken as the [ToastChangeScope] above starts a dissolve, and
/// takes no part in layout, hits, or semantics. Content that paints nothing
/// at that moment only fades in. A dissolve set to its end drops the picture:
/// [child] shows at once.
class ToastContentDissolve extends StatefulWidget {
  const new({super.key, this.cutsToWidth = false, required this.child});

  /// Whether the picture ends at the width of [child] too, not at its height
  /// alone: true for content whose width eases.
  final bool cutsToWidth;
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
    cutsToWidth: widget.cutsToWidth,
    child: widget.child,
  );
}

class _Dissolve extends SingleChildRenderObjectWidget {
  const new({
    required this.progress,
    required this.textDirection,
    required this.cutsToWidth,
    required Widget super.child,
  });

  final Animation<double> progress;
  final TextDirection textDirection;
  final bool cutsToWidth;

  @override
  _RenderDissolve createRenderObject(BuildContext context) =>
      _RenderDissolve(progress, textDirection, cutsToWidth: cutsToWidth);

  @override
  void updateRenderObject(BuildContext context, _RenderDissolve renderObject) {
    renderObject
      ..progress = progress
      ..textDirection = textDirection
      ..cutsToWidth = cutsToWidth;
  }
}

/// Its own repaint boundary, so the picture it takes holds the content alone.
///
/// It takes the height the card gives its content, which cuts the picture.
class _RenderDissolve extends RenderProxyBox {
  new(this._progress, this._textDirection, {required bool cutsToWidth})
    : _cutsToWidth = cutsToWidth;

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

  bool _cutsToWidth;
  set cutsToWidth(bool value) {
    if (value == _cutsToWidth) return;
    _cutsToWidth = value;
    markNeedsPaint();
  }

  ui.Image? _picture;
  Size _pictureSize = Size.zero;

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

  /// Keeps what the boundary painted last, unless [isHidden] or the content
  /// is empty, which no picture can be taken of. Reads the retained layer, so
  /// a queued paint does not block it.
  void startChange(double pixelRatio, {required bool isHidden}) {
    _drop();
    markNeedsPaint();
    final layer = this.layer;
    if (isHidden || layer is! OffsetLayer || !hasSize || size.isEmpty) return;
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
    if (t >= 1) {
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
    // This box has the card's inner height, so the picture ends in the card.
    // Under a style with an `alignment` it has the new content's height, so
    // the picture is cut there at once.
    final clip = _cutsToWidth
        ? size
        : Size(math.max(size.width, _pictureSize.width), size.height);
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

/// Eases [child]'s height from where it is to a new one that comes with a
/// notice of [changes]; any other new height shows at once.
class ToastHeightEase extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.progress,
    required this.changes,
    required Widget super.child,
    required this.onHeightChanged,
  });

  /// 0 as an ease starts, 1 at rest, already curved.
  final Animation<double> progress;

  /// Notifies as the content of [child] changes, before it lays out.
  final Listenable changes;

  /// Restarts [progress] from 0; runs in the layout that finds a change gave
  /// [child] a new height with no run left to take it.
  final VoidCallback onHeightChanged;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightEase(progress, changes, onHeightChanged);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderHeightEase)
        ..progress = progress
        ..changes = changes
        ..onHeightChanged = onHeightChanged;
}

class _RenderHeightEase extends RenderProxyBox {
  new(this._progress, this._changes, this.onHeightChanged);

  Animation<double> _progress;
  set progress(Animation<double> value) {
    if (identical(value, _progress)) return;
    if (attached) {
      _progress.removeListener(_follow);
      value.addListener(_follow);
    }
    _progress = value;
    markNeedsLayout();
  }

  Listenable _changes;
  set changes(Listenable value) {
    if (identical(value, _changes)) return;
    if (attached) {
      _changes.removeListener(_awaitHeight);
      value.addListener(_awaitHeight);
    }
    _changes = value;
  }

  VoidCallback onHeightChanged;

  final ToastMovingEase _ease = ToastMovingEase();

  /// The height the running ease started at; null at rest.
  double? _from;

  /// The child's own height at the latest layout; null before the first.
  double? _natural;

  /// Whether a change waits for the layout that finds its height.
  bool _easesHeight = false;

  /// Whether this layout restarts [_progress], whose first tick then asks for
  /// no other one.
  bool _isRestarting = false;

  void _awaitHeight() {
    _easesHeight = true;
    markNeedsLayout();
  }

  void _follow() {
    if (!_isRestarting) markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(_follow);
    _changes.addListener(_awaitHeight);
  }

  @override
  void detach() {
    _progress.removeListener(_follow);
    _changes.removeListener(_awaitHeight);
    super.detach();
  }

  @override
  void performLayout() {
    final child = this.child!..layout(constraints, parentUsesSize: true);
    final natural = child.size.height;
    if (_easesHeight && _natural != null && natural != _natural) {
      _from = size.height;
      if (!_ease.retarget(_progress.value)) {
        _isRestarting = true;
        onHeightChanged();
        _isRestarting = false;
      }
    }
    _easesHeight = false;
    _natural = natural;
    final t = _ease.advance(_progress.value);
    if (t >= 1) _from = null;
    final from = _from;
    if (from != null) {
      final height = lerpDouble(from, natural, t)!;
      child.layout(
        constraints.tighten(height: constraints.constrainHeight(height)),
        parentUsesSize: true,
      );
    }
    size = child.size;
  }
}
