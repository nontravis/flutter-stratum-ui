import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Returns the translucent black of the chrome's top and bottom bands: 60%, or
/// 80% where high contrast is asked for.
///
/// Over a white picture the top bar's subtitle falls below AA contrast on 60%.
Color mediaViewerBandColor(BuildContext context) {
  final black = StratumTheme.of(context).transparent.black;
  return StratumThemeApplication.isHighContrast(context)
      ? black.p80
      : black.p60;
}

/// Returns the translucent black of the round grounds that stand alone over a
/// picture: the counter's pill and the spinner over a cover.
///
/// It keeps every chrome color at AA contrast over a white picture.
Color mediaViewerPillColor(StratumTheme theme) => theme.transparent.black.p80;

/// The drag's and the route's opacity of the chrome, not the tap fade's.
class MediaViewerBandOpacity extends InheritedWidget {
  const new({super.key, required this.opacity, required super.child});

  /// From 0 to 1.
  final double opacity;

  @override
  bool updateShouldNotify(MediaViewerBandOpacity oldWidget) =>
      opacity != oldWidget.opacity;
}

/// Draws [mediaViewerBandColor] behind [child], as deep and as wide as the
/// child measures.
///
/// It declares that color for the automatic bar icons, at the alpha of the
/// [MediaViewerBandOpacity] above. It adds no semantics node and takes no
/// tap.
class MediaViewerBand extends StatelessWidget {
  const new({super.key, required this.child});

  /// The chrome the band sits behind.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = mediaViewerBandColor(context);
    final opacity =
        context
            .dependOnInheritedWidgetOfExactType<MediaViewerBandOpacity>()
            ?.opacity ??
        1;
    return StackLayout(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: IgnorePointer(child: ColoredBox(color: color)),
          ),
        ),
        // Its own boundary: a drag frame repaints the declaration alone.
        Positioned.fill(
          child: RepaintBoundary(
            child: SystemBarFill(
              color: color.withValues(alpha: color.a * opacity),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
