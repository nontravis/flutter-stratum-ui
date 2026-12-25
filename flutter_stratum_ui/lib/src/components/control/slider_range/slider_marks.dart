import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_geometry.dart';

/// The thickness of one tick line, along the track.
const double _kTickThickness = 1;

/// The length of one tick line of a horizontal track.
const double _kUprightTickLength = 9;

/// The height of the row the ticks of a horizontal track stand in.
const double _kTickRowHeight = 16;

/// The length of one tick line of a vertical track, and the width of its box.
const double _kFlatTickLength = 8;

/// The most ticks a slider draws.
const int _kTickCount = 10;

/// The fewest tick labels that take the place of the tick lines.
const int _kMinLabels = 2;

/// The least room between two tick labels, in logical px.
const double _kLabelGap = 4;

/// The ticks or tick labels of a slider, each at the point of its value on a
/// track as long as this widget is along [axis].
///
/// Across the axis it takes what its marks need, and the marks of a vertical
/// track stand against its end side. It draws no semantics node, since the
/// value text of a handle already says what a mark would.
///
/// Internal: no barrel exports this file.
@internal
class SliderMarks extends LeafRenderObjectWidget {
  const new({
    super.key,
    required this.axis,
    required this.scale,
    required this.handleExtent,
    required this.isRange,
    this.labels,
    required this.tickColor,
    required this.labelStyle,
    required this.textScaler,
    required this.textDirection,
  });

  // MARK: - Properties

  /// The axis of the track.
  final Axis axis;

  final SliderScale scale;

  /// The length of one handle along the axis.
  final double handleExtent;

  final bool isRange;

  /// The texts that take the place of the tick lines, from the minimum to the
  /// maximum; fewer than two draw the lines.
  final List<String>? labels;

  /// The color of a tick line. A tick is a mark and no text, so no font and no
  /// text scale reaches it.
  final Color tickColor;

  final TextStyle labelStyle;

  /// The text scale of the labels.
  final TextScaler textScaler;

  final TextDirection textDirection;

  // MARK: - Public Methods

  /// Whether [labels] number enough to take the place of the tick lines.
  static bool hasLabels(List<String>? labels) =>
      (labels?.length ?? 0) >= _kMinLabels;

  // MARK: - Lifecycle

  @override
  RenderSliderMarks createRenderObject(BuildContext context) =>
      RenderSliderMarks(this);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSliderMarks renderObject,
  ) {
    renderObject.marks = this;
  }
}

/// One mark and the box it takes: a tick with no [painter], or a label.
class _Mark {
  const new(this.box, [this.painter]);

  final TextPainter? painter;
  final Rect box;
}

