import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_logo/stratum_artwork.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/constant_bytes_loader.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:vector_graphics/vector_graphics_compat.dart';

/// Draws a flag or Thai bank logo in its own colors, at [size] or
/// [defaultSize].
///
/// Reads no [IconTheme], never mirrors under right-to-left text, and keeps
/// its size under any text scale.
///
/// ## Accessibility
///
/// - Reads as one image: [semanticLabel], else the artwork's name in the
///   app's language, Thai or English; an empty [semanticLabel] stops a debug
///   build
/// - Adds no node for [StratumArtworkImage.decorative]; use it only beside
///   text that already names the artwork, such as a picker row
class StratumArtworkImage extends StatelessWidget {
  const new(this.artwork, {super.key, this.semanticLabel, this.size})
    : _isDecorative = false,
      assert(
        semanticLabel != '',
        'StratumArtworkImage.semanticLabel must not be empty; pass null for '
        'the artwork name, or use StratumArtworkImage.decorative for no node.',
      );

  /// Draws an artwork that adds nothing a screen reader needs, such as one
  /// beside text that already names it; screen readers skip it.
  const new decorative(this.artwork, {super.key, this.size})
    : semanticLabel = null,
      _isDecorative = true;

  /// The side in logical pixels the artwork draws at when [size] is null.
  static const double defaultSize = 24;

  /// The flag or logo to draw, such as `StratumCircleFlags.thailand`.
  final StratumArtwork artwork;

  /// The side of the square box in logical pixels; null draws [defaultSize].
  final double? size;

  /// What a screen reader says, such as "Pay with Thailand"; null reads the
  /// artwork's name in the app's language. Always null for a decorative
  /// artwork.
  final String? semanticLabel;

  /// True for the decorative form, which adds no semantics node.
  final bool _isDecorative;

  @override
  Widget build(BuildContext context) {
    final side = size ?? defaultSize;
    final art = createCompatVectorGraphic(
      strategy: RenderingStrategy.picture,
      loader: ConstantBytesLoader(artwork),
      width: side,
      height: side,
      matchTextDirection: false,
      excludeFromSemantics: true,
    );
    return ContainerLayout(
      style: WidgetStyle(width: side, height: side),
      child: _isDecorative
          ? ExcludeSemantics(child: art)
          : Semantics(
              image: true,
              label:
                  semanticLabel ??
                  artwork.displayName(builtInLocaleOf(context)),
              child: art,
            ),
    );
  }
}
