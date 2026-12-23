import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf, unitRange;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/premultiplied_color_tween.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_geometry.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The length of a track that no parent bounds and no length sets.
const double _kDefaultLength = 280;

/// A radius large enough to round a one-value handle into a circle.
const double _kPillRadius = 99;

/// The drawn lengths of one size of a track, in logical px: the rail's
/// thickness and corners, a one-value handle's side and ring, and a range
/// handle's extent along the axis, ring, and outer corners.
@internal
typedef SliderTrackLengths = ({
  double thickness,
  double handle,
  double rangeHandle,
  double ringWidth,
  double rangeRingWidth,
  double railRadius,
  double rangeCornerRadius,
});

/// The colors of a track.
@internal
@immutable
final class SliderTrackLook {
  const new({
    required this.rail,
    required this.fill,
    required this.handle,
    required this.handleHovered,
    required this.handlePressed,
    required this.ring,
  });

  /// The brand tokens of [colors] while [colored], else the neutral ones.
  factory of(StratumColorTokens colors, {required bool colored}) {
    final button = colors.button;
    final normal = colored ? button.primary.normal : button.filled.normal;
    return SliderTrackLook(
      rail: colors.background.defaults.surfaceStrong,
      fill: normal,
      handle: normal,
      handleHovered: colored ? button.primary.hover : button.filled.hover,
      handlePressed: colored ? button.primary.active : button.filled.active,
      ring: colors.background.defaults.normal,
    );
  }

  // MARK: - Properties

  final Color rail;
  final Color fill;
  final Color handle;
  final Color handleHovered;
  final Color handlePressed;

  /// The band around a handle that cuts it out of the track.
  final Color ring;

  // MARK: - Public Methods

  SliderTrackLook copyWith({
    Color? rail,
    Color? fill,
    Color? handle,
    Color? handleHovered,
    Color? handlePressed,
    Color? ring,
  }) => SliderTrackLook(
    rail: rail ?? this.rail,
    fill: fill ?? this.fill,
    handle: handle ?? this.handle,
    handleHovered: handleHovered ?? this.handleHovered,
    handlePressed: handlePressed ?? this.handlePressed,
    ring: ring ?? this.ring,
  );

  // MARK: - Equality

  @override
  bool operator ==(Object other) =>
      other is SliderTrackLook &&
      other.rail == rail &&
      other.fill == fill &&
      other.handle == handle &&
      other.handleHovered == handleHovered &&
      other.handlePressed == handlePressed &&
      other.ring == ring;

  @override
  int get hashCode =>
      Object.hash(rail, fill, handle, handleHovered, handlePressed, ring);
}

/// The largest of [steps], given smallest first, whose thickness fits
/// [thickness], else the first; [orElse] with no finite thickness above zero.
@internal
WidgetSize sliderStepOf(
  double? thickness, {
  required double Function(WidgetSize step) thicknessOf,
  required List<WidgetSize> steps,
  required WidgetSize orElse,
}) {
  if (thickness == null || !thickness.isFinite || thickness <= 0) {
    return orElse;
  }
  return steps.lastWhere(
    (step) => thicknessOf(step) <= thickness,
    orElse: () => steps.first,
  );
}

/// The drawn lengths of a step; a size the design lacks takes its nearest step.
@internal
SliderTrackLengths sliderTrackLengthsOf(WidgetSize step) => switch (step) {
  WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => (
    thickness: 2,
    handle: 12,
    rangeHandle: 8,
    ringWidth: 2,
    rangeRingWidth: 3,
    railRadius: 4,
    rangeCornerRadius: 2,
  ),
  WidgetSize.medium => (
    thickness: 4,
    handle: 16,
    rangeHandle: 10,
    ringWidth: 3,
    rangeRingWidth: 3,
    railRadius: 4,
    rangeCornerRadius: 4,
  ),
  WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => (
    thickness: 8,
    handle: 20,
    rangeHandle: 12,
    ringWidth: 3,
    rangeRingWidth: 3,
    railRadius: 4,
    rangeCornerRadius: 4,
  ),
};

