import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/item_tap_surface.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The close glyph at the end of a closable tab, in the opacity of its
/// [state].
///
/// It reads [label] to a screen reader and calls [onTap] when tapped; without
/// [onTap] it draws the glyph only and adds no semantics node. It takes
/// `metrics.closeBox` in its tab, while its hit area is the platform's tap
/// size centered on the glyph; the tab's bar and `CloseHitRedirect` send a tap
/// there to the button.
/// Library-internal: the barrel never exports it; tests read it.
class TabCloseButton extends StatelessWidget {
  const new({
    super.key,
    required this.label,
    this.state = FullWidgetState.normal,
    this.onTap,
    required this.metrics,
  });

  /// The lengths of the step the bar draws.
  final StratumTabsMetrics metrics;

  /// The screen-reader label of the button.
  final String label;

  /// Called when the user taps the glyph; null leaves it inert.
  final VoidCallback? onTap;

  /// The state whose opacity the glyph shows.
  final FullWidgetState state;

  /// The side of the square the glyph's two strokes cross in, at every size.
  static const double glyph = 7;

  /// The opacity of the glyph in [state]: 0.6 at rest, 0.8 hovered, 1 pressed,
  /// and 0.5 disabled.
  static double opacityOf(FullWidgetState state) => switch (state) {
    FullWidgetState.hovered => 0.8,
    FullWidgetState.pressed => 1,
    FullWidgetState.disabled => 0.5,
    _ => 0.6,
  };

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final padding = theme.space.xs4;
    final minimum = TapTargetSize.currentMinimum;
    final button = CloseTargetBox(
      footprint: Size.square(metrics.closeBox),
      target: Size(
        math.max(metrics.closeBox, minimum.width),
        math.max(metrics.closeBox, minimum.height),
      ),
      child: ContainerLayout(
        style: WidgetStyle(
          padding: EdgeInsets.all(padding),
          alignment: Alignment.center,
          opacity: opacityOf(state),
        ),
        interaction: itemInteractionOf(
          state,
          onTap: onTap,
          canRequestFocus: false,
          tapTargetSize: TapTargetSize.shrinkWrap,
        ),
        semantics: onTap == null ? null : SemanticsProperties(label: label),
        child: CustomPaint(
          size: const Size.square(glyph),
          painter: CloseGlyphPainter(
            color: theme.color.icon.defaults.primary,
            shadows: const [],
            opacity: 1,
          ),
        ),
      ),
    );
    return onTap == null ? ExcludeSemantics(child: button) : button;
  }
}
