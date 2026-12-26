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
/// where a ground reaches it, whatever its fill.
@internal
class MediaRingScope extends InheritedWidget {
  const new({super.key, required super.child});

  /// Whether [context] lies in a button that a ground reaches.
  static bool isOn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MediaRingScope>() != null &&
      context.dependOnInheritedWidgetOfExactType<MediaReach>()?.ground != null;

  @override
  bool updateShouldNotify(MediaRingScope oldWidget) => false;
}
