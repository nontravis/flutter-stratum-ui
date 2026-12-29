import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Returns the translucent black of the chrome's bands and the counter's pill.
///
/// It is the ramp step that keeps every chrome color at AA contrast over a
/// white picture.
Color mediaViewerBandColor(StratumTheme theme) => theme.transparent.black.p80;

/// The opacity the chrome shows at, for the bands below to declare.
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
/// It declares that color for the automatic bar icons, at the opacity of the
/// [MediaViewerBandOpacity] above. The band adds no semantics node and takes
/// no tap.
class MediaViewerBand extends StatelessWidget {
  const new({super.key, required this.child});

  /// The chrome the band sits behind.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = mediaViewerBandColor(StratumTheme.of(context));
    final opacity =
        context
            .dependOnInheritedWidgetOfExactType<MediaViewerBandOpacity>()
            ?.opacity ??
        1;
    return StackLayout(
      children: [
        Positioned.fill(
          child: SystemBarFill(
            color: color.withValues(alpha: color.a * opacity),
            child: ExcludeSemantics(
              child: IgnorePointer(child: ColoredBox(color: color)),
            ),
          ),
        ),
        // A drag frame changes only the declaration, so the chrome keeps
        // its raster.
        RepaintBoundary(child: child),
      ],
    );
  }
}
