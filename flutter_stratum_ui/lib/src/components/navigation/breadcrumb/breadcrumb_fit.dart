import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        BoxParentData,
        ClipRectLayer,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        LayerHandle,
        PaintingContext,
        PipelineOwner,
        RenderBoxContainerDefaultsMixin,
        RenderProxyBox;
import 'package:material_ui/material_ui.dart' hide Badge;

/// The width each label takes when the row has [available] width for them.
///
/// Middle labels give up width first, each down to [minMiddle]; the first and
/// last labels give up width next, each down to [minEnds]. A label already
/// narrower than its minimum keeps its natural width. When even the minimums
/// exceed [available], they come back and the row scrolls. An [available]
/// that is not finite returns [natural].
///
/// [natural] holds each label's own text width, nothing else of its section.
/// A label never shrinks below its entry of [floorAtLeast], when given, but
/// still never above its natural width.
List<double> breadcrumbLabelWidths({
  required List<double> natural,
  required double available,
  required double minMiddle,
  required double minEnds,
  List<double>? floorAtLeast,
}) {
  final widths = List.of(natural);
  final total = natural.fold(0.0, (sum, width) => sum + width);
  if (natural.isEmpty || !available.isFinite || total <= available) {
    return widths;
  }
  final last = natural.length - 1;
  final floors = breadcrumbLabelFloors(
    natural: natural,
    minMiddle: minMiddle,
    minEnds: minEnds,
    floorAtLeast: floorAtLeast,
  );
  var excess = total - available;
  excess = _shrink(widths, floors, [
    for (var index = 1; index < last; index++) index,
  ], excess);
  if (excess > 0) {
    _shrink(widths, floors, {0, last}.toList(), excess);
  }
  return widths;
}

/// Each label's floor: the least width it gives up to before the row scrolls.
///
/// A middle label's floor is [minMiddle], an end label's [minEnds], and none
/// rises above the label's natural width, so a label already narrower keeps
/// it. A label never has a floor below its entry of [floorAtLeast], when
/// given, but still never above its natural width.
List<double> breadcrumbLabelFloors({
  required List<double> natural,
  required double minMiddle,
  required double minEnds,
  List<double>? floorAtLeast,
}) {
  final last = natural.length - 1;
  bool isEnd(int index) => index == 0 || index == last;
  return [
    for (final (index, width) in natural.indexed)
      math.min(
        width,
        math.max(isEnd(index) ? minEnds : minMiddle, floorAtLeast?[index] ?? 0),
      ),
  ];
}

/// Takes up to [excess] from [widths] at [indices], each in proportion to the
/// width it can still give up above its floor; returns what is left to take.
double _shrink(
  List<double> widths,
  List<double> floors,
  List<int> indices,
  double excess,
) {
  final room = indices.fold(
    0.0,
    (sum, index) => sum + widths[index] - floors[index],
  );
  if (room <= 0) return excess;
  final taken = math.min(excess, room);
  for (final index in indices) {
    widths[index] -= (widths[index] - floors[index]) / room * taken;
  }
  return excess - taken;
}

/// The width of the ellipsis [style] paints, at the text scale and direction
/// of [context]: the least a middle label may take.
double breadcrumbEllipsisWidth(BuildContext context, TextStyle style) =>
    _textWidth(context, '…', style).ceilToDouble();

/// The width of the first character of [label] and an ellipsis in [style]: the
/// least box in which the text engine paints an ellipsis after [label].
double breadcrumbClusterEllipsisWidth(
  BuildContext context,
  String label,
  TextStyle style,
) => _textWidth(context, '${label.characters.take(1)}…', style);

/// The width the text [label] paints in [style], at the text scale and
/// direction of [context].
double breadcrumbLabelWidth(
  BuildContext context,
  String label,
  TextStyle style,
) => _textWidth(context, label, style);

/// The style a section's [Text] paints [style] in: over the ambient default
/// style, bold under the platform's Bold Text.
TextStyle breadcrumbPaintedStyle(BuildContext context, TextStyle style) {
  final painted = DefaultTextStyle.of(context).style.merge(style);
  if (!MediaQuery.boldTextOf(context)) return painted;
  return painted.merge(const TextStyle(fontWeight: FontWeight.bold));
}

/// Measures [text] as the [Text] of a section draws it, in the text scale,
/// direction, and locale of [context].
double _textWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: breadcrumbPaintedStyle(context, style)),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// Below this much, a difference of widths is rounding, not a shrink.
const _tolerance = 0.001;