/// The render object of [SliderMarks].
///
/// Internal: no barrel exports this file.
@internal
class RenderSliderMarks extends RenderBox
    with RelayoutWhenSystemFontsChangeMixin {
  new(this._marks);

  // MARK: - Properties

  SliderMarks _marks;
  set marks(SliderMarks value) {
    final old = _marks;
    _marks = value;
    if (old.axis != value.axis ||
        old.scale != value.scale ||
        old.handleExtent != value.handleExtent ||
        old.isRange != value.isRange ||
        !listEquals(old.labels, value.labels) ||
        old.tickColor != value.tickColor ||
        old.labelStyle != value.labelStyle ||
        old.textScaler != value.textScaler ||
        old.textDirection != value.textDirection) {
      markNeedsLayout();
    }
  }

  /// The marks the last layout placed.
  List<_Mark> _placed = const [];

  bool get _isHorizontal => _marks.axis == Axis.horizontal;

  bool get _hasLabels => SliderMarks.hasLabels(_marks.labels);

  // MARK: - Layout

  // Along the axis the track sets the length, so the marks ask for none.
  @override
  double computeMinIntrinsicWidth(double height) =>
      _isHorizontal ? 0 : _sizeFor(BoxConstraints(maxHeight: height)).width;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      computeMinIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _isHorizontal ? _sizeFor(BoxConstraints(maxWidth: width)).height : 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sizeFor(constraints);

  @override
  void performLayout() {
    _disposeMarks(_placed);
    _placed = _place(constraints);
    size = _sizeOf(_placed, constraints);
    if (_isHorizontal || _marks.textDirection == TextDirection.ltr) return;
    // Right to left, the end side of a vertical track is its left, so the
    // marks line up on the right, next to the track.
    _placed = [
      for (final mark in _placed)
        _Mark(
          Offset(size.width - mark.box.width, mark.box.top) & mark.box.size,
          mark.painter,
        ),
    ];
  }

  Size _sizeFor(BoxConstraints constraints) {
    final placed = _place(constraints);
    final result = _sizeOf(placed, constraints);
    _disposeMarks(placed);
    return result;
  }

  Size _sizeOf(List<_Mark> placed, BoxConstraints constraints) {
    var across = 0.0;
    for (final mark in placed) {
      across = math.max(
        across,
        _isHorizontal ? mark.box.bottom : mark.box.width,
      );
    }
    final length = _lengthOf(constraints);
    return constraints.constrain(
      _isHorizontal ? Size(length, across) : Size(across, length),
    );
  }

  /// The length of the track: all the room along the axis.
  double _lengthOf(BoxConstraints constraints) {
    final max = _isHorizontal ? constraints.maxWidth : constraints.maxHeight;
    if (max.isFinite) return max;
    return _isHorizontal ? constraints.minWidth : constraints.minHeight;
  }

  // MARK: - Placement

  List<_Mark> _place(BoxConstraints constraints) {
    final length = _lengthOf(constraints);
    final geometry = SliderGeometry(
      length: length,
      handleExtent: _marks.handleExtent,
      isRange: _marks.isRange,
      isReversed: !_isHorizontal || _marks.textDirection == TextDirection.rtl,
    );
    if (!_hasLabels) return _ticks(geometry);
    final maxWidth = _isHorizontal ? double.infinity : constraints.maxWidth;
    // With no end to the room, as in an intrinsic query, none drops or wraps.
    final isUnbounded = _isHorizontal
        ? !constraints.hasBoundedWidth
        : !constraints.hasBoundedHeight;
    if (isUnbounded) {
      return [
        for (var i = 0; i < _marks.labels!.length; i++)
          _labelAt(i, geometry, maxWidth: maxWidth),
      ];
    }
    return _labels(geometry, maxWidth: maxWidth);
  }

  List<_Mark> _ticks(SliderGeometry geometry) {
    final scale = _marks.scale;
    final stops = scale.stopsUpTo(_kTickCount);
    final fractions = stops != null
        ? stops.map(scale.fractionOf)
        : [for (var i = 0; i < _kTickCount; i++) i / (_kTickCount - 1)];
    return [
      for (final fraction in fractions) _tickAt(geometry.pointOf(fraction)),
    ];
  }

  /// The box a tick takes: its place in the row across a horizontal track, or
  /// the line itself beside a vertical one.
  _Mark _tickAt(double point) {
    final start = point - _kTickThickness / 2;
    return _Mark(
      _isHorizontal
          ? Rect.fromLTWH(start, 0, _kTickThickness, _kTickRowHeight)
          : Rect.fromLTWH(0, start, _kFlatTickLength, _kTickThickness),
    );
  }

  /// The labels that show: every one, or each that an even stride from the
  /// first to the last keeps, or the two ends alone.
  List<_Mark> _labels(SliderGeometry geometry, {required double maxWidth}) {
    final last = _marks.labels!.length - 1;
    for (var stride = 1; stride <= last; stride++) {
      if (last % stride != 0) continue;
      final placed = [
        for (var i = 0; i <= last; i += stride)
          _labelAt(i, geometry, maxWidth: maxWidth),
      ];
      if (_areApart(placed)) return placed;
      _disposeMarks(placed);
    }
    // The ends do not fit on one line each: each wraps inside its half. A track
    // with no room for both draws the first alone.
    final endWidth = _isHorizontal
        ? math.max(0.0, (geometry.length - _kLabelGap) / 2)
        : maxWidth;
    final ends = [
      _labelAt(0, geometry, maxWidth: endWidth),
      _labelAt(last, geometry, maxWidth: endWidth),
    ];
    if (_areApart(ends)) return ends;
    _disposeMarks([ends.removeLast()]);
    return ends;
  }

  /// The label [index] centered on its point, or moved to stay inside the two
  /// ends of the track.
  _Mark _labelAt(
    int index,
    SliderGeometry geometry, {
    required double maxWidth,
  }) {
    final labels = _marks.labels!;
    final painter = TextPainter(
      text: TextSpan(text: labels[index], style: _marks.labelStyle),
      textScaler: _marks.textScaler,
      textDirection: _marks.textDirection,
      textAlign: _isHorizontal ? TextAlign.center : TextAlign.start,
      textWidthBasis: TextWidthBasis.longestLine,
    )..layout(maxWidth: maxWidth);
    final extent = _isHorizontal ? painter.width : painter.height;
    final point = geometry.pointOf(index / (labels.length - 1));
    final start = math.max(
      0.0,
      math.min(point - extent / 2, geometry.length - extent),
    );
    final offset = _isHorizontal ? Offset(start, 0) : Offset(0, start);
    return _Mark(offset & painter.size, painter);
  }

  bool _areApart(List<_Mark> placed) {
    double startOf(Rect box) => _isHorizontal ? box.left : box.top;
    double endOf(Rect box) => _isHorizontal ? box.right : box.bottom;
    final boxes = [for (final mark in placed) mark.box]
      ..sort((a, b) => startOf(a).compareTo(startOf(b)));
    for (var i = 1; i < boxes.length; i++) {
      final gap = startOf(boxes[i]) - endOf(boxes[i - 1]);
      // Two wrapped ends leave the least gap exactly, rounding aside.
      if (gap < _kLabelGap - precisionErrorTolerance) return false;
    }
    return true;
  }

  // MARK: - Painting

  @override
  void paint(PaintingContext context, Offset offset) {
    final tick = Paint()..color = _marks.tickColor;
    for (final _Mark(:painter, :box) in _placed) {
      final place = box.shift(offset);
      if (painter != null) {
        painter.paint(context.canvas, place.topLeft);
        continue;
      }
      context.canvas.drawRect(
        _isHorizontal
            ? Rect.fromCenter(
                center: place.center,
                width: _kTickThickness,
                height: _kUprightTickLength,
              )
            : place,
        tick,
      );
    }
  }

  // MARK: - Lifecycle

  void _disposeMarks(List<_Mark> marks) {
    for (final mark in marks) {
      mark.painter?.dispose();
    }
  }

  @override
  void dispose() {
    _disposeMarks(_placed);
    _placed = const [];
    super.dispose();
  }
}
