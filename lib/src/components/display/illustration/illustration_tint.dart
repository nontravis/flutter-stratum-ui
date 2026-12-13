import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;

/// Draws every `StratumIllustration` below it in [color] alone, at the color's
/// own alpha wherever the art paints.
///
/// A one-file art draws its roles opaque before the tint, so a role's alpha
/// never multiplies the tint's; a light and dark pair keeps its own alpha.
class IllustrationTint extends InheritedWidget {
  const new({super.key, required super.child, required this.color});

  /// The one color the art draws in.
  final Color color;

  /// The tint of the nearest [IllustrationTint] above [context], or null when
  /// none is.
  static Color? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IllustrationTint>()?.color;

  @override
  bool updateShouldNotify(IllustrationTint oldWidget) =>
      color != oldWidget.color;
}