/// The one mechanism every slider draws: a rail, its fill, and one handle, or
/// two on a range.
///
/// It draws the values it is given and keeps none of its own: a value outside
/// the [scale] draws at the nearer end, and every value on an unusable scale
/// at the minimum. A [start] above [end] draws the lower of the two as the
/// start. A new value or scale glides the handles there over the theme's
/// `fast` level, and jumps when motion is reduced.
///
/// The box is as thick as the rail, and the handles and their rings paint past
/// it. Internal: no barrel exports this file.
@internal
class SliderTrack extends StatefulWidget {
  const new({
    super.key,
    required this.axis,
    required this.scale,
    this.start,
    required this.end,
    required this.lengths,
    required this.look,
    this.length,
    required this.semanticLabel,
    this.startWord,
    this.endWord,
    this.valueText,
    this.showTooltip = false,
    this.themeMode,
    this.onChanged,
    this.onChangeEnd,
  });

  // MARK: - Properties

  final Axis axis;
  final SliderScale scale;

  /// The start value of a range; null draws one handle.
  final double? start;

  /// The end value of a range, or the only value.
  final double end;

  final SliderTrackLengths lengths;
  final SliderTrackLook look;

  /// The length along the [axis]. Null fills a bounded width, or a height the
  /// parent fixes, and is 280 elsewhere.
  final double? length;

  /// The name a screen reader reads.
  final String semanticLabel;

  /// The word a screen reader adds to the start handle of a range.
  final String? startWord;

  /// The word a screen reader adds to the end handle of a range.
  final String? endWord;

  /// The text of a value; null takes the text of the [scale].
  final String Function(double value)? valueText;

  final bool showTooltip;
  final ThemeMode? themeMode;
  final void Function(double? start, double end)? onChanged;
  final void Function(double? start, double end)? onChangeEnd;

  @override
  State<SliderTrack> createState() => _SliderTrackState();
}

/// The fractions of the scale the two handles stand at; the start one is
/// 0 on a one-value track.
@immutable
final class _Fractions {
  const new({required this.start, required this.end});

  final double start;
  final double end;

