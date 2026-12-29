import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/animations/shared_element/click_watch.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar_press_scope.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';

/// The app-wide style under [StratumScrollbar] in componentPartDefaults, then
/// [customStyle], field by field.
StratumScrollbarStyle _styleOf(
  BuildContext context, [
  StratumScrollbarStyle? customStyle,
]) =>
    (StratumComponentDefaults.partsOf<StratumScrollbarStyle>(
              context,
              StratumScrollbar,
            ) ??
            const StratumScrollbarStyle())
        .merge(customStyle);

/// The look a bar at [context] draws: its own [look], then its
/// [customStyle]'s, then the app-wide one, then custom.
///
/// Internal: `utility.dart` hides it.
StratumScrollbarLook scrollbarLookOf(
  BuildContext context, {
  StratumScrollbarLook? look,
  StratumScrollbarStyle? customStyle,
}) =>
    look ?? _styleOf(context, customStyle).look ?? StratumScrollbarLook.custom;

/// [padding] with room for a bar in the app-wide look beside the content: at
/// the end of a vertical [axis] and the bottom of a horizontal one.
///
/// A custom bar takes no room of its own: it draws over [padding] as given.
///
/// Internal: `utility.dart` hides it.
EdgeInsetsDirectional clearOfScrollbar(
  BuildContext context,
  EdgeInsetsDirectional padding, {
  Axis axis = Axis.vertical,
}) {
  final look = scrollbarLookOf(context);
  if (look == StratumScrollbarLook.custom) return padding;
  final thickness = StratumScrollbarMetrics.of(look).barThickness;
  return switch (axis) {
    Axis.vertical => padding.copyWith(end: math.max(padding.end, thickness)),
    Axis.horizontal => padding.copyWith(
      bottom: math.max(padding.bottom, thickness),
    ),
  };
}

/// [clearOfScrollbar] for a scroll view along [axis] at [context] where
/// [behavior] builds it a scrollbar, else [padding] as given.
///
/// Internal: `utility.dart` hides it.
EdgeInsetsDirectional clearOfBuiltScrollbar(
  BuildContext context,
  EdgeInsetsDirectional padding,
  ScrollBehavior behavior, {
  Axis axis = Axis.vertical,
}) {
  final cleared = clearOfScrollbar(context, padding, axis: axis);
  if (cleared == padding) return padding;
  return buildsScrollbar(context, behavior, axis: axis) ? cleared : padding;
}

/// Whether [behavior] builds a scrollbar over a scroll view along [axis] at
/// [context].
///
/// Internal: `utility.dart` hides it.
bool buildsScrollbar(
  BuildContext context,
  ScrollBehavior behavior, {
  Axis axis = Axis.vertical,
}) {
  final controller = ScrollController();
  const probe = SizedBox.shrink();
  final built = behavior.buildScrollbar(context, probe, switch (axis) {
    Axis.vertical => ScrollableDetails.vertical(controller: controller),
    Axis.horizontal => ScrollableDetails.horizontal(controller: controller),
  });
  controller.dispose();
  return !identical(built, probe);
}

/// The bar style of a disabled field, which paints no part. The look is pinned
/// because it, not these colors, paints the Windows arrows and the macOS edge.
///
/// Internal: `utility.dart` hides it.
const disabledScrollbarStyle = StratumScrollbarStyle(
  look: StratumScrollbarLook.custom,
  thumbColor: Color(0x00000000),
  trackColor: Color(0x00000000),
);

/// Draws a scrollbar over the scroll view it wraps, in one of three looks.
///
/// By default the thumb and track show while the content scrolls and fade out
/// after it rests; set `visibility` to `always` in `customStyle` to keep the
/// thumb in view while the content overflows. A mouse over the bar's edge
/// reveals it. Under the pointer or a drag the thumb grows stronger (darker
/// in light mode, lighter in dark), and thickens except in the Windows look.
/// Pressing the track scrolls one viewport; the Windows look adds an arrow
/// button at each end. Pass the scroll view's own [controller]; its axis
/// picks the bar's axis. `customWidth` sets the bar's thickness and
/// `customHeight` its length along the scroll axis.
///
/// ## Use when
///
/// - A sidebar, modal, code block, or log viewer has a fixed size and its
///   content overflows
/// - Dense content, such as a data table or terminal output, needs a handle
///   the user can find at once; set `visibility` to `always`
///
/// ## Don't use when
///
/// - The whole page scrolls, or a virtualized list draws its own handle
/// - The user sets a value on a range; use a slider instead
///
/// ## Accessibility
///
/// - Takes no focus and adds no screen reader node; the arrow keys, Page Up,
///   Page Down, Home, and End scroll through the package scroll view it wraps,
///   not through the bar, and a plain Flutter scroll view handles only the
///   keys its own shortcuts map
/// - Pressing the track scrolls one viewport and a Windows arrow button
///   scrolls one step and repeats while held (on a page view, one page and no
///   repeat), so dragging is never required
/// - At rest the clipped edge is the cue that content overflows in on-scroll
///   mode, and the thumb is the cue in always mode
/// - Keeps its fades and the wait when motion is reduced; only the hover and
///   drag change in thickness jumps
class StratumScrollbar extends StratumStatefulWidget {
  const new({
    super.key,
    required this.child,
    this.controller,
    this.look,
    super.customWidth,
    super.customHeight,
    this.customStyle,
  });

