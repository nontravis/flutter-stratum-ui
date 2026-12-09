import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A row of caps at a custom [width]: lays [child] out at [width], or at
/// its least intrinsic width when that is wider, so the row never squeezes
/// a cap below its own width and the caps wrap above that.
///
/// Not exported: the shortcut group widgets wrap their row box in it, with
/// or without a custom width, so setting one keeps the caps mounted.
class ShortcutRowFloor extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.width,
    this.hugsChild = false,
    super.child,
  });

  /// The row's width before its caps floor it; null lays [child] out as
  /// its parent does.
  final double? width;

  /// True: at a [width], [child] hugs its content, centered in the row;
  /// false stretches it to the row.
  final bool hugsChild;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderShortcutRowFloor(width, hugsChild);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderShortcutRowFloor renderObject,
  ) {
    renderObject
      ..width = width
      ..hugsChild = hugsChild;
  }
}

/// One cap of a row: reports its own width as the least it lays out in, as
/// a cap never wraps its text inside a row.
///
/// Not exported: the shortcut group widgets wrap each cap in it, so
/// [ShortcutRowFloor] floors the row at its widest cap.
class ShortcutRowCap extends SingleChildRenderObjectWidget {
  const new({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRowCap();
}

/// The width of a row of caps at [customWidth] under [style], resolved for
/// the window: [style]'s own width wins, bounded by its min and max width
/// as a box bounds it.
///
/// Not exported: the shortcut group widgets size their row with it.
double shortcutRowWidth(WidgetStyle style, double customWidth) {
  final width = style.width;
  if (width == null) return customWidth;
  final maxWidth = style.maxWidth;
  final capped = maxWidth == null ? width : math.min(width, maxWidth);
  return math.max(capped, style.minWidth ?? 0);
}

/// [style] without its width, min width, and max width, in the base and in
/// every window override.
///
/// Not exported: a row of caps at a custom width takes its width from
/// [ShortcutRowFloor], so its box sets none.
WidgetStyle shortcutWithoutWidthFields(WidgetStyle style) => style.copyWith(
  width: null,
  minWidth: null,
  maxWidth: null,
  windowOverrides: style.windowOverrides?.map(
    (size, override) => MapEntry(size, shortcutWithoutWidthFields(override)),
  ),
);

/// The render object of [ShortcutRowFloor].
class RenderShortcutRowFloor extends RenderShiftedBox {
  new(this._width, this._hugsChild) : super(null);

  double? _width;

  set width(double? value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  bool _hugsChild;

  set hugsChild(bool value) {
    if (value == _hugsChild) return;
    _hugsChild = value;
    markNeedsLayout();
  }

  /// The row's width inside [maxWidth]: [_width], floored by the child's
  /// least intrinsic width; null with no width, where the child sizes
  /// itself.
  double? _rowWidth(double maxWidth) {
    final width = _width;
    if (width == null) return null;
    final floor = child?.getMinIntrinsicWidth(double.infinity) ?? 0;
    return math.min(math.max(width, floor), maxWidth);
  }

  /// The child's constraints: [constraints] with no row width; at a row
  /// width, that width tight, or loose with the height when the row hugs its
  /// child, as a [Center] with a height factor of 1 gives them.
  BoxConstraints _childConstraints(BoxConstraints constraints) {
    final rowWidth = _rowWidth(constraints.maxWidth);
    if (rowWidth == null) return constraints;
    if (!_hugsChild) return constraints.tighten(width: rowWidth);
    return constraints.loosen().copyWith(maxWidth: rowWidth);
  }

  /// The row's size for a child of [childSize]: the child's own size with no
  /// row width, else the row width by the child's height.
  Size _size(BoxConstraints constraints, Size childSize) {
    final rowWidth = _rowWidth(constraints.maxWidth);
    if (rowWidth == null) return childSize;
    return constraints.constrain(Size(rowWidth, childSize.height));
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _rowWidth(double.infinity) ?? super.computeMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _rowWidth(double.infinity) ?? super.computeMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(_rowWidth(width) ?? width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(_rowWidth(width) ?? width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    final childConstraints = _childConstraints(constraints);
    if (child == null) return childConstraints.smallest;
    return _size(constraints, child.getDryLayout(childConstraints));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = computeDryLayout(constraints);
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    size = _size(constraints, child.size);
    final parentData = child.parentData;
    if (parentData is BoxParentData) {
      parentData.offset = Alignment.center.alongOffset(
        size - child.size as Offset,
      );
    }
  }
}

class _RenderRowCap extends RenderProxyBox {
  @override
  double computeMinIntrinsicWidth(double height) =>
      child?.getMaxIntrinsicWidth(height) ?? 0;
}