  @override
  bool operator ==(Object other) =>
      other is _Fractions && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

class _SliderTrackState extends State<SliderTrack>
    with SingleTickerProviderStateMixin {
  // MARK: - Properties

  late final AnimationController _glide = AnimationController(
    vsync: this,
    value: 1,
  );
  late _Fractions _from;
  late _Fractions _to;
  AnimationStyle _motion = AnimationStyle.noAnimation;

  // MARK: - Lifecycle

  @override
  void initState() {
    super.initState();
    _from = _to = _target();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion = context.reducesMotion
        ? AnimationStyle.noAnimation
        : context.theme.animation.fast;
    if (durationOf(_motion) == Duration.zero) _glide.value = 1;
  }

  @override
  void didUpdateWidget(SliderTrack oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = _target();
    final changesForm = (oldWidget.start == null) != (widget.start == null);
    if (target == _to && !changesForm) return;
    _from = _shown();
    _to = target;
    final duration = durationOf(_motion);
    if (changesForm || duration == Duration.zero) {
      _from = target;
      _glide.value = 1;
      return;
    }
    _glide
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _glide.dispose();
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _glide,
    builder: (context, _) => _buildParts(context),
  );

  Widget _buildParts(BuildContext context) {
    final lengths = widget.lengths;
    final look = widget.look;
    final isRange = widget.start != null;
    final isReversed =
        widget.axis == Axis.vertical ||
        Directionality.of(context) == TextDirection.rtl;
    final rail = WidgetStyle(
      backgroundColor: look.rail,
      borderRadius: BorderRadius.circular(lengths.railRadius),
    );

    Widget handle(SliderHandle which) => _SliderHandle(
      key: Key('slider_track.handle.${which.name}'),
      color: look.handle,
      ring: look.ring,
      ringWidth: isRange ? lengths.rangeRingWidth : lengths.ringWidth,
      radius: isRange
          ? _outerCorners(which, isReversed)
          : BorderRadius.circular(_kPillRadius),
      duration: durationOf(_motion),
      curve: curveOf(_motion),
    );

    return _SliderParts(
      axis: widget.axis,
      length: widget.length,
      lengths: lengths,
      isRange: isRange,
      isReversed: isReversed,
      fractions: _shown(),
      children: [
        ContainerLayout(key: const Key('slider_track.rail'), style: rail),
        ContainerLayout(
          key: const Key('slider_track.fill'),
          style: rail.copyWith(backgroundColor: look.fill),
        ),
        if (isRange) handle(SliderHandle.start),
        handle(SliderHandle.end),
      ],
    );
  }

  // MARK: - Private Methods

  /// The fractions of the widget's values, the lower one as the start.
  _Fractions _target() {
    final end = widget.scale.fractionOf(widget.end);
    final startValue = widget.start;
    if (startValue == null) return _Fractions(start: 0, end: end);
    final start = widget.scale.fractionOf(startValue);
    return _Fractions(start: math.min(start, end), end: math.max(start, end));
  }

  /// The fractions of the current frame of the glide. Both ends move by the
  /// same share, held in 0 to 1 under an overshooting curve, so the handles
  /// never cross or leave the rail.
  _Fractions _shown() {
    final t = unitRange.transform(curveOf(_motion).transform(_glide.value));
    double between(double from, double to) => from + (to - from) * t;
    return _Fractions(
      start: between(_from.start, _to.start),
      end: between(_from.end, _to.end),
    );
  }

  /// The corners of a range handle on its side away from the other handle.
  BorderRadius _outerCorners(SliderHandle which, bool isReversed) {
    final radius = Radius.circular(widget.lengths.rangeCornerRadius);
    // Whether that side is the left or the top one.
    final leads = (which == SliderHandle.start) != isReversed;
    if (widget.axis == Axis.horizontal) {
      return leads
          ? BorderRadius.horizontal(left: radius)
          : BorderRadius.horizontal(right: radius);
    }
    return leads
        ? BorderRadius.vertical(top: radius)
        : BorderRadius.vertical(bottom: radius);
  }
}

/// Sizes a track and lays its parts out at [fractions]: the rail, the fill,
/// the start handle of a range, then the end handle.
///
/// It answers intrinsic sizes and a dry layout, so it builds in a parent that
/// sizes itself to its content, such as an alert dialog.
class _SliderParts extends MultiChildRenderObjectWidget {
  const new({
    required this.axis,
    required this.length,
    required this.lengths,
    required this.isRange,
    required this.isReversed,
    required this.fractions,
    required super.children,
  });

  final Axis axis;
  final double? length;
  final SliderTrackLengths lengths;
  final bool isRange;
  final bool isReversed;
  final _Fractions fractions;

  @override
  _RenderSliderParts createRenderObject(BuildContext context) =>
      _RenderSliderParts(this);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSliderParts renderObject,
  ) {
    renderObject.parts = this;
  }
}

class _SliderPartData extends ContainerBoxParentData<RenderBox>;

class _RenderSliderParts extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SliderPartData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SliderPartData> {
  new(this._parts);

  // MARK: - Properties

  _SliderParts _parts;

  set parts(_SliderParts value) {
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

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// One handle: [color] with a ring outside its box, crossfading to a new color
/// over [duration] on [curve].
class _SliderHandle extends ImplicitlyAnimatedWidget {
  const new({
    super.key,
    required this.color,
    required this.ring,
    required this.ringWidth,
    required this.radius,
    required super.duration,
    required super.curve,
  });

  final Color color;
  final Color ring;
  final double ringWidth;
  final BorderRadius radius;

  @override
  ImplicitlyAnimatedWidgetState<_SliderHandle> createState() =>
      _SliderHandleState();
}

class _SliderHandleState extends AnimatedWidgetBaseState<_SliderHandle> {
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
  Widget build(BuildContext context) => ContainerLayout(
    style: WidgetStyle(
      backgroundColor: _color!.evaluate(animation),
      borderRadius: widget.radius,
      border: Border.all(
        color: widget.ring,
        width: widget.ringWidth,
        strokeAlign: BorderSide.strokeAlignOutside,
      ),
    ),
  );
}