/// Sits above the scroll view of a breadcrumb and hands its [BreadcrumbFitRow]
/// the width the parent allows, so the row fits its labels at layout.
///
/// Answers every intrinsic query with the scroll view's, so the breadcrumb
/// sits in an `IntrinsicHeight`, an `IntrinsicWidth`, or a `Table` column. It
/// clips its child only while the row scrolls, so a focus ring that paints
/// past the row stays whole while the row fits.
class BreadcrumbFitBox extends SingleChildRenderObjectWidget {
  const new({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderBreadcrumbFitBox();
}

/// The render object of [BreadcrumbFitBox].
class RenderBreadcrumbFitBox extends RenderProxyBox {
  RenderBreadcrumbFitRow? _row;
  final _clipLayer = LayerHandle<ClipRectLayer>();

  @override
  void performLayout() {
    final row = _row;
    if (row != null) {
      // The row sits below this box, so only a layout callback may dirty it.
      invokeLayoutCallback<BoxConstraints>(
        (_) => row.available = constraints.maxWidth,
      );
    }
    super.performLayout();
  }

  /// Whether a clip layer is held; false while the row fits.
  @visibleForTesting
  bool get holdsClipLayer => _clipLayer.layer != null;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_row?.scrolls != true) {
      _clipLayer.layer = null;
      return super.paint(context, offset);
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

/// The sections of a breadcrumb with a separator between each two, drawn in
/// one row that fits its labels to the width of the [BreadcrumbFitBox] above
/// it.
///
/// [children] alternate section, separator, section. The middle labels shrink
/// first, each to at least [minMiddle], then the first and last labels shrink
/// to [minEnds]; past that the row stays wider than the box and the scroll
/// view around it scrolls. Each section holds its label to the width it is
/// given, so [fixedWidths], the width of each section outside its label, and
/// [labelWidths], the width of each label's text, let the row tell the label's
/// width from the rest. A section the tap size pads is [minWidths] wide at
/// least, and its label gives up no width below what that leaves it.
class BreadcrumbFitRow extends MultiChildRenderObjectWidget {
  const new({
    super.key,
    required this.fixedWidths,
    required this.labelWidths,
    required this.minWidths,
    required this.minMiddle,
    required this.minEnds,
    required this.textDirection,
    required super.children,
  });

  /// Per section, the width outside its label: its inset and any icon.
  final List<double> fixedWidths;

  /// Per section, the width of its label's text at its natural size.
  final List<double> labelWidths;

  /// Per section, the least width its tap surface pads it to; 0 for none.
  final List<double> minWidths;

  /// The least width a middle label takes.
  final double minMiddle;

  /// The least width the first and last labels take.
  final double minEnds;

  /// The side the first section sits on.
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderBreadcrumbFitRow(
        fixedWidths: fixedWidths,
        labelWidths: labelWidths,
        minWidths: minWidths,
        minMiddle: minMiddle,
        minEnds: minEnds,
        textDirection: textDirection,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderBreadcrumbFitRow renderObject,
  ) {
    renderObject
      ..fixedWidths = fixedWidths
      ..labelWidths = labelWidths
      ..minWidths = minWidths
      ..minMiddle = minMiddle
      ..minEnds = minEnds
      ..textDirection = textDirection;
  }
}

/// How a [RenderBreadcrumbFitRow] sizes its children for one constraint.
class _RowFit {
  const new({required this.sizes, required this.size, required this.scrolls});

  /// Per child, the size it takes.
  final List<Size> sizes;

  /// The size of the row.
  final Size size;

  /// Whether the row, at its minimums, is wider than the width it may fill.
  final bool scrolls;
}

/// The parent data of each child of a [RenderBreadcrumbFitRow].
class _SectionParentData extends ContainerBoxParentData<RenderBox>;

/// The render object of [BreadcrumbFitRow].
class RenderBreadcrumbFitRow extends RenderBox
    with
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        > {
  new({
    required List<double> fixedWidths,
    required List<double> labelWidths,
    required List<double> minWidths,
    required double minMiddle,
    required double minEnds,
    required TextDirection textDirection,
  }) : _fixedWidths = fixedWidths,
       _labelWidths = labelWidths,
       _minWidths = minWidths,
       _minMiddle = minMiddle,
       _minEnds = minEnds,
       _textDirection = textDirection;

  List<double> _fixedWidths;
  set fixedWidths(List<double> value) {
    if (listEquals(_fixedWidths, value)) return;
    _fixedWidths = value;
    markNeedsLayout();
  }

  List<double> _labelWidths;
  set labelWidths(List<double> value) {
    if (listEquals(_labelWidths, value)) return;
    _labelWidths = value;
    markNeedsLayout();
  }

  List<double> _minWidths;
  set minWidths(List<double> value) {
    if (listEquals(_minWidths, value)) return;
    _minWidths = value;
    markNeedsLayout();
  }

  double _minMiddle;
  set minMiddle(double value) {
    if (_minMiddle == value) return;
    _minMiddle = value;
    markNeedsLayout();
  }

  double _minEnds;
  set minEnds(double value) {
    if (_minEnds == value) return;
    _minEnds = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _available = double.infinity;

  /// The width the row may fill; infinite when the parent has no bound.
  set available(double value) {
    if (_available == value) return;
    _available = value;
    markNeedsLayout();
  }

  bool _scrolls = false;

  /// Whether the row, at its minimums, is wider than [available], as of the
  /// last layout.
  bool get scrolls => _scrolls;

  RenderBreadcrumbFitBox? _fitBox;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var above = parent;
    while (above != null && above is! RenderBreadcrumbFitBox) {
      above = above.parent;
    }
    _fitBox = above as RenderBreadcrumbFitBox?;
    _fitBox?._row = this;
  }

  @override
  void detach() {
    if (_fitBox?._row == this) _fitBox!._row = null;
    _fitBox = null;
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! ContainerBoxParentData<RenderBox>) {
      child.parentData = _SectionParentData();
    }
  }

  List<RenderBox> get _children {
    final children = <RenderBox>[];
    for (var child = firstChild; child != null; child = childAfter(child)) {
      children.add(child);
    }
    return children;
  }

  /// Per section, what the tap size adds beyond the section's outside width.
  List<double> get _lifts => [
    for (var n = 0; n < _fixedWidths.length; n++)
      math.max(0.0, _minWidths[n] - _fixedWidths[n]),
  ];

  _RowFit _fit(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure, {
    required double available,
  }) {
    final children = _children;
    final loose = BoxConstraints(maxHeight: constraints.maxHeight);
    final sizes = [for (final child in children) measure(child, loose)];
    final sections = [for (var i = 0; i < children.length; i += 2) i];
    assert(
      sections.length == _fixedWidths.length &&
          sections.length == _labelWidths.length &&
          sections.length == _minWidths.length,
      'BreadcrumbFitRow needs one fixed width, label width, and least width '
      'per section.',
    );
    final natural = _labelWidths;
    // What the tap size adds beyond the section's own width is space no label
    // can give back, so it counts as fixed and the label's floor rises to
    // what keeps the section at its least width.
    final lifts = _lifts;
    var fixed = 0.0;
    for (final (i, size) in sizes.indexed) {
      if (i.isOdd) {
        fixed += size.width;
        continue;
      }
      final n = i ~/ 2;
      fixed +=
          _fixedWidths[n] +
          math.max(0.0, _minWidths[n] - _fixedWidths[n] - natural[n]);
    }
    final widths = breadcrumbLabelWidths(
      natural: natural,
      available: available - fixed,
      minMiddle: _minMiddle,
      minEnds: _minEnds,
      floorAtLeast: lifts,
    );
    for (final (n, i) in sections.indexed) {
      if (widths[n] < natural[n] - _tolerance) {
        sizes[i] = measure(
          children[i],
          BoxConstraints(
            maxWidth: math.max(_fixedWidths[n] + widths[n], _minWidths[n]),
            maxHeight: constraints.maxHeight,
          ),
        );
      }
    }
    var width = 0.0;
    var height = 0.0;
    for (final size in sizes) {
      width += size.width;
      height = math.max(height, size.height);
    }
    return _RowFit(
      sizes: sizes,
      size: constraints.constrain(Size(width, height)),
      scrolls: width > available + _tolerance,
    );
  }

  @override
  void performLayout() {
    final fit = _fit(constraints, (child, childConstraints) {
      child.layout(childConstraints, parentUsesSize: true);
      return child.size;
    }, available: _available);
    size = fit.size;
    if (_scrolls != fit.scrolls) {
      _scrolls = fit.scrolls;
      _fitBox?.markNeedsPaint();
    }
    final children = _children;
    var start = 0.0;
    for (final (i, child) in children.indexed) {
      final childSize = fit.sizes[i];
      final dx = switch (_textDirection) {
        TextDirection.ltr => start,
        TextDirection.rtl => size.width - start - childSize.width,
      };
      (child.parentData! as BoxParentData).offset = Offset(
        dx,
        (size.height - childSize.height) / 2,
      );
      start += childSize.width;
    }
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => _fit(
    constraints,
    (child, childConstraints) => child.getDryLayout(childConstraints),
    available: constraints.maxWidth,
  ).size;

  double _naturalWidth(double height) => _children.fold(
    0.0,
    (sum, child) => sum + child.getMaxIntrinsicWidth(height),
  );

  double _naturalHeight() => _children.fold(
    0.0,
    (tallest, child) =>
        math.max(tallest, child.getMaxIntrinsicHeight(double.infinity)),
  );

  /// The width below which the row scrolls: every label at its floor, and
  /// each section no narrower than its tap size.
  @override
  double computeMinIntrinsicWidth(double height) {
    final floors = breadcrumbLabelFloors(
      natural: _labelWidths,
      minMiddle: _minMiddle,
      minEnds: _minEnds,
      floorAtLeast: _lifts,
    );
    var width = 0.0;
    for (final (i, child) in _children.indexed) {
      if (i.isOdd) {
        width += child.getMaxIntrinsicWidth(height);
        continue;
      }
      final n = i ~/ 2;
      width += math.max(_fixedWidths[n] + floors[n], _minWidths[n]);
    }
    return width;
  }

  @override
  double computeMaxIntrinsicWidth(double height) => _naturalWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) => _naturalHeight();

  @override
  double computeMaxIntrinsicHeight(double width) => _naturalHeight();

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
