/// @docImport 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_cap.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows one keyboard key as a key cap.
///
/// Also called: Keycap, Kbd. A [StratumShortcutStyle.button] cap stands
/// raised on its depth and sinks while its hardware key is down, so a screen
/// that teaches a shortcut answers the user's fingers; [pressesOnKey] false
/// keeps it still. It stays up while a person types in a focused text field.
/// A [StratumShortcutStyle.subtle] cap is flat and never sinks.
///
/// ## Use when
///
/// - The whole shortcut is one key, such as Enter or Tab, beside a menu item
///   or tooltip
/// - Building your own key layout, such as a shortcut reference grid
///
/// ## Don't use when
///
/// - Two or more keys must read as one combination, or the key sits on a
///   dark surface; use [StratumShortcutGroup] instead
/// - The shortcut is the main thing being taught; use [StratumLargeShortcut]
///   instead
///
/// ## Content
///
/// - Write the key as printed on the keyboard, such as "Enter" or "K", with
///   named keys in title case
/// - Do not show a key the platform lacks, such as Command on Windows
///
/// ## Accessibility
///
/// - Reads the key's name in words, such as "Command" for the command glyph;
///   [semanticLabel] or the key's own label replaces it; the pressed look is
///   never announced
/// - With [onPressed], reads as a button that Tab reaches and Enter, Space,
///   or a tap runs; its target grows to the platform minimum
/// - An empty [semanticLabel] asserts in debug builds; wrap the widget in
///   [ExcludeSemantics] for no screen-reader node
/// - Never handles a key event: the app's shortcuts and a focused field get
///   every key while the cap listens
class StratumShortcut extends StratumStatelessWidget {
  const new({
    super.key,
    required this.keyboardKey,
    this.pressesOnKey = true,
    this.semanticLabel,
    this.style = StratumShortcutStyle.button,
    super.size,
    super.customWidth,
    super.customHeight,
    super.state,
    super.disabled,
    this.onPressed,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel == null || semanticLabel.length > 0,
         'semanticLabel must not be empty; wrap the widget in '
         'ExcludeSemantics to drop its semantics node.',
       );

  /// The key the cap shows; named so because `key` is the widget's own key.
  final StratumKey keyboardKey;

  final StratumShortcutStyle style;

  /// True, the default: a raised cap sinks while its hardware key is down,
  /// unless it is dimmed. False keeps it still and adds no keyboard handler.
  final bool pressesOnKey;

  /// Called on a tap, Enter, or Space; null takes no focus and no tap.
  final VoidCallback? onPressed;

  /// What a screen reader reads in place of the key's name.
  final String? semanticLabel;

  /// Laid over the cap's theme look. A raised cap adds its depth to any
  /// margin and owns its pressed shadow, so it still sinks.
  final WidgetStyle? customStyle;

  /// The lengths the cap draws in place of its step's; null draws the step's
  /// own. A custom width or height sets the cap's box, and [customStyle] wins
  /// over both.
  final StratumShortcutMetrics? metrics;

  /// The steps the cap draws.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  @override
  Widget build(BuildContext context) {
    // The instance style bounds the face, so a raised cap's layout bounds
    // are those plus the depth of the step they pick: the largest step whose
    // own depth, added to the bounds, picks that same step.
    StratumBoxSize pick(double depth) => resolveBoxSize(
      context,
      boxOf: (step) {
        final own = StratumShortcutMetrics.of(step);
        return own.side + own.depth;
      },
      steps: _steps,
      bounds: shortcutLayoutBounds(customStyle, depth),
    );
    StratumBoxSize settle() {
      for (final step in _steps.reversed) {
        final candidate = pick(
          metrics?.depth ?? StratumShortcutMetrics.of(step).depth,
        );
        if (candidate.step == step) return candidate;
      }
      return pick(0);
    }

    final fit = style == StratumShortcutStyle.button && customStyle != null
        ? settle()
        : pick(0);
    return ShortcutTextScale(
      child: ShortcutCap(
        keyboardKey: keyboardKey,
        metrics: metrics ?? StratumShortcutMetrics.of(fit.step),
        style: style,
        size: fit.step,
        layoutWidth: fit.width,
        layoutHeight: fit.height,
        state: state,
        pressesOnKey: pressesOnKey,
        onPressed: onPressed,
        semanticLabel:
            semanticLabel ?? keyboardKey.spokenName(builtInLabelsOf(context)),
        customStyle: resolveStyle(context, const WidgetStyle(), customStyle),
      ),
    );
  }
}
