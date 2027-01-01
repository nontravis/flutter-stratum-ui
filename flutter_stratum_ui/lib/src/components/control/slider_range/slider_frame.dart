import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_min_max_position.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The spaces a slider frame puts between its parts.
///
/// Internal: no barrel exports this file.
@internal
typedef SliderFrameLengths = ({
  double gap,
  double marksGap,
  double marksInset,
  double sideTrackBottomInset,
  double boundaryGap,
  double helperInset,
});

/// The share of the frame's width a boundary label beside the track may take.
const double _sideLabelShare = 0.25;

String? _shown(String? text) => text == null || text.isEmpty ? null : text;

/// The label, the helper, and the boundary labels around a horizontal track.
///
/// Internal: no barrel exports this file.
@internal
class HorizontalSliderFrame extends StatelessWidget {
  /// Puts the texts around [track], with [marks] above it.
  const new({
    super.key,
    this.label,
    this.helperText,
    this.minLabel,
    this.maxLabel,
    required this.minMaxPosition,
    required this.track,
    this.marks,
    required this.lengths,
    required this.labelStyle,
    required this.helperStyle,
    required this.boundaryStyle,
    this.keepsOwnWidth = false,
  });

  /// Drawn above everything, and left to the track to read out.
  final String? label;

  /// Drawn below everything.
  final String? helperText;

  /// The text of the minimum end.
  final String? minLabel;

  /// The text of the maximum end.
  final String? maxLabel;

  /// Where the boundary labels stand.
  final StratumSliderMinMaxPosition minMaxPosition;

  /// The track.
  final Widget track;

  /// The ticks or tick labels of [track].
  final Widget? marks;

  /// The spaces between the parts.
  final SliderFrameLengths lengths;

  /// The style of [label].
  final TextStyle labelStyle;

  /// The style of [helperText].
  final TextStyle helperStyle;

  /// The style of [minLabel] and [maxLabel].
  final TextStyle boundaryStyle;

  /// Whether the frame takes the width its track asks for, up to its parent's,
  /// also where the parent bounds more or stretches it.
  final bool keepsOwnWidth;

  @override
  Widget build(BuildContext context) => _KeepsTrack(builder: _buildAround);

  Widget _buildAround(BuildContext context, Key trackKey) {
    final label = _shown(this.label);
    final helper = _shown(helperText);
    final min = _shown(minLabel);
    final max = _shown(maxLabel);
    final position = minMaxPosition;
    final body = ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: lengths.marksGap,
      children: [
        ?marks,
        KeyedSubtree(key: trackKey, child: track),
      ],
    );
    final ends = min == null && max == null ? null : _ends(min, max);
    final frame = _OwnWidth(
      always: keepsOwnWidth,
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: lengths.gap,
        children: [
          if (label != null)
            _YieldsToTrack(
              child: ExcludeSemantics(child: Text(label, style: labelStyle)),
            ),
          if (position == StratumSliderMinMaxPosition.top) ?ends,
          if (position == StratumSliderMinMaxPosition.leftRight)
            _SideRow(
              gap: lengths.boundaryGap,
              textDirection: Directionality.of(context),
              min: min == null ? null : Text(min, style: boundaryStyle),
              body: Padding(
                padding: EdgeInsets.only(bottom: lengths.sideTrackBottomInset),
                child: body,
              ),
              max: max == null ? null : Text(max, style: boundaryStyle),
            )
          else
            body,
          if (position == StratumSliderMinMaxPosition.bottom) ?ends,
          if (helper != null)
            _YieldsToTrack(
              child: Padding(
                padding: EdgeInsets.only(top: lengths.helperInset),
                child: OwnTextLines(child: Text(helper, style: helperStyle)),
              ),
            ),
        ],
      ),
    );
    if (!keepsOwnWidth) return frame;
    // A frame that keeps its own width needs a parent that leaves the minimum
    // at 0, also where the slider's own parent stretches it.
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: frame,
    );
  }

  Widget _ends(String? min, String? max) => _YieldsToTrack(
    child: RowLayout(
      crossAxisAlignment: CrossAxisAlignment.end,
      gap: lengths.boundaryGap,
      children: [
        Expanded(
          child: min == null
              ? const SizedBox.shrink()
              : Text(min, style: boundaryStyle),
        ),
        Expanded(
          child: max == null
              ? const SizedBox.shrink()
              : Text(max, style: boundaryStyle, textAlign: TextAlign.end),
        ),
      ],
    ),
  );
}

/// The boundary labels above and below a vertical track, with its marks
/// beside it.
///
/// Internal: no barrel exports this file.
@internal
class VerticalSliderFrame extends StatelessWidget {
  /// Puts the labels around [track], with [marks] on its trailing side.
  const new({
    super.key,
    this.height,
    this.minLabel,
    this.maxLabel,
    required this.track,
    this.marks,
    required this.gap,
    required this.marksGap,
    required this.marksInset,
    required this.boundaryStyle,
  });

