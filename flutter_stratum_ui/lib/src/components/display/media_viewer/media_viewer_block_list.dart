import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show clampDouble, precisionErrorTolerance;
import 'package:flutter/rendering.dart' show RenderSliverList, SliverGeometry;
import 'package:flutter/widgets.dart';

/// A [ListView] of blocks of unknown height that lays out only the blocks near
/// the screen, however far one frame scrolls.
///
/// A plain list lays out every block a jump passes. This one starts afresh at
/// the block the average height puts there, so the scroll length after a jump
/// is an estimate until an end is reached. When the width changes, the block
/// [topInset] below the top stays where it is.
class MediaViewerBlockList extends ListView {
  new builder({
    super.key,
    super.controller,
    super.physics,
    super.padding,
    super.itemCount,
    this.topInset = 0,
    required super.itemBuilder,
  }) : super.builder();

  /// The height at the top that something else covers, in logical px.
  final double topInset;

  @override
  Widget buildChildLayout(BuildContext context) =>
      _BlockSliver(delegate: childrenDelegate, topInset: topInset);
}

class _BlockSliver extends SliverList {
  const new({required super.delegate, required this.topInset});

  final double topInset;

  @override
  RenderSliverList createRenderObject(BuildContext context) =>
      _RenderBlockSliver(
        childManager: context as SliverMultiBoxAdaptorElement,
        topInset: topInset,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderBlockSliver renderObject,
  ) => renderObject.topInset = topInset;
}

class _RenderBlockSliver extends RenderSliverList {
  new({required super.childManager, required this.topInset});

  /// Read only as the width changes, so a new one needs no layout.
  double topInset;

  /// The width of the last layout; null before the first.
  double? _width;

  /// The viewports a scroll may pass and still lay out each block on the way.
  static const double _walkedViewports = 2;

  @override
  void performLayout() {
    final width = _width;
    _width = constraints.crossAxisExtent;
    if (width != null && width != _width && _holdTop()) return;
    _leap();
    super.performLayout();
  }

  /// Lays out the block at the top in the new width, and returns whether the
  /// scroll must move to keep the same part of it there, which lays out again.
  ///
  /// Only that block keeps its offset: those before it change height too, so
  /// they are dropped and laid out back from it. The start stays the start.
  bool _holdTop() {
    if (constraints.scrollOffset <= 0) return false;
    final line = constraints.scrollOffset + topInset;
    var before = 0;
    var block = firstChild;
    while (block != null && block.hasSize) {
      final start = childScrollOffset(block);
      if (start == null) return false;
      final height = paintExtentOf(block);
      final next = childAfter(block);
      if (start + height <= line && next != null) {
        before++;
        block = next;
        continue;
      }
      childManager.didStartLayout();
      collectGarbage(before, 0);
      block.layout(constraints.asBoxConstraints(), parentUsesSize: true);
      final part = height <= 0
          ? 0.0
          : clampDouble((line - start) / height, 0, 1);
      final moved = math.max(
        part * (paintExtentOf(block) - height),
        -constraints.scrollOffset,
      );
      if (moved.abs() <= precisionErrorTolerance) return false;
      geometry = SliverGeometry(scrollOffsetCorrection: moved);
      return true;
    }
    return false;
  }

  /// Replaces the blocks laid out by the one estimated at the scroll offset,
  /// when that lies too far off to walk to.
  void _leap() {
    final first = firstChild;
    final last = lastChild;
    if (first == null || last == null || !last.hasSize) return;
    final start = childScrollOffset(first);
    final lastStart = childScrollOffset(last);
    if (start == null || lastStart == null) return;
    final end = lastStart + paintExtentOf(last);
    final target = constraints.scrollOffset + constraints.cacheOrigin;
    final walked = constraints.viewportMainAxisExtent * _walkedViewports;

    final int from;
    final double offset;
    final double average;
    if (target - end > walked) {
      from = indexOf(last) + 1;
      offset = end;
      average = (end - start) / childCount;
    } else if (start - target > walked && indexOf(first) > 0) {
      // Spread from the top, so the top is the first block exactly.
      from = 0;
      offset = 0;
      average = start / indexOf(first);
    } else {
      return;
    }
    if (average <= 0) return;
    final skipped = math.min(
      (target - offset) ~/ average,
      childManager.childCount - 1 - from,
    );
    if (skipped < 0) return;
    childManager.didStartLayout();
    collectGarbage(childCount, 0);
    addInitialChild(
      index: from + skipped,
      layoutOffset: offset + skipped * average,
    );
  }
}
