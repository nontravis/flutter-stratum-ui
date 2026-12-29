import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:meta/meta.dart';

/// The least width a finger needs. A desktop or a browser asks for less, and
/// its screen may take a finger too.
const double _kLeastWidth = 44;

/// Gives the track of the volume [child] panel every point of the panel's
/// height, 44 px wide or as wide as a wider panel, which stays in the middle.
///
/// It brings its own [HitOnlyRegion], since a panel in an overlay may sit
/// outside the app's.
///
/// Internal: no barrel exports this file.
@internal
class MediaVolumeReach extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      HitOnlyRegion(child: _Reach(child: child));
}

class _Reach extends SingleChildRenderObjectWidget {
  const new({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderReach();
}

class _RenderReach extends RenderShiftedBox implements HitOnlyReachOwner {
  new() : super(null);

  @override
  Rect hitOnlyReachOf(RenderTapTargetPadding surface) =>
      MatrixUtils.transformRect(getTransformTo(surface), Offset.zero & size);

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(_kLeastWidth, super.computeMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(_kLeastWidth, super.computeMaxIntrinsicWidth(height));

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _around(child!.getDryLayout(constraints.loosen()), constraints);

  @override
  void performLayout() {
    final child = this.child!
      ..layout(constraints.loosen(), parentUsesSize: true);
    size = _around(child.size, constraints);
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      size - child.size as Offset,
    );
  }

  static Size _around(Size child, BoxConstraints constraints) => constraints
      .constrain(Size(math.max(_kLeastWidth, child.width), child.height));
}
