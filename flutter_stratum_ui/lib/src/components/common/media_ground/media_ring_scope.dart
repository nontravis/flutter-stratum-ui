import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';

/// The focus ring of a button on a picture: one of its two lines stands out
/// on any color.
@internal
const mediaRingStyle = StratumFocusBorderStyle(
  color: WidgetStatePropertyAll(Color(0xFFFFFFFF)),
  secondRing: WidgetStatePropertyAll((color: Color(0xFF000000), width: null)),
);

/// Marks the tap surface below as a button's, which draws [mediaRingStyle]
/// where a ground reaches this scope, or one around it, whatever fill lies
/// between the scope and the surface.
@internal
class MediaRingScope extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  /// Whether [context] lies in a button that a ground reaches.
  static bool isOn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MediaRing>()?.isOn ?? false;

  @override
  Widget build(BuildContext context) => _MediaRing(
    isOn: mediaGroundOf(context) != null || isOn(context),
    child: child,
  );
}

class _MediaRing extends InheritedWidget {
  const new({required this.isOn, required super.child});

  final bool isOn;

  @override
  bool updateShouldNotify(_MediaRing oldWidget) => isOn != oldWidget.isOn;
}