  /// The height of the whole frame, the track taking what the labels leave.
  /// Labels that leave the track under [kMinInteractiveDimension] make the
  /// frame taller. Null lets the track keep its own length.
  final double? height;

  /// The text below the track.
  final String? minLabel;

  /// The text above the track.
  final String? maxLabel;

  /// The track.
  final Widget track;

  /// The ticks or tick labels of [track]. They add nothing to the frame's
  /// width, so the track stays centered under its labels.
  final Widget? marks;

  /// The space between a boundary label and the track.
  final double gap;

  /// The space from the track to [marks], before [marksInset].
  final double marksGap;

  /// The space added to [marksGap].
  final double marksInset;

  /// The style of [minLabel] and [maxLabel].
  final TextStyle boundaryStyle;

  @override
  Widget build(BuildContext context) => _KeepsTrack(builder: _buildAround);

  Widget _buildAround(BuildContext context, Key trackKey) {
    final min = _shown(minLabel);
    final max = _shown(maxLabel);
    final body = StackLayout(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        KeyedSubtree(key: trackKey, child: track),
        if (marks case final marks?) _trailing(context, marks),
      ],
    );
    final height = this.height;
    final column = ColumnLayout(
      mainAxisSize: height == null ? MainAxisSize.min : MainAxisSize.max,
      gap: gap,
      children: [
        if (max != null) _boundary(max),
        if (height == null)
          // Loose, so a room shorter than the track shrinks it, as a narrow
          // parent does a horizontal one.
          Flexible(child: body)
        else
          Expanded(
            child: SizedBox(
              height: math.min(kMinInteractiveDimension, height),
              child: body,
            ),
          ),
        if (min != null) _boundary(min),
      ],
    );
    if (height == null) return column;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: IntrinsicHeight(child: column),
    );
  }

  Widget _boundary(String text) =>
      Text(text, style: boundaryStyle, textAlign: TextAlign.center);

  /// [marks] moved one track width to the trailing side, at its own width.
  Widget _trailing(BuildContext context, Widget marks) => Positioned.fill(
    child: FractionalTranslation(
      translation: Offset(
        Directionality.of(context) == TextDirection.ltr ? 1 : -1,
        0,
      ),
      child: OverflowBox(
        alignment: AlignmentDirectional.centerStart,
        minWidth: 0,
        maxWidth: double.infinity,
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: marksGap + marksInset),
          child: marks,
        ),
      ),
    ),
  );
}

/// Holds the key that keeps the State of a frame's track, so a drag, the focus,
/// and a tooltip outlive a change of the parts around it.
class _KeepsTrack extends StatefulWidget {
  const new({required this.builder});

  /// Builds the frame with its track under the key it is given.
  final Widget Function(BuildContext context, Key trackKey) builder;

  @override
  State<_KeepsTrack> createState() => _KeepsTrackState();
}

class _KeepsTrackState extends State<_KeepsTrack> {
  final GlobalKey _trackKey = GlobalKey();

  @override
  Widget build(BuildContext context) => widget.builder(context, _trackKey);
}

/// Gives [child] its own intrinsic width where the parent bounds none, and
/// with [always] also under a wider parent. It answers its heights at the
/// width it lays [child] out at.
class _OwnWidth extends SingleChildRenderObjectWidget {
  const new({required this.always, required super.child});

  final bool always;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOwnWidth(always);

  @override
  void updateRenderObject(BuildContext context, _RenderOwnWidth renderObject) {
    renderObject.always = always;
  }
}

class _RenderOwnWidth extends RenderProxyBox {
  new(this._always);

  bool _always;
  set always(bool value) {
    if (value == _always) return;
    _always = value;
    markNeedsLayout();
  }

  /// The width [child] takes where the parent allows up to [maxWidth].
  double _widthFor(RenderBox child, double maxWidth) =>
      !_always && maxWidth.isFinite
      ? maxWidth
      : math.min(child.getMaxIntrinsicWidth(double.infinity), maxWidth);

  BoxConstraints _bounded(RenderBox child, BoxConstraints constraints) =>
      !_always && constraints.hasBoundedWidth
      ? constraints
      : constraints.tighten(width: _widthFor(child, constraints.maxWidth));