  /// The scroll view the bar draws over.
  final Widget child;

  /// The controller of [child]'s scroll view; null reads the primary one, and
  /// the bar draws only while that one is attached to [child]'s scroll view.
  final ScrollController? controller;

  /// Which Figma variant the bar draws; null takes `customStyle.look`, then
  /// the app-wide look, then custom, and never the running platform's.
  final StratumScrollbarLook? look;

  /// Replaces the app-wide look, visibility, thumb color, track fill, or thumb
  /// radius for this bar.
  final StratumScrollbarStyle? customStyle;

  /// False: the bar is decorative, so a screen reader reads the scroll view
  /// alone.
  @override
  bool get contributesSemantics => false;

  @override
  State<StratumScrollbar> createState() => _StratumScrollbarState();
}

class _StratumScrollbarState extends State<StratumScrollbar>
    with SingleTickerProviderStateMixin {
  /// How long an on-scroll bar stays shown after the scroll stops.
  static const _hideDelay = Duration(milliseconds: 1200);

  /// The least length of the thumb along the scroll axis, in logical px.
  static const _minThumbLength = 18.0;

  /// 0 hidden, 1 shown; an always bar holds 1.
  late final AnimationController _shown;

  /// Whether [_shown] is at 0, so the arrow buttons let a press through.
  bool _hidden = true;

  Timer? _hideTimer;

  /// Whether the pointer is over the strip or the thumb is being dragged.
  bool _barHeld = false;

  /// Whether a mouse is over a Windows arrow button.
  bool _arrowHeld = false;

  /// The mode in force; null until the first resolve.
  StratumScrollbarVisibility? _mode;

  /// The position of the scroll view the bar wraps; null until its first
  /// metrics arrive.
  ScrollPosition? _position;

  /// The scroll view's axis direction; null until its first metrics arrive.
  AxisDirection? _axisDirection;

  /// The scroll view's viewport length along its axis.
  double _viewportExtent = 0;

  /// Whether the content overflows the viewport.
  bool _overflows = false;

  @override
  void initState() {
    super.initState();
    _shown = AnimationController(
      vsync: this,
      animationBehavior: AnimationBehavior.preserve,
    )..addListener(_onShownChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveMode();
  }

  @override
  void didUpdateWidget(StratumScrollbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _resolveMode();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _shown.dispose();
    super.dispose();
  }

  void _onShownChanged() {
    final hidden = _shown.value == 0;
    if (hidden != _hidden) setState(() => _hidden = hidden);
  }

  /// Follows [StratumScrollbarStyle.visibility]; a bar with none runs
  /// on-scroll.
  void _resolveMode() {
    final mode =
        _styleOf(context, widget.customStyle).visibility ??
        StratumScrollbarVisibility.onScroll;
    final previous = _mode;
    if (mode == previous) return;
    _mode = mode;
    _hideTimer?.cancel();
    switch (mode) {
      case StratumScrollbarVisibility.always:
        _shown.value = 1;
      case StratumScrollbarVisibility.onScroll:
        if (previous == null) {
          _shown.value = 0;
        } else {
          _scheduleHide();
        }
    }
  }

  /// Fades out in reverse, so a fade-out in flight reads `reverse` and the
  /// next show restarts it instead of being dropped.
  void _fadeOut(AnimationStyle motion) => _shown.animateBack(
    0,
    duration: motion.duration ?? Duration.zero,
    curve: motion.curve ?? Curves.easeInOutSine,
  );

  void _show() {
    _hideTimer?.cancel();
    if (_shown.isCompleted || _shown.status == AnimationStatus.forward) return;
    final motion = widget.resolveTheme(context).animation.fast;
    _shown.animateTo(
      1,
      duration: motion.duration ?? Duration.zero,
      curve: motion.curve ?? Curves.easeInOutSine,
    );
  }

  /// Whether anything keeps the bar shown: the pointer on the strip or an
  /// arrow button, or a thumb drag.
  bool get _held => _barHeld || _arrowHeld;

  void _onHeldChanged(bool held) {
    _barHeld = held;
    _syncHold();
  }

  void _onArrowHeldChanged(bool held) {
    _arrowHeld = held;
    _syncHold();
  }

  void _syncHold() {
    if (_held) {
      _show();
    } else {
      _scheduleHide();
    }
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    if (_mode != StratumScrollbarVisibility.onScroll || _held) return;
    _hideTimer = Timer(
      _hideDelay,
      () => _fadeOut(widget.resolveTheme(context).animation.slow),
    );
  }

  bool _onScroll(ScrollNotification notification) {
    if (!_wraps(notification)) return false;
    switch (notification) {
      case ScrollStartNotification() || ScrollUpdateNotification():
        _show();
      case ScrollEndNotification():
        _scheduleHide();
      default:
    }
    return false;
  }

  /// The look in force.
  StratumScrollbarLook get _look => scrollbarLookOf(
    context,
    look: widget.look,
    customStyle: widget.customStyle,
  );

  bool get _needsMetrics =>
      _look == StratumScrollbarLook.windows || widget.customHeight != null;

  /// Whether the bar has a scroll position of its own to draw: the given
  /// controller always has, and the primary one only while [position], the
  /// scroll view the bar wraps, is the one position it holds.
  bool _draws(ScrollPosition? position) {
    if (widget.controller != null) return true;
    final positions = PrimaryScrollController.maybeOf(context)?.positions;
    return positions != null &&
        positions.length == 1 &&
        positions.single == position;
  }

  ScrollPosition? _positionOf(BuildContext scrollable) =>
      Scrollable.maybeOf(scrollable)?.position;

  /// Whether [notification] comes from the scroll view the bar draws over.
  bool _wraps(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    if (widget.controller != null) return true;
    final scrollable = notification.context;
    return scrollable != null && _draws(_positionOf(scrollable));
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    if (notification.depth != 0) return false;
    final metrics = notification.metrics;
    final position = _positionOf(notification.context);
    final overflows =
        metrics.maxScrollExtent - metrics.minScrollExtent >
        precisionErrorTolerance;
    final redraws = _draws(position) != _draws(_position);
    final replaced = position != _position;
    final changed =
        replaced ||
        metrics.axisDirection != _axisDirection ||
        metrics.viewportDimension != _viewportExtent ||
        overflows != _overflows;
    if (!changed) return false;
    void record() {
      _position = position;
      _axisDirection = metrics.axisDirection;
      _viewportExtent = metrics.viewportDimension;
      _overflows = overflows;
    }

    // Read by the build only for the Windows look and a custom length, but
    // always recorded: a later change of either must find them current.
    if (_needsMetrics || redraws) {
      setState(record);
    } else {
      record();
    }
    // A position that went away mid-scroll sent no end, so no wait is running.
    if (replaced && _shown.value > 0) _scheduleHide();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final draws = _draws(_position);
    final theme = widget.resolveTheme(context);
    // The scrollbar reads no entry of the componentDefaults styles map; one
    // registered under StratumScrollbar is a mistake.
    assert(
      debugCheckNoComponentStyle(
        context,
        StratumScrollbar,
        StratumScrollbarStyle,
      ),
      'unreachable: debugCheckNoComponentStyle either returns true or throws',
    );
    final style = _styleOf(context, widget.customStyle);
    final look = _look;
    final length = widget.customHeight;
    final inset = length == null || _viewportExtent == 0
        ? 0.0
        : math.max(0.0, _viewportExtent - length);
    final trackLength = _viewportExtent - inset;
    final metrics = _fitted(StratumScrollbarMetrics.of(look), trackLength);
    final barThickness = widget.customWidth ?? metrics.barThickness;
    final thumbThickness = math.max(
      1.0,
      barThickness - 2 * metrics.crossPadding,
    );
    final hoverThickness = math.min(
      barThickness,
      thumbThickness + metrics.hoverThumbThickness - metrics.thumbThickness,
    );
    final misc = theme.color.misc;
    // Each look's theme colors; null draws nothing.
    final (:thumb, :track, :border, :arrow) = switch (look) {
      StratumScrollbarLook.custom => (
        thumb: misc.scrollbar,
        track: null,
        border: null,
        arrow: null,
      ),
      StratumScrollbarLook.macOs => (
        thumb: misc.scrollbarMacosThumb,
        track: null,
        border: misc.scrollbarMacosBorder,
        arrow: null,
      ),
      StratumScrollbarLook.windows => (
        thumb: misc.scrollbarWindowsThumb,
        track: misc.scrollbarWindowsTrack,
        border: null,
        arrow: misc.scrollbarWindowsArrow,
      ),
    };
    final trackColor = style.trackColor ?? track;
    final motion = theme.animation.fast;
    final axisDirection = _axisDirection;
    final vertical =
        axisDirection == null ||
        axisDirectionToAxis(axisDirection) == Axis.vertical;
    final scrollView = ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: widget.child,
    );
    final pressScope = ScrollbarPressScope.maybeOf(context);
    final bar = _StratumRawScrollbar(
      controller: widget.controller,
      thumbVisibility: draws,
      notificationPredicate: _wraps,
      fadeDuration: Duration.zero,
      timeToFade: Duration.zero,
      radius: Radius.circular(style.thumbRadius ?? metrics.thumbRadius),
      thickness: thumbThickness,
      minThumbLength: _minThumbLength,
      thumbColor: style.thumbColor ?? thumb,
      trackVisibility: draws && (trackColor != null || border != null),
      trackColor: trackColor ?? const Color(0x00000000),
      // Null would make Flutter paint its own grey edge on a shown track.
      trackBorderColor: border ?? const Color(0x00000000),
      mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.basic),
      mainAxisMargin: metrics.mainPadding + metrics.buttonLength,
      padding: vertical
          ? EdgeInsetsDirectional.only(bottom: inset)
          : EdgeInsetsDirectional.only(end: inset),
      barThickness: barThickness,
      hoverThickness: hoverThickness,
      hoverEmphasis: metrics.hoverEmphasis,
      dragEmphasis: metrics.dragEmphasis,
      strongEnd: theme.themeMode == ThemeMode.dark
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF000000),
      motionDuration: motion.duration ?? Duration.zero,
      motionCurve: motion.curve ?? Curves.easeInOutSine,
      shown: _shown,
      onHeldChanged: _onHeldChanged,
      pageExtent: pressScope?.pageExtent,
      child: pressScope == null ? scrollView : _TrackTap(child: scrollView),
    );
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final arrows =
        draws && arrow != null && _overflows && axisDirection != null;
    // One structure for every look, so a change of look or of overflow never
    // remounts the scroll view.
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: _onMetrics,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: StackLayout(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            bar,
            if (arrows)
              ..._arrowButtons(
                metrics: metrics,
                barThickness: barThickness,
                // A horizontal track lies at the start side of the viewport.
                trackStart: vertical || !isRtl ? 0 : inset,
                trackLength: trackLength,
                fill: trackColor ?? const Color(0x00000000),
                arrowColor: arrow,
                vertical: vertical,
              ),
          ],
        ),
      ),
    );
  }

  /// [metrics] for a track [trackLength] long: on one too short for both arrow
  /// buttons and the least thumb, the buttons split it and leave the thumb no
  /// room, so none draws.
  static StratumScrollbarMetrics _fitted(
    StratumScrollbarMetrics metrics,
    double trackLength,
  ) {
    final isShort = trackLength < 2 * metrics.buttonLength + _minThumbLength;
    return metrics.buttonLength > 0 && trackLength > 0 && isShort
        ? metrics.copyWith(buttonLength: trackLength / 2)
        : metrics;
  }

  /// The two arrow buttons at the ends of the track, each pointing at the
  /// screen edge it sits on whatever the text direction.
  ///
  /// The track is as long as the viewport, which a box with padding around its
  /// scroll view outruns, so both buttons are placed from [trackStart], the
  /// distance from the box's top or left edge.
  List<Widget> _arrowButtons({
    required StratumScrollbarMetrics metrics,
    required double barThickness,
    required double trackStart,
    required double trackLength,
    required Color fill,
    required Color arrowColor,
    required bool vertical,
  }) {
    Widget button(AxisDirection arrow) => _WindowsArrowButton(
      arrow: arrow,
      controller: widget.controller,
      metrics: metrics,
      thickness: barThickness,
      fill: fill,
      arrowColor: arrowColor,
      shown: _shown,
      hidden: _hidden,
      onHoverChanged: _onArrowHeldChanged,
    );
    final trackEnd = trackStart + trackLength;
    return vertical
        ? [
            PositionedDirectional(
              end: 0,
              top: trackStart,
              child: button(AxisDirection.up),
            ),
            PositionedDirectional(
              end: 0,
              top: trackEnd - metrics.buttonLength,
              child: button(AxisDirection.down),
            ),
          ]
        : [
            Positioned(
              left: trackStart,
              bottom: 0,
              child: button(AxisDirection.left),
            ),
            Positioned(
              left: trackEnd - metrics.buttonLength,
              bottom: 0,
              child: button(AxisDirection.right),
            ),
          ];
  }
}

