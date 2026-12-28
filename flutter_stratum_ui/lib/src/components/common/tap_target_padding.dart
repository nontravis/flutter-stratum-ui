import 'dart:math';

import 'package:flutter/gestures.dart' show HitTestTarget;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';

/// Pads the child's layout footprint to [minSize] and forwards a hit
/// outside it, but inside the padded box, as a hit on its center that moves
/// with the pointer.
///
/// Ported from the SDK's `_InputPadding` (`material/button.dart`): only the
/// hit area and the reserved space grow, never the painted child.
///
/// With [hitOnly] the layout footprint stays the child's and only the hit
/// area and the semantics node grow, through the [HitOnlyRegion] above.
class TapTargetPadding extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.minSize,
    this.hitOnly = false,
    super.child,
  });

  final Size minSize;
  final bool hitOnly;

  @override
  RenderObject createRenderObject(BuildContext context) {
    assert(_hasRegion(context), _noRegion);
    return RenderTapTargetPadding(minSize, hitOnly: hitOnly);
  }

  bool _hasRegion(BuildContext context) =>
      !hitOnly ||
      context.findAncestorRenderObjectOfType<RenderHitOnlyRegion>() != null;

  static const _noRegion =
      'A hit-only tap surface needs a HitOnlyRegion above it: '
      'StratumApplication places one, else wrap the surface in HitOnlyRegion.';

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderTapTargetPadding renderObject,
  ) {
    assert(_hasRegion(context), _noRegion);
    renderObject
      ..minimumSize = minSize
      ..hitOnly = hitOnly;
  }
}

/// The part of [box] that paints, in [box]'s space: the child of a
/// [RenderTapTargetPadding] that spans all of [box], else all of [box].
///
/// Walks down single children that fill [box] in place, so a padding around
/// only part of [box] leaves the whole box.
Rect drawnRectOf(RenderBox box) {
  RenderObject node = box;
  while (node is RenderObjectWithChildMixin<RenderBox>) {
    final child = node.child;
    if (child == null || !child.hasSize) break;
    if (node is RenderTapTargetPadding) {
      return (child.parentData! as BoxParentData).offset & child.size;
    }
    if (child.size != box.size || !_paintsInPlace(node, child)) break;
    node = child;
  }
  return Offset.zero & box.size;
}

/// The hit area of [box], in [box]'s space: the [RenderTapTargetPadding]
/// in hit-only mode that spans all of [box] grown to the platform minimum,
/// else all of [box].
Rect grownRectOf(RenderBox box) {
  RenderObject node = box;
  while (true) {
    if (node is RenderTapTargetPadding && node.hitOnly) return node.grownRect;
    if (node is! RenderObjectWithChildMixin<RenderBox>) break;
    final child = node.child;
    if (child == null || !child.hasSize) break;
    if (child.size != box.size || !_paintsInPlace(node, child)) break;
    node = child;
  }
  return Offset.zero & box.size;
}

bool _paintsInPlace(RenderObject parent, RenderObject child) {
  final transform = Matrix4.identity();
  parent.applyPaintTransform(child, transform);
  return transform.isIdentity();
}

/// A layout above hit-only surfaces that sets how far each reaches, in place
/// of the even growth on every side, so the hit area it gives a part is the
/// one it gives that part's semantics node.
abstract interface class HitOnlyReachOwner {
  /// The hit area of [surface] in its own space, or null for the even growth.
  Rect? hitOnlyReachOf(RenderTapTargetPadding surface);
}

/// Whether [ancestor] is [node] or stands above it in the render tree.
bool isAncestorOrSelf(HitTestTarget ancestor, RenderObject node) {
  for (RenderObject? up = node; up != null; up = up.parent) {
    if (identical(up, ancestor)) return true;
  }
  return false;
}

/// Lays [child] out at `constraints.constrain(max(child, minimumSize))`,
/// centers it, and falls a hit outside it through to its center, shifting
/// the rest of the gesture by the same step.
///
/// In [hitOnly] mode its size is the child's, its [grownRect] reaches the
/// minimum past each edge, and the nearest [RenderHitOnlyRegion] reaches it
/// from there.
class RenderTapTargetPadding extends RenderShiftedBox {
  new(this._minimumSize, {bool hitOnly = false, RenderBox? child})
    : _hitOnly = hitOnly,
      super(child);

