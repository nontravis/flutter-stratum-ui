import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The tail's width where it leaves the bubble, from the Figma set.
const double _tailWidth = 10;

/// How far the tail reaches out of the bubble, from the Figma set.
const double _tailHeight = 5;

/// The widest the bubble grows before its text wraps onto further lines.
const double _maxWidth = 240;

/// The width of the stroke around the bubble.
const double _strokeWidth = 0.5;

/// The share of the default border color the stroke keeps.
const double _strokeAlpha = 0.1;

/// Draws the small dark bubble that names an element or gives a one-phrase
/// hint, with an optional shortcut and a pointing tail.
///
/// Also called: Hint, Tooltip Bubble. The bubble only draws; it places,
/// opens, and closes nothing, and it takes its width from its parent's
/// constraints, so a long [text] wraps inside them.
///
/// ## Use when
///
/// - An icon button needs its name shown, or a control needs a hint that fits
///   in one phrase
///
/// ## Don't use when
///
/// - The hint needs a title, an image, or an action; use a rich tooltip
///   instead
/// - The user opens a panel to read or act in; use a popover instead
/// - The only copy of a fact would live in the hint: touch users reach it
///   only by a long-press
///
/// ## Content
///
/// - Write [text] in under about 60 characters, in sentence case, with no
///   trailing period
/// - A null or empty [text] draws nothing
///
/// ## Accessibility
///
/// - The bubble stays hidden from the screen reader: its text names or
///   describes the trigger, which carries the label
/// - Adds no focus stop, tap target, or key handling
/// - Grows with its text at a larger text scale and wraps
/// - Moves and resizes nothing itself, so reduced motion changes nothing
class StratumSimpleTooltip extends StratumStatelessWidget {
  const new({
    super.key,
    required this.text,
    this.shortcutKeys,
    this.tailSide,
    this.tailOffset = 0.5,
    super.themeMode,
  });

  /// The hint; null or empty draws nothing.
  final String? text;

  /// The keys of the trigger's shortcut, drawn after the text on the bubble's
  /// own color; null or empty hides the shortcut.
  final List<StratumKey>? shortcutKeys;

  /// The side of the bubble the tail points out of; null draws no tail.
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
    final label = text;
    if (label == null || label.isEmpty) return const SizedBox.shrink();

    final theme = StratumTheme.of(context, themeMode: themeMode);
    final shape = OverlayBubbleBorder(
      radius: BorderRadius.circular(theme.radius.sm),
      tailWidth: _tailWidth,
      tailHeight: _tailHeight,
      tailSide: tailSide,
      tailOffset: tailOffset,
      side: BorderSide(
        color: theme.color.border.defaults.normal.withValues(
          alpha: _strokeAlpha,
        ),
        width: _strokeWidth,
      ),
    );
    final keys = shortcutKeys;
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: theme.color.background.control.tooltip,
            shape: shape,
            shadows: theme.shadow.level3,
          ),
          child: ContainerLayout(
            style: WidgetStyle(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: theme.space.xs2,
                vertical: theme.space.xs4,
              ).add(shape.dimensions),
            ),
            child: RowLayout(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              gap: theme.space.xs2,
              children: [
                Flexible(
                  // The bubble is never interactive: its scroll takes no focus.
                  child: ExcludeFocus(
                    child: ContainerLayout(
                      scroll: const Scroll(),
                      child: Text(
                        label,
                        style: StratumTextStyle
                            .body
                            .s12
                            .medium
                            .colorPrimaryOnColor
                            .build(context),
                      ),
                    ),
                  ),
                ),
                if (keys != null && keys.isNotEmpty)
                  StratumShortcutGroup(keys: keys, onColor: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
