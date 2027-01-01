import 'dart:math' as math;

import 'package:flutter/foundation.dart' show FlutterTimeline, kReleaseMode;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The resolved corners and surface box of a modal layout.
///
/// [corners] already holds the text direction's resolution. [size] is the
/// surface box the part rects are measured in.
@immutable
class const ModalShape({
  required final BorderRadius corners,
  required final Size size,
}) {
  @override
  bool operator ==(Object other) =>
      other is ModalShape && other.corners == corners && other.size == size;

  @override
  int get hashCode => Object.hash(corners, size);
}

/// Returns [own] with each corner of [part] that lies inside a modal corner
/// rounded to `min(max(own, R - d), half the shorter side)`.
///
/// [part] is the part's painted rect in the surface's coordinate space. Returns
/// [own] itself when no corner bends.
BorderRadius bendCorners({
  required BorderRadius own,
  required Rect part,
  required ModalShape shape,
}) {
  final halfSide = math.min(part.width, part.height) / 2;
  final size = shape.size;
  final modal = shape.corners;

  final topLeft = _bend(
    own.topLeft,
    modal.topLeft,
    part.left,
    part.top,
    halfSide,
  );
  final topRight = _bend(
    own.topRight,
    modal.topRight,
    size.width - part.right,
    part.top,
    halfSide,
  );
  final bottomLeft = _bend(
    own.bottomLeft,
    modal.bottomLeft,
    part.left,
    size.height - part.bottom,
    halfSide,
  );
  final bottomRight = _bend(
    own.bottomRight,
    modal.bottomRight,
    size.width - part.right,
    size.height - part.bottom,
    halfSide,
  );

  if (identical(topLeft, own.topLeft) &&
      identical(topRight, own.topRight) &&
      identical(bottomLeft, own.bottomLeft) &&
      identical(bottomRight, own.bottomRight)) {
    return own;
  }
  return BorderRadius.only(
    topLeft: topLeft,
    topRight: topRight,
    bottomLeft: bottomLeft,
    bottomRight: bottomRight,
  );
}

/// Returns [own] with its corners bent by [bendCorners] for [part].
RRect bentRRect(RRect own, Rect part, ModalShape shape) {
  final bent = bendCorners(
    own: BorderRadius.only(
      topLeft: own.tlRadius,
      topRight: own.trRadius,
      bottomLeft: own.blRadius,
      bottomRight: own.brRadius,
    ),
    part: part,
    shape: shape,
  );
  return bent.toRRect(own.outerRect);
}

Radius _bend(
  Radius own,
  Radius modal,
  double offsetX,
  double offsetY,
  double halfSide,
) {
  final modalRadius = _reachOf(modal);
  if (offsetX >= modalRadius || offsetY >= modalRadius) return own;
  final bent = modalRadius - math.max(offsetX, offsetY);
  if (bent <= own.x) return own;
  return Radius.circular(math.min(bent, halfSide));
}

/// How far [modal] reaches into the surface: its larger axis, so a part
/// bends at least enough to stay inside an elliptical curve.
double _reachOf(Radius modal) => math.max(modal.x, modal.y);

/// How far below the radius that keeps a corner inside the modal's curve a
/// radius may sit before the modal's clip counts as trimming it.
const _trimTolerance = 1e-6;

/// Whether some corner of [part], rounded by [radius], pokes past the curve
/// of the modal corner it lies inside, so the modal's clip trims it.
///
/// A radius past half the shorter side paints as that half, so it counts as
/// that half: a pill's ring would cross the curve as its corner does.
bool _trims(BorderRadius radius, Rect part, ModalShape shape) {
  final halfSide = math.min(part.width, part.height) / 2;
  final size = shape.size;
  final modal = shape.corners;
  bool trims(Radius corner, Radius modal, double offsetX, double offsetY) {
    final modalRadius = _reachOf(modal);
    if (offsetX >= modalRadius || offsetY >= modalRadius) return false;
    final inside = modalRadius - math.max(offsetX, offsetY);
    return math.min(corner.x, halfSide) < inside - _trimTolerance;
  }

  return trims(radius.topLeft, modal.topLeft, part.left, part.top) ||
      trims(
        radius.topRight,
        modal.topRight,
        size.width - part.right,
        part.top,
      ) ||
      trims(
        radius.bottomLeft,
        modal.bottomLeft,
        part.left,
        size.height - part.bottom,
      ) ||
      trims(
        radius.bottomRight,
        modal.bottomRight,
        size.width - part.right,
        size.height - part.bottom,
      );
}

