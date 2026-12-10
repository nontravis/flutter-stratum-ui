import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        BoxParentData,
        ClipRectLayer,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        LayerHandle,
        RenderObjectVisitor,
        RenderProxyBox,
        RenderShiftedBox;
import 'package:material_ui/material_ui.dart' hide Badge;

/// The label of a text button, which wraps at the width it is given. A
/// [ButtonContentBox] around it lays the other parts at their full width
/// and lets the label take less than its longest word, while the button's
/// own least width keeps that word whole.
///
/// With [truncatesWhenSqueezed], a label given less than its longest word
/// draws one line cut with an ellipsis instead of breaking inside a word.
class ButtonLabel extends StatelessWidget {
  const new({
    super.key,
    required this.text,
    this.truncatesWhenSqueezed = false,
    required this.style,
  });

  final String text;
  final bool truncatesWhenSqueezed;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final wrapped = Text(text, textAlign: TextAlign.center, style: style);
    if (!truncatesWhenSqueezed) return _LabelBounds(child: wrapped);
    return _SqueezeLabel(children: [wrapped, _truncated(context)]);
  }

  /// The one-line label, resolved from the context as [Text] resolves its
  /// own, drawn as a bare [RichText] so it never reads as a second label.
  Widget _truncated(BuildContext context) {
    final defaults = DefaultTextStyle.of(context);
    var resolved = style.inherit ? defaults.style.merge(style) : style;
    if (MediaQuery.boldTextOf(context)) {
      resolved = resolved.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    return RichText(
      text: TextSpan(text: text, style: resolved),
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textScaler: MediaQuery.textScalerOf(context),
      textWidthBasis: defaults.textWidthBasis,
      textHeightBehavior:
          defaults.textHeightBehavior ??
          DefaultTextHeightBehavior.maybeOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
  }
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

/// Holds a wrapping label and a one-line ellipsized one, and draws the second
/// where the width given is under the first's longest word.
/// It marks a [ButtonLabel] for the [ButtonContentBox] above it.
class _SqueezeLabel extends MultiChildRenderObjectWidget {
  const new({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSqueezeLabel();
}

class _LabelParentData extends ContainerBoxParentData<RenderBox>;

class _RenderSqueezeLabel extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _LabelParentData> {
  RenderBox get _wrapped => firstChild!;
  RenderBox get _truncated => lastChild!;

  /// The part drawn, the one the last layout picked.
  RenderBox? _shown;

  RenderBox _pick(double maxWidth) =>
      maxWidth < _wrapped.getMinIntrinsicWidth(double.infinity)
      ? _truncated
      : _wrapped;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _LabelParentData) {
      child.parentData = _LabelParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _wrapped.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _wrapped.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _pick(width).getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _pick(width).getMaxIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _pick(constraints.maxWidth).getDryLayout(constraints);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _pick(constraints.maxWidth).getDryBaseline(constraints, baseline);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _shown?.getDistanceToActualBaseline(baseline);

  @override
  void performLayout() {
    final shown = _pick(constraints.maxWidth);
    // Both forms are laid out so neither reads as unlaid-out, only the shown
    // one paints, takes hits, and reaches semantics.
    _wrapped.layout(constraints, parentUsesSize: shown == _wrapped);
    _truncated.layout(constraints, parentUsesSize: shown == _truncated);
    _shown = shown;
    size = shown.size;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_shown case final shown?) context.paintChild(shown, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _shown?.hitTest(result, position: position) ?? false;

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (_shown case final shown?) visitor(shown);
  }
}

/// The least widths of the [ButtonLabel]s under [node], summed.
double _labelsLeastWidth(RenderObject node) {
  var total = 0.0;
  node.visitChildren((child) {
    total += child is _RenderLabel || child is _RenderSqueezeLabel
        ? (child as RenderBox).getMinIntrinsicWidth(double.infinity)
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
