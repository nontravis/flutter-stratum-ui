import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';

/// Draws a scrollbar over the scroll view it wraps, in one of three looks.
///
/// The thumb stays visible while the content overflows, with no fade, and
/// darkens and thickens under the pointer. Pressing the track scrolls one
/// viewport; the Windows look adds an arrow button at each end. Pass the
/// scroll view's own [controller]; the scroll view's axis picks the bar's
/// axis. `customWidth` sets the bar's thickness and `customHeight` its length
/// along the scroll axis.
///
/// ## Use when
///
/// - A sidebar, modal, code block, or log viewer has a fixed size and its
///   content overflows
/// - Dense content, such as a data table or terminal output, needs a handle
///   the user can find at once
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
///   scrolls one step and repeats while held, so dragging is never required
/// - Keeps its look when motion is reduced; the hover and drag change jumps
class StratumScrollbar extends StratumStatefulWidget {
  const new({
    super.key,
    required this.child,
    this.controller,
    this.look = StratumScrollbarLook.custom,
    super.customWidth,
    super.customHeight,
    this.customStyle,
  });

  /// The scroll view the bar draws over.
  final Widget child;

  /// The controller of [child]'s scroll view; null reads the primary one, and
  /// the bar draws only while that one is attached to [child]'s scroll view.
  final ScrollController? controller;

  /// Which Figma variant the bar draws; never follows the running platform.
  final StratumScrollbarLook look;

  /// Replaces the look's thumb color, track fill, or thumb radius.
  final StratumScrollbarStyle? customStyle;

  /// False: the bar is decorative, so a screen reader reads the scroll view
  /// alone.
  @override
  bool get contributesSemantics => false;

  @override
  State<StratumScrollbar> createState() => _StratumScrollbarState();
}

class _StratumScrollbarState extends State<StratumScrollbar> {
  /// The position of the scroll view the bar wraps; null until its first
  /// metrics arrive.
  ScrollPosition? _position;

  /// The scroll view's axis direction; null until its first metrics arrive.
  AxisDirection? _axisDirection;

  /// The scroll view's viewport length along its axis.
  double _viewportExtent = 0;

  /// Whether the content overflows the viewport.
  bool _overflows = false;

  bool get _needsMetrics =>
      widget.look == StratumScrollbarLook.windows ||
      widget.customHeight != null;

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
    final changed =
        position != _position ||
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
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final draws = _draws(_position);
    final theme = widget.resolveTheme(context);
    final metrics = StratumScrollbarMetrics.of(widget.look);
    final style = widget.customStyle;
    final barThickness = widget.customWidth ?? metrics.barThickness;
    final thumbThickness = math.max(
      1.0,
      barThickness - 2 * metrics.crossPadding,
    );
    final hoverThickness = math.min(
      barThickness,
      thumbThickness + metrics.hoverThumbThickness - metrics.thumbThickness,
    );
    final trackColor = style?.trackColor ?? metrics.trackColor;
    final borderColor = metrics.borderColor;
    final motion = theme.animation.fast;
    final axisDirection = _axisDirection;
    final vertical =
        axisDirection == null ||
        axisDirectionToAxis(axisDirection) == Axis.vertical;
    final length = widget.customHeight;
    final inset = length == null || _viewportExtent == 0
        ? 0.0
        : math.max(0.0, _viewportExtent - length);
    final bar = _StratumRawScrollbar(
      controller: widget.controller,
      thumbVisibility: draws,
      notificationPredicate: _wraps,
      fadeDuration: Duration.zero,
      timeToFade: Duration.zero,
      radius: Radius.circular(style?.thumbRadius ?? metrics.thumbRadius),
      thickness: thumbThickness,
      thumbColor:
          style?.thumbColor ?? metrics.thumbColor ?? theme.color.misc.scrollbar,
      trackVisibility: draws && (trackColor != null || borderColor != null),
      trackColor: trackColor ?? const Color(0x00000000),
      trackBorderColor: borderColor,
      mainAxisMargin: metrics.mainPadding + metrics.buttonLength,
      padding: vertical
          ? EdgeInsetsDirectional.only(bottom: inset)
          : EdgeInsetsDirectional.only(end: inset),
      barThickness: barThickness,
      hoverThickness: hoverThickness,
      hoverEmphasis: metrics.hoverEmphasis,
      dragEmphasis: metrics.dragEmphasis,
      motionDuration: motion.duration ?? Duration.zero,
      motionCurve: motion.curve ?? Curves.easeInOutSine,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: widget.child,
      ),
    );
    final arrows =
        draws &&
        widget.look == StratumScrollbarLook.windows &&
        _overflows &&
        axisDirection != null;
    // One structure for every look, so a change of look or of overflow never
    // remounts the scroll view.
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: _onMetrics,
      child: StackLayout(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          bar,
          if (arrows)
            ..._arrowButtons(
              metrics: metrics,
              barThickness: barThickness,
              inset: inset,
              fill: trackColor ?? const Color(0x00000000),
              vertical: vertical,
              isRtl: Directionality.of(context) == TextDirection.rtl,
            ),
        ],
      ),
    );
  }

  /// The two arrow buttons at the ends of the bar, each pointing at the
  /// screen edge it sits on whatever the text direction.
  List<Widget> _arrowButtons({
    required StratumScrollbarMetrics metrics,
    required double barThickness,
    required double inset,
    required Color fill,
    required bool vertical,
    required bool isRtl,
  }) {
    Widget button(AxisDirection arrow) => _WindowsArrowButton(
      arrow: arrow,
      controller: widget.controller,
      metrics: metrics,
      thickness: barThickness,
      fill: fill,
    );
    return vertical
        ? [
            PositionedDirectional(
              end: 0,
              top: 0,
              child: button(AxisDirection.up),
            ),
            PositionedDirectional(
              end: 0,
              bottom: inset,
              child: button(AxisDirection.down),
            ),
          ]
        : [
            // The track starts at the start side and its length insets the end
            // side, so each button sits at its end of the track; each keeps the
            // screen edge it points at.
            PositionedDirectional(
              start: 0,
              bottom: 0,
              child: button(isRtl ? AxisDirection.right : AxisDirection.left),
            ),
            PositionedDirectional(
              end: inset,
              bottom: 0,
              child: button(isRtl ? AxisDirection.left : AxisDirection.right),
            ),
          ];
  }
}

