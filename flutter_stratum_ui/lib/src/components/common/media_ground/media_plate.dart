import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ink_tween.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/media_plate_ink.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

const _defaultPadding = EdgeInsetsDirectional.symmetric(
  horizontal: 8,
  vertical: 4,
);

/// Puts a fill behind [child] on a [MediaGround], so it reads on any picture.
///
/// Text and icons in [child] that name no color take the one that reads on
/// the fill, a [Text] whose style was built above the plate included. A button
/// with no opaque fill takes the plate's look. Outside a ground the plate shows
/// [child] alone; in another plate it only pads.
class MediaPlate extends StatelessWidget {
  const new({super.key, required this.child, this.padding, this.borderRadius});

  final Widget child;

  /// Null pads 8 px at the start and end, and 4 px at the top and bottom.
  final EdgeInsetsGeometry? padding;

  /// Null takes the theme's `radius.md`.
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    // Keeps the child's state when a ground starts or ends around the plate.
    final content = KeyedSubtree(key: GlobalObjectKey(context), child: child);
    final look = MediaGround.maybeOf(context);
    if (look == null) return content;
    final inset = padding ?? _defaultPadding;
    // The outer plate's fill and color already lie under this one.
    if (mediaPlateLookOf(context) != null) {
      return ContainerLayout(
        style: WidgetStyle(padding: inset),
        child: content,
      );
    }
    final theme = StratumTheme.of(context);
    final motion = context.reducesMotion
        ? AnimationStyle.noAnimation
        : theme.animation.fast.copyWith(curve: Curves.easeInOutSine);
    return ContainerLayout(
      style: WidgetStyle(
        padding: inset,
        backgroundColor: look.fill,
        borderRadius: borderRadius ?? BorderRadius.circular(theme.radius.md),
        animationStyle: motion,
      ),
      // Inside the box, whose own fill ends the ground when it is opaque.
      child: MediaReach(
        ground: mediaGroundOf(context),
        plateLook: look,
        child: TweenAnimationBuilder<Color?>(
          tween: MediaInkTween(end: look.content),
          duration: motion.duration ?? Duration.zero,
          curve: Curves.easeInOutSine,
          builder: (_, color, child) =>
              MediaPlateInk.cover(color: color ?? look.content, child: child!),
          child: content,
        ),
      ),
    );
  }
}
