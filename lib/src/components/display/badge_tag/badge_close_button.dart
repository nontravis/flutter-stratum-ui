import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/src.dart';

const _normalOpacity = 0.6;
const _hoveredOpacity = 1.0;
const _pressedOpacity = 0.7;

const _strokeWidth = 1.5;

/// The least side of the tap area, whatever the chip's height; a larger area
/// would cover the next chip.
const _minimumTarget = 24.0;

/// Clears a badge or tag that has an `onRemove` callback in one press.
///
/// Internal part of the badge and tag chips; never placed alone and not
/// exported for apps.
///
/// The glyph fades between 0.6, 1.0, and 0.7 opacity for the normal, hovered,
/// and pressed looks over the theme's `fast` motion on its curve, and jumps
/// when motion is reduced. The button itself is as large as its [box], while
/// its hit area is a 24 px square centered on the glyph, or the box when that
/// is larger, at every chip height; the chip's root forwards a tap that lands
/// in the part of that square outside the chip (see `CloseHitRedirect`).
///
/// ## Use when
///
/// - A badge or tag shows a filter or selection the user can clear one at a
///   time
///
/// ## Don't use when
///
/// - A standalone dismiss button is needed; use an icon button instead
///
/// ## Accessibility
///
/// - A button named [semanticsLabel], the item it removes, never a bare close
/// - One Tab stop; Enter, Space, Delete, and Backspace call [onPressed]
/// - Takes no tap or focus under a disabled ancestor
class StratumBadgeCloseButton extends StratumStatefulWidget {
  const new({
    super.key,
    required WidgetSize super.size,
    super.state,
    this.onPressed,
    required this.semanticsLabel,
    this.glyphColor,
    this.glyphShadows = const [],
    this.onFocusChange,
    this.metrics,
    this.box,
    this.glyphInset,
    this.customStyle,
  });

  /// Removes the item; null leaves the button with no tap, key, or focus.
  final VoidCallback? onPressed;

  /// The name a screen reader reads, such as "Remove Draft".
  final String semanticsLabel;

  /// The glyph's color at full opacity; null is the theme's primary icon
  /// color.
  final Color? glyphColor;

  /// The shadow layers drawn under the glyph, each fading with it.
  final List<Shadow> glyphShadows;

  /// Called when the button gains or loses focus.
  final ValueChanged<bool>? onFocusChange;

  /// The glyph and box this button draws in place of its step's; null draws
  /// the step.
  final StratumBadgeCloseButtonMetrics? metrics;

  /// The side the button takes in its row; null is the [metrics] box.
  final double? box;

  /// The space inside the box the glyph is centered in; null centers the
  /// glyph in the box.
  final EdgeInsetsGeometry? glyphInset;

  /// The glyph box's style over the theme's.
  final WidgetStyle? customStyle;

  @override
  State<StratumBadgeCloseButton> createState() =>
      _StratumBadgeCloseButtonState();
}

class _StratumBadgeCloseButtonState extends State<StratumBadgeCloseButton> {
  final WidgetStatesController _states = WidgetStatesController();

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  /// The glyph opacity of a press or a hover the pointer holds now, else of
  /// the `state` prop.
  double _opacityOf(Set<WidgetState> states) {
    final shown = states.contains(WidgetState.pressed)
        ? FullWidgetState.pressed
        : states.contains(WidgetState.hovered)
        ? FullWidgetState.hovered
        : widget.state;
    return switch (shown) {
      FullWidgetState.hovered => _hoveredOpacity,
      FullWidgetState.pressed => _pressedOpacity,
      _ => _normalOpacity,
    };
  }

