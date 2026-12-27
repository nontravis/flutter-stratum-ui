/// @docImport 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
library;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/media_plate_ink.dart';

/// Ends the [MediaGround] around an opaque surface the app draws itself:
/// what lies in [child] keeps the look it has off a ground, in a `MediaPlate`
/// too.
///
/// A Stratum box with an opaque fill ends the ground on its own.
class MediaGroundEnd extends StatelessWidget {
  const new({super.key, required this.child});

  /// The content of the opaque surface.
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaReach(
    ground: null,
    child: MediaPlateInk.end(
      context,
      // Keeps the child's state when a plate starts or ends around it.
      child: KeyedSubtree(key: GlobalObjectKey(context), child: child),
    ),
  );
}

/// Whether [style], at its target, lies opaque over what is behind it.
@internal
bool endsMediaGround(WidgetStyle style) {
  if ((style.opacity ?? 1) < 1) return false;
  // A gradient is painted in place of the color.
  final colors = style.backgroundGradient?.colors;
  if (colors != null) return colors.every((color) => color.a >= 1);
  return (style.backgroundColor?.a ?? 0) >= 1;
}
