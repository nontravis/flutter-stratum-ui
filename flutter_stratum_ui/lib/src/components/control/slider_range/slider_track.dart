import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show SemanticsHitTestBehavior;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf, unitRange;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_geometry.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_parts.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_tooltip.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// A radius large enough to round a one-value handle into a circle.
const double _kPillRadius = 99;

/// How long after the lift of a drag a change is still drawn at once, so an
/// app that answers late does not make the handles glide.
const Duration _kAfterLift = Duration(milliseconds: 300);

/// How many steps Page Up and Page Down move.
const int _kPageSteps = 10;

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

/// The track's callback for [one] or [range]; null with neither, so a track
/// with no callback takes no input.
@internal
void Function(double? start, double end)? sliderReportOf(
  ValueChanged<double>? one,
  ValueChanged<RangeValues>? range,
) {
  if (range != null) {
    return (start, end) => range(RangeValues(start ?? end, end));
  }
  if (one != null) return (_, end) => one(end);
  return null;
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
/// Each handle is then one Tab stop, the start one first, and ringed while the
/// keyboard moves it. The arrows move it by a step, Page Up and Page Down by
/// ten, and Home and End as far as it may go; only Left and Right swap, on a
/// horizontal track under right-to-left text. A screen reader reads each
/// handle as a slider, with no action on a track that takes no input.
///
/// With [showTooltip], a track that takes input shows one value above the
/// handle that a hover, the focus ring, or a drag came to last, and keeps it
/// while the mouse is on it. A value with no text opens none. Escape closes it
/// until one of the three begins again, a hover only after the mouse has left.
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

  /// Whether a handle in use shows its value in a tooltip.
  final bool showTooltip;
  final ThemeMode? themeMode;

  /// Called with each new value the EndUser picks; null draws the values only.
  /// The handles move when the app passes the values back.
  final void Function(double? start, double end)? onChanged;

  /// Called once after a tap, drag, key, or screen reader action that called
  /// [onChanged], with its last values.
  final void Function(double? start, double end)? onChangeEnd;

  @override
  State<SliderTrack> createState() => _SliderTrackState();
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
  late SliderFractions _from;
  late SliderFractions _to;
  AnimationStyle _motion = AnimationStyle.noAnimation;

  final FocusNode _startFocus = FocusNode(debugLabel: 'SliderTrack.start');
  final FocusNode _endFocus = FocusNode(debugLabel: 'SliderTrack.end');

  /// Keeps the start handle first where it is not first in reading order.
  final FocusTraversalPolicy _traversal = OrderedTraversalPolicy();

  /// What redraws the parts: the glide, and what shows a focus ring.
  late final Listenable _redraws = Listenable.merge([
    _glide,
    _startFocus,
    _endFocus,
    FocusVisibility.instance,
  ]);

  _Drag? _drag;

  final SliderTooltipUse _tooltip = SliderTooltipUse();
  bool _isTooltipSyncQueued = false;

  /// The handle whose tooltip the mouse is on.
  SliderHandle? _tooltipHover;

  /// Runs for [_kAfterLift] from the lift of a drag, until a new pointer, a
  /// key, a screen reader action, or a dropped pointer state ends it sooner.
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

  /// Whether the app and the scale let the EndUser change the values.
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
    // Read first: an answer can take the callbacks away in the same rebuild.
    final justLifted = _afterLift?.isActive ?? false;
    // A new axis disposes of the drag recognizer with no end call.
    if (changesForm || changesAxis || !_canChange) _dropPointer();
    // The resting mouse was measured along the old axis.
    if (changesAxis) _mouse = null;
    // A tooltip that leaves the tree reports no exit of the mouse.
    if (changesForm || !widget.showTooltip) _tooltipHover = null;
    if (target == _to && !changesForm) return;
    _from = _shown();
    _to = target;
    // A dragged handle stays under the pointer.
    final follows = _drag != null || justLifted;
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
    _startFocus.dispose();
    _endFocus.dispose();
    _tooltip.dispose();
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
              animation: _redraws,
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
    final disabled = StratumDisabledScope.of(context);
    final takes = !disabled && _canChange;
    final hovered = takes ? _lit() : null;
    if (widget.showTooltip || _tooltip.isInUse) _queueTooltipSync();
    final rail = WidgetStyle(
      backgroundColor: look.rail,
      borderRadius: BorderRadius.circular(lengths.railRadius),
    );

    Widget tooltipped(SliderHandle which, Widget box) => widget.showTooltip
        ? SliderHandleTooltip(
            controller: _tooltip.controllerOf(which),
            text: _textOf(_shownValue(which)),
            onEscape: _holdTooltipClosed,
            onHover: (isOn) => _setTooltipHover(which, isOn),
            themeMode: widget.themeMode,
            child: box,
          )
        : box;

    Widget handle(SliderHandle which) => _buildSlider(
      context,
      which,
      takes: takes,
      child: tooltipped(
        which,
        SliderHandleBox(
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
          isFocusRinged: _isRinged(which),
          duration: durationOf(_motion),
          curve: curveOf(_motion),
        ),
      ),
    );

    // Its own node, so the sort keys order the two handles alone.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: FocusTraversalGroup(
        policy: _traversal,
        child: SliderParts(
          axis: widget.axis,
          length: widget.length,
          lengths: lengths,
          isRange: isRange,
          isReversed: isReversed,
          fractions: _shown(),
          isStartOnTop: isRange && _isRinged(SliderHandle.start),
          children: [
            ContainerLayout(key: const Key('slider_track.rail'), style: rail),
            ContainerLayout(
              key: const Key('slider_track.fill'),
              style: rail.copyWith(backgroundColor: look.fill),
            ),
            if (isRange) handle(SliderHandle.start),
            handle(SliderHandle.end),
          ],
        ),
      ),
    );
  }

  // MARK: - Keys and Screen Reader

  /// [child] as the slider of [which]: its Tab stop and its semantics node.
  Widget _buildSlider(
    BuildContext context,
    SliderHandle which, {
    required bool takes,
    required Widget child,
  }) {
    final focus = _focusOf(which);
    final order = which == SliderHandle.start ? 0.0 : 1.0;
    final raised = takes ? _nudgedValue(which, 1) : null;
    final lowered = takes ? _nudgedValue(which, -1) : null;
    return Semantics(
      key: ValueKey(which),
      // The web slider input would otherwise take the pointer.
      hitTestBehavior: SemanticsHitTestBehavior.transparent,
      container: true,
      slider: true,
      enabled: !StratumDisabledScope.of(context),
      focusable: takes,
      focused: takes ? focus.hasPrimaryFocus : null,
      onFocus: takes && defaultTargetPlatform != TargetPlatform.iOS
          ? focus.requestFocus
          : null,
      sortKey: OrdinalSortKey(order),
      label: _nameOf(context, which),
      value: _textOf(_shownValue(which)),
      increasedValue: raised == null ? null : _textOf(raised),
      decreasedValue: lowered == null ? null : _textOf(lowered),
      onIncrease: raised == null ? null : () => _nudge(which, 1),
      onDecrease: lowered == null ? null : () => _nudge(which, -1),
      child: FocusTraversalOrder(
        order: NumericFocusOrder(order),
        child: Focus(
          focusNode: focus,
          canRequestFocus: takes,
          skipTraversal: !takes,
          includeSemantics: false,
          onKeyEvent: (_, event) => _handleKey(which, event),
          child: child,
        ),
      ),
    );
  }

  FocusNode _focusOf(SliderHandle which) =>
      which == SliderHandle.start ? _startFocus : _endFocus;

  /// Whether the focus border shows around [which].
  bool _isRinged(SliderHandle which) =>
      _focusOf(which).hasPrimaryFocus &&
      FocusVisibility.instance.showsRing(FocusType.focusedVisible);

  String _textOf(double value) =>
      (widget.valueText ?? widget.scale.textOf)(value);

  /// The name of the slider, followed on a range by the word for [which].
  String _nameOf(BuildContext context, SliderHandle which) {
    if (widget.start == null) return widget.semanticLabel;
    final labels = builtInLabelsOf(context);
    final word = which == SliderHandle.start
        ? widget.startWord ?? labels.sliderMinimumLabel
        : widget.endWord ?? labels.sliderMaximumLabel;
    return '${widget.semanticLabel} $word';
  }

  /// The value [which] is drawn at: the held one, at the nearer end when it is
  /// off the scale, and at the minimum of an unusable one.
  double _shownValue(SliderHandle which) {
    final scale = widget.scale;
    final held = _held().of(which);
    if (!scale.isUsable || held.isNaN || held < scale.min) return scale.min;
    return math.min(held, scale.max);
  }

  /// The values that moving [which] to [moved] gives; null when that does not
  /// take the handle past its shown value in [direction], 1 up or -1 down.
  _Values? _moveOf(SliderHandle which, double moved, int direction) {
    final values = _withMoved(which, moved);
    final travel = values.of(which) - _shownValue(which);
    return travel * direction > 0 ? values : null;
  }

  /// The value of [which] one screen reader action in [direction] away; null
  /// when the action would not move the handle that way.
  double? _nudgedValue(SliderHandle which, int direction) {
    final nudged = widget.scale.nudged(_held().of(which), direction);
    return _moveOf(which, nudged, direction)?.of(which);
  }

  void _nudge(SliderHandle which, int direction) => _pick(
    which,
    widget.scale.nudged(_held().of(which), direction),
    direction,
  );

  /// Takes a key of the slider also when it changes nothing, so the app's
  /// directional focus never leaves it at an end.
  KeyEventResult _handleKey(SliderHandle which, KeyEvent event) {
    if (event is KeyUpEvent || !_canChange) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    final isChord =
        keyboard.isShiftPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed;
    final move = _keyMoveOf(which, event.logicalKey);
    if (isChord || move == null) return KeyEventResult.ignored;
    _pick(which, move.value, move.direction);
    return KeyEventResult.handled;
  }

  /// The value [key] sends [which] to, and the direction it moves it in; null
  /// for a key the slider leaves alone.
  ({double value, int direction})? _keyMoveOf(
    SliderHandle which,
    LogicalKeyboardKey key,
  ) {
    final scale = widget.scale;
    final held = _held().of(which);
    final isMirrored =
        _isHorizontal && Directionality.of(context) == TextDirection.rtl;
    final rightward = isMirrored ? -1 : 1;
    ({double value, int direction}) by(int steps) =>
        (value: scale.moved(held, steps), direction: steps.sign);
    if (key == LogicalKeyboardKey.arrowUp) return by(1);
    if (key == LogicalKeyboardKey.arrowDown) return by(-1);
    if (key == LogicalKeyboardKey.arrowRight) return by(rightward);
    if (key == LogicalKeyboardKey.arrowLeft) return by(-rightward);
    if (key == LogicalKeyboardKey.pageUp) return by(_kPageSteps);
    if (key == LogicalKeyboardKey.pageDown) return by(-_kPageSteps);
    if (key == LogicalKeyboardKey.home) {
      return (value: scale.min, direction: -1);
    }
    if (key == LogicalKeyboardKey.end) return (value: scale.max, direction: 1);
    return null;
  }

  /// Puts [which] at [moved] for a key or a screen reader action, which ends
  /// the time after a drag as a new pointer does. While a drag runs it does
  /// nothing, so the drag ends once with its own value.
  void _pick(SliderHandle which, double moved, int direction) {
    if (_drag != null) return;
    _afterLift?.cancel();
    if (_moveOf(which, moved, direction) case final values?) _run(values);
  }

  /// Runs both callbacks for [values].
  void _run(_Values values) {
    widget.onChanged?.call(values.start, values.end);
    widget.onChangeEnd?.call(values.start, values.end);
  }

  // MARK: - Tooltip

  /// Sets the tooltip after the frame, since an overlay cannot open or close
  /// during a build. Every change of a way in rebuilds the parts.
  void _queueTooltipSync() {
    if (_isTooltipSyncQueued) return;
    _isTooltipSyncQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isTooltipSyncQueued = false;
      if (!mounted) return;
      final ways = _tooltipWays();
      _tooltip.update(
        hover: ways.hover,
        focus: ways.focus,
        drag: ways.drag,
        blank: {
          for (final handle in _handles)
            if (_textOf(_shownValue(handle)).isEmpty) handle,
        },
      );
    });
  }

  List<SliderHandle> get _handles => [
    if (widget.start != null) SliderHandle.start,
    SliderHandle.end,
  ];

  void _setTooltipHover(SliderHandle which, bool isOn) {
    if (!mounted) return;
    final next = isOn ? which : (_tooltipHover == which ? null : _tooltipHover);
    if (next != _tooltipHover) setState(() => _tooltipHover = next);
  }

  /// Escape can itself bring the focus ring up, so the ways are read now.
  void _holdTooltipClosed() {
    final ways = _tooltipWays();
    _tooltip.holdClosed(hover: ways.hover, focus: ways.focus, drag: ways.drag);
  }

  /// The handle each way into the tooltip is on; none while the tooltip is off
  /// or the track takes no input.
  ({SliderHandle? hover, SliderHandle? focus, SliderHandle? drag})
  _tooltipWays() {
    final takes = !StratumDisabledScope.of(context) && _canChange;
    if (!widget.showTooltip || !takes) {
      return (hover: null, focus: null, drag: null);
    }
    // The open tooltip the mouse is on keeps its handle, whichever handle the
    // track below it would light.
    // A tooltip removed at once reports no exit of the mouse, so a closed one
    // is forgotten.
    final held = _tooltipHover;
    if (held != null && !_tooltip.controllerOf(held).isOpen) {
      _tooltipHover = null;
    }
    return (
      hover: _tooltipHover ?? _lit(),
      focus: _handles.where(_isRinged).firstOrNull,
      drag: _drag?.handle,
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
    _focusOf(handle).requestFocus();
    final values = _valuesAt(handle, offset);
    if (values.of(handle) != _held().of(handle)) _run(values);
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
    final isNewHandle = drag.handle == null;
    final handle = drag.handle ??= _nearest(
      drag.down,
      direction: offset - drag.down,
    );
    if (isNewHandle || _pressed != handle) setState(() => _pressed = handle);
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
    if (drag?.handle case final moved? when _canChange) {
      _focusOf(moved).requestFocus();
    }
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
  SliderFractions _target() {
    final end = widget.scale.fractionOf(widget.end);
    final startValue = widget.start;
    if (startValue == null) return SliderFractions(start: 0, end: end);
    final start = widget.scale.fractionOf(startValue);
    return SliderFractions(
      start: math.min(start, end),
      end: math.max(start, end),
    );
  }

  /// The fractions of the current frame of the glide. Both ends move by the
  /// same share, held in 0 to 1 under an overshooting curve, so the handles
  /// never cross or leave the rail.
  SliderFractions _shown() {
    final t = unitRange.transform(curveOf(_motion).transform(_glide.value));
    double between(double from, double to) => from + (to - from) * t;
    return SliderFractions(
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