/// How a focus ring around a box resolves against the nearest modal layout
/// this frame.
///
/// [radius] is the box's own radius, bent near a modal corner. [insideEdge]
/// holds when an outside ring must draw on the box's inner edge, because
/// around the box it would cross the modal's edge or the modal's clip trims
/// the box. [modal] is the modal's rounded rect in the box's space when the
/// clip trims the box, so the ring follows the trimmed outline; else null.
@immutable
class const BentRing({
  required final BorderRadius radius,
  final bool insideEdge = false,
  final RRect? modal,
}) {
  @override
  bool operator ==(Object other) =>
      other is BentRing &&
      other.radius == radius &&
      other.insideEdge == insideEdge &&
      other.modal == modal;

  @override
  int get hashCode => Object.hash(radius, insideEdge, modal);
}

/// Wraps the painted surface [box] of a modal layout, whose corners this
/// frame are [radius], so [ModalShapeSurface] can publish both.
typedef ModalSurfaceMark = Widget Function(
  BorderRadiusGeometry? radius,
  Widget box,
);

/// Publishes a modal layout's [corners] and painted surface box to the parts
/// inside it through a [ModalShapeScope].
///
/// [builder] builds the surface and wraps its painted box, inside the margin
/// and around the fill, with the mark it receives. The scope sits inside the
/// mark, so the surface itself never bends against its own corners.
class ModalShapeSurface extends StatefulWidget {
  const new({super.key, required this.corners, required this.builder});

  /// The surface's corners, resolved for the text direction.
  final BorderRadius corners;
  final Widget Function(ModalSurfaceMark mark) builder;

  @override
  State<ModalShapeSurface> createState() => _ModalShapeSurfaceState();
}

class _ModalShapeSurfaceState extends State<ModalShapeSurface> {
  final _holder = _SurfaceHolder();

  @override
  void dispose() {
    _holder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(
      (radius, box) => _ModalSurfaceMarker(
        holder: _holder,
        radius: radius,
        child: ModalShapeScope._(
          corners: widget.corners,
          holder: _holder,
          child: box,
        ),
      ),
    );
  }
}

/// The resolved corners and painted surface box of the nearest modal layout.
class ModalShapeScope extends InheritedWidget {
  const new _({
    required this.corners,
    required _SurfaceHolder holder,
    required super.child,
  }) : _holder = holder;

  /// The surface's target corners, resolved for the text direction.
  final BorderRadius corners;
  final _SurfaceHolder _holder;

  /// The nearest scope, with a dependency on it; null outside a modal layout.
  static ModalShapeScope? maybeOf(BuildContext context) {
    final element = context
        .getElementForInheritedWidgetOfExactType<ModalShapeScope>();
    if (element == null) return null;
    return context.dependOnInheritedElement(element) as ModalShapeScope;
  }

  @override
  bool updateShouldNotify(ModalShapeScope oldWidget) =>
      corners != oldWidget.corners || _holder != oldWidget._holder;
}

/// Clips [child] to the painted surface box and corners of the nearest
/// modal layout.
class ModalSurfaceClip extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = ModalShapeScope.maybeOf(context);
    if (scope == null) return child;
    return _ModalClip(holder: scope._holder, child: child);
  }
}

