import 'package:flutter/rendering.dart'
    show
        BoxParentData,
        ClipRectLayer,
        LayerHandle,
        RenderProxyBox,
        RenderShiftedBox;
import 'package:material_ui/material_ui.dart' hide Badge;

/// The label of a text button, which wraps at the width it is given. A
/// [ButtonContentBox] around it lays the other parts at their full width
/// and lets the label take less than its longest word, while the button's
/// own least width keeps that word whole.
class ButtonLabel extends StatelessWidget {
  const new({super.key, required this.text, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => _LabelBounds(
    child: Text(text, textAlign: TextAlign.center, style: style),
  );
}

/// Lays the content of a button at least as wide as its parts other than a
/// [ButtonLabel], centered, and clips it at this box's edge where the button
/// is narrower, so a too-narrow button cuts its content instead of
/// overflowing. Each label must be the one flexible part of a row.
class ButtonContentBox extends SingleChildRenderObjectWidget {
  const new({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderButtonContent();
}

/// Marks a [ButtonLabel] for the [ButtonContentBox] above it.
class _LabelBounds extends SingleChildRenderObjectWidget {
  const new({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLabel();
}

class _RenderLabel extends RenderProxyBox;

/// The least widths of the [ButtonLabel]s under [node], summed.
double _labelsLeastWidth(RenderObject node) {
  var total = 0.0;
  node.visitChildren((child) {
    total += child is _RenderLabel
        ? child.getMinIntrinsicWidth(double.infinity)
        : _labelsLeastWidth(child);
  });
  return total;
}

class _RenderButtonContent extends RenderShiftedBox {
  new() : super(null);

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  /// [constraints], widened to the least width of the child's parts other
  /// than its labels where they are narrower.
  BoxConstraints _childConstraints(
    RenderBox child,
    BoxConstraints constraints,
  ) {
    if (!constraints.hasBoundedWidth) return constraints;
    final least =
        child.getMinIntrinsicWidth(double.infinity) - _labelsLeastWidth(child);
    if (least <= constraints.maxWidth) return constraints;
    return constraints.copyWith(minWidth: least, maxWidth: least);
  }

  /// Whether the laid-out child is wider than this box.
  bool get _overflows => (child?.size.width ?? 0) > size.width;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(
      child.getDryLayout(_childConstraints(child, constraints)),
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final childConstraints = _childConstraints(child, constraints);
    final distance = child.getDryBaseline(childConstraints, baseline);
    if (distance == null) return null;
    final childSize = child.getDryLayout(childConstraints);
    return distance +
        (constraints.constrain(childSize).height - childSize.height) / 2;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_childConstraints(child, constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      size - child.size as Offset,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    if (!_overflows) {
      _clip.layer = null;
      super.paint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clip.layer,
    );
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      _overflows ? Offset.zero & size : null;

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}
