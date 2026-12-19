import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The translucent black of the chrome's bands and the counter's pill.
const Color mediaViewerBandColor = Color.fromRGBO(0, 0, 0, _bandOpacity);

/// The lowest opacity at which every chrome text and icon color keeps AA
/// contrast over a white picture.
const double _bandOpacity = 0.75;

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
        const Positioned.fill(
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: ColoredBox(color: mediaViewerBandColor),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
