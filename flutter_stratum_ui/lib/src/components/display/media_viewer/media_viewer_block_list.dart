import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderSliverList;
import 'package:flutter/widgets.dart';

/// A [ListView] of blocks of unknown height that lays out only the blocks near
/// the screen, however far one frame scrolls.
///
/// A plain list lays out every block a jump passes. This one starts afresh at
/// the block the average height puts there, so the scroll length after a jump
/// is an estimate until an end is reached.
class MediaViewerBlockList extends ListView {
  new builder({
    super.key,
    super.controller,
    super.physics,
    super.padding,
    super.itemCount,
    required super.itemBuilder,
  }) : super.builder();

  @override
  Widget buildChildLayout(BuildContext context) =>
      _BlockSliver(delegate: childrenDelegate);
}

class _BlockSliver extends SliverList {
  const new({required super.delegate});

  @override
  RenderSliverList createRenderObject(BuildContext context) =>
      _RenderBlockSliver(childManager: context as SliverMultiBoxAdaptorElement);
}

class _RenderBlockSliver extends RenderSliverList {
  new({required super.childManager});

  /// The viewports a scroll may pass and still lay out each block on the way.
  static const double _walkedViewports = 2;

  @override
  void performLayout() {
    _leap();
    super.performLayout();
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
