import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/widgets.dart';

/// Tells a picture below whether its parent already clips it, so that it draws
/// square corners unless its own style sets a radius.
@internal
class ClippedMediaScope extends InheritedWidget {
  const new({super.key, this.isClipped = true, required super.child});

  /// False ends an outer scope for a subtree the parent's clip does not shape.
  final bool isClipped;

  /// Whether [context] lies in a scope whose parent clips it.
  static bool isOn(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ClippedMediaScope>()
          ?.isClipped ??
      false;

  @override
  bool updateShouldNotify(ClippedMediaScope oldWidget) =>
      isClipped != oldWidget.isClipped;
}