  @override
  Widget build(BuildContext context) {
    final widget = this.widget;
    final theme = widget.resolveTheme(context);
    final size = widget.resolveDefaultSize(context);
    final step = widget.metrics ?? StratumBadgeCloseButtonMetrics.of(size);
    final glyph = step.glyph;
    final motion = theme.animation.fast;
    final onPressed = widget.onPressed;
    final style = widget.resolveStyle(
      context,
      WidgetStyle(padding: widget.glyphInset),
      widget.customStyle,
    );
    final footprint = widget.box ?? step.box;
    final padding =
        style.padding?.resolve(Directionality.of(context)) ?? EdgeInsets.zero;
    return CloseTargetBox(
      footprint: footprint,
      target: math.max(footprint, _minimumTarget),
      glyphOffset: Offset(
        (padding.left - padding.right) / 2,
        (padding.top - padding.bottom) / 2,
      ),
      child: StratumInkWell(
        onTap: onPressed,
        shortcuts: onPressed == null
            ? const {}
            : {
                const SingleActivator(
                  LogicalKeyboardKey.delete,
                  includeRepeats: false,
                ): onPressed,
                const SingleActivator(
                  LogicalKeyboardKey.backspace,
                  includeRepeats: false,
                ): onPressed,
              },
        statesController: _states,
        tapTargetSize: TapTargetSize.shrinkWrap,
        disabledPressAnimation: true,
        focusType: FocusType.invisible,
        onFocusChange: widget.onFocusChange,
        semantics: SemanticsProperties(label: widget.semanticsLabel),
        child: ContainerLayout(
          // The glyph's inset moves the target, not the glyph in it.
          style: style.copyWith(padding: EdgeInsets.zero),
          // Below the surface, which writes its states while it builds.
          child: ListenableBuilder(
            listenable: _states,
            builder: (context, _) => Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: _opacityOf(_states.value)),
                duration: context.reducesMotion
                    ? Duration.zero
                    : motion.duration ?? Duration.zero,
                curve: motion.curve ?? Curves.easeInOutSine,
                builder: (context, opacity, _) => CustomPaint(
                  size: Size.square(glyph),
                  painter: CloseGlyphPainter(
                    color:
                        widget.glyphColor ?? theme.color.icon.defaults.primary,
                    shadows: widget.glyphShadows,
                    opacity: opacity,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints the close glyph, two crossed strokes filling the canvas, with
/// [shadows] blurred under them, all at [opacity].
///
/// Library-internal: the barrel never exports it; tests read it.
class CloseGlyphPainter extends CustomPainter {
  const new({
    required this.color,
    required this.shadows,
    required this.opacity,
  });

  /// The strokes' color at full opacity.
  final Color color;

  /// The shadow layers, each at its own offset and blur.
  final List<Shadow> shadows;

  /// Scales the alpha of the strokes and of every shadow.
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = _strokeWidth / 2;
    const from = Offset(inset, inset);
    final to = Offset(size.width - inset, size.height - inset);
    final across = Offset(size.width - inset, inset);
    final back = Offset(inset, size.height - inset);
    for (final shadow in shadows) {
      final paint = Paint()
        ..color = _faded(shadow.color)
        ..strokeWidth = _strokeWidth
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadow.blurSigma);
      canvas
        ..drawLine(from + shadow.offset, to + shadow.offset, paint)
        ..drawLine(across + shadow.offset, back + shadow.offset, paint);
    }
    final paint = Paint()
      ..color = _faded(color)
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(from, to, paint)
      ..drawLine(across, back, paint);
  }

  Color _faded(Color source) => source.withValues(alpha: source.a * opacity);

  @override
  bool shouldRepaint(CloseGlyphPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.opacity != opacity ||
      !listEquals(oldDelegate.shadows, shadows);
}

/// Sizes its child to the hit [target] while taking only the
/// glyph's [footprint] in its parent, the child centered on the glyph, so the
/// hit area reaches past the chip with nothing painted there.
class CloseTargetBox extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.footprint,
    required this.target,
    this.glyphOffset = Offset.zero,
    required super.child,
  });

  /// The side the button takes in its parent.
  final double footprint;

  /// The side of the child, the hit area.
  final double target;

  /// How far the glyph sits from the center of the footprint.
  final Offset glyphOffset;

  @override
  RenderCloseTarget createRenderObject(BuildContext context) =>
      RenderCloseTarget(
        footprint: footprint,
        target: target,
        glyphOffset: glyphOffset,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderCloseTarget renderObject,
  ) {
    renderObject
      ..footprint = footprint
      ..target = target
      ..glyphOffset = glyphOffset;
  }
}

/// The render object of [CloseTargetBox].
///
/// Its ancestors reject a point outside their own size, so a
/// `CloseHitRedirect` above the chip re-targets such a point to it.
class RenderCloseTarget extends RenderShiftedBox {
  new({
    required double footprint,
    required double target,
    required Offset glyphOffset,
  }) : _footprint = footprint,
       _target = target,
       _glyphOffset = glyphOffset,
       super(null);

  double _footprint;
  double _target;
  Offset _glyphOffset;

  set glyphOffset(Offset value) {
    if (value == _glyphOffset) return;
    _glyphOffset = value;
    markNeedsLayout();
  }

  set footprint(double value) {
    if (value == _footprint) return;
    _footprint = value;
    markNeedsLayout();
  }

  set target(double value) {
    if (value == _target) return;
    _target = value;
    markNeedsLayout();
  }

  Size get _size => Size.square(_footprint);

  @override
  double computeMinIntrinsicWidth(double height) => _footprint;

  @override
  double computeMaxIntrinsicWidth(double height) => _footprint;

  @override
  double computeMinIntrinsicHeight(double width) => _footprint;

  @override
  double computeMaxIntrinsicHeight(double width) => _footprint;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_size);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => null;

  @override
  void performLayout() {
    final child = this.child;
    size = constraints.constrain(_size);
    if (child == null) return;
    child.layout(
      BoxConstraints.tight(Size.square(_target)),
      parentUsesSize: true,
    );
    (child.parentData! as BoxParentData).offset =
        Alignment.center.alongOffset((size - child.size) as Offset) +
        _glyphOffset;
  }

  /// The hit area, the whole [target] square, in this box's coordinates; it
  /// reaches past [size] when the footprint is smaller than the target.
  Rect get hitRect {
    final offset = (child!.parentData! as BoxParentData).offset;
    return offset & child!.size;
  }
}
