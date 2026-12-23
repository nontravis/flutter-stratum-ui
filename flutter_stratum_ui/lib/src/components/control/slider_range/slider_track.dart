import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf, unitRange;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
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

/// How long after the lift of a drag a change is still drawn at once, so an
/// app that answers late does not make the handles glide.
const Duration _kAfterLift = Duration(milliseconds: 300);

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
/// While [onChanged] is set, the [scale] is usable, and nothing above disables
/// it, the whole track takes a tap and a drag along the [axis], also in the
/// platform's minimum target around the box, through the `HitOnlyRegion` the
/// track needs above it. A swipe across the axis stays with the page, and so
/// does every trackpad scroll.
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

  /// Called with each new value the EndUser picks; null draws the values only.
  /// The handles move when the app passes the values back.
  final void Function(double? start, double end)? onChanged;

  /// Called once after a tap or drag that called [onChanged], with its last
  /// values.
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

/// The values of a track, the lower one as the start of a range.
@immutable
final class _Values {
  const new({this.start, required this.end});

  final double? start;
  final double end;

  double of(SliderHandle handle) => handle == SliderHandle.start ? start! : end;
}

/// A drag in progress: where it was pressed, the handle it moves once that is
/// known, and the last values it reported.
final class _Drag {
  new(this.down);

  /// The offset of the press along the axis.
  final double down;

  SliderHandle? handle;
  _Values? reported;
}

/// The pointers a drag takes. A trackpad scroll arrives as a pan with no
/// place on the track, so it stays the page's; a trackpad click is a mouse.
final Set<PointerDeviceKind> _dragDevices = {...PointerDeviceKind.values}
  ..remove(PointerDeviceKind.trackpad);

/// Keeps a drag recognizer with its first pointer: a later one neither takes
/// the drag over nor ends it.
mixin _FirstPointerOnly on OneSequenceGestureRecognizer {
  int? _first;

  // A drag recognizer takes any pointer event here, its base only a down.
  @override
  bool isPointerAllowed(PointerEvent event) =>
      _first == null && super.isPointerAllowed(event as PointerDownEvent);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _first = event.pointer;
    super.addAllowedPointer(event);
  }

  // The default rejects every pointer the recognizer tracks.
  @override
  void handleNonAllowedPointer(PointerDownEvent event) {}

  @override
  void didStopTrackingLastPointer(int pointer) {
    _first = null;
    super.didStopTrackingLastPointer(pointer);
  }
}

class _HorizontalDrag extends HorizontalDragGestureRecognizer
    with _FirstPointerOnly;

