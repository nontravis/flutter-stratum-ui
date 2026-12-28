import 'package:flutter/animation.dart';

/// Tweens the color of a look; from or to a see-through one it changes the
/// opacity alone, so no gray shows between.
///
/// Internal: not exported.
class MediaInkTween extends ColorTween {
  new({super.end});

  @override
  Color? lerp(double t) => Color.lerp(_seen(begin), _seen(end), t);

  static Color? _seen(Color? color) => color?.a == 0 ? null : color;
}
