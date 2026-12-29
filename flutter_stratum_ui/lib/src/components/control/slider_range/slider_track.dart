import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show SemanticsHitTestBehavior;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show OrdinalSortKey, SemanticsProperties;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf, unitRange;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_fractions.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_track_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_geometry.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_parts.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_drag_scope.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_handle_scope.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// How long after the lift of a drag a change is still drawn at once, so an
/// app that answers late does not make the handles glide.
const Duration _kAfterLift = Duration(milliseconds: 300);

/// How many steps Page Up and Page Down move.
const int _kPageSteps = 10;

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

/// The one mechanism every slider draws: a rail, its fill, and one handle, or
/// two on a range.
///
/// It draws the values it is given and keeps none of its own: a value outside
/// the [scale] draws at the nearer end, and every value on an unusable scale
/// at the minimum. A [start] above [end] draws the lower of the two as the
/// start. A new value or scale glides the handles there over the theme's
/// `fast` level, and jumps when motion is reduced or a [TrackHandleScope] says
/// so.
///
/// While [onChanged] is set, the [scale] is usable, and nothing above disables
/// it, the whole track takes a tap and a drag along the [axis], also in the
/// platform's minimum target around the box, and across the axis as far as
/// a larger handle, through the `HitOnlyRegion` the track needs above it. A
/// swipe across the axis stays with the page, and so does every trackpad
/// scroll.
///
/// Each handle is then one Tab stop, the start one first, and ringed while the
/// keyboard moves it. The arrows move it by a step, Page Up and Page Down by
/// ten, and Home and End as far as it may go; only Left and Right swap, on a
/// horizontal track under right-to-left text. A screen reader reads each
/// handle as a slider, with no action on a track that takes no input.
///
/// With [keyStep], a key or a screen reader action moves by it, clamped to the
/// scale and never snapped to its stops, while the pointer keeps to them.
///
/// With [showHandleOnlyInUse], the handles stay invisible until the mouse, the
/// focus ring, or a drag is on the track.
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
    this.keyStep,
    this.valueText,
    this.semanticValueText,
    this.showTooltip = false,
    this.showHandleOnlyInUse = false,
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
  /// parent fixes, and takes the length of [lengths] elsewhere.
  final double? length;

  /// The name a screen reader reads.
  final String semanticLabel;

  /// The word a screen reader adds to the start handle of a range.
  final String? startWord;

  /// The word a screen reader adds to the end handle of a range.
  final String? endWord;

  /// The move of one arrow key or screen reader action; null keeps the steps
  /// of the [scale].
  final double? keyStep;

  /// The text of a value; null takes the text of the [scale].
  final String Function(double value)? valueText;

  /// The text a screen reader gets in place of [valueText].
  final String Function(double value)? semanticValueText;

  /// Whether a handle in use shows its value in a tooltip.
  final bool showTooltip;

  /// Whether the handles are invisible while the track is not in use.
  final bool showHandleOnlyInUse;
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

/// A drag in progress: where it was pressed, the track it is read against, the
/// handle it moves once that is known, and the last values it reported.
final class _Drag {
  new(this.down, {required this.length, required this.grip});

  /// The offset of the press along the axis.
  final double down;

  /// The length of the track at the press. The recognizer keeps the track's
  /// place from then, and a text that follows the value can change both.
  final double length;

  /// How far the pointer stays off the middle of the handle.
  final double grip;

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

/// A drag in every direction. It wins at the slop of a drag along one axis,
/// not the longer one of a pan, or a drag of the page's would win first.
class _AnyDrag extends PanGestureRecognizer with _FirstPointerOnly {
  /// Takes each later finger of a drag and moves nothing by it, so that what
  /// lies around the track gets none of them.
  final _later = EagerGestureRecognizer();

  /// Hears the drag start and end; see [TrackDragScope.onDrag].
  void Function(Object track, {required bool isOn})? onDrag;
  bool _isDragging = false;

  void _setDragging(bool value) {
    if (value == _isDragging) return;
    _isDragging = value;
    onDrag?.call(this, isOn: value);
  }

  @override
  void acceptGesture(int pointer) {
    super.acceptGesture(pointer);
    _setDragging(pointer == _first);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    super.didStopTrackingLastPointer(pointer);
    _setDragging(false);
  }

  @override
  void handleNonAllowedPointer(PointerDownEvent event) {
    if (_first != null) _later.addPointer(event);
  }