  @override
  double computeMinIntrinsicHeight(double width) =>
      child!.getMinIntrinsicHeight(_widthFor(child!, width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      child!.getMaxIntrinsicHeight(_widthFor(child!, width));

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child!;
    return child.getDryLayout(_bounded(child, constraints));
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child!;
    return child.getDryBaseline(_bounded(child, constraints), baseline);
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(_bounded(child, constraints), parentUsesSize: true);
    size = child.size;
  }
}

/// Keeps a text from widening a frame that takes its track's width, and from
/// taking a pointer in the track's reach beside it.
class _YieldsToTrack extends SingleChildRenderObjectWidget {
  const new({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderYieldsToTrack();
}

class _RenderYieldsToTrack extends RenderProxyBox {
  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => 0;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => false;
}

enum _Side { min, body, max }

/// The minimum label, the track, and the maximum label on one line, their
/// bottoms level. A label takes at most [_sideLabelShare] of the width and the
/// track the rest; a flex row cannot cap a child by a share of itself.
class _SideRow extends SlottedMultiChildRenderObjectWidget<_Side, RenderBox> {
  const new({
    required this.gap,
    required this.textDirection,
    this.min,
    required this.body,
    this.max,
  });

  final double gap;
  final TextDirection textDirection;
  final Widget? min;
  final Widget body;
  final Widget? max;

  @override
  Iterable<_Side> get slots => _Side.values;

  @override
  Widget? childForSlot(_Side slot) => switch (slot) {
    _Side.min => min,
    _Side.body => body,
    _Side.max => max,
  };

  @override
  _RenderSideRow createRenderObject(BuildContext context) =>
      _RenderSideRow(gap, textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderSideRow renderObject) {
    renderObject.update(gap, textDirection);
  }
}

class _RenderSideRow extends RenderBox
    with SlottedContainerRenderObjectMixin<_Side, RenderBox> {
  new(this._gap, this._textDirection);

  double _gap;
  TextDirection _textDirection;

  void update(double gap, TextDirection textDirection) {
    if (gap == _gap && textDirection == _textDirection) return;
    _gap = gap;
    _textDirection = textDirection;
    markNeedsLayout();
  }

  RenderBox get _body => childForSlot(_Side.body)!;

  List<RenderBox> get _labels => [
    ?childForSlot(_Side.min),
    ?childForSlot(_Side.max),
  ];

  BoxConstraints _childConstraints(
    _Side side,
    double width,
    ChildLayouter layout,
  ) {
    final cap = BoxConstraints(maxWidth: width * _sideLabelShare);
    if (side != _Side.body) return cap;
    var taken = 0.0;
    for (final label in _labels) {
      taken += layout(label, cap).width + _gap;
    }
    return BoxConstraints.tightFor(width: math.max(0, width - taken));
  }

  /// The children's sizes at [width], in the order of [_Side].
  List<Size?> _sizes(double width, ChildLayouter layout) => [
    for (final side in _Side.values)
      if (childForSlot(side) case final child?)
        layout(child, _childConstraints(side, width, layout))
      else
        null,
  ];

  static double _height(List<Size?> sizes) =>
      sizes.fold(0, (height, size) => math.max(height, size?.height ?? 0));

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final sizes = _sizes(width, ChildLayoutHelper.layoutChild);
    size = constraints.constrain(Size(width, _height(sizes)));
    var start = 0.0;
    for (final side in _Side.values) {
      final child = childForSlot(side);
      if (child == null) continue;
      final childSize = sizes[side.index]!;
      (child.parentData! as BoxParentData).offset = Offset(
        _textDirection == TextDirection.ltr
            ? start
            : width - start - childSize.width,
        size.height - childSize.height,
      );
      start += childSize.width + _gap;
    }
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final sizes = _sizes(width, ChildLayoutHelper.dryLayoutChild);
    return constraints.constrain(Size(width, _height(sizes)));
  }

  static double? _highest(double? a, double? b) =>
      a == null || (b != null && b < a) ? b : a;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    double? highest;
    for (final child in children) {
      final distance = child.getDistanceToActualBaseline(baseline);
      if (distance == null) continue;
      final offset = (child.parentData! as BoxParentData).offset;
      highest = _highest(highest, distance + offset.dy);
    }
    return highest;
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final width = constraints.maxWidth;
    const layout = ChildLayoutHelper.dryLayoutChild;
    final sizes = _sizes(width, layout);
    final height = constraints.constrainHeight(_height(sizes));
    double? highest;
    for (final side in _Side.values) {
      final child = childForSlot(side);
      if (child == null) continue;
      final distance = child.getDryBaseline(
        _childConstraints(side, width, layout),
        baseline,
      );
      if (distance == null) continue;
      highest = _highest(
        highest,
        distance + height - sizes[side.index]!.height,
      );
    }
    return highest;
  }

  /// The narrowest width at which layout leaves the track [track] wide: each
  /// label takes its own width, or its share of the total when that is less.
  double _intrinsicWidth(double track) {
    final widths = [
      for (final label in _labels) label.getMaxIntrinsicWidth(double.infinity),
    ]..sort((a, b) => b.compareTo(a));
    var fixed = widths.fold(track, (total, width) => total + _gap + width);
    var shares = 1.0;
    for (final width in widths) {
      if (width <= fixed / shares * _sideLabelShare) break;
      fixed -= width;
      shares -= _sideLabelShare;
    }
    return fixed / shares;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsicWidth(_body.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsicWidth(_body.getMaxIntrinsicWidth(height));

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _height(
    _sizes(
      width.isFinite ? width : computeMaxIntrinsicWidth(double.infinity),
      ChildLayoutHelper.dryLayoutChild,
    ),
  );

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}
