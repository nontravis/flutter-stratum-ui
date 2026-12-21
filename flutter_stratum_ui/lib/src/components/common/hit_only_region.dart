import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';

/// Forwards a hit outside a hit-only tap surface's box, but inside its grown
/// rect, to that surface.
///
/// [RenderBox.hitTest] drops a point outside a parent's size, so a surface
/// whose hit area grows past its box needs an ancestor that forwards the
/// point. `StratumApplication` places one at its root; a row of abutting
/// surfaces places its own, which splits the strip they share at its midline.
/// Every surface registers with the nearest region above it.
class HitOnlyRegion extends SingleChildRenderObjectWidget {
  const new({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderHitOnlyRegion();
}

/// The render box of [HitOnlyRegion]; package-internal.
class RenderHitOnlyRegion extends RenderProxyBox {
  final Set<RenderTapTargetPadding> _surfaces = {};

  /// The nearest region above [object], else null.
  static RenderHitOnlyRegion? maybeOf(RenderObject object) {
    for (var node = object.parent; node != null; node = node.parent) {
      if (node is RenderHitOnlyRegion) return node;
    }
    return null;
  }

  void register(RenderTapTargetPadding surface) => _surfaces.add(surface);

  void unregister(RenderTapTargetPadding surface) => _surfaces.remove(surface);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final target = _targetAt(position);
    if (target != null && target.hitTestGrown(result)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return super.hitTest(result, position: position);
  }

  /// The surface that takes [position] from outside its box: the nearest
  /// box among those whose grown rect holds it, which gives each side of a
  /// shared strip's midline to its own surface. Null when [position] is in
  /// a surface's box, which the child's own hit test reaches.
  RenderTapTargetPadding? _targetAt(Offset position) {
    RenderTapTargetPadding? nearest;
    var nearestDistance = double.infinity;
    for (final surface in _surfaces) {
      if (!surface.attached || !surface.hasSize) continue;
      final toRegion = surface.getTransformTo(this);
      final grown = MatrixUtils.transformRect(toRegion, surface.grownRect);
      if (!grown.contains(position)) continue;
      final box = MatrixUtils.transformRect(
        toRegion,
        Offset.zero & surface.size,
      );
      final distance = _distance(box, position);
      if (distance == 0) return null;
      if (distance < nearestDistance) {
        nearest = surface;
        nearestDistance = distance;
      }
    }
    return nearest;
  }

  static double _distance(Rect box, Offset point) => sqrt(
    pow(max(0, max(box.left - point.dx, point.dx - box.right)), 2) +
        pow(max(0, max(box.top - point.dy, point.dy - box.bottom)), 2),
  );
}
