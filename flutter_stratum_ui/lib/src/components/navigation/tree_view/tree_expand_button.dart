import 'dart:math' as math;

import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_view_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart';
import 'package:flutter_stratum_ui/src/components/navigation/item_tap_surface.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// How a [TreeExpandButton] draws its box.
enum TreeExpandButtonStyle {
  /// A fill and a border at rest, for a button that takes an icon's place.
  shaded,

  /// A caret alone until the pointer is on it.
  ghost,
}

/// The chevron of a tree row: a caret that points to the end while the row
/// is closed and down while it is open, on the box of its [style], which the
/// pointer on the button fills. It takes the secondary icon color, or the
/// primary one in a disabled row.
///
/// It takes `metrics.chevron` square in its row and fills [boxSideOf] square
/// around the caret, past its slot where that is smaller. Its hit area is the
/// larger of that box and the platform's tap size; the row's `CloseHitRedirect`
/// sends a tap there to the button.
/// Library-internal: the barrel never exports it; tests read it.
class TreeExpandButton extends StatelessWidget {
  const new({
    super.key,
    required this.expanded,
    this.spillShift = 0,
    required this.style,
    this.disabled = false,
    this.onTap,
    this.onPressChanged,
    required this.metrics,
  });

  /// The side of the box the button fills on hover and press, at every step.
  static const _boxSide = 24.0;

  /// The side of the button's box: a caret made larger than it grows it.
  static double boxSideOf(StratumTreeViewMetrics metrics) =>
      math.max(_boxSide, metrics.chevron);

  /// Whether the row is open.
  final bool expanded;

  /// The lengths of the step the tree draws.
  final StratumTreeViewMetrics metrics;

  /// Called when the user taps the chevron; null leaves it with no tap
  /// surface of its own.
  final VoidCallback? onTap;

  /// Called as a pointer goes down on the button and as it lets go.
  final ValueChanged<bool>? onPressChanged;

  /// How the box is drawn.
  final TreeExpandButtonStyle style;

  /// Whether the row is disabled.
  final bool disabled;

  /// How far down in px the hit area moves from the caret's center, so it stays
  /// inside the row, whose edge refuses a tap past it.
  final double spillShift;

  /// The box's fill in [state]: the hover or press layer over the rest fill.
  Color? _fillOf(StratumTheme theme, FullWidgetState state) {
    final rest = style == TreeExpandButtonStyle.shaded
        ? theme.color.button.shaded.normal
        : null;
    final layer = switch (state) {
      FullWidgetState.hovered => theme.color.state.hover,
      FullWidgetState.pressed => theme.color.state.pressLight,
      _ => null,
    };
    if (layer == null) return rest;
    return rest == null ? layer : Color.alphaBlend(layer, rest);
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final minimum = TapTargetSize.currentMinimum;
    final box = boxSideOf(metrics);
    final animation = itemFillAnimationOf(context);
    final forced = disabled ? FullWidgetState.disabled : FullWidgetState.normal;
    return CloseTargetBox(
      glyphOffset: Offset(0, spillShift),
      footprint: Size.square(metrics.chevron),
      target: Size(math.max(box, minimum.width), math.max(box, minimum.height)),
      child: ContainerLayout(
        style: const WidgetStyle(alignment: Alignment.center),
        // The row's own node carries the semantics; the chevron adds none.
        interaction:
            itemInteractionOf(
              forced,
              onTap: onTap,
              canRequestFocus: false,
              tapTargetSize: TapTargetSize.shrinkWrap,
            ).copyWith(
              excludeFromSemantics: true,
              onHighlightChanged: onPressChanged,
            ),
        builder: (context, surface) {
          final state = itemFillStateOf(forced, surface);
          // The shift moves the hit area alone; the box stays on its slot.
          return Transform.translate(
            offset: Offset(0, -spillShift),
            child: ContainerLayout(
              style: WidgetStyle(
                width: box,
                height: box,
                alignment: Alignment.center,
                borderRadius: BorderRadius.circular(theme.radius.sm),
                backgroundColor: _fillOf(theme, state),
                border: style == TreeExpandButtonStyle.shaded
                    ? Border.all(color: theme.color.border.control.shaded)
                    : null,
                animationStyle: animation,
              ),
              child: StratumCaret(
                customSize: metrics.chevron,
                customColor: disabled
                    ? theme.color.icon.defaults.primary
                    : theme.color.icon.defaults.secondary,
                direction: expanded
                    ? StratumCaretDirection.down
                    : StratumCaretDirection.end,
              ),
            ),
          );
        },
      ),
    );
  }
}