/// A [RawScrollbar] whose thumb strengthens and thickens under the pointer and
/// while dragged, and whose track press pages one whole viewport.
class _StratumRawScrollbar extends RawScrollbar {
  const new({
    required super.child,
    super.controller,
    super.thumbVisibility,
    super.notificationPredicate,
    super.fadeDuration,
    super.timeToFade,
    super.radius,
    super.thickness,
    super.minThumbLength,
    super.thumbColor,
    super.trackVisibility,
    super.trackColor,
    super.trackBorderColor,
    super.mouseCursor,
    super.mainAxisMargin,
    super.padding,
    required this.barThickness,
    required this.hoverThickness,
    required this.hoverEmphasis,
    required this.dragEmphasis,
    required this.strongEnd,
    required this.motionDuration,
    required this.motionCurve,
    required this.shown,
    required this.onHeldChanged,
    this.pageExtent,
  });

  /// See [ScrollbarPressScope.pageExtent]; null outside such a scope.
  final ValueGetter<double>? pageExtent;

  /// The bar's thickness; the thumb's margin shrinks as the thumb grows.
  final double barThickness;

  /// The thumb's thickness while hovered or dragged.
  final double hoverThickness;

  /// How far the thumb color moves toward full contrast while hovered.
  final double hoverEmphasis;