  @override
  void dispose() {
    _setDragging(false);
    _later.dispose();
    super.dispose();
  }

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) =>
      globalDistanceMoved.abs() >
      computeHitSlop(pointerDeviceKind, gestureSettings);
}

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

  /// Whether a new value glides; see [TrackHandleScope.glides].
  bool _glides = true;
  bool _keepsGrip = false;

  /// The spoken text of each value asked for since the widget or what it
  /// depends on last changed, so a glide words no value twice.
  final Map<double, String> _spoken = {};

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

  /// The length of the track as the pointer of a tap or a drag came down.
  late double _pressedLength;

  /// How far off the middle of the handle it came down; null beside the handle
  /// and with no [TrackHandleScope.keepsGrip].
  double? _grip;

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
    // An app words a value in its language, which a track of one handle would
    // not otherwise depend on.
    Localizations.maybeLocaleOf(context);
    _spoken.clear();
    _motion = context.reducesMotion
        ? AnimationStyle.noAnimation
        : context.theme.animation.fast;
    final scope = TrackHandleScope.maybeOf(context);
    _glides = scope?.glides ?? true;
    _keepsGrip = scope?.keepsGrip ?? false;
    if (!_glides || durationOf(_motion) == Duration.zero) _glide.value = 1;
    // The pointer block above hides the release and the exit.
    if (StratumDisabledScope.of(context)) _dropPointer();
  }

  @override
  void didUpdateWidget(SliderTrack oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Also with the same callback, which can read what the app has changed.
    _spoken.clear();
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
    final jumps = !_glides || _drag != null || justLifted;
    final duration = jumps ? Duration.zero : durationOf(_motion);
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
      minSize: _reach,
      hitOnly: true,
      child: MouseRegion(
        cursor: disabled
            ? SystemMouseCursors.forbidden
            : takes
            ? WidgetStateMouseCursor.adaptiveClickable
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
            gestures: takes
                ? _gestures()
                : TrackDragScope.maybeOf(context) != null
                ? _claim()
                : const {},
            child: AnimatedBuilder(
              animation: _redraws,
              builder: (context, _) => _buildParts(context),
            ),
          ),
        ),
      ),
    );
  }

  /// The least size a press takes: the platform's, and across the axis no
  /// less than the handle as drawn.
  Size get _reach {
    final least = TapTargetSize.currentMinimum;
    final handle = widget.lengths.handle;
    return _isHorizontal
        ? Size(least.width, math.max(least.height, handle))
        : Size(math.max(least.width, handle), least.height);
  }

  Widget _buildParts(BuildContext context) {
    final lengths = widget.lengths;
    final look = widget.look;
    final isRange = widget.start != null;
    final isReversed = _isReversed;
    final disabled = StratumDisabledScope.of(context);
    final takes = !disabled && _canChange;
    final hovered = takes ? _lit() : null;
    final showsHandles = !widget.showHandleOnlyInUse || _isInUse(hovered);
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

    // Invisible, not removed: it holds the Tab stop, the semantics node, and
    // the tooltip's anchor.
    Widget hideable(Widget box) => widget.showHandleOnlyInUse
        ? AnimatedOpacity(
            opacity: showsHandles ? 1 : 0,
            duration: durationOf(_motion),
            curve: curveOf(_motion),
            child: box,
          )
        : box;

    Widget handle(SliderHandle which) => _buildSlider(
      context,
      which,
      takes: takes,
      child: tooltipped(
        which,
        hideable(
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
                : BorderRadius.circular(lengths.handleRadius),
            isFocusRinged: _isRinged(which),
            duration: durationOf(_motion),
            curve: curveOf(_motion),
          ),
        ),
      ),
    );

    final touchAcross = widget.axis == Axis.horizontal
        ? _reach.height
        : _reach.width;

    // Its own node, so the sort keys order the two handles alone.
    return SliderTrackNode(
      axis: widget.axis,
      lengths: lengths,
      touchAcross: touchAcross,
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
          touchAcross: touchAcross,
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
    return SliderHandleNode(
      key: ValueKey(which),
      properties: SemanticsProperties(
        // The web slider input would otherwise take the pointer.
        hitTestBehavior: SemanticsHitTestBehavior.transparent,
        slider: true,
        enabled: !StratumDisabledScope.of(context),
        focused: takes ? focus.hasPrimaryFocus : null,
        onFocus: takes && defaultTargetPlatform != TargetPlatform.iOS
            ? focus.requestFocus
            : null,
        sortKey: OrdinalSortKey(order),
        label: _nameOf(context, which),
        value: _spokenOf(_shownValue(which)),
        increasedValue: raised == null ? null : _spokenOf(raised),
        decreasedValue: lowered == null ? null : _spokenOf(lowered),
        onIncrease: raised == null ? null : () => _nudge(which, 1),
        onDecrease: lowered == null ? null : () => _nudge(which, -1),
      ),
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

  /// Whether the mouse, the focus ring, or a drag is on the track, the mouse
  /// on an open tooltip of it included.
  bool _isInUse(SliderHandle? hovered) {
    final onTooltip = _tooltipHover;
    return hovered != null ||
        _drag != null ||
        _handles.any(_isRinged) ||
        (onTooltip != null && _tooltip.controllerOf(onTooltip).isOpen);
  }

  String _textOf(double value) =>
      (widget.valueText ?? widget.scale.textOf)(value);

  String _spokenOf(double value) =>
      _spoken.putIfAbsent(value, () => _wordsOf(value));

  /// The text a screen reader gets: its own, else that of [_textOf], else the
  /// scale's, since a slider with an action must have a value.
  String _wordsOf(double value) {
    final spoken = widget.semanticValueText?.call(value) ?? '';
    if (spoken.isNotEmpty) return spoken;
    final text = _textOf(value);
    return text.isEmpty ? widget.scale.textOf(value) : text;
  }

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

  /// The key step of the track; null also for one that cannot move a handle,
  /// which a release build lets through.
  double? get _keyStep {
    final keyStep = widget.keyStep;
    return keyStep != null && keyStep.isFinite && keyStep > 0 ? keyStep : null;
  }

  /// The value [steps] keys send [which] to.
  double _keyed(SliderHandle which, int steps) {
    final scale = widget.scale;
    final keyStep = _keyStep;
    if (keyStep == null) return scale.moved(_held().of(which), steps);
    // A scale that starts at the value and steps by the key step, so the move
    // rounds as a stop does and ten steps of 0.1 are 1. A move down is the
    // same move up with every number negated.
    final sign = steps.sign;
    final from = sign * _shownValue(which);
    final ahead = SliderScale(
      min: from,
      max: sign > 0 ? scale.max : -scale.min,
      step: keyStep,
    ).moved(from, steps.abs());
    // Adding 0 turns -0.0 into 0.0.
    return sign * ahead + 0;
  }

  /// The value one screen reader action in [direction] sends [which] to.
  double _actionTarget(SliderHandle which, int direction) => _keyStep == null
      ? widget.scale.nudged(_held().of(which), direction)
      : _keyed(which, direction);

  /// The values that moving [which] to [moved] by a key or a screen reader
  /// gives; null when that does not take the handle past its shown value in
  /// [direction], 1 up or -1 down.
  _Values? _moveOf(SliderHandle which, double moved, int direction) {
    final values = _withMoved(which, moved, snaps: _keyStep == null);
    final travel = values.of(which) - _shownValue(which);
    return travel * direction > 0 ? values : null;
  }

  /// The value of [which] one screen reader action in [direction] away; null
  /// when the action would not move the handle that way.
  double? _nudgedValue(SliderHandle which, int direction) {
    final target = _actionTarget(which, direction);
    return _moveOf(which, target, direction)?.of(which);
  }

  void _nudge(SliderHandle which, int direction) =>
      _pick(which, _actionTarget(which, direction), direction);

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
    final isMirrored =
        _isHorizontal && Directionality.of(context) == TextDirection.rtl;
    final rightward = isMirrored ? -1 : 1;
    ({double value, int direction}) by(int steps) =>
        (value: _keyed(which, steps), direction: steps.sign);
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
    // The removed tooltip reports no exit of the mouse, and closing it
    // rebuilds nothing.
    setState(() => _tooltipHover = null);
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

  /// A drag that reports nothing, for a track with no input in a
  /// [TrackDragScope]: it still keeps the drags that start on it.
  Map<Type, GestureRecognizerFactory> _claim() {
    final settings = MediaQuery.maybeGestureSettingsOf(context);
    return {
      _AnyDrag: GestureRecognizerFactoryWithHandlers<_AnyDrag>(
        _AnyDrag.new,
        // The recognizer may be the one the track took input with, so each
        // callback is set. A drag with none takes no pointer.
        (drag) => drag
          ..onDrag = TrackDragScope.maybeOf(context)?.onDrag
          ..supportedDevices = _dragDevices
          ..gestureSettings = settings
          ..onDown = null
          ..onStart = (_) {}
          ..onUpdate = null
          ..onEnd = null
          ..onCancel = null,
      ),
    };
  }

  /// One tap and one drag along the axis, so a swipe across it is the page's,
  /// but in a [TrackDragScope].
  Map<Type, GestureRecognizerFactory> _gestures() {
    final settings = MediaQuery.maybeGestureSettingsOf(context);
    void setUp(DragGestureRecognizer drag) => drag
      ..supportedDevices = _dragDevices
      // The handle nearest the press is the one that moves.
      ..dragStartBehavior = DragStartBehavior.down
      ..gestureSettings = settings
      ..onDown = _handleDragDown
      ..onStart = _handleDragStart
      ..onUpdate = _handleDragUpdate
      ..onEnd = _handleDragEnd
      // A cancel before the drag won, so nothing was reported.
      ..onCancel = null;

    final scope = TrackDragScope.maybeOf(context);
    return {
      TapGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
            TapGestureRecognizer.new,
            (tap) => tap
              ..gestureSettings = settings
              ..onTapUp = _handleTapUp,
          ),
      if (scope != null)
        _AnyDrag: GestureRecognizerFactoryWithHandlers<_AnyDrag>(
          _AnyDrag.new,
          (drag) => setUp(drag..onDrag = scope.onDrag),
        )
      else if (_isHorizontal)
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

  /// The values that putting [handle] at [offset] of a track of [length]
  /// gives: the other one stays, and [handle] stops against it.
  _Values _valuesAt(
    SliderHandle handle,
    double offset, {
    required double length,
  }) {
    final scale = widget.scale;
    final fraction = _geometry(length).fractionAt(offset, handle);
    return _withMoved(handle, scale.valueAt(fraction));
  }

  /// The values the app holds with [handle] moved to [moved], on the scale of
  /// now: each at a stop when [snaps], else only clamped.
  _Values _withMoved(SliderHandle handle, double moved, {bool snaps = true}) {
    final scale = widget.scale;
    double within(double value, double low, double high) =>
        snaps ? scale.valueWithin(value, low, high) : value.clamp(low, high);
    final held = _held();
    final start = held.start;
    if (start == null) {
      return _Values(end: within(moved, scale.min, scale.max));
    }
    if (handle == SliderHandle.start) {
      final end = within(held.end, scale.min, scale.max);
      return _Values(start: within(moved, scale.min, end), end: end);
    }
    final low = within(start, scale.min, scale.max);
    return _Values(start: low, end: within(moved, low, scale.max));
  }

  void _handleTapUp(TapUpDetails details) {
    // A second finger's tap during a drag moves nothing.
    if (_drag != null) return;
    final offset = _along(details.localPosition);
    final handle = _nearest(offset, length: _pressedLength);
    _focusOf(handle).requestFocus();
    if (_grip != null) return;
    final values = _valuesAt(handle, offset, length: _pressedLength);
    if (values.of(handle) != _held().of(handle)) _run(values);
  }

  // Comes with the press, before the app can rebuild in answer to it. The tap
  // takes the same pointers, so it reads this length too.
  void _handleDragDown(DragDownDetails details) {
    _pressedLength = _length;
    _grip = _keepsGrip ? _gripAt(_along(details.localPosition)) : null;
  }

  /// How far [offset] lies off the middle of the handle it is on; null beside
  /// the handles.
  double? _gripAt(double offset) {
    final geometry = _geometry(_pressedLength);
    final handle = _nearest(offset, length: _pressedLength);
    final fraction = handle == SliderHandle.start ? _to.start : _to.end;
    final grip = offset - geometry.centerOf(fraction, handle);
    return grip.abs() <= geometry.handleExtent / 2 ? grip : null;
  }

  void _handleDragStart(DragStartDetails details) {
    _glide.value = 1;
    _drag = _Drag(
      _along(details.localPosition),
      length: _pressedLength,
      grip: _grip ?? 0,
    );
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
      length: drag.length,
      direction: offset - drag.down,
    );
    if (isNewHandle || _pressed != handle) setState(() => _pressed = handle);
    final values = _valuesAt(handle, offset - drag.grip, length: drag.length);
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