class _VerticalDrag extends VerticalDragGestureRecognizer
    with _FirstPointerOnly;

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

  _Drag? _drag;

  /// Runs for [_kAfterLift] from the lift of a drag, until a new pointer or a
  /// dropped pointer state ends it sooner.
  Timer? _afterLift;
  SliderHandle? _pressed;

  /// The pointer whose press shows; a later one leaves it alone.
  int? _pressPointer;

  /// Where the mouse rests along the axis, and the track's length then; null
  /// while it is off the track.
  ({double offset, double length})? _mouse;

  bool get _isHorizontal => widget.axis == Axis.horizontal;

  /// Whether the minimum is at the right or the bottom end.
  bool get _isReversed =>
      !_isHorizontal || Directionality.of(context) == TextDirection.rtl;

  /// Whether the app and the scale let a pointer change the values.
  bool get _canChange => widget.onChanged != null && widget.scale.isUsable;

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
    // The pointer block above hides the release and the exit.
    if (StratumDisabledScope.of(context)) _dropPointer();
  }

  @override
  void didUpdateWidget(SliderTrack oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = _target();
    final changesForm = (oldWidget.start == null) != (widget.start == null);
    final changesAxis = oldWidget.axis != widget.axis;
    // A new axis disposes of the drag recognizer with no end call.
    if (changesForm || changesAxis || !_canChange) _dropPointer();
    // The resting mouse was measured along the old axis.
    if (changesAxis) _mouse = null;
    if (target == _to && !changesForm) return;
    _from = _shown();
    _to = target;
    // A dragged handle stays under the pointer.
    final follows = _drag != null || (_afterLift?.isActive ?? false);
    final duration = follows ? Duration.zero : durationOf(_motion);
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
    _afterLift?.cancel();
    _glide.dispose();
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final disabled = StratumDisabledScope.of(context);
    final takes = !disabled && _canChange;
    return TapTargetPadding(
      minSize: TapTargetSize.currentMinimum,
      hitOnly: true,
      child: MouseRegion(
        cursor: disabled
            ? SystemMouseCursors.forbidden
            : takes
            ? WidgetStateMouseCursor.adaptiveClickable.resolve(
                const <WidgetState>{},
              )
            : SystemMouseCursors.basic,
        // Followed also while the track takes no input, so the handle is lit
        // as soon as it does again.
        onEnter: _handleHover,
        onHover: _handleHover,
        onExit: _handleExit,
        // Opaque, so a point beside the rail or off its round corners is a
        // hit on the track.
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: takes ? _handlePointerDown : null,
          onPointerUp: takes ? _handlePointerUp : null,
          onPointerCancel: takes ? _handlePointerCancel : null,
          child: RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            gestures: takes ? _gestures() : const {},
            child: AnimatedBuilder(
              animation: _glide,
              builder: (context, _) => _buildParts(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildParts(BuildContext context) {
    final lengths = widget.lengths;
    final look = widget.look;
    final isRange = widget.start != null;
    final isReversed = _isReversed;
    final hovered = !StratumDisabledScope.of(context) && _canChange
        ? _lit()
        : null;
    final rail = WidgetStyle(
      backgroundColor: look.rail,
      borderRadius: BorderRadius.circular(lengths.railRadius),
    );

    Widget handle(SliderHandle which) => _SliderHandle(
      key: Key('slider_track.handle.${which.name}'),
      color: which == _pressed
          ? look.handlePressed
          : which == hovered
          ? look.handleHovered
          : look.handle,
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

  // MARK: - Pointer

  /// One tap and one drag along the axis, so a swipe across it is the page's.
  Map<Type, GestureRecognizerFactory> _gestures() {
    final settings = MediaQuery.maybeGestureSettingsOf(context);
    void setUp(DragGestureRecognizer drag) => drag
      ..supportedDevices = _dragDevices
      // The handle nearest the press is the one that moves.
      ..dragStartBehavior = DragStartBehavior.down
      ..gestureSettings = settings
      ..onStart = _handleDragStart
      ..onUpdate = _handleDragUpdate
      ..onEnd = _handleDragEnd
      // A cancel before the drag won, so nothing was reported.
      ..onCancel = null;

    return {
      TapGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
            TapGestureRecognizer.new,
            (tap) => tap
              ..gestureSettings = settings
              ..onTapUp = _handleTapUp,
          ),
      if (_isHorizontal)
        _HorizontalDrag: GestureRecognizerFactoryWithHandlers<_HorizontalDrag>(
          _HorizontalDrag.new,
          setUp,
        )
      else
        _VerticalDrag: GestureRecognizerFactoryWithHandlers<_VerticalDrag>(
          _VerticalDrag.new,
          setUp,
        ),
    };
  }

  /// The part of [point] along the axis. A press beside the rail arrives
  /// shifted across it, so only this part says where the pointer is.
  double _along(Offset point) => _isHorizontal ? point.dx : point.dy;

  /// The length of the last layout; only for a pointer event.
  double get _length =>
      _isHorizontal ? context.size!.width : context.size!.height;

  SliderGeometry _geometry(double length) => SliderGeometry(
    length: length,
    handleExtent: widget.start == null
        ? widget.lengths.handle
        : widget.lengths.rangeHandle,
    isRange: widget.start != null,
    isReversed: _isReversed,
  );

  SliderHandle _nearest(
    double offset, {
    double? length,
    double direction = 0,
  }) => _geometry(length ?? _length)
      .nearerTo(offset, start: _to.start, end: _to.end, direction: direction);

  /// The handle the mouse lights: the dragged one, else the one a press at
  /// its resting place would move, on the values held now.
  SliderHandle? _lit() {
    final mouse = _mouse;
    if (mouse == null) return null;
    return _drag?.handle ?? _nearest(mouse.offset, length: mouse.length);
  }

  _Values _held() {
    final end = widget.end;
    final start = widget.start;
    if (start == null) return _Values(end: end);
    return _Values(start: math.min(start, end), end: math.max(start, end));
  }

  /// The values that putting [handle] at [offset] gives: the other one stays,
  /// and [handle] stops against it.
  _Values _valuesAt(SliderHandle handle, double offset) {
    final scale = widget.scale;
    final fraction = _geometry(_length).fractionAt(offset, handle);
    return _withMoved(handle, scale.valueAt(fraction));
  }

  /// The values the app holds with [handle] moved to [moved], on the scale of
  /// now.
  _Values _withMoved(SliderHandle handle, double moved) {
    final scale = widget.scale;
    final held = _held();
    final start = held.start;
    if (start == null) {
      return _Values(end: scale.valueWithin(moved, scale.min, scale.max));
    }
    if (handle == SliderHandle.start) {
      final end = scale.valueWithin(held.end, scale.min, scale.max);
      return _Values(start: scale.valueWithin(moved, scale.min, end), end: end);
    }
    final low = scale.valueWithin(start, scale.min, scale.max);
    return _Values(start: low, end: scale.valueWithin(moved, low, scale.max));
  }

  void _handleTapUp(TapUpDetails details) {
    // A second finger's tap during a drag moves nothing.
    if (_drag != null) return;
    final offset = _along(details.localPosition);
    final handle = _nearest(offset);
    final values = _valuesAt(handle, offset);
    if (values.of(handle) == _held().of(handle)) return;
    widget.onChanged?.call(values.start, values.end);
    widget.onChangeEnd?.call(values.start, values.end);
  }

  void _handleDragStart(DragStartDetails details) {
    _glide.value = 1;
    _drag = _Drag(_along(details.localPosition));
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final drag = _drag;
    if (drag == null) return;
    final offset = _along(details.localPosition);
    // Two handles on one value wait for the first move to say which.
    final isShared = widget.start != null && _to.start == _to.end;
    if (drag.handle == null && isShared && offset == drag.down) return;
    final handle = drag.handle ??= _nearest(
      drag.down,
      direction: offset - drag.down,
    );
    if (_pressed != handle) setState(() => _pressed = handle);
    final values = _valuesAt(handle, offset);
    if (values.of(handle) == (drag.reported ?? _held()).of(handle)) return;
    drag.reported = values;
    widget.onChanged?.call(values.start, values.end);
  }

  /// Ends the drag: its last value for the moved handle, the other one as
  /// the app holds it.
  void _handleDragEnd(DragEndDetails details) {
    final drag = _drag;
    // The press of this pointer can outlive the drag's claim on it.
    setState(_dropPointer);
    _afterLift = Timer(_kAfterLift, () {});
    final last = drag?.reported;
    if (last == null || !_canChange) return;
    final handle = drag!.handle!;
    final values = _withMoved(handle, last.of(handle));
    widget.onChangeEnd?.call(values.start, values.end);
  }

  void _handleHover(PointerEvent event) =>
      _setMouse((offset: _along(event.localPosition), length: _length));

  void _handleExit(PointerExitEvent event) => _setMouse(null);

  void _setMouse(({double offset, double length})? mouse) {
    final lit = _lit();
    _mouse = mouse;
    if (_lit() != lit) setState(() {});
  }

  void _handlePointerDown(PointerDownEvent event) {
    _afterLift?.cancel();
    if (_pressPointer != null || event.buttons != kPrimaryButton) return;
    _pressPointer = event.pointer;
    setState(() => _pressed = _nearest(_along(event.localPosition)));
  }

  /// Ends the press. A lifted mouse rests with no hover event to say where.
  /// A press still held when the track leaves the tree ends here too.
  void _handlePointerUp(PointerUpEvent event) {
    if (!mounted || event.pointer != _pressPointer) return;
    _pressPointer = null;
    if (_mouse != null) {
      _mouse = (offset: _along(event.localPosition), length: _length);
    }
    setState(() => _pressed = null);
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (!mounted || event.pointer != _pressPointer) return;
    _pressPointer = null;
    setState(() => _pressed = null);
  }

  /// Forgets the press, the drag, and the time after it, with no rebuild of
  /// its own.
  void _dropPointer() {
    _afterLift?.cancel();
    _drag = null;
    _pressed = null;
    _pressPointer = null;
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