  /// How far the thumb color moves toward full contrast while dragged.
  final double dragEmphasis;

  /// The full-contrast color of the theme's mode, which an opaque thumb moves
  /// toward.
  final Color strongEnd;

  /// The time the thumb takes to change look.
  final Duration motionDuration;

  /// The curve of the thumb's change of look.
  final Curve motionCurve;

  /// How much of the thumb and track shows, 0 to 1.
  final Animation<double> shown;

  /// Called with true when the pointer reaches the strip or a thumb drag
  /// starts, and with false when neither holds.
  final ValueChanged<bool> onHeldChanged;

  @override
  RawScrollbarState<_StratumRawScrollbar> createState() =>
      _StratumRawScrollbarState();
}

class _StratumRawScrollbarState
    extends RawScrollbarState<_StratumRawScrollbar> {
  /// 0 at rest, 1 hovered, 2 dragged.
  late final AnimationController _emphasis;

  double get _target => _dragged
      ? 2
      : _hovered
      ? 1
      : 0;

  bool _hovered = false;
  bool _dragged = false;

  /// Whether a mouse is over the strip, track or thumb.
  bool _onStrip = false;
  bool _reducesMotion = false;

  late final _BarPainter _painter;

  @override
  ScrollbarPainter get scrollbarPainter => _painter;

  /// Puts a [_BarPainter] in place of the painter the SDK makes, the only way
  /// to change where a press counts.
  @override
  set scrollbarPainter(ScrollbarPainter made) {
    _painter = _BarPainter(
      color: made.color,
      fadeoutOpacityAnimation: made.fadeoutOpacityAnimation,
    );
    made.dispose();
  }

  @override
  void initState() {
    super.initState();
    _emphasis = AnimationController(vsync: this, upperBound: 2)
      ..addListener(updateScrollbarPainter);
    widget.shown.addListener(updateScrollbarPainter);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducesMotion = context.reducesMotion;
  }

  @override
  void dispose() {
    widget.shown.removeListener(updateScrollbarPainter);
    _emphasis.dispose();
    super.dispose();
  }

  void _setHold({bool? onStrip, bool? dragged}) {
    final before = _onStrip || _dragged;
    _onStrip = onStrip ?? _onStrip;
    _dragged = dragged ?? _dragged;
    final held = _onStrip || _dragged;
    if (held != before) widget.onHeldChanged(held);
  }

  void _retarget() {
    _emphasis.animateTo(
      _target,
      duration: widget.motionDuration,
      curve: widget.motionCurve,
    );
    // A thickness that jumps does not wait for the first tick.
    updateScrollbarPainter();
  }

  @override
  void updateScrollbarPainter() {
    super.updateScrollbarPainter();
    final value = _emphasis.value;
    final hover = value.clamp(0.0, 1.0);
    final drag = (value - 1).clamp(0.0, 1.0);
    final growth = (_reducesMotion ? _target : value).clamp(0.0, 1.0);
    final thickness =
        widget.thickness! +
        (widget.hoverThickness - widget.thickness!) * growth;
    final emphasis =
        widget.hoverEmphasis * hover +
        (widget.dragEmphasis - widget.hoverEmphasis) * drag;
    final shown = widget.shown.value;
    _painter.takesWholeBox = widget.pageExtent != null;
    scrollbarPainter
      ..thickness = thickness
      ..crossAxisMargin = (widget.barThickness - thickness) / 2
      ..color = _fade(
        _emphasize(widget.thumbColor!, emphasis, widget.strongEnd),
        shown,
      )
      ..trackColor = _fade(scrollbarPainter.trackColor, shown)
      ..trackBorderColor = _fade(scrollbarPainter.trackBorderColor, shown)
      // A hidden bar takes no touch or pen: the painter refuses the pointer, so
      // the scroll view beneath gets it.
      ..ignorePointer = scrollbarPainter.ignorePointer || shown == 0;
  }

  static Color _fade(Color color, double shown) =>
      color.withValues(alpha: color.a * shown);

  /// [rest] moved [amount] of the way to full contrast: a translucent color
  /// gains opacity, an opaque one moves toward [strongEnd].
  static Color _emphasize(Color rest, double amount, Color strongEnd) =>
      rest.a < 1
      ? rest.withValues(alpha: rest.a + (1 - rest.a) * amount)
      : Color.lerp(rest, strongEnd, amount)!;

  @override
  void handleHover(PointerHoverEvent event) {
    super.handleHover(event);
    _setHold(
      onStrip:
          event.kind == PointerDeviceKind.mouse &&
          (widget.shown.value == 0
              ? _onStripAt(event.position)
              : isPointerOverScrollbar(
                  event.position,
                  event.kind,
                  forHover: true,
                )),
    );
    final over = isPointerOverThumb(event.position, event.kind);
    if (over != _hovered) {
      _hovered = over;
      _retarget();
    }
  }

  /// Whether [globalPosition] is on the bar's band while the bar is hidden,
  /// where the painter ignores every pointer and cannot answer.
  bool _onStripAt(Offset globalPosition) {
    final controller =
        widget.controller ?? PrimaryScrollController.maybeOf(context);
    final box = context.findRenderObject() as RenderBox?;
    if (controller == null || controller.positions.length != 1 || box == null) {
      return false;
    }
    final position = controller.position;
    if (position.maxScrollExtent - position.minScrollExtent <=
        precisionErrorTolerance) {
      return false;
    }
    final direction = Directionality.of(context);
    final padding = widget.padding?.resolve(direction) ?? EdgeInsets.zero;
    final track = padding.deflateRect(Offset.zero & box.size);
    final vertical =
        axisDirectionToAxis(position.axisDirection) == Axis.vertical;
    // The painter lays the track along the scroll view's viewport, which a
    // box taller or wider than that viewport (a padded field) outruns.
    final length =
        position.viewportDimension -
        (vertical ? padding.vertical : padding.horizontal);
    final band = vertical
        ? direction == TextDirection.rtl
              ? Rect.fromLTWH(
                  track.left,
                  track.top,
                  widget.barThickness,
                  length,
                )
              : Rect.fromLTWH(
                  track.right - widget.barThickness,
                  track.top,
                  widget.barThickness,
                  length,
                )
        : Rect.fromLTWH(
            track.left,
            track.bottom - widget.barThickness,
            length,
            widget.barThickness,
          );
    return band.contains(box.globalToLocal(globalPosition));
  }

  /// Wraps the scrollbar to end a thumb drag the SDK drops without a word:
  /// content that comes to fit mid-drag disposes the drag recognizer, which
  /// reports neither an end nor a cancel.
  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _endDragWhenContentFits,
        child: super.build(context),
      );

  bool _endDragWhenContentFits(ScrollMetricsNotification notification) {
    final metrics = notification.metrics;
    final fits =
        metrics.maxScrollExtent - metrics.minScrollExtent <=
        precisionErrorTolerance;
    if (notification.depth == 0 && _dragged && fits) _endDrag();
    return false;
  }

  /// A controller swapped mid-drag drops the drag recognizer the same way.
  @override
  void didUpdateWidget(_StratumRawScrollbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_dragged && widget.controller != oldWidget.controller) _endDrag();
  }

  void _endDrag() {
    _setHold(dragged: false);
    _retarget();
  }

  @override
  void handleHoverExit(PointerExitEvent event) {
    super.handleHoverExit(event);
    _setHold(onStrip: false);
    if (_hovered) {
      _hovered = false;
      _retarget();
    }
  }

  @override
  void handleThumbPressStart(Offset localPosition) {
    super.handleThumbPressStart(localPosition);
    _setHold(dragged: true);
    _retarget();
  }

  @override
  void handleThumbPressEnd(Offset localPosition, Velocity velocity) {
    super.handleThumbPressEnd(localPosition, velocity);
    _endDrag();
  }

  @override
  // ignore: must_call_super, the SDK pages 80% of a viewport, not one.
  void handleTrackTapDown(TapDownDetails details) {
    // A [_TrackTap] pages on the lift instead.
    if (widget.pageExtent == null) pageToward(details.localPosition);
  }

  /// Whether a press at [global] belongs to the track, off the thumb.
  bool isOnTrack(Offset global, PointerDeviceKind kind) =>
      isPointerOverTrack(global, kind);

  /// Scrolls one page from the thumb toward [local], a point of the bar's box.
  void pageToward(Offset local) {
    final controller =
        widget.controller ?? PrimaryScrollController.maybeOf(context);
    if (controller == null || !controller.hasClients) return;
    final position = controller.position;
    if (!position.physics.shouldAcceptUserOffset(position)) return;
    final along = axisDirectionToAxis(position.axisDirection) == Axis.vertical
        ? local.dy
        : local.dx;
    final extent = position.maxScrollExtent - position.minScrollExtent;
    final tapped =
        scrollbarPainter.getTrackToScroll(along - widget.mainAxisMargin) /
        extent;
    final reversed = axisDirectionIsReversed(position.axisDirection);
    final past = (position.pixels - position.minScrollExtent) / extent;
    final towardEnd = tapped > (reversed ? 1 - past : past);
    final sign = towardEnd != reversed ? 1 : -1;
    final page = widget.pageExtent?.call() ?? position.viewportDimension;
    position.moveTo(
      (position.pixels + sign * page).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
      duration: _reducesMotion ? Duration.zero : widget.motionDuration,
      curve: widget.motionCurve,
    );
  }
}

