import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Sizes its child to the hit [target] while taking only the glyph's
/// [footprint] in its parent, the child centered on the glyph, so the hit area
/// reaches past the parent's box with nothing painted there.
///
/// Not exported. A part that nests a small tap target inside a larger one (a
/// close button, a chevron) places it here.
class CloseTargetBox extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.footprint,
    required this.target,
    this.glyphOffset = Offset.zero,
    required super.child,
  });

  /// The size the button takes in its parent.
  final Size footprint;

  /// The size of the child, the hit area.
  final Size target;

  /// How far the glyph sits from the center of the footprint.
  final Offset glyphOffset;

  @override
  RenderCloseTarget createRenderObject(BuildContext context) =>
      RenderCloseTarget(
        footprint: footprint,
        target: target,
        glyphOffset: glyphOffset,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderCloseTarget renderObject,
  ) {
    renderObject
      ..footprint = footprint
      ..target = target
      ..glyphOffset = glyphOffset;
  }
}

/// The render object of [CloseTargetBox].
///
/// Its ancestors reject a point outside their own size, so a
/// [CloseHitRedirect] above the owning box re-targets such a point to it.
class RenderCloseTarget extends RenderShiftedBox {
  new({
    required Size footprint,
    required Size target,
    required Offset glyphOffset,
  }) : _footprint = footprint,
       _target = target,
       _glyphOffset = glyphOffset,
       super(null);

  Size _footprint;
  Size _target;
  Offset _glyphOffset;

  set glyphOffset(Offset value) {
    if (value == _glyphOffset) return;
    _glyphOffset = value;
    markNeedsLayout();
  }

  set footprint(Size value) {
    if (value == _footprint) return;
    _footprint = value;
    markNeedsLayout();
  }

  set target(Size value) {
    if (value == _target) return;
    _target = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _footprint.width;

  @override
  double computeMaxIntrinsicWidth(double height) => _footprint.width;

  @override
  double computeMinIntrinsicHeight(double width) => _footprint.height;

  @override
  double computeMaxIntrinsicHeight(double width) => _footprint.height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_footprint);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => null;