/// A [RawScrollbar] whose thumb darkens and thickens under the pointer and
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
    super.thumbColor,
    super.trackVisibility,
    super.trackColor,
    super.trackBorderColor,
    super.mainAxisMargin,
    super.padding,
    required this.barThickness,
    required this.hoverThickness,
    required this.hoverEmphasis,
    required this.dragEmphasis,
    required this.motionDuration,
    required this.motionCurve,
  });

  /// The bar's thickness; the thumb's margin shrinks as the thumb grows.
  final double barThickness;

  /// The thumb's thickness while hovered or dragged.
  final double hoverThickness;

  /// How far the thumb color moves toward full contrast while hovered.
  final double hoverEmphasis;

  /// How far the thumb color moves toward full contrast while dragged.
  final double dragEmphasis;

  /// The time the thumb takes to change look.
  final Duration motionDuration;

  /// The curve of the thumb's change of look.
  final Curve motionCurve;

  @override
  RawScrollbarState<_StratumRawScrollbar> createState() =>
      _StratumRawScrollbarState();
}

class _StratumRawScrollbarState
    extends RawScrollbarState<_StratumRawScrollbar> {
  /// 0 at rest, 1 hovered, 2 dragged.
  late final AnimationController _emphasis;

  bool _hovered = false;
  bool _dragged = false;
  bool _reducesMotion = false;

  @override
  void initState() {
    super.initState();
    _emphasis = AnimationController(vsync: this, upperBound: 2)
      ..addListener(updateScrollbarPainter);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducesMotion = context.reducesMotion;
  }

  @override
  void dispose() {
    _emphasis.dispose();
    super.dispose();
  }

  void _retarget() {
    final target = _dragged
        ? 2.0
        : _hovered
        ? 1.0
        : 0.0;
    _emphasis.animateTo(
      target,
      duration: _reducesMotion ? Duration.zero : widget.motionDuration,
      curve: widget.motionCurve,
    );
  }

  @override
  void updateScrollbarPainter() {
    super.updateScrollbarPainter();
    final value = _emphasis.value;
    final hover = value.clamp(0.0, 1.0);
    final drag = (value - 1).clamp(0.0, 1.0);
    final thickness =
        widget.thickness! + (widget.hoverThickness - widget.thickness!) * hover;
    final emphasis =
        widget.hoverEmphasis * hover +
        (widget.dragEmphasis - widget.hoverEmphasis) * drag;
    scrollbarPainter
      ..thickness = thickness
      ..crossAxisMargin = (widget.barThickness - thickness) / 2
      ..color = _emphasize(widget.thumbColor!, emphasis);
  }

  /// [rest] moved [amount] of the way to full contrast: a translucent color
  /// gains opacity, an opaque one darkens.
  static Color _emphasize(Color rest, double amount) => rest.a < 1
      ? rest.withValues(alpha: rest.a + (1 - rest.a) * amount)
      : Color.lerp(rest, const Color(0xFF000000), amount)!;

  @override
  void handleHover(PointerHoverEvent event) {
    super.handleHover(event);
    final over = isPointerOverThumb(event.position, event.kind);
    if (over != _hovered) {
      _hovered = over;
      _retarget();
    }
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
    if (notification.depth == 0 && _dragged && fits) {
      _dragged = false;
      _retarget();
    }
    return false;
  }

  @override
  void handleHoverExit(PointerExitEvent event) {
    super.handleHoverExit(event);
    if (_hovered) {
      _hovered = false;
      _retarget();
    }
  }

  @override
  void handleThumbPressStart(Offset localPosition) {
    super.handleThumbPressStart(localPosition);
    _dragged = true;
    _retarget();
  }

  @override
  void handleThumbPressEnd(Offset localPosition, Velocity velocity) {
    super.handleThumbPressEnd(localPosition, velocity);
    _dragged = false;
    _retarget();
  }

  @override
  // ignore: must_call_super, the SDK pages 80% of a viewport, not one.
  void handleTrackTapDown(TapDownDetails details) {
    final controller =
        widget.controller ?? PrimaryScrollController.maybeOf(context);
    if (controller == null || !controller.hasClients) return;
    final position = controller.position;
    if (!position.physics.shouldAcceptUserOffset(position)) return;
    final along = axisDirectionToAxis(position.axisDirection) == Axis.vertical
        ? details.localPosition.dy
        : details.localPosition.dx;
    final extent = position.maxScrollExtent - position.minScrollExtent;
    final tapped =
        scrollbarPainter.getTrackToScroll(along - widget.mainAxisMargin) /
        extent;
    final reversed = axisDirectionIsReversed(position.axisDirection);
    final past = (position.pixels - position.minScrollExtent) / extent;
    final towardEnd = tapped > (reversed ? 1 - past : past);
    final sign = towardEnd != reversed ? 1 : -1;
    position.moveTo(
      (position.pixels + sign * position.viewportDimension).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
      duration: _reducesMotion ? Duration.zero : widget.motionDuration,
      curve: widget.motionCurve,
    );
  }
}

