import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Holds a field's lead and the text beside it, and clips what a box too
/// narrow for the lead cannot show, so the row never reports an overflow.
///
/// The text shrinks and ends in an ellipsis first, as the row's own flexible
/// child does. Only once it has nothing left, and the incoming width is under
/// [least], does the group lay out [least] wide and the box clip its end. A
/// wider box lays the child out as given.
///
/// Internal: no barrel exports this file.
class LeadClip extends SingleChildRenderObjectWidget {
  const new({super.key, required this.least, required super.child});

  /// The width of the lead and the gap after it: the narrowest the group lays
  /// out at before it clips.
  final double least;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLeadClip(least, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderLeadClip)
      ..least = least
      ..textDirection = Directionality.of(context);
  }
}

class _RenderLeadClip extends RenderShiftedBox {
  new(this._least, this._textDirection) : super(null);

  final LayerHandle<ClipRectLayer> _clipLayer = LayerHandle<ClipRectLayer>();

  double _least;
  set least(double value) {
    if (_least == value) return;
    _least = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  BoxConstraints _childConstraints(BoxConstraints constraints) {
    if (constraints.maxWidth >= _least) return constraints;
    return constraints.copyWith(
      minWidth: math.min(constraints.minWidth, _least),
      maxWidth: _least,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(
      child.getDryLayout(_childConstraints(constraints)),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    final overflow = math.max(0.0, child.size.width - size.width);
    (child.parentData! as BoxParentData).offset = Offset(
      _textDirection == TextDirection.rtl ? -overflow : 0,
      0,
    );
  }

  bool get _clips => (child?.size.width ?? 0) > size.width;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_clips) {
      super.paint(context, offset);
      return;
    }
    _clipLayer.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      clipBehavior: Clip.hardEdge,
      oldLayer: _clipLayer.layer,
    );
  }

  @override
  void dispose() {
    _clipLayer.layer = null;
    super.dispose();
  }
}
