import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Lays [child] out at its own width and paints it smaller when the room is
/// narrower. Its size and its baseline shrink with it.
@internal
class ShrinkToWidth extends SingleChildRenderObjectWidget {
  const new({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderShrinkToWidth();
}

class _RenderShrinkToWidth extends RenderProxyBox {
  double _scale = 1;

  /// Fills a wider place, so the child can sit at either edge of it.
  BoxConstraints _childConstraints(BoxConstraints constraints) =>
      BoxConstraints(minWidth: constraints.minWidth);

  double _scaleFor(Size childSize, BoxConstraints constraints) =>
      childSize.width > constraints.maxWidth
      ? constraints.maxWidth / childSize.width
      : 1;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = computeSizeForNoChild(constraints);
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    _scale = _scaleFor(child.size, constraints);
    size = constraints.constrain(child.size * _scale);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return computeSizeForNoChild(constraints);
    final childSize = child.getDryLayout(_childConstraints(constraints));
    return constraints.constrain(childSize * _scaleFor(childSize, constraints));
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = child?.getDistanceToActualBaseline(baseline);
    return distance == null ? null : distance * _scale;
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final childConstraints = _childConstraints(constraints);
    final distance = child.getDryBaseline(childConstraints, baseline);
    if (distance == null) return null;
    final childSize = child.getDryLayout(childConstraints);
    return distance * _scaleFor(childSize, constraints);
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      child?.getMaxIntrinsicWidth(double.infinity) ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightAt(width);

  double _heightAt(double width) =>
      getDryLayout(BoxConstraints(maxWidth: math.max(0, width))).height;

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  @override
  bool paintsChild(RenderBox child) => _scale > 0;

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.multiply(_transform);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _transform,
        position: position,
        hitTest: (result, position) =>
            super.hitTestChildren(result, position: position),
      );

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1 || _scale == 0) {
      layer = null;
      if (_scale == 1) super.paint(context, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }
}