/// An arrow button of the Windows look: one press scrolls a step toward the
/// arrow and holding repeats it until release.
class _WindowsArrowButton extends StatefulWidget {
  const new({
    required this.arrow,
    required this.controller,
    required this.metrics,
    required this.thickness,
    required this.fill,
  });

  /// The screen edge the arrow points at, whatever the text direction.
  final AxisDirection arrow;

  final ScrollController? controller;
  final StratumScrollbarMetrics metrics;

  /// The button's size across the scroll axis.
  final double thickness;

  /// The button's background.
  final Color fill;

  @override
  State<_WindowsArrowButton> createState() => _WindowsArrowButtonState();
}

class _WindowsArrowButtonState extends State<_WindowsArrowButton> {
  Timer? _repeat;

  void _step() {
    final controller =
        widget.controller ?? PrimaryScrollController.maybeOf(context);
    if (controller == null || !controller.hasClients) return;
    final position = controller.position;
    if (!position.physics.shouldAcceptUserOffset(position)) return;
    final sign = widget.arrow == position.axisDirection ? 1 : -1;
    position.jumpTo(
      (position.pixels + sign * widget.metrics.arrowStep).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
  }

  void _press() {
    _release();
    _step();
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vertical = axisDirectionToAxis(widget.arrow) == Axis.vertical;
    final length = widget.metrics.buttonLength;
    return Listener(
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
          color: widget.metrics.arrowColor ?? const Color(0xFF000000),
          width: widget.metrics.arrowWidth,
          height: widget.metrics.arrowHeight,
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
  });

  final AxisDirection arrow;
  final Color fill;
  final Color color;

  /// The triangle's size across its direction.
  final double width;

  /// The triangle's size along its direction.
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = fill);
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
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) =>
      oldDelegate.arrow != arrow ||
      oldDelegate.fill != fill ||
      oldDelegate.color != color ||
      oldDelegate.width != width ||
      oldDelegate.height != height;
}