/// The SDK's scrollbar painter, which can take a press across its whole box.
class _BarPainter extends ScrollbarPainter {
  new({required super.color, required super.fadeoutOpacityAnimation});

  /// Whether a press beside the vertical bar, inside the box, counts as one on
  /// the bar at the same height.
  bool takesWholeBox = false;

  Size _box = Size.zero;

  @override
  void paint(Canvas canvas, Size size) {
    _box = size;
    super.paint(canvas, size);
  }

  /// A hit here would keep the press from the [_TrackTap] inside the bar.
  @override
  bool? hitTest(Offset? position) =>
      takesWholeBox ? false : super.hitTest(position);

  Offset _onBar(Offset position) {
    if (!takesWholeBox || !(Offset.zero & _box).contains(position)) {
      return position;
    }
    final center = crossAxisMargin + thickness / 2;
    return Offset(
      textDirection == TextDirection.rtl ? center : _box.width - center,
      position.dy,
    );
  }

  @override
  bool hitTestInteractive(
    Offset position,
    PointerDeviceKind kind, {
    bool forHover = false,
  }) => super.hitTestInteractive(_onBar(position), kind, forHover: forHover);

  @override
  bool hitTestOnlyThumbInteractive(Offset position, PointerDeviceKind kind) =>
      super.hitTestOnlyThumbInteractive(_onBar(position), kind);
}

