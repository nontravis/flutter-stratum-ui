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

/// The chevron of a tree row: a caret that points to the end while the row
/// is closed and down while it is open, on the fill of its [state]. It takes the
/// secondary icon color, or the primary one in a disabled row.
///
/// It takes `metrics.chevron` square in its row and paints at that size,
/// while its hit area is the platform's tap size centered on the caret; the
/// row's `CloseHitRedirect` sends a tap there to the button.
/// Library-internal: the barrel never exports it; tests read it.
class TreeExpandButton extends StatelessWidget {
  const new({
    super.key,
    required this.expanded,
    this.spillShift = 0,
    this.state = FullWidgetState.normal,
    this.onTap,
    required this.metrics,
  });

  /// Whether the row is open.
  final bool expanded;

  /// The lengths of the step the tree draws.
  final StratumTreeViewMetrics metrics;

  /// Called when the user taps the chevron; null leaves it with no tap
  /// surface of its own.
  final VoidCallback? onTap;

  /// The state whose fill the button shows.
  final FullWidgetState state;

  /// How far down in px the hit area moves from the caret's center, so it stays
  /// inside the row, whose edge refuses a tap past it.
  final double spillShift;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final minimum = TapTargetSize.currentMinimum;
    final animation = itemFillAnimationOf(context);
    return CloseTargetBox(
      glyphOffset: Offset(0, spillShift),
      footprint: Size.square(metrics.chevron),
      target: Size(
        math.max(metrics.chevron, minimum.width),
        math.max(metrics.chevron, minimum.height),
      ),
      child: ContainerLayout(
        style: const WidgetStyle(alignment: Alignment.center),
        // The row's own node carries the semantics; the chevron adds none.
        interaction: itemInteractionOf(
          state,
          onTap: onTap,
          canRequestFocus: false,
          tapTargetSize: TapTargetSize.shrinkWrap,
        ).copyWith(excludeFromSemantics: true),
        child: ContainerLayout(
          style: WidgetStyle(
            width: metrics.chevron,
            height: metrics.chevron,
            alignment: Alignment.center,
            borderRadius: BorderRadius.circular(theme.radius.sm),
            backgroundColor: switch (state) {
              FullWidgetState.hovered => theme.color.state.hoverLight,
              FullWidgetState.pressed => theme.color.state.pressLight,
              _ => null,
            },
            animationStyle: animation,
          ),
          child: StratumCaret(
            customSize: metrics.chevron,
            customColor: state == FullWidgetState.disabled
                ? theme.color.icon.defaults.primary
                : theme.color.icon.defaults.secondary,
            direction: expanded
                ? StratumCaretDirection.down
                : StratumCaretDirection.end,
          ),
        ),
      ),
    );
  }
}
