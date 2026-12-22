import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_logo/stratum_artwork.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/constant_bytes_loader.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:vector_graphics/vector_graphics_compat.dart';

/// One compiled part of a brand artwork; a non-null `tint` repaints it in that
/// color, and null keeps the artwork's own colors.
typedef BrandArtworkLayer = ({StratumArtwork artwork, Color? tint});

/// Draws the layers of one brand artwork stacked at [width] by [height].
///
/// Internal: not exported. Never mirrors under right-to-left text and adds no
/// semantics node; the button that holds it names the brand.
class BrandArtwork extends StatelessWidget {
  const new({
    super.key,
    required this.layers,
    required this.width,
    required this.height,
  });

  /// The parts to stack, first at the bottom.
  final List<BrandArtworkLayer> layers;

  /// The drawn width in logical pixels.
  final double width;

  /// The drawn height in logical pixels.
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: StackLayout(
        style: WidgetStyle(width: width, height: height),
        children: [
          for (final layer in layers)
            createCompatVectorGraphic(
              strategy: RenderingStrategy.picture,
              loader: ConstantBytesLoader(layer.artwork),
              width: width,
              height: height,
              matchTextDirection: false,
              excludeFromSemantics: true,
              colorFilter: layer.tint == null
                  ? null
                  : ColorFilter.mode(layer.tint!, BlendMode.srcIn),
            ),
        ],
      ),
    );
  }
}
