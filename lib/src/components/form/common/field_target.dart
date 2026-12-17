import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

/// The least height a field box draws at, so no control inside it falls under
/// the 24 px tap area.
///
/// Internal: no barrel exports this file.
const minFieldHeight = 24.0;

/// The height a field box lays out at: [customHeight] raised to
/// [minFieldHeight], or [stepHeight] when there is none.
///
/// A debug build asserts a [customHeight] under [minFieldHeight] in the
/// field's constructor; a release build lands here.
double fieldBoxHeight(double? customHeight, double stepHeight) =>
    customHeight == null ? stepHeight : max(customHeight, minFieldHeight);

/// The tap extent of a control inside a field box at [step] on [platform],
/// never taller than [boxHeight].
///
/// The small and medium steps take 24 on every platform; the large step takes
/// the platform's tap minimum, 24 on the [web] whatever the user agent. A
/// custom [boxHeight] under that minimum wins.
///
/// Internal: no barrel exports this file.
double fieldTargetExtent({
  required WidgetSize step,
  required TargetPlatform platform,
  required double boxHeight,
  bool web = kIsWeb,
}) {
  final target = switch (step) {
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => TapTargetSize.minimumFor(platform, web: web).height,
    _ => 24.0,
  };
  return min(target, boxHeight);
}

/// A control inside a field box, drawn at its own size, whose tap area is the
/// [fieldTargetExtent] square centered on it and kept inside the box.
///
/// The control keeps its layout footprint; a [FieldTargetHost] above the box
/// sends a tap in the part of the area around the control to it. With
/// [reaches] false the control takes only its drawn rect, and still keeps a
/// neighbor's area off it.
///
/// Internal: no barrel exports this file.
class FieldTarget extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.step,
    required this.boxHeight,
    this.reaches = true,
    required super.child,
  });

  /// The size step of the field the control sits in.
  final WidgetSize step;

  /// The height of the field box; a shorter box than the platform target
  /// shrinks the area to it.
  final double boxHeight;

  /// Whether the area grows past the drawn control; false for a disabled one.
  final bool reaches;

  double get _extent => reaches
      ? fieldTargetExtent(
          step: step,
          platform: defaultTargetPlatform,
          boxHeight: boxHeight,
        )
      : 0;

  @override
  RenderFieldTarget createRenderObject(BuildContext context) =>
      RenderFieldTarget(extent: _extent);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderFieldTarget renderObject,
  ) {
    renderObject.extent = _extent;
  }
}

/// The render object of [FieldTarget].
class RenderFieldTarget extends RenderProxyBox {
  new({required double extent}) : _extent = extent;

  double _extent;

  RenderFieldTargetHost? _host;

  set extent(double value) => _extent = value;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var node = parent;
    while (node != null && node is! RenderFieldTargetHost) {
      node = node.parent;
    }
    _host = node as RenderFieldTargetHost?;
    _host?._targets.add(this);
  }

  @override
  void detach() {
    _host?._targets.remove(this);
    _host = null;
    super.detach();
  }

  /// The tap area in [ancestor]'s coordinates: the extent square centered on
  /// the drawn control, never smaller than it, moved to lie inside
  /// [ancestor]'s size. [drawn] is the control's rect there when known.
  Rect hitRectIn(RenderBox ancestor, {Rect? drawn}) {
    final control = drawn ?? drawnRectIn(ancestor);
    final bounds = Offset.zero & ancestor.size;
    final area = Rect.fromCenter(
      center: control.center,
      width: max(control.width, _extent),
      height: max(control.height, _extent),
    );
    final moved = area.shift(
      Offset(
        _shiftInto(area.left, area.right, bounds.left, bounds.right),
        _shiftInto(area.top, area.bottom, bounds.top, bounds.bottom),
      ),
    );
    return moved.intersect(bounds);
  }

  /// The drawn control's rect in [ancestor]'s coordinates.
  Rect drawnRectIn(RenderBox ancestor) =>
      MatrixUtils.transformRect(getTransformTo(ancestor), Offset.zero & size);

  static double _shiftInto(
    double start,
    double end,
    double boundsStart,
    double boundsEnd,
  ) {
    if (start < boundsStart) return boundsStart - start;
    if (end > boundsEnd) return boundsEnd - end;
    return 0;
  }
}

/// Lets a tap in a [FieldTarget]'s area around its control reach the control,
/// when the point is not on any control's drawn rect.
///
/// Internal: no barrel exports this file. A box rejects a point outside its
/// own size and so does every part between the box and the control, so the
/// area past the control's slot never gets the tap; this box above all of
/// them re-targets such a point to the control's center. A tap on a control's
/// own drawn rect, a neighbor's included, goes its normal way.
class FieldTargetHost extends SingleChildRenderObjectWidget {
  const new({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderFieldTargetHost();
}

/// The render object of [FieldTargetHost].
class RenderFieldTargetHost extends RenderProxyBox {
  /// The controls below that registered with this host, the nearest host
  /// owning each.
  final Set<RenderFieldTarget> _targets = HashSet.identity();

  /// The drawn rects of [_targets] in iteration order; one list is reused
  /// between hit tests, each rect is still computed per hit test.
  final List<Rect> _drawn = [];

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final target = _targets.isEmpty || !size.contains(position)
        ? null
        : _targetAt(position);
    if (target != null) {
      final center = target.drawnRectIn(this).center;
      if (super.hitTest(result, position: center)) return true;
    }
    return super.hitTest(result, position: position);
  }

  /// The control whose area holds [position], nearest first, unless
  /// [position] lies on a control's drawn rect.
  RenderFieldTarget? _targetAt(Offset position) {
    _drawn.clear();
    for (final target in _targets) {
      final rect = target.hasSize ? target.drawnRectIn(this) : Rect.zero;
      if (rect.contains(position)) return null;
      _drawn.add(rect);
    }
    RenderFieldTarget? nearest;
    var nearestDistance = double.infinity;
    var index = 0;
    for (final target in _targets) {
      final rect = _drawn[index++];
      if (!target.hasSize) continue;
      if (!target.hitRectIn(this, drawn: rect).contains(position)) continue;
      final distance = (rect.center - position).distance;
      if (distance < nearestDistance) {
        nearest = target;
        nearestDistance = distance;
      }
    }
    return nearest;
  }
}
