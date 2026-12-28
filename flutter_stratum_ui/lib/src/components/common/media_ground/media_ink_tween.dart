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

/// Fades to the end of [tween] on Curves.easeInOutSine, and shows it at once
/// when [duration] turns zero in the middle.
///
/// Not a [TweenAnimationBuilder], which holds a fade that runs as its tickers
/// go off.
///
/// Internal: not exported.
class MediaLookFade<T extends Object?> extends ImplicitlyAnimatedWidget {
  const new({
    super.key,
    required this.tween,
    required super.duration,
    super.curve = Curves.easeInOutSine,
    required this.builder,
    this.child,
  });

  /// Its begin is left out: the first look shows without a fade.
  final Tween<T> tween;
  final ValueWidgetBuilder<T> builder;
  final Widget? child;

  @override
  AnimatedWidgetBaseState<MediaLookFade<T>> createState() =>
      _MediaLookFadeState<T>();
}

class _MediaLookFadeState<T extends Object?>
    extends AnimatedWidgetBaseState<MediaLookFade<T>> {
  late Tween<T> _tween = widget.tween..begin = widget.tween.end;

  @override
  void didUpdateWidget(MediaLookFade<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration == Duration.zero) controller.value = 1;
  }

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _tween =
        visitor(_tween, widget.tween.end, (_) => widget.tween)! as Tween<T>;
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _tween.evaluate(animation), widget.child);
}
