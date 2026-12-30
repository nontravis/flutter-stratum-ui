/// @docImport 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut_group.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/large_shortcut/stratum_large_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut_cap.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_cap.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows one keyboard key as a large key cap.
///
/// A modifier cap shows its glyph above its word, such as "command"; a
/// character cap shows its character. The cap stands raised on its depth;
/// [darkKeys] draws it black with white text. It sinks while its hardware key
/// is down, so a screen that teaches a key answers the user's fingers;
/// [pressesOnKey] false keeps it still. It stays up while a person types in a
/// focused text field.
///
/// ## Use when
///
/// - Building your own layout of large keys, such as a keyboard map in an
///   onboarding step
///
/// ## Don't use when
///
/// - Two or more keys must read as one combination; use
///   [StratumLargeShortcutGroup] instead
/// - The key sits beside an action label, as in a menu item or tooltip; use
///   [StratumShortcut] instead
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
/// - [disabled] dims the cap, reports it disabled, and with [onPressed]
///   refuses taps, keys, and focus
/// - An empty [semanticLabel] asserts in debug builds; wrap the widget in
///   [ExcludeSemantics] for no screen-reader node
/// - Never handles a key event: the app's shortcuts and a focused field get
///   every key while the cap listens
class StratumLargeShortcut extends StratumStatelessWidget {
  const new({
    super.key,
    required this.keyboardKey,
    this.darkKeys = false,
    this.pressesOnKey = true,
    this.semanticLabel,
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

  /// True: a black cap with white text; the app's theme mode never picks
  /// this look.
  final bool darkKeys;

  /// True, the default: the cap sinks while its hardware key is down, unless
  /// it is dimmed. False keeps it still and adds no keyboard handler.
  final bool pressesOnKey;

  /// Called on a tap, Enter, or Space; null takes no focus and no tap.
  final VoidCallback? onPressed;

  /// What a screen reader reads in place of the key's name.
  final String? semanticLabel;

  /// Laid over the cap's theme look. The cap adds its depth to any margin and
  /// owns its pressed shadow, so it still sinks.
  final WidgetStyle? customStyle;

  /// The lengths the cap draws in place of the one step's; null draws the
  /// step's own. A custom width or height sets the cap's box, and
  /// [customStyle] wins over both.
  final StratumLargeShortcutMetrics? metrics;

  /// The one step the cap draws.
  static const List<WidgetSize> _steps = [WidgetSize.medium];

  @override
  Widget build(BuildContext context) {
    final own = metrics ?? StratumLargeShortcutMetrics.of(_steps.single);
    final fit = resolveBoxSize(
      context,
      boxOf: (step) {
        final drawn = StratumLargeShortcutMetrics.of(step);
        return drawn.height + drawn.depth;
      },
      steps: _steps,
      // The instance style bounds the face, so the layout bounds are those
      // plus the depth.
      bounds: shortcutLayoutBounds(customStyle, own.depth),
    );
    return ShortcutTextScale(
      child: LargeShortcutCap(
        keyboardKey: keyboardKey,
        metrics: own,
        darkKeys: darkKeys,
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
