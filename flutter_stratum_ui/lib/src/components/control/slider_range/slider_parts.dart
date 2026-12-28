import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_fractions.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/premultiplied_color_tween.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_geometry.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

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
    required this.touchAcross,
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

  /// The extent across the axis of the area a press takes.
  final double touchAcross;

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

/// The least extent of a handle's screen reader node along the track.
const double _kLeastNodeExtent = 24;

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
        value.lengths != old.lengths) {
      // These give the size, so the parent lays out again too.
      markNeedsLayoutForSizedByParentChange();
    } else if (value.isRange != old.isRange ||
        value.isReversed != old.isReversed ||
        value.fractions != old.fractions ||
        value.touchAcross != old.touchAcross) {
      markNeedsLayout();
    }
    if (value.isStartOnTop != old.isStartOnTop) markNeedsPaint();
  }

  bool get _isHorizontal => _parts.axis == Axis.horizontal;

  double get _ownLength => _parts.length ?? _parts.lengths.length;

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

  // The size needs no part, so a move of a handle lays out no ancestor.
  @override
  bool get sizedByParent => true;

  @override
  void performLayout() {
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

    void placeHandle(double center, {double? other}) {
      final handle = child as _RenderHandleNode;
      place(center - extent / 2, center + extent / 2, lengths.handle);
      handle.node = _nodeOf(center, extent, other);
    }

    place(0, along, lengths.thickness);
    place(fillLow, fillHigh, lengths.thickness);
    if (_parts.isRange) {
      placeHandle(startCenter, other: endCenter);
      placeHandle(endCenter, other: startCenter);
    } else {
      placeHandle(endCenter);
    }
  }

  /// The screen reader node of the handle [drawn] long around [center], in
  /// that handle's space: along the axis at least [_kLeastNodeExtent] around
  /// [center], across it the touch area. A node that would reach past the
  /// middle to the [other] handle of a range stops there, as a press on that
  /// side takes the other one.
  Rect _nodeOf(double center, double drawn, double? other) {
    final extent = math.max(_kLeastNodeExtent, drawn);
    var from = center - extent / 2;
    if (other != null && other != center) {
      final middle = (center + other) / 2;
      from = center < other
          ? math.min(from, middle - extent)
          : math.max(from, middle);
    }
    final start = from - (center - drawn / 2);
    final lengths = _parts.lengths;
    final across = math.max(lengths.thickness, _parts.touchAcross);
    final acrossStart = (lengths.handle - across) / 2;
    return _isHorizontal
        ? Rect.fromLTWH(start, acrossStart, extent, across)
        : Rect.fromLTWH(acrossStart, start, across, extent);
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
    required this.ring,
    required this.ringWidth,
    required this.radius,
    required this.isFocusRinged,
    required super.duration,
    required super.curve,
    required this.color,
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

/// The screen reader node of a handle, described by [properties], which
/// [RenderSliderParts] makes larger than the handle it draws. It changes no
/// layout, paint, or pointer target.
@internal
class SliderHandleNode extends SingleChildRenderObjectWidget {
  const new({super.key, required this.properties, required super.child});

  final SemanticsProperties properties;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHandleNode(
    properties: properties,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderSemanticsAnnotations renderObject,
  ) => renderObject
    ..properties = properties
    ..textDirection = Directionality.of(context);
}

class _RenderHandleNode extends RenderSemanticsAnnotations {
  new({required super.properties, required super.textDirection})
    : super(container: true);

  Rect? _node;

  set node(Rect value) {
    if (value == _node) return;
    _node = value;
    markNeedsSemanticsUpdate();
  }

  @override
  Rect get semanticBounds => _node ?? super.semanticBounds;
}

/// The node around the handles of a track, which keeps their sort order to
/// themselves. A screen reader that explores by touch drops each point outside
/// a parent's node, so this one reaches as far as a handle's node can, however
/// thin the track that [child] draws.
@internal
class SliderTrackNode extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.axis,
    required this.lengths,
    required this.touchAcross,
    required super.child,
  });

  final Axis axis;
  final SliderTrackLengths lengths;

  /// The extent across the axis of the area a press takes.
  final double touchAcross;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTrackNode(this);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderTrackNode).track = this;
}

class _RenderTrackNode extends RenderSemanticsAnnotations {
  new(this._track)
    : super(
        properties: const SemanticsProperties(),
        container: true,
        explicitChildNodes: true,
      );

  SliderTrackNode _track;

  set track(SliderTrackNode value) {
    final old = _track;
    _track = value;
    if (value.axis != old.axis ||
        value.lengths != old.lengths ||
        value.touchAcross != old.touchAcross) {
      markNeedsSemanticsUpdate();
    }
  }

  @override
  Rect get semanticBounds {
    final lengths = _track.lengths;
    // A handle's node ends at most its own length past an end of the track.
    final along = math.max(
      _kLeastNodeExtent,
      math.max(lengths.handle, lengths.rangeHandle),
    );
    final isHorizontal = _track.axis == Axis.horizontal;
    final drawnAcross = isHorizontal ? size.height : size.width;
    final across = math.max(
      0.0,
      (math.max(lengths.thickness, _track.touchAcross) - drawnAcross) / 2,
    );
    return EdgeInsets.symmetric(
      horizontal: isHorizontal ? along : across,
      vertical: isHorizontal ? across : along,
    ).inflateRect(Offset.zero & size);
  }
}

/// A node of its own around a part that may be a slider track, described by
/// [properties]. It reaches as far as the track's node does, so that it cuts
/// no point of it from a screen reader that explores by touch.
@internal
class SliderNodeRoom extends SingleChildRenderObjectWidget {
  const new({super.key, required this.properties, required super.child});

  final SemanticsProperties properties;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderNodeRoom(
    properties: properties,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as RenderSemanticsAnnotations)
        ..properties = properties
        ..textDirection = Directionality.of(context);
}

class _RenderNodeRoom extends RenderSemanticsAnnotations {
  new({required super.properties, required super.textDirection})
    : super(container: true);

  @override
  Rect get semanticBounds {
    var bounds = super.semanticBounds;
    void find(RenderObject node) {
      if (node is _RenderTrackNode) {
        bounds = bounds.expandToInclude(
          MatrixUtils.transformRect(
            node.getTransformTo(this),
            node.semanticBounds,
          ),
        );
        return;
      }
      node.visitChildren(find);
    }

    visitChildren(find);
    return bounds;
  }
}