/// Pages by a tap on the track around it, once the pointer lifts. It sits
/// inside the bar, so it wins a plain tap before any recognizer outside.
class _TrackTap extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    _StratumRawScrollbarState? bar() =>
        context.findAncestorStateOfType<_StratumRawScrollbarState>();
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: {
        _TrackTapRecognizer:
            GestureRecognizerFactoryWithHandlers<_TrackTapRecognizer>(
              () => _TrackTapRecognizer(
                isOnTrack: (event) =>
                    bar()?.isOnTrack(event.position, event.kind) ?? false,
              ),
              (recognizer) =>
                  recognizer.onTapUp = (details) =>
                      bar()?.pageToward(details.localPosition),
            ),
      },
      child: child,
    );
  }
}

class _TrackTapRecognizer extends TapGestureRecognizer {
  new({required this.isOnTrack});

  final bool Function(PointerDownEvent event) isOnTrack;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      isOnTrack(event) && super.isPointerAllowed(event);
}

/// An arrow button of the Windows look: one press scrolls a step toward the
/// arrow and holding repeats it until release. On a page view it turns one
/// page and does not repeat.
class _WindowsArrowButton extends StatefulWidget {
  const new({
    required this.arrow,
    required this.controller,
    required this.metrics,
    required this.thickness,
    required this.fill,
    required this.arrowColor,
    required this.shown,
    required this.hidden,
    required this.onHoverChanged,
  });

