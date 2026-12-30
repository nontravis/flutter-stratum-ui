import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show RenderAbstractViewport, RenderProxyBox;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:material_ui/material_ui.dart' hide Badge;

/// How far the viewer's chrome reaches in from the top and the bottom edge,
/// as [MediaViewerChromeExtent] last laid it out.
///
/// A hidden chrome keeps its extents, so an item padded by them never moves
/// as the chrome comes and goes.
class MediaViewerChromeExtents extends ValueNotifier<EdgeInsets> {
  /// Starts at no chrome.
  new() : super(EdgeInsets.zero);
}

/// Reports the height [child] lays out at to [extents], after the frame.
class MediaViewerChromeExtent extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.extents,
    required this.isTop,
    required super.child,
  });

  final MediaViewerChromeExtents extents;

  /// Whether [child] sits at the top edge; false is the bottom edge.
  final bool isTop;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderChromeExtent(extents, isTop: isTop);

  @override
  void updateRenderObject(
    BuildContext context,
    // The render object's type is private to this file.
    // ignore: library_private_types_in_public_api
    _RenderChromeExtent renderObject,
  ) => renderObject
    ..extents = extents
    ..isTop = isTop;
}

class _RenderChromeExtent extends RenderProxyBox {
  new(this.extents, {required this.isTop});

  MediaViewerChromeExtents extents;
  bool isTop;

  @override
  void performLayout() {
    super.performLayout();
    // A listener rebuilds, which a layout may not ask for.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached) _report();
    });
  }

  void _report() => extents.value = isTop
      ? extents.value.copyWith(top: size.height)
      : extents.value.copyWith(bottom: size.height);
}

/// How far up from the bottom edge the player of the page in view reaches; 0
/// with none. A withdraw clears only what its own [report]er set, so the order
/// of a page that leaves and one that comes does not matter.
class MediaViewerPlayerReach extends ValueNotifier<double> {
  new() : super(0);

  Object? _reporter;
  bool _isDisposed = false;

  void report(Object reporter, double reach) {
    if (_isDisposed) return;
    _reporter = reporter;
    value = reach;
  }

  void withdraw(Object reporter) {
    if (_isDisposed || !identical(reporter, _reporter)) return;
    _reporter = null;
    value = 0;
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

/// Reports to [reach], while [isInView], how far the top of [child] lies above
/// the foot of the scroll view around it, before any scroll.
class MediaViewerPlayerExtent extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.reach,
    required this.isInView,
    required super.child,
  });

  final MediaViewerPlayerReach? reach;

  /// Whether the page is the item in view; another one reports nothing.
  final bool isInView;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPlayerExtent(reach, isInView: isInView);

  @override
  void updateRenderObject(
    BuildContext context,
    // The render object's type is private to this file.
    // ignore: library_private_types_in_public_api
    _RenderPlayerExtent renderObject,
  ) => renderObject
    ..reach = reach
    ..isInView = isInView;
}

class _RenderPlayerExtent extends RenderProxyBox {
  new(this.reach, {required bool isInView}) : _isInView = isInView;

  MediaViewerPlayerReach? reach;

  bool _isInView;
  set isInView(bool value) {
    if (value == _isInView) return;
    _isInView = value;
    value ? markNeedsPaint() : _withdraw();
  }

  /// The reach last sent to [reach]; null once withdrawn.
  double? _sent;

  // Read at paint, since a move alone lays nothing out here.
  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (_isInView) _measure();
  }

  @override
  void detach() {
    _withdraw();
    super.detach();
  }

  void _measure() {
    final viewport = RenderAbstractViewport.maybeOf(this);
    if (viewport is! RenderBox) return;
    final box = viewport! as RenderBox;
    final top = viewport.getOffsetToReveal(this, 0).offset;
    final next = math.max(0.0, box.size.height - top);
    if (next == _sent) return;
    _sent = next;
    // A listener rebuilds, which a paint may not ask for.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached && _isInView) reach?.report(this, next);
    });
  }

  void _withdraw() {
    if (_sent == null) return;
    _sent = null;
    final from = reach;
    SchedulerBinding.instance.addPostFrameCallback((_) => from?.withdraw(this));
  }
}
