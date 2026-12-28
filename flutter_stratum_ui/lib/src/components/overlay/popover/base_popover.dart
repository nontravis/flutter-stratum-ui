import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_end.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The tail's width where it leaves the shell, from the Figma set.
const double _tailWidth = 18;

/// Draws the floating shell and pointing tail behind a popover, around a
/// [child] of the caller's own.
///
/// Also called: Popover Surface, Bubble.
///
/// The shell takes the popover background, a 0.5 px hairline border at a
/// tenth of the default border color, the theme's `radius.3xl` corners, and
/// the level 3 shadow. The bubble and the tail are one shape, so the
/// fill, the stroke, and the shadow follow the tail with no seam. It hugs its
/// [child], which brings its own padding, text, and colors, and sets no
/// height. A [customWidth] fixes the shell's width, the tail not counted.
///
/// The tail is an input: [tailSide] names the side of the shell it points
/// out of and [tailOffset] where it sits along that edge, so the shell keeps
/// no positioning of its own; pass the side and offset an anchored overlay
/// reports. The tail takes 8 px outside the [child]'s box and the shell on
/// its side. A null [tailSide] draws the shell with no tail.
///
/// ## Use when
///
/// - Building a popover-family surface that needs the shell and the pointing
///   tail around its own content
///
/// ## Don't use when
///
/// - Showing content to users; use the Popover instead
///
/// ## Accessibility
///
/// - Adds no role, label, focus stop, or key handling: the shell is
///   decorative, and its child's semantics and focus read unchanged
/// - Grows with its child at a larger text scale
/// - Moves and resizes nothing itself, so reduced motion changes nothing
class StratumBasePopover extends StratumStatelessWidget {
  const new({
    super.key,
    required this.child,
    this.tailSide,
    this.tailOffset = 0.5,
    super.customWidth,
    super.themeMode,
  });

  /// The content the shell wraps.
  final Widget child;

  /// The side of the shell the tail points out of; null draws no tail.
  ///
  /// `start` and `end` follow the text direction.
  final StratumOverlaySide? tailSide;

  /// Where the tail sits along its edge, from 0 to 1.
  ///
  /// Measured from the edge's visual left on the top and bottom, and from its
  /// top on the start and end side; the tail stays clear of the corners.
  final double tailOffset;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final shape = OverlayBubbleBorder(
      radius: BorderRadius.circular(theme.radius.xl3),
      tailWidth: _tailWidth,
      tailHeight: popoverTailHeight,
      tailSide: tailSide,
      tailOffset: tailOffset,
      side: BorderSide(color: theme.color.border.defaults.normal, width: 0.5),
    );
    return MediaGroundEnd(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: theme.color.background.control.popover,
          shape: shape,
          shadows: theme.shadow.level3,
        ),
        child: ContainerLayout(
          style: WidgetStyle(
            padding: shape.dimensions,
            width: switch (customWidth) {
              final width? => width + shape.dimensions.horizontal,
              null => null,
            },
          ),
          child: child,
        ),
      ),
    );
  }
}
