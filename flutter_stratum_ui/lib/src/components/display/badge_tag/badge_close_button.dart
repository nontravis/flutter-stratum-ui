import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

const _normalOpacity = 0.6;
const _hoveredOpacity = 1.0;
const _pressedOpacity = 0.7;

const _strokeWidth = 1.5;

/// The least side of the tap area, whatever the chip's height; a larger area
/// would cover the next chip.
const _minimumTarget = 24.0;

/// The height of a tap area that runs the chip's whole height. It is taller
/// than any chip on purpose: the `CloseReachBox` around the chip trims it to
/// the chip's laid-out height, so the area never depends on a guess of that
/// height.
const _chipTallTarget = 4096.0;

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
// An internal part, sized by its owner's metrics.
// ignore: stratum_lint/stratum_custom_size_forwarding
class StratumBadgeCloseButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.semanticsLabel,
    this.glyphColor,
    this.glyphShadows = const [],
    this.box,
    this.glyphInset,
    this.trimmedTargetWidth,
    required WidgetSize super.size,
    super.state,
    this.onPressed,
    this.onFocusChange,
    this.customStyle,
    this.metrics,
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

  /// The width of a tap area whose height the enclosing `CloseReachBox` trims
  /// to the chip, in place of a 24 px square; the drawn glyph and box stay.
  /// Null keeps the 24 px square.
  final double? trimmedTargetWidth;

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
      footprint: Size.square(footprint),
      target: widget.trimmedTargetWidth == null
          ? Size.square(math.max(footprint, _minimumTarget))
          : Size(
              math.max(footprint, widget.trimmedTargetWidth!),
              _chipTallTarget,
            ),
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
    // The strokes run corner to corner of the box, centered on that path,
    // and their square caps reach past the box by half a stroke.
    const from = Offset.zero;
    final to = Offset(size.width, size.height);
    final across = Offset(size.width, 0);
    final back = Offset(0, size.height);
    // One path per draw, so where the strokes cross the color takes its
    // opacity once, as the design's single vector does.
    Path glyph(Offset shift) => Path()
      ..moveTo(from.dx + shift.dx, from.dy + shift.dy)
      ..lineTo(to.dx + shift.dx, to.dy + shift.dy)
      ..moveTo(across.dx + shift.dx, across.dy + shift.dy)
      ..lineTo(back.dx + shift.dx, back.dy + shift.dy);
    for (final shadow in shadows) {
      final paint = Paint()
        ..color = _faded(shadow.color)
        ..style = PaintingStyle.stroke
        ..strokeWidth = _strokeWidth
        ..strokeCap = StrokeCap.square
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadow.blurSigma);
      canvas.drawPath(glyph(shadow.offset), paint);
    }
    final paint = Paint()
      ..color = _faded(color)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.square;
    canvas.drawPath(glyph(Offset.zero), paint);
  }

  Color _faded(Color source) => source.withValues(alpha: source.a * opacity);

  @override
  bool shouldRepaint(CloseGlyphPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.opacity != opacity ||
      !listEquals(oldDelegate.shadows, shadows);
}