/// The surface box a [_ModalSurfaceMarker] registers and the [BentRadius]
/// boxes inside it; tells its listeners when the corners the surface paints
/// change.
///
/// A part behind a repaint boundary does not paint again when only its
/// position changes (a scroll, an insert or removal above it, a keep-alive
/// reinsert, a surface resize), so after every layout of the surface's view
/// and before its paint, the holder's [_BendPass] repaints each part whose
/// bent radius now differs from the one it last painted.
class _SurfaceHolder extends ChangeNotifier {
  late final _pass = _BendPass(this);
  final Set<RenderBentRadius> _parts = {};
  _RenderModalSurfaceMarker? _box;

  /// The view's pipeline owner that runs [_pass]; null while none does.
  PipelineOwner? _passHost;

  /// Counts the passes, so a part knows its measured rect is this frame's.
  int _passCount = 0;

  /// The corners the surface painted as of the last pass, so a change that
  /// only a bend above the surface makes still repaints the modal clip.
  BorderRadius? _passCorners;

  _RenderModalSurfaceMarker? get box => _box;

  set box(_RenderModalSurfaceMarker? value) {
    _box = value;
    final host = value?.owner;
    if (identical(host, _passHost)) return;
    _passHost?.dropChild(_pass);
    _passHost = host;
    host?.adoptChild(_pass);
  }

  void cornersChanged() => notifyListeners();

  /// Repaints every painted part whose bent radius changed since it painted.
  void _repaintMovedParts() {
    _passCount++;
    final surface = _box;
    if (surface == null || !surface.attached || !surface.hasSize) return;
    final corners = surface.corners;
    if (corners != _passCorners) {
      _passCorners = corners;
      notifyListeners();
    }
    final transforms = _SurfaceTransforms(surface);
    for (final part in _parts) {
      part._repaintIfBendChanged(surface, transforms);
    }
  }

  @override
  void dispose() {
    _passHost?.dropChild(_pass);
    _passHost = null;
    _pass.dispose();
    super.dispose();
  }
}

/// The paint transforms of boxes into [_surface], valid while layout is
/// frozen.
///
/// Boxes asked for in tree order share most ancestors with the box before
/// them, so only the transforms where two paths part are kept: a map entry
/// per ancestor costs more than applying its transform.
final class _SurfaceTransforms {
  new(this._surface) : _last = _surface;

  final RenderObject _surface;

  /// The box asked for last; every one of [_forks] is on its path.
  RenderObject _last;

  /// The shared ancestors with a known transform, the surface first.
  late final List<_Fork> _forks = [_Fork(_surface, Matrix4.identity())];

  final Matrix4 _transform = Matrix4.zero();

  /// The paint transform from the surface down to [box]; null when the
  /// surface is not a render ancestor. The next call overwrites it.
  Matrix4? of(RenderObject box) {
    final shared = _sharedAncestor(_last, box);
    if (shared == null || shared.depth < _surface.depth) return null;
    while (_forks.last.node.depth > shared.depth) {
      _forks.removeLast();
    }
    var fork = _forks.last;
    if (!identical(fork.node, shared)) {
      final transform = fork.transform.clone();
      _applyDown(fork.node, shared, transform);
      _forks.add(fork = _Fork(shared, transform));
    }
    _last = box;
    _transform.setFrom(fork.transform);
    _applyDown(fork.node, box, _transform);
    return _transform;
  }

  /// The lowest node on the paths of both [a] and [b]; null when they share
  /// none.
  static RenderObject? _sharedAncestor(RenderObject a, RenderObject b) {
    RenderObject? left = a;
    RenderObject? right = b;
    while (!identical(left, right)) {
      if (left == null || right == null) return null;
      if (left.depth > right.depth) {
        left = left.parent;
      } else {
        right = right.parent;
      }
    }
    return left;
  }

  /// Multiplies the paint transforms from [ancestor] down to [node] into
  /// [transform].
  static void _applyDown(
    RenderObject ancestor,
    RenderObject node,
    Matrix4 transform,
  ) {
    if (identical(node, ancestor)) return;
    final parent = node.parent!;
    _applyDown(ancestor, parent, transform);
    parent.applyPaintTransform(node, transform);
  }
}

/// The paint [transform] from a surface down to [node].
class const _Fork(final RenderObject node, final Matrix4 transform);

