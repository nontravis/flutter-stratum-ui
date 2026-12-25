import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/image_blur_filter.dart';
import 'package:material_ui/material_ui.dart';

/// [child], blurred by [filter] while [enabled], over a sharp copy of itself.
///
/// The blurred copy stays in the tree while not [enabled], so turning the blur
/// on and off keeps the state of [child].
class SharpBackedBlur extends StatelessWidget {
  const new({
    super.key,
    required this.filter,
    required this.child,
    this.enabled = true,
  });

  final ImageBlurFilter filter;

  /// Whether the blur shows.
  final bool enabled;

  /// What draws twice while [enabled], so it must hold no global key.
  final Widget child;

  @override
  Widget build(BuildContext context) => StackLayout(
    fit: StackFit.passthrough,
    children: [
      // WORKAROUND: the web engine builds ImageFilter.blur with no crop rect,
      // so TileMode.clamp acts as decal and a blurred picture fades out at its
      // edges; remove when the web engine clamps a blur to its child's bounds.
      if (enabled) child else const SizedBox.shrink(),
      ImageFiltered(
        enabled: enabled,
        // A decal edge would fade the picture into the surface.
        imageFilter: filter.copyWith(tileMode: TileMode.clamp).blur,
        child: child,
      ),
    ],
  );
}
