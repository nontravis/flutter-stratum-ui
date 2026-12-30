import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart'
    show isScrubberHit;
import 'package:meta/meta.dart';

/// The least width a finger needs. A desktop or a browser asks for less, and
/// its screen may take a finger too.
const double _kLeastWidth = 44;

/// The least width a mouse needs.
const double _kLeastMouseWidth = 24;

/// Gives the track of the volume [child] panel every point of the panel's
/// height, 44 px wide or as wide as a wider panel, which stays in the middle.
///
/// It brings its own [HitOnlyRegion], since a panel in an overlay may sit
/// outside the app's. A [MediaVolumeSides] around it leaves its clear sides to
/// a finger alone.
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

/// Keeps the clear sides of the [MediaVolumeReach] in [child], which show what
/// lies under them, from every pointer but a finger or a pen. Where a scrubber
/// lies under them they take nothing, so a press there seeks.
///
/// Internal: no barrel exports this file.
@internal
class MediaVolumeSides extends SingleChildRenderObjectWidget {
  const new({super.key, required super.child});

  @override
  RenderProxyBox createRenderObject(BuildContext context) =>
      _RenderSides(View.of(context).viewId);

  @override
  void updateRenderObject(BuildContext context, RenderProxyBox renderObject) =>
      (renderObject as _RenderSides).viewId = View.of(context).viewId;
}

class _RenderSides extends RenderProxyBox {
  new(this.viewId);

  int viewId;

  /// Whether this box looks at what lies under it, and so stands aside.
  bool _isLooking = false;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (_isLooking || !size.contains(position)) return false;
    if (!_isOnSide(position)) return super.hitTest(result, position: position);
    if (_isOverScrubber(position)) return false;
    return super.hitTest(_FingerResult(result), position: position);
  }

  /// Whether [position] lies beside the drawn panel, which counts as 24 px wide
  /// where it is narrower.
  bool _isOnSide(Offset position) {
    final panel = _panel;
    if (panel == null) return false;
    final middle = panel.localToGlobal(
      panel.size.center(Offset.zero),
      ancestor: this,
    );
    final reach = math.max(_kLeastMouseWidth, panel.size.width) / 2;
    return (position.dx - middle.dx).abs() > reach;
  }

  RenderBox? get _panel {
    RenderBox? panel;
    void find(RenderObject node) {
      if (panel != null) return;
      node is _RenderReach ? panel = node.child : node.visitChildren(find);
    }

    visitChildren(find);
    return panel;
  }

  bool _isOverScrubber(Offset position) {
    final under = HitTestResult();
    _isLooking = true;
    GestureBinding.instance.hitTestInView(
      under,
      localToGlobal(position),
      viewId,
    );
    _isLooking = false;
    return isScrubberHit(under);
  }
}

/// Puts a [_FingerTarget] in the path in place of each target.
class _FingerResult extends BoxHitTestResult {
  new(super.result) : super.wrap();

  @override
  void add(HitTestEntry entry) => super.add(HitTestEntry(_FingerTarget(entry)));
}

/// Hands the target of [_entry] the events of a finger or a pen. A hit test
/// knows no pointer kind, so the kind is read as the event comes.
class _FingerTarget implements HitTestTarget {
  const new(this._entry);

  final HitTestEntry _entry;

  @override
  void handleEvent(PointerEvent event, HitTestEntry entry) {
    if (event.kind == PointerDeviceKind.mouse ||
        event.kind == PointerDeviceKind.trackpad) {
      return;
    }
    _entry.target.handleEvent(event, _entry);
  }
}
