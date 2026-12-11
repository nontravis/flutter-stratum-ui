import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';

/// Draws a duotone glyph: its back layer, faint, under its front layer, both
/// at [size].
///
/// The front layer takes [color], else the nearest [IconTheme]'s color. The
/// back layer takes [secondaryColor], else the front layer's color, at its own
/// alpha times [secondaryOpacity]. Both layers mirror together under
/// right-to-left text when the glyph is on the mirror list.
///
/// ## Accessibility
///
/// - Reads [semanticLabel] once for both layers; adds no node without one
class StratumDuotoneIcon extends StatelessWidget {
  const new(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.secondaryColor,
    this.secondaryOpacity = 0.2,
    this.semanticLabel,
  }) : assert(
         secondaryOpacity >= 0 && secondaryOpacity <= 1,
         'StratumDuotoneIcon.secondaryOpacity must be from 0 to 1.',
       );

  /// The glyph to draw, such as `PhosphorIconsDuotone.bell`.
  final PhosphorDuotoneIconData icon;

  /// The side of each layer in logical pixels; null takes the nearest
  /// [IconTheme]'s size.
  final double? size;

  /// The front layer's color; null takes the nearest [IconTheme]'s color.
  final Color? color;

  /// The back layer's color before [secondaryOpacity]; null takes the front
  /// layer's color.
  final Color? secondaryColor;

  /// A factor of the back color's own alpha, from 0 to 1.
  final double secondaryOpacity;

  /// What a screen reader says for the glyph; null adds no semantics node.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final backColor = secondaryColor ?? color ?? IconTheme.of(context).color;
    final layers = Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Icon(
          icon.back,
          size: size,
          color: backColor?.withValues(alpha: backColor.a * secondaryOpacity),
        ),
        Icon(icon.front, size: size, color: color),
      ],
    );
    final label = semanticLabel;
    if (label == null) return layers;
    return Semantics(label: label, excludeSemantics: true, child: layers);
  }
}