/// A pipeline owner with no nodes of its own: its parent, the view's owner,
/// flushes it after laying out every node of the view and before painting
/// any, which is when a part's final position is known and a repaint still
/// lands in the same frame.
final class _BendPass extends PipelineOwner {
  new(this._holder) : super(onSemanticsUpdate: (_) {});

  final _SurfaceHolder _holder;

  @override
  void flushLayout() {
    super.flushLayout();
    if (!kReleaseMode) FlutterTimeline.startSync('ModalBendPass');
    try {
      _holder._repaintMovedParts();
    } finally {
      if (!kReleaseMode) FlutterTimeline.finishSync();
    }
  }
}

class _ModalSurfaceMarker extends SingleChildRenderObjectWidget {
  const new({required this.holder, required this.radius, super.child});

  final _SurfaceHolder holder;

  /// The corners the surface paints this frame.
  final BorderRadiusGeometry? radius;

  BorderRadius _corners(BuildContext context) =>
      radius?.resolve(Directionality.maybeOf(context)) ?? BorderRadius.zero;

  @override
  _RenderModalSurfaceMarker createRenderObject(BuildContext context) =>
      _RenderModalSurfaceMarker(holder, _corners(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderModalSurfaceMarker renderObject,
  ) {
    renderObject
      ..holder = holder
      ..corners = _corners(context);
  }
}

class _RenderModalSurfaceMarker extends RenderProxyBox {
  new(this._holder, this._corners);

  _SurfaceHolder _holder;
  BorderRadius _corners;

  /// The corners the surface paints: its own, bent by the proxy its box
  /// layout puts right above the mark when the surface sits inside another
  /// modal layout.
  BorderRadius get corners {
    final proxy = parent;
    return proxy is RenderBentRadius ? proxy._peek(_corners) : _corners;
  }

  set corners(BorderRadius value) {
    if (value == _corners) return;
    _corners = value;
    if (identical(_holder.box, this)) _holder.cornersChanged();
  }

  set holder(_SurfaceHolder value) {
    if (identical(value, _holder)) return;
    if (identical(_holder.box, this)) _holder.box = null;
    _holder = value;
    if (attached) _holder.box = this;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _holder.box = this;
  }

  @override
  void detach() {
    if (identical(_holder.box, this)) _holder.box = null;
    super.detach();
  }
}

class _ModalClip extends SingleChildRenderObjectWidget {
  const new({required this.holder, super.child});

  final _SurfaceHolder holder;

  @override
  _RenderModalClip createRenderObject(BuildContext context) =>
      _RenderModalClip(holder);

  @override
  void updateRenderObject(BuildContext context, _RenderModalClip renderObject) {
    renderObject.holder = holder;
  }
}

/// Clips to the surface's rounded rect in the corners it paints this frame,
/// read at paint time so the clip follows the surface in the same frame.
///
/// The clip trims paint only: a tap on a part's trimmed corner still reaches
/// the part, so the corner never changes what a pointer hits.
class _RenderModalClip extends RenderProxyBox {
  new(this._holder);

  _SurfaceHolder _holder;

  set holder(_SurfaceHolder value) {
    if (identical(value, _holder)) return;
    if (attached) {
      _holder.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _holder = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _holder.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _holder.removeListener(markNeedsPaint);
    super.detach();
  }

  /// The surface's rounded rect in this box's space; null when the surface
  /// is not laid out or not a plain translation away.
  RRect? get _clip {
    final surface = _holder.box;
    if (surface == null || !surface.attached || !surface.hasSize) return null;
    final offset = MatrixUtils.getAsTranslation(surface.getTransformTo(this));
    if (offset == null) return null;
    return surface.corners.toRRect(offset & surface.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final clip = _clip;
    if (child == null || clip == null) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushClipRRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      clip,
      super.paint,
      clipBehavior: Clip.antiAlias,
      oldLayer: layer as ClipRRectLayer?,
    );
  }
}

/// Resolves the corners of the painted box it wraps against the nearest
/// modal layout, at paint time.
///
/// Every painter of the box (fill, border, shadow, blur clip, own clip)
/// sits below it and asks [RenderBentRadius.resolve] for its radius, so all
/// of them take one radius in the same frame.
class BentRadius extends SingleChildRenderObjectWidget {
  const new({super.key, required this.scope, super.child});