  /// The screen edge the arrow points at, whatever the text direction.
  final AxisDirection arrow;

  final ScrollController? controller;
  final StratumScrollbarMetrics metrics;

  /// The button's size across the scroll axis.
  final double thickness;

  /// The button's background.
  final Color fill;

  /// The arrow glyph's color.
  final Color arrowColor;

  /// How much of the button shows, 0 to 1.
  final Animation<double> shown;

  /// Whether the button is hidden, so a press passes through to the content
  /// beneath.
  final bool hidden;

  /// Called with true when a mouse enters the button, and with false when it
  /// leaves or the button goes away under it.
  final ValueChanged<bool> onHoverChanged;

  @override
  State<_WindowsArrowButton> createState() => _WindowsArrowButtonState();
}

class _WindowsArrowButtonState extends State<_WindowsArrowButton> {
  Timer? _repeat;
  bool _hovered = false;

  void _setHovered(bool hovered) {
    if (hovered == _hovered) return;
    _hovered = hovered;
    widget.onHoverChanged(hovered);
  }

  /// Steps toward the arrow; false on a page position, where holding must
  /// not repeat.
  bool _step() {
    final controller =
        widget.controller ?? PrimaryScrollController.maybeOf(context);
    if (controller == null || !controller.hasClients) return true;
    final position = controller.position;
    if (!position.physics.shouldAcceptUserOffset(position)) return true;
    final sign = widget.arrow == position.axisDirection ? 1 : -1;
    final step = position is PageMetrics
        ? position.viewportDimension *
              (position as PageMetrics).viewportFraction
        : widget.metrics.arrowStep;
    position.jumpTo(
      (position.pixels + sign * step).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    return position is! PageMetrics;
  }

  void _press() {
    _release();
    if (!_step()) return;
    _repeat = Timer(widget.metrics.arrowRepeatDelay, () {
      _step();
      _repeat = Timer.periodic(
        widget.metrics.arrowRepeatInterval,
        (_) => _step(),
      );
    });
  }

  void _release() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _release();
    _setHovered(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vertical = axisDirectionToAxis(widget.arrow) == Axis.vertical;
    final length = widget.metrics.buttonLength;
    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      hitTestBehavior: HitTestBehavior.translucent,
      onEnter: (event) => _setHovered(event.kind == PointerDeviceKind.mouse),
      onExit: (_) => _setHovered(false),
      child: IgnorePointer(
        ignoring: widget.hidden,
        child: ClickSurface(
          takesDrags: true,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (_) => _press(),
            onPointerUp: (_) => _release(),
            onPointerCancel: (_) => _release(),
            child: CustomPaint(
              size: vertical
                  ? Size(widget.thickness, length)
                  : Size(length, widget.thickness),
              painter: _ArrowPainter(
                arrow: widget.arrow,
                fill: widget.fill,
                color: widget.arrowColor,
                width: widget.metrics.arrowWidth,
                height: widget.metrics.arrowHeight,
                shown: widget.shown,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints a button's background and its triangle, centered.
class _ArrowPainter extends CustomPainter {
  const new({
    required this.arrow,
    required this.fill,
    required this.color,
    required this.width,
    required this.height,
    required this.shown,
  }) : super(repaint: shown);

  final AxisDirection arrow;
  final Color fill;
  final Color color;

  /// The triangle's size across its direction.
  final double width;

  /// The triangle's size along its direction.
  final double height;

  /// How much of the button shows, 0 to 1; scales both colors' alpha.
  final Animation<double> shown;

  Color _faded(Color base) => base.withValues(alpha: base.a * shown.value);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _faded(fill));
    final c = size.center(Offset.zero);
    final halfWidth = width / 2;
    final halfHeight = height / 2;
    final path = Path();
    switch (arrow) {
      case AxisDirection.up:
        path
          ..moveTo(c.dx - halfWidth, c.dy + halfHeight)
          ..lineTo(c.dx + halfWidth, c.dy + halfHeight)
          ..lineTo(c.dx, c.dy - halfHeight);
      case AxisDirection.down:
        path
          ..moveTo(c.dx - halfWidth, c.dy - halfHeight)
          ..lineTo(c.dx + halfWidth, c.dy - halfHeight)
          ..lineTo(c.dx, c.dy + halfHeight);
      case AxisDirection.left:
        path
          ..moveTo(c.dx + halfHeight, c.dy - halfWidth)
          ..lineTo(c.dx + halfHeight, c.dy + halfWidth)
          ..lineTo(c.dx - halfHeight, c.dy);
      case AxisDirection.right:
        path
          ..moveTo(c.dx - halfHeight, c.dy - halfWidth)
          ..lineTo(c.dx - halfHeight, c.dy + halfWidth)
          ..lineTo(c.dx + halfHeight, c.dy);
    }
    canvas.drawPath(path..close(), Paint()..color = _faded(color));
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) =>
      oldDelegate.arrow != arrow ||
      oldDelegate.fill != fill ||
      oldDelegate.color != color ||
      oldDelegate.width != width ||
      oldDelegate.height != height ||
      oldDelegate.shown != shown;
}
