import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/premultiplied_color_tween.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_geometry.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The length of a track that no parent bounds and no length sets.
const double _kDefaultLength = 280;

/// The fractions of the scale the two handles stand at; the start one is
/// 0 on a one-value track.
@internal
@immutable
final class SliderFractions {
  const new({required this.start, required this.end});

  final double start;
  final double end;

  @override
  bool operator ==(Object other) =>
      other is SliderFractions && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// Sizes a track and lays its parts out at [fractions]: the rail, the fill,
/// the start handle of a range, then the end handle.
///
/// It answers intrinsic sizes and a dry layout, so it builds in a parent that
/// sizes itself to its content, such as an alert dialog.
@internal
class SliderParts extends MultiChildRenderObjectWidget {
  const new({
    super.key,
    required this.axis,
    required this.length,
    required this.lengths,
    required this.isRange,
    required this.isReversed,
    required this.fractions,
    required this.isStartOnTop,
    required super.children,
  });

  final Axis axis;
  final double? length;
  final SliderTrackLengths lengths;
  final bool isRange;
  final bool isReversed;
  final SliderFractions fractions;

  /// Whether the start handle of a range paints over the end one.
  final bool isStartOnTop;

  @override
  RenderSliderParts createRenderObject(BuildContext context) =>
      RenderSliderParts(this);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSliderParts renderObject,
  ) {
    renderObject.parts = this;
  }
}

class _SliderPartData extends ContainerBoxParentData<RenderBox>;

@internal
class RenderSliderParts extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SliderPartData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SliderPartData> {
  new(this._parts);

  // MARK: - Properties

  SliderParts _parts;

  set parts(SliderParts value) {
    final old = _parts;
    _parts = value;
    if (value.axis != old.axis ||
        value.length != old.length ||
        value.lengths != old.lengths ||
        value.isRange != old.isRange ||
        value.isReversed != old.isReversed ||
        value.fractions != old.fractions) {
      markNeedsLayout();
    }
    if (value.isStartOnTop != old.isStartOnTop) markNeedsPaint();
  }

  bool get _isHorizontal => _parts.axis == Axis.horizontal;

  double get _ownLength => _parts.length ?? _kDefaultLength;

  double get _ownWidth => _isHorizontal ? _ownLength : _parts.lengths.thickness;

  double get _ownHeight =>
      _isHorizontal ? _parts.lengths.thickness : _ownLength;

  // MARK: - Layout

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SliderPartData) {
      child.parentData = _SliderPartData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => _ownWidth;

  @override
  double computeMaxIntrinsicWidth(double height) => _ownWidth;

  @override
  double computeMinIntrinsicHeight(double width) => _ownHeight;

  @override
  double computeMaxIntrinsicHeight(double width) => _ownHeight;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final fillsWidth =
        _isHorizontal && _parts.length == null && constraints.hasBoundedWidth;
    return constraints.constrain(
      Size(fillsWidth ? constraints.maxWidth : _ownWidth, _ownHeight),
    );
  }

  @override
  void performLayout() {
    size = computeDryLayout(constraints);
    final lengths = _parts.lengths;
    final fractions = _parts.fractions;
    final along = _isHorizontal ? size.width : size.height;
    final across = _isHorizontal ? size.height : size.width;
    final extent = _parts.isRange ? lengths.rangeHandle : lengths.handle;
    final geometry = SliderGeometry(
      length: along,
      handleExtent: extent,
      isRange: _parts.isRange,
      isReversed: _parts.isReversed,
    );
    final startCenter = geometry.centerOf(fractions.start, SliderHandle.start);
    final endCenter = geometry.centerOf(fractions.end, SliderHandle.end);
    final fillFrom = _parts.isRange
        ? startCenter
        : (_parts.isReversed ? along : 0.0);
    // A track with no room puts a point past an end; the fill stays on it.
    final fillLow = math.min(fillFrom, endCenter).clamp(0.0, along);
    final fillHigh = math.max(fillFrom, endCenter).clamp(0.0, along);

    var child = firstChild!;
    void place(double from, double to, double crossExtent) {
      final placed = child;
      final data = placed.parentData! as _SliderPartData;
      final cross = (across - crossExtent) / 2;
      data.offset = _isHorizontal ? Offset(from, cross) : Offset(cross, from);
      placed.layout(
        BoxConstraints.tight(
          _isHorizontal
              ? Size(to - from, crossExtent)
              : Size(crossExtent, to - from),
        ),
      );
      if (data.nextSibling case final next?) child = next;
    }

    void placeHandle(double center) =>
        place(center - extent / 2, center + extent / 2, lengths.handle);

    place(0, along, lengths.thickness);
    place(fillLow, fillHigh, lengths.thickness);
    if (_parts.isRange) placeHandle(startCenter);
    placeHandle(endCenter);
  }

  // MARK: - Painting and Hit Testing

  // Only the paint order changes: layout and hit testing keep the child order.
  @override
  void paint(PaintingContext context, Offset offset) {
    // The start handle is the child before the end one.
    final raised = _parts.isStartOnTop ? childBefore(lastChild!) : null;
    void paintPart(RenderBox child) {
      final data = child.parentData! as _SliderPartData;
      context.paintChild(child, data.offset + offset);
    }

    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (child != raised) paintPart(child);
    }
    if (raised != null) paintPart(raised);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// One handle: [color] with a ring outside its box, crossfading to a new color
/// over [duration] on [curve], and the focus border around both.
@internal
class SliderHandleBox extends ImplicitlyAnimatedWidget {
  const new({
    super.key,
    required this.color,
    required this.ring,
    required this.ringWidth,
    required this.radius,
    required this.isFocusRinged,
    required super.duration,
    required super.curve,
  });

  final Color color;
  final Color ring;
  final double ringWidth;
  final BorderRadius radius;

  /// Whether the focus border shows around the handle.
  final bool isFocusRinged;

  @override
  ImplicitlyAnimatedWidgetState<SliderHandleBox> createState() =>
      _SliderHandleBoxState();
}

class _SliderHandleBoxState extends AnimatedWidgetBaseState<SliderHandleBox> {
  PremultipliedColorTween? _color;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _color = visitor(
      _color,
      widget.color,
      (value) => PremultipliedColorTween(begin: value as Color),
    ) as PremultipliedColorTween?;
  }

  @override
  Widget build(BuildContext context) => StratumFocusBorder(
    state: widget.isFocusRinged
        ? FullWidgetState.focused
        : FullWidgetState.normal,
    borderRadius: widget.radius,
    child: ContainerLayout(
      style: WidgetStyle(
        backgroundColor: _color!.evaluate(animation),
        borderRadius: widget.radius,
        border: Border.all(
          color: widget.ring,
          width: widget.ringWidth,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
    ),
  );
}