  final ModalShapeScope scope;

  /// The nearest proxy above [descendant]; null when none is.
  static RenderBentRadius? of(RenderObject descendant) {
    var node = descendant.parent;
    while (node != null) {
      if (node is RenderBentRadius) return node;
      node = node.parent;
    }
    return null;
  }

  @override
  RenderBentRadius createRenderObject(BuildContext context) =>
      RenderBentRadius._(scope._holder);

  @override
  void updateRenderObject(BuildContext context, RenderBentRadius renderObject) {
    renderObject._holderValue = scope._holder;
  }
}

/// The render object of a [BentRadius].
class RenderBentRadius extends RenderProxyBox {
  new _(this._holder);

  _SurfaceHolder _holder;

  /// What each painter asked since this box last painted, with the answer
  /// it got: one entry per own radius, so a ring whose focus style sets a
  /// radius and the fill under it each stay current.
  final Map<_Ask, Object> _asked = {};

  /// This box's rect in the surface as the pass numbered [_rectPass]
  /// measured it; null when it is not a plain translation away.
  Rect? _rect;
  int _rectPass = -1;

  set _holderValue(_SurfaceHolder value) {
    if (identical(value, _holder)) return;
    if (attached) {
      _holder._parts.remove(this);
      value._parts.add(this);
    }
    _holder = value;
    _rectPass = -1;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _holder._parts.add(this);
  }

  @override
  void detach() {
    _holder._parts.remove(this);
    super.detach();
  }

  /// [own] with each corner that lies inside a modal corner bent by
  /// [bendCorners]; [own] itself when none does or the box is not a plain
  /// translation away from the surface.
  ///
  /// [within] is the rect, in this box's space, that the asking painter
  /// paints in when it is not the whole box.
  BorderRadius resolve(BorderRadius own, {Rect? within}) {
    final surface = _holder.box;
    final bent = _bent(
      own,
      surface,
      within: within,
      measure: () => _measured(surface!),
    );
    _asked[_RadiusAsk(own, within)] = bent;
    return bent;
  }

  /// How a focus ring around this box, whose own radius is [own] and which
  /// reaches [reach] px past the box's edge, draws this frame.
  BentRing ring(BorderRadius own, {required double reach}) {
    final surface = _holder.box;
    final ring = _ring(own, reach, surface, measure: () => _measured(surface!));
    _asked[_RingAsk(own, reach)] = ring;
    return ring;
  }

