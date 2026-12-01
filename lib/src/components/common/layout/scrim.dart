import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/src.dart';

/// The scrim a modal layout's route and a page drawer share: the theme's
/// `normal-inverse` color, or `normal` with [inverse], its own alpha times
/// the `opacity.scrim` opacity as a Figma layer opacity, blurred by `blur/1`,
/// fading with [animation], over a [ModalBarrier] that blocks what sits under
/// it for taps and screen readers, reads the dismiss label, and calls
/// [onDismiss] on a tap; with [showBackground] false only the barrier stays.
///
/// It reads the theme from its own context, so a theme switch restyles an open
/// scrim. It declares the color it paints at this frame for the automatic bar
/// icons, so the icons flip when the blend crosses the contrast pick, as the
/// eye sees it, in every mode the fade runs.
class Scrim extends StatelessWidget {
  const new({
    super.key,
    required this.animation,
    this.showBackground = true,
    this.inverse = false,
    this.onDismiss,
  });

  /// The fade, already on the theme's `standard` curve: the scrim eases
  /// nothing again, so a modal and a drawer fade alike.
  final Animation<double> animation;

  final bool showBackground;

  /// Whether the scrim paints the light `normal` color in place of the dark
  /// `normal-inverse` one.
  final bool inverse;

  /// Dismisses what the scrim sits under; null pops the nearest
  /// navigator's top route.
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final fills = theme.color.background.defaults;
    final color = inverse ? fills.normal : fills.normalInverse;
    return StackLayout(
      fit: StackFit.expand,
      children: [
        if (showBackground)
          IgnorePointer(
            child: FadeTransition(
              opacity: animation,
              child: AnimatedBuilder(
                animation: animation,
                builder: (context, child) => SystemBarFill(
                  color: color.withValues(
                    alpha: color.a * theme.data.opacity.scrim * animation.value,
                  ),
                  child: child!,
                ),
                // The box behind this boundary paints the same pixels every
                // frame; only the declaration above it changes. Isolating
                // it here stops the per-frame fill color from re-executing
                // the blur.
                child: RepaintBoundary(
                  child: ContainerLayout(
                    style: WidgetStyle(
                      backgroundColor: color.withValues(
                        alpha: color.a * theme.data.opacity.scrim,
                      ),
                      backgroundBlur: theme.blur.level1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ModalBarrier(
          semanticsLabel: builtInLabelsOf(context).dismissLabel,
          onDismiss: onDismiss,
        ),
      ],
    );
  }
}