  /// Whether the footprint stays the child's and only the hit area grows.
  bool get hitOnly => _hitOnly;
  bool _hitOnly;
  set hitOnly(bool value) {
    if (_hitOnly == value) return;
    _hitOnly = value;
    _syncRegion();
    markNeedsLayout();
    markNeedsSemanticsUpdate();
  }

  RenderHitOnlyRegion? _region;

  void _syncRegion() {
    final region = hitOnly && attached
        ? RenderHitOnlyRegion.maybeOf(this)
        : null;
    if (region == _region) return;
    _region?.unregister(this);
    _region = region?..register(this);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _syncRegion();
  }

  @override
  void detach() {
    _region?.unregister(this);
    _region = null;
    super.detach();
  }

  /// The hit area in this box's space: [minimumSize] centered on the box,
  /// never smaller than the box, unless an ancestor [HitOnlyReachOwner] sets
  /// the reach of its parts itself.
  Rect get grownRect => _ownedRect() ?? _evenRect;

  Rect? _ownedRect() {
    for (var node = parent; node != null; node = node.parent) {
      if (node is HitOnlyReachOwner) {
        return (node as HitOnlyReachOwner).hitOnlyReachOf(this);
      }
    }
    return null;
  }

  Rect get _evenRect {
    final reachX = max(0.0, (minimumSize.width - size.width) / 2);
    final reachY = max(0.0, (minimumSize.height - size.height) / 2);
    return Rect.fromLTRB(
      -reachX,
      -reachY,
      size.width + reachX,
      size.height + reachY,
    );
  }

  @override
  Rect get semanticBounds =>
      hitOnly && hasSize ? grownRect : super.semanticBounds;

  Size get minimumSize => _minimumSize;
  Size _minimumSize;
  set minimumSize(Size value) {
    if (_minimumSize == value) return;
    _minimumSize = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    final child = this.child;
    if (child == null) return 0;
    final size = child.getMinIntrinsicWidth(height);
    return hitOnly ? size : max(size, minimumSize.width);
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final child = this.child;
    if (child == null) return 0;
    final size = child.getMinIntrinsicHeight(width);
    return hitOnly ? size : max(size, minimumSize.height);
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final child = this.child;
    if (child == null) return 0;
    final size = child.getMaxIntrinsicWidth(height);
    return hitOnly ? size : max(size, minimumSize.width);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final child = this.child;
    if (child == null) return 0;
    final size = child.getMaxIntrinsicHeight(width);
    return hitOnly ? size : max(size, minimumSize.height);
  }

  Size _computeSize({
    required BoxConstraints constraints,
    required ChildLayouter layoutChild,
  }) {
    final child = this.child;
    if (child == null) return Size.zero;
    final childSize = layoutChild(child, constraints);
    if (hitOnly) return constraints.constrain(childSize);
    final width = max(childSize.width, minimumSize.width);
    final height = max(childSize.height, minimumSize.height);
    return constraints.constrain(Size(width, height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _computeSize(
    constraints: constraints,
    layoutChild: ChildLayoutHelper.dryLayoutChild,
  );

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final result = child.getDryBaseline(constraints, baseline);
    if (result == null) return null;
    final childSize = child.getDryLayout(constraints);
    if (hitOnly) return result;
    return result +
        Alignment.center
            .alongOffset(getDryLayout(constraints) - childSize as Offset)
            .dy;
  }

  @override
  void performLayout() {
    size = _computeSize(
      constraints: constraints,
      layoutChild: ChildLayoutHelper.layoutChild,
    );
    final child = this.child;
    if (child == null) return;
    if (hitOnly) {
      (child.parentData! as BoxParentData).offset = Offset.zero;
      return;
    }
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      size - child.size as Offset,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    if (hitOnly) return false;
    final child = this.child;
    if (child == null) return false;
    final shift = child.size.center(Offset.zero) - position;
    return result.addWithRawTransform(
      transform: Matrix4.translationValues(shift.dx, shift.dy, 0),
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }
}
