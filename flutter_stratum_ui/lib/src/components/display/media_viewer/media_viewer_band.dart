import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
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

/// Draws [mediaViewerBandColor] behind [child], as deep and as wide as the
/// child measures.
///
/// The band adds no semantics node and takes no tap.
class MediaViewerBand extends StatelessWidget {
  const new({super.key, required this.child});

  /// The chrome the band sits behind.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return StackLayout(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: ColoredBox(color: mediaViewerBandColor(context)),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