  /// What [resolve] would answer now, measured afresh and never tracked:
  /// a surface inside another modal reads its painted corners through it,
  /// in its own pass, which may run before this box's.
  BorderRadius _peek(BorderRadius own) {
    final surface = _holder.box;
    return _bent(
      own,
      surface,
      measure: () => _rectIn(_SurfaceTransforms(surface!)),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // The painters below ask again as they paint, so only this paint's
    // questions stay tracked.
    _asked.clear();
    super.paint(context, offset);
  }

  /// The ring [own] and [reach] resolve to against [surface].
  BentRing _ring(
    BorderRadius own,
    double reach,
    _RenderModalSurfaceMarker? surface, {
    required Rect? Function() measure,
  }) {
    if (surface == null || !surface.attached || !surface.hasSize) {
      return BentRing(radius: own);
    }
    final rect = measure();
    if (rect == null) return BentRing(radius: own);
    final size = surface.size;
    final shape = ModalShape(corners: surface.corners, size: size);
    final radius = bendCorners(own: own, part: rect, shape: shape);
    final trimmed = _trims(radius, rect, shape);
    final crosses =
        rect.left < reach ||
        rect.top < reach ||
        size.width - rect.right < reach ||
        size.height - rect.bottom < reach;
    return BentRing(
      radius: radius,
      insideEdge: trimmed || (reach > 0 && crosses),
      modal: trimmed ? shape.corners.toRRect((-rect.topLeft) & size) : null,
    );
  }

  /// The radius [own] bends to against [surface] at [within], or at the
  /// whole box when null, measuring this box's rect with [measure] only
  /// when some corner can bend.
  BorderRadius _bent(
    BorderRadius own,
    _RenderModalSurfaceMarker? surface, {
    Rect? within,
    required Rect? Function() measure,
  }) {
    if (surface == null || !surface.attached || !surface.hasSize) return own;
    final corners = surface.corners;
    if (_covers(own, corners)) return own;
    final rect = measure();
    if (rect == null) return own;
    return bendCorners(
      own: own,
      part: within == null ? rect : within.shift(rect.topLeft),
      shape: ModalShape(corners: corners, size: surface.size),
    );
  }

  /// This box's rect in [surface], measured once per frame: by this
  /// frame's pass, else by the first painter that asks.
  Rect? _measured(RenderBox surface) {
    if (_rectPass == _holder._passCount) return _rect;
    if (!attached || !hasSize) return null;
    return _remember(_rectIn(_SurfaceTransforms(surface)));
  }

  /// This box's rect in the surface of [transforms]; null when that is not a
  /// render ancestor or not a plain translation away, such as for an overlay
  /// a part inside the modal opens.
  Rect? _rectIn(_SurfaceTransforms transforms) {
    if (!hasSize) return null;
    final transform = transforms.of(this);
    final offset = transform == null
        ? null
        : MatrixUtils.getAsTranslation(transform);
    return offset == null ? null : offset & size;
  }

  /// Keeps [rect] as this frame's measure: layout is frozen from the pass
  /// until paint ends, and the next pass starts a new frame's count.
  Rect? _remember(Rect? rect) {
    _rect = rect;
    _rectPass = _holder._passCount;
    return rect;
  }

  /// Marks this box for paint when some answer its painters would get now
  /// differs from the one they painted; a box no painter has asked about is
  /// skipped.
  void _repaintIfBendChanged(
    _RenderModalSurfaceMarker surface,
    _SurfaceTransforms transforms,
  ) {
    if (_asked.isEmpty || !hasSize) return;
    assert(identical(owner, surface.owner), 'A part shares its surface view.');
    Rect? measure() => _rectPass == _holder._passCount
        ? _rect
        : _remember(_rectIn(transforms));

    for (final MapEntry(key: ask, value: painted) in _asked.entries) {
      final now = switch (ask) {
        _RadiusAsk(:final own, :final within) => _bent(
          own,
          surface,
          within: within,
          measure: measure,
        ),
        _RingAsk(:final own, :final reach) => _ring(
          own,
          reach,
          surface,
          measure: measure,
        ),
      };
      if (now != painted) {
        markNeedsPaint();
        return;
      }
    }
  }

  /// Whether every corner of [own] is at least as round as the modal corner
  /// at its place, so none can bend.
  static bool _covers(BorderRadius own, BorderRadius modal) =>
      own.topLeft.x >= _reachOf(modal.topLeft) &&
      own.topRight.x >= _reachOf(modal.topRight) &&
      own.bottomLeft.x >= _reachOf(modal.bottomLeft) &&
      own.bottomRight.x >= _reachOf(modal.bottomRight);
}

/// A question a painter asks a [RenderBentRadius] while it paints.
@immutable
sealed class _Ask {
  const new();
}

/// The corners for [own] of the box, or of [within] in it when set.
final class const _RadiusAsk(final BorderRadius own, final Rect? within)
    extends _Ask {
  @override
  bool operator ==(Object other) =>
      other is _RadiusAsk && other.own == own && other.within == within;

  @override
  int get hashCode => Object.hash(own, within);
}

/// The ring around the box for [own] that reaches [reach] px past its edge.
final class const _RingAsk(final BorderRadius own, final double reach)
    extends _Ask {
  @override
  bool operator ==(Object other) =>
      other is _RingAsk && other.own == own && other.reach == reach;

  @override
  int get hashCode => Object.hash(own, reach);
}
