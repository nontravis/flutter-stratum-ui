import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/src.dart';

const _normalOpacity = 0.6;
const _hoveredOpacity = 1.0;
const _pressedOpacity = 0.7;

const _strokeWidth = 1.5;

/// The chip height from which the hit area grows to the platform's minimum
/// tap target; a shorter chip keeps the ladder's `target`, since a larger
/// area would cover the next chip.
const _platformTargetChipHeight = 32.0;

/// Clears a badge or tag that has an `onRemove` callback in one press.
///
/// Internal part of the badge and tag chips; never placed alone and not
/// exported for apps.
///
/// The glyph fades between 0.6, 1.0, and 0.7 opacity for the normal, hovered,
/// and pressed looks over the theme's `fast` motion on its curve, and jumps
/// when motion is reduced. The button itself is as large as its [box], while
/// its hit area is the ladder's `target` square centered on the box, or the
/// platform's minimum tap target when that is larger and the chip is
/// [chipHeight] 32 or more; the chip's root forwards a tap that lands in the
/// part of that square outside the chip (see `CloseHitRedirect`).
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
    this.chipHeight = 0,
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

  /// The height of the chip the button sits in, at least; from 32 the hit
  /// area is no smaller than the platform's minimum tap target.
  final double chipHeight;

  /// The side the button takes in its row; null is the ladder's `box`.
  final double? box;

  /// The space inside the box the glyph is centered in, past the ladder's
  /// target; null centers the glyph in the box.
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

  /// The ladder's [target], grown to the platform minimum on a tall chip.
  double _targetOf(double target) {
    if (widget.chipHeight < _platformTargetChipHeight) return target;
    final minimum = TapTargetSize.minimumFor(
      defaultTargetPlatform,
      web: kIsWeb,
    );
    return math.max(target, minimum.width);
  }

  @override
  Widget build(BuildContext context) {
    final widget = this.widget;
    final theme = widget.resolveTheme(context);
    final ladder = theme.component.badgeCloseButton;
    final size = widget.resolveDefaultSize(context);
    final glyph = ladder.glyph(size);
    final motion = theme.animation.fast;
    final onPressed = widget.onPressed;
    final style = widget.resolveStyle(
      context,
      WidgetStyle(padding: widget.glyphInset),
      widget.customStyle,
    );
    return CloseTargetBox(
      footprint: widget.box ?? ladder.box(size),
      target: _targetOf(ladder.target(size)),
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
          style: style,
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

/// Sizes its child to the ladder's hit [target] while taking only the
/// glyph's [footprint] in its parent, the child centered, so the hit area
/// reaches past the chip with nothing painted there.
class CloseTargetBox extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.footprint,
    required this.target,
    required super.child,
  });

  /// The side the button takes in its parent.
  final double footprint;

  /// The side of the child, the hit area.
  final double target;

  @override
  RenderCloseTarget createRenderObject(BuildContext context) =>
      RenderCloseTarget(footprint: footprint, target: target);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderCloseTarget renderObject,
  ) {
    renderObject
      ..footprint = footprint
      ..target = target;
  }
}

/// The render object of [CloseTargetBox].
///
/// Its ancestors reject a point outside their own size, so a
/// `CloseHitRedirect` above the chip re-targets such a point to it.
class RenderCloseTarget extends RenderShiftedBox {
  new({required double footprint, required double target})
    : _footprint = footprint,
      _target = target,
      super(null);

  double _footprint;
  double _target;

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
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      (size - child.size) as Offset,
    );
  }

  /// The hit area, the whole [target] square, in this box's coordinates; it
  /// reaches past [size] when the footprint is smaller than the target.
  Rect get hitRect {
    final offset = (child!.parentData! as BoxParentData).offset;
    return offset & child!.size;
  }
}
