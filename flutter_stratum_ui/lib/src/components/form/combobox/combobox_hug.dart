import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Where the hug finds the box it sizes the field by.
///
/// Internal: no barrel exports this file.
class ComboboxBoxRef {
  RenderBox? _box;
}

/// Marks its child as the box [ref] points to.
///
/// Internal: no barrel exports this file.
class ComboboxBoxMark extends SingleChildRenderObjectWidget {
  const new({super.key, required this.ref, super.child});

  final ComboboxBoxRef ref;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBoxMark(ref);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderBoxMark).ref = ref;
  }
}

class _RenderBoxMark extends RenderProxyBox {
  new(ComboboxBoxRef ref) : _ref = ref;

  ComboboxBoxRef _ref;
  set ref(ComboboxBoxRef value) {
    if (_ref == value) return;
    if (_ref._box == this) _ref._box = null;
    _ref = value;
    _ref._box = this;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _ref._box = this;
  }

  @override
  void detach() {
    if (_ref._box == this) _ref._box = null;
    super.detach();
  }
}

/// Lays [child], the field's frame, out as wide as its constraint when that
/// fixes the width, else as wide as the box marked through [ref], so the
/// label and the messages take the box's width and wrap there.
///
/// Every answer, laid out, dry, or intrinsic, comes from the constraints it
/// is asked about, so an ancestor that asks for intrinsic sizes gets them.
///
/// Internal: no barrel exports this file.
class ComboboxHug extends SingleChildRenderObjectWidget {
  const new({super.key, required this.ref, super.child});

  final ComboboxBoxRef ref;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHug(ref);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderHug).ref = ref;
  }
}

class _RenderHug extends RenderProxyBox {
  new(ComboboxBoxRef ref) : _ref = ref;

  ComboboxBoxRef _ref;
  set ref(ComboboxBoxRef value) {
    if (_ref == value) return;
    _ref = value;
    markNeedsLayout();
  }

  BoxConstraints _fit(BoxConstraints constraints) {
    final box = _ref._box;
    if (constraints.hasTightWidth || box == null) return constraints;
    final content = box.getMaxIntrinsicWidth(double.infinity);
    return constraints.tighten(
      width: content.clamp(constraints.minWidth, constraints.maxWidth),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _ref._box?.getMinIntrinsicWidth(height) ??
      super.computeMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _ref._box?.getMaxIntrinsicWidth(height) ??
      super.computeMaxIntrinsicWidth(height);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      child?.getDryLayout(_fit(constraints)) ?? constraints.smallest;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_fit(constraints), parentUsesSize: true);
    size = child.size;
  }
}
