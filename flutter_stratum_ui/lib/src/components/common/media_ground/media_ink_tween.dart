import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';

/// Whether a look shows at once: motion is reduced, or tickers are off, where a
/// fade would never leave its start.
///
/// Internal: not exported.
bool skipsLookFade(BuildContext context) =>
    context.reducesMotion || !TickerMode.valuesOf(context).enabled;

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
