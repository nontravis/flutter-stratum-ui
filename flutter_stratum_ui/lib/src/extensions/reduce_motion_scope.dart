import 'package:flutter/widgets.dart';

/// Forces `context.reducesMotion` to true below it when [reduceMotion] is true.
///
/// A catalog's reduced-motion view and an app's own motion setting use it:
/// `ReduceMotionScope(reduceMotion: settings.reduceMotion, child: ...)`.
/// `false` never turns motion back on that the app or the device reduced.
class ReduceMotionScope extends InheritedWidget {
  const new({required this.reduceMotion, required super.child, super.key});

  final bool reduceMotion;

  /// The [reduceMotion] of the nearest [ReduceMotionScope], or null when none
  /// is above [context]; the caller rebuilds when it changes.
  static bool? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ReduceMotionScope>()
      ?.reduceMotion;

  @override
  bool updateShouldNotify(ReduceMotionScope oldWidget) =>
      reduceMotion != oldWidget.reduceMotion;
}
