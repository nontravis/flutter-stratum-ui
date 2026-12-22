import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Returns the translucent black of the chrome's bands and the counter's pill.
///
/// It is the ramp step that keeps every chrome color at AA contrast over a
/// white picture.
Color mediaViewerBandColor(StratumTheme theme) => theme.transparent.black.p80;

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
              child: ColoredBox(
                color: mediaViewerBandColor(StratumTheme.of(context)),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
