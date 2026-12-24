import 'dart:math';

import 'package:flutter/gestures.dart' show HitTestTarget;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';

/// Forwards a hit outside a hit-only tap surface's box, but inside its grown
/// rect, to that surface, when nothing else is hit there.
///
/// [RenderBox.hitTest] drops a point outside a parent's size, so a surface
/// whose hit area grows past its box needs an ancestor that forwards the
/// point, down the surface's own ancestors, so its listeners and mouse
/// region see it. `StratumApplication` places one at its root; a row of
/// abutting surfaces places its own, which splits the strip they share at its
/// midline.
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
    if (!size.contains(position)) return false;
    final target = _surfaces.isEmpty ? null : _stripTarget(position);
    if (target == null) return super.hitTest(result, position: position);
    final shift = target.projected - position;
    return result.addWithRawTransform(
      transform: Matrix4.translationValues(shift.dx, shift.dy, 0),
      position: position,
      hitTest: (result, position) => super.hitTest(result, position: position),
    );
  }

  /// The surface that takes [position] when it falls in a grown strip, with
  /// the point of its box the hit is re-run at.
  ///
  /// The children's own hit test goes first: a hit on anything but the
  /// surface's ancestors, such as a neighbour or an overlay route, keeps the
  /// point. Otherwise the nearest box among the surfaces whose grown rect
  /// holds [position] takes it, which gives each side of a shared strip's
  /// midline to its own surface, and only when the topmost hit is its
  /// ancestor, never a farther surface's. It must still be reached at the
  /// projected point, so an Offstage, IgnorePointer, or clip above a surface
  /// leaves it nothing.
  ({RenderTapTargetPadding surface, Offset projected})? _stripTarget(
    Offset position,
  ) {
    final candidates = <({RenderTapTargetPadding surface, Rect box})>[];
    for (final surface in _surfaces) {
      if (!surface.attached || !surface.hasSize) continue;
      final toRegion = surface.getTransformTo(this);
      final grown = MatrixUtils.transformRect(toRegion, surface.grownRect);
      if (!grown.contains(position)) continue;
      final box = MatrixUtils.transformRect(
        toRegion,
        Offset.zero & surface.size,
      );
      if (box.contains(position)) return null;
      // A box thinner than the inset has no point inside to project onto.
      if (box.width <= _edgeInset || box.height <= _edgeInset) continue;
      candidates.add((surface: surface, box: box));
    }
    if (candidates.isEmpty) return null;
    candidates.sort(
      (a, b) =>
          _distance(a.box, position).compareTo(_distance(b.box, position)),
    );
    final own = _pathAt(position);
    if (own.isNotEmpty &&
        !_isAncestorOrSelf(own.first.target, candidates.first.surface)) {
      return null;
    }
    for (final (:surface, :box) in candidates) {
      if (own.isNotEmpty && !_isAncestorOrSelf(own.first.target, surface)) {
        continue;
      }
      final projected = Offset(
        position.dx.clamp(box.left, box.right - _edgeInset),
        position.dy.clamp(box.top, box.bottom - _edgeInset),
      );
      if (_pathAt(projected).any((entry) => identical(entry.target, surface))) {
        return (surface: surface, projected: projected);
      }
    }
    return null;
  }

  /// The hit path of the children alone at [position], front first.
  List<HitTestEntry> _pathAt(Offset position) {
    final scratch = BoxHitTestResult();
    super.hitTest(scratch, position: position);
    return scratch.path.toList();
  }

  static bool _isAncestorOrSelf(HitTestTarget target, RenderObject surface) {
    for (RenderObject? node = surface; node != null; node = node.parent) {
      if (identical(node, target)) return true;
    }
    return false;
  }

  /// Keeps a projected point inside its box, whose far edges do not hold it.
  static const _edgeInset = 0.001;

  static double _distance(Rect box, Offset point) => sqrt(
    pow(max(0, max(box.left - point.dx, point.dx - box.right)), 2) +
        pow(max(0, max(box.top - point.dy, point.dy - box.bottom)), 2),
  );
}
