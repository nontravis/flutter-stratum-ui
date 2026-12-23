import 'package:flutter/rendering.dart' show RenderProxyBox;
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

/// The width the item in view keeps for itself at its end side, which the side
/// button there stays clear of.
class MediaViewerSideRoom extends ValueNotifier<double> {
  new() : super(0);

  Object? _holder;
  bool _isDisposed = false;

  /// Keeps [width] for [holder] until it drops it or another one holds.
  void hold(Object holder, double width) {
    _holder = holder;
    _setAfterFrame(width);
  }

  /// Gives the room back, unless another holder has taken it since.
  void drop(Object holder) {
    if (!identical(_holder, holder)) return;
    _holder = null;
    _setAfterFrame(0);
  }

  /// A listener rebuilds, which a build or an unmount under way may not ask
  /// for.
  void _setAfterFrame(double width) =>
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!_isDisposed) value = width;
      });

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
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
