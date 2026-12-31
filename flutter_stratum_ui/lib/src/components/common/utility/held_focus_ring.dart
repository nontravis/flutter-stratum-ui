import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Shows the focus ring of a `StratumFocusBorder` below it while [isHeld],
/// whatever its own state, for a trigger whose shortcut its keys just ran.
///
/// It moves no focus and adds no semantics. Keep it in place and change
/// [isHeld], so the trigger below never remounts.
@internal
class HeldFocusRing extends InheritedWidget {
  const new({super.key, required this.isHeld, required super.child});

  /// Whether the ring below shows as it does on focus.
  final bool isHeld;

  /// Whether the nearest one above [context] holds the ring; false with none
  /// above.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HeldFocusRing>()?.isHeld ??
      false;

  @override
  bool updateShouldNotify(HeldFocusRing oldWidget) =>
      isHeld != oldWidget.isHeld;
}
