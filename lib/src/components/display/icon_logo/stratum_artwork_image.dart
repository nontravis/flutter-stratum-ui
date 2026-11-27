import 'package:flutter_stratum_ui/src/components/display/icon_logo/constant_bytes_loader.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// Draws a flag or Thai bank logo in its own colors, at [size] or
/// [defaultSize].
///
/// Reads no [IconTheme], never mirrors under right-to-left text, and keeps
/// its size under any text scale.
///
/// A non-empty [semanticLabel] makes it an image for a screen reader; with
/// none it is silent.
class StratumArtworkImage extends StatelessWidget {
  const new(this.artwork, {super.key, this.size, this.semanticLabel});

  /// The side in logical pixels the artwork draws at when [size] is null.
  static const double defaultSize = 24;

  /// The flag or logo to draw, such as `StratumCircleFlags.thailand`.
  final StratumArtwork artwork;

  /// The side of the square box in logical pixels; null draws [defaultSize].
  final double? size;

  /// What a screen reader says, such as `artwork.englishName`; null or empty
  /// says nothing.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final side = size ?? defaultSize;
    final label = semanticLabel;
    final art = VectorGraphic(
      loader: ConstantBytesLoader(artwork),
      width: side,
      height: side,
      matchTextDirection: false,
      excludeFromSemantics: true,
    );
    return ContainerLayout(
      style: WidgetStyle(width: side, height: side),
      child: label == null || label.isEmpty
          ? ExcludeSemantics(child: art)
          : Semantics(image: true, label: label, child: art),
    );
  }
}