  @override
  void performLayout() {
    final child = this.child;
    size = constraints.constrain(_footprint);
    if (child == null) return;
    child.layout(BoxConstraints.tight(_target), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset =
        Alignment.center.alongOffset((size - child.size) as Offset) +
        _glyphOffset;
  }

  /// The hit area, the whole target rect, in this box's coordinates; it
  /// reaches past [size] when the footprint is smaller than the target.
  Rect get hitRect {
    final offset = (child!.parentData! as BoxParentData).offset;
    return offset & child!.size;
  }
}

/// Lets a tap that lands in a close button's hit area reach the button, in
/// the box beside the glyph and outside the box's edge.
///
/// Not exported. A box's hit area is larger than the button's box and than a
/// short box, and every box above rejects a point outside its own
/// size, so a plain child never gets that tap; the part outside the box
/// also needs a parent whose size includes it. A component on a component
/// base returns this widget from the base's `wrapOutside`, above the disabled
/// wrapper: it re-targets
/// such a point to the button's center, so the point passes every inner box
/// as a point inside the box does, and a disabled box still refuses it.
/// The component returns it whether or not it has a close button, so a toggle
/// of `onRemove` keeps the tree shape and the states below; with no button
/// found it hit-tests as a plain box.
class CloseHitRedirect extends SingleChildRenderObjectWidget {
  const new({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCloseHitRedirect();
}

class _RenderCloseHitRedirect extends RenderProxyBox {
  RenderCloseTarget? _target;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final target = _targetBelow();
    if (target != null) {
      final transform = target.getTransformTo(this);
      final inverse = Matrix4.tryInvert(transform);
      if (inverse != null &&
          target.hitRect.contains(
            MatrixUtils.transformPoint(inverse, position),
          ) &&
          super.hitTest(
            result,
            position: MatrixUtils.transformPoint(
              transform,
              target.size.center(Offset.zero),
            ),
          )) {
        return true;
      }
    }
    return super.hitTest(result, position: position);
  }

  /// The close button's render object below, found once and kept while it
  /// stays attached. The search stops at a nested redirect, whose own button
  /// belongs to it, such as a removable badge inside a closable tab.
  RenderCloseTarget? _targetBelow() {
    final known = _target;
    if (known != null && known.attached && known.hasSize) return known;
    RenderCloseTarget? found;
    void visit(RenderObject object) {
      if (found != null || object is _RenderCloseHitRedirect) return;
      if (object is RenderCloseTarget) {
        found = object;
        return;
      }
      object.visitChildren(visit);
    }

    visitChildren(visit);
    final target = found;
    return _target = target != null && target.hasSize ? target : null;
  }
}

/// Lets a press on a control in [child] also reach the widget painted below
/// it in the same stack, so both join one gesture arena and the control, the
/// nearer one, claims the press.
///
/// Not exported. A widget that lies over a trigger (a clear button, a tag's
/// remove button) places its controls here: a press on a control runs it and
/// never the trigger, and any other press falls to the trigger.
class HitThrough extends SingleChildRenderObjectWidget {
  const new({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHitThrough();
}

class _RenderHitThrough extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    super.hitTest(result, position: position);
    return false;
  }
}

/// Reaches the hit area and the semantics of its box past its start and end
/// edges to a close button's hit area below, and clips them to the box's
/// height.
///
/// Not exported. A box rejects a point outside its own size, so a close
/// button whose hit area passes the box's end gets no tap there; this box
/// hands such a point to the button, and no further than the button's area, so
/// the semantics read no larger than a tap hits. Without a close button it
/// hit-tests as a plain box and clips semantics to its size.
///
/// The reach stops [maxReach] past the box's edge, so a neighbor placed that
/// far away never loses a tap to it.
class CloseReachBox extends SingleChildRenderObjectWidget {
  const new({super.key, required this.maxReach, required super.child});

  /// The furthest the hit area passes the box's start or end edge.
  final double maxReach;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCloseReachBox(maxReach);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderCloseReachBox).maxReach = maxReach;
  }
}

class _RenderCloseReachBox extends RenderProxyBox {
  new(this.maxReach);

  double maxReach;

  /// The close button's hit area in this box's coordinates, when it passes the
  /// box's start or end edge.
  Rect? get _reach {
    final target = _closeTargetBelow(this);
    if (target == null || !target.hasSize || !target.attached) return null;
    final area = MatrixUtils.transformRect(
      target.getTransformTo(this),
      target.hitRect,
    );
    final rect = Rect.fromLTRB(
      max(area.left, -maxReach),
      area.top,
      min(area.right, size.width + maxReach),
      area.bottom,
    );
    return rect.left < 0 || rect.right > size.width ? rect : null;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final isBeside =
        (position.dx < 0 || position.dx > size.width) &&
        position.dy >= 0 &&
        position.dy <= size.height;
    if (isBeside && (_reach?.contains(position) ?? false)) {
      return super.hitTest(
        result,
        position: Offset(
          position.dx.clamp(0.0, size.width - 0.01),
          position.dy,
        ),
      );
    }
    return super.hitTest(result, position: position);
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) {
    final reach = _reach;
    return Rect.fromLTRB(
      reach == null ? 0 : min(0, reach.left),
      0,
      reach == null ? size.width : max(size.width, reach.right),
      size.height,
    );
  }
}

RenderCloseTarget? _closeTargetBelow(RenderObject root) {
  RenderCloseTarget? found;
  void visit(RenderObject object) {
    if (found != null) return;
    if (object is RenderCloseTarget) {
      found = object;
      return;
    }
    object.visitChildren(visit);
  }

  root.visitChildren(visit);
  return found;
}
