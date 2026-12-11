import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The size of a step button's glyph, in logical pixels.
const double _glyphSize = 16;

/// Two step buttons across a split's seam, pointing by screen direction.
///
/// Each takes the platform's minimum tap target, no focus, and no semantics.
/// A null [onBackward] or [onForward] draws that button disabled. They fade
/// with [shown] and take no pointer while hidden.
class SplitStepButtons extends StatelessWidget {
  const new({
    super.key,
    required this.axis,
    required this.shown,
    required this.onBackward,
    required this.onForward,
  });

  /// The split's axis; the buttons line up along it.
  final Axis axis;

  /// Whether the buttons are visible and take a tap.
  final bool shown;

  /// Called when the left (or up) button is tapped; null disables it.
  final VoidCallback? onBackward;

  /// Called when the right (or down) button is tapped; null disables it.
  final VoidCallback? onForward;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final motion = theme.animation.fast;
    final horizontal = axis == Axis.horizontal;
    final buttons = [
      _button(
        theme,
        horizontal
            ? PhosphorIconsRegular.caretLeft
            : PhosphorIconsRegular.caretUp,
        onBackward,
      ),
      _button(
        theme,
        horizontal
            ? PhosphorIconsRegular.caretRight
            : PhosphorIconsRegular.caretDown,
        onForward,
      ),
    ];
    return IgnorePointer(
      ignoring: !shown,
      child: AnimatedOpacity(
        opacity: shown ? 1 : 0,
        duration: motion.duration ?? Duration.zero,
        curve: motion.curve ?? Curves.easeInOutSine,
        child: ExcludeSemantics(
          // Fixed so a right-to-left page neither reorders the buttons nor
          // mirrors their glyphs: each points by screen direction.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: horizontal
                ? RowLayout(mainAxisSize: MainAxisSize.min, children: buttons)
                : ColumnLayout(
                    mainAxisSize: MainAxisSize.min,
                    children: buttons,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _button(StratumTheme theme, IconData glyph, VoidCallback? onTap) {
    final size = TapTargetSize.minimumFor(defaultTargetPlatform);
    final button = ContainerLayout(
      style: WidgetStyle(
        width: size.width,
        height: size.height,
        alignment: Alignment.center,
        backgroundColor: theme.color.background.defaults.surface,
        border: Border.all(color: theme.color.border.defaults.normal),
        borderRadius: BorderRadius.circular(theme.radius.sm),
      ),
      interaction: Interaction(
        onTap: onTap,
        disabled: onTap == null,
        canRequestFocus: false,
        excludeFromSemantics: true,
      ),
      child: Icon(
        glyph,
        size: _glyphSize,
        color: theme.color.icon.defaults.primary,
      ),
    );
    // The tap surface shows the forbidden cursor only for a disabled surface
    // that has a callback, and a disabled button has none, so it shows it here.
    return MouseRegion(
      cursor: onTap == null ? SystemMouseCursors.forbidden : MouseCursor.defer,
      child: button,
    );
  }
}
