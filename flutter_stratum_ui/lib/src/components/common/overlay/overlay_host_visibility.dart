import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Hides the overlays that the controls in [child] opened while [isShown] is
/// false, as where those controls fade out. An overlay lies above its control,
/// so it does not fade with it.
///
/// A control keeps its focus and its open overlay, which shows again with it.
///
/// Internal: no barrel exports this file.
@internal
class OverlayHostVisibility extends InheritedWidget {
  const new({super.key, required this.isShown, required super.child});

  final bool isShown;

  /// Whether the controls at [context] show; true outside any.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<OverlayHostVisibility>()
          ?.isShown ??
      true;

  @override
  bool updateShouldNotify(OverlayHostVisibility oldWidget) =>
      isShown != oldWidget.isShown;
}
