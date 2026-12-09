import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction_state.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The interaction of a navigation item part: a tap surface that reports
/// hover and press to the part's `ContainerLayout.builder`, and paints no
/// overlay of its own, so the part's fill is the only hover and press paint.
///
/// A [forced] `disabled` state disables the surface. With [onTap] the surface
/// activates it and builds its own semantics node; without, it adds none.
/// A free-standing item keeps the default [TapTargetSize.platform], which pads
/// its layout footprint to the platform tap size while the part paints at its
/// own size; a part nested in another target passes
/// [TapTargetSize.shrinkWrap] and spills its hit area apart.
/// Library-internal: the barrel never exports it.
Interaction itemInteractionOf(
  FullWidgetState forced, {
  GestureTapCallback? onTap,
  bool canRequestFocus = true,
  TapTargetSize tapTargetSize = TapTargetSize.platform,
}) => Interaction(
  onTap: onTap,
  // A tap surface builds only with a callback; this one needs hover alone.
  onHover: _ignoreHover,
  disabled: forced == FullWidgetState.disabled,
  disabledPressAnimation: true,
  // With no activation callback the surface adds no node of its own.
  excludeFromSemantics: onTap == null,
  tapTargetSize: tapTargetSize,
  canRequestFocus: canRequestFocus,
);

void _ignoreHover(bool hovered) {}

/// The state whose fill a part shows: [forced] when it is not `normal`,
/// else `pressed` or `hovered` from [surface].
FullWidgetState itemFillStateOf(
  FullWidgetState forced,
  InteractionState surface,
) {
  if (forced != FullWidgetState.normal) return forced;
  if (surface.pressed) return FullWidgetState.pressed;
  if (surface.hovered) return FullWidgetState.hovered;
  return FullWidgetState.normal;
}

/// [child] aligned inside a box that is at least as tall as its style's
/// `minHeight` and as tall as [child] when that is taller.
///
// WORKAROUND: a ContainerLayout with an alignment and only a min height
// fills its parent's max height; remove when ContainerLayout sizes a
// min-height box with alignment to its child.
Widget itemAlignedInMinHeight({
  required Widget? child,
  AlignmentGeometry alignment = Alignment.center,
}) => Align(heightFactor: 1, alignment: alignment, child: child);

/// The animation of a part's fill: the theme's `fast` duration on
/// [Curves.easeInOutSine], reduced motion included, since a fill is paint.
AnimationStyle itemFillAnimationOf(BuildContext context) => AnimationStyle(
  duration: StratumTheme.of(context).animation.fast.duration,
  curve: Curves.easeInOutSine,
);
