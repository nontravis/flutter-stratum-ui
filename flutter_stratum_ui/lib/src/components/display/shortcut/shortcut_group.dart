/// @docImport 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut_group.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut_group/stratum_shortcut_group_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_cap.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows a full keyboard shortcut as a row of key caps read as one combined
/// action.
///
/// Also called: Keyboard Shortcut, Hotkey. Place it beside the action it
/// triggers. Each raised cap sinks while its hardware key is down, so holding
/// Command and S sinks both caps. In a group with a modifier, any other cap
/// sinks only while every modifier of the group is down too, so typing its
/// letter moves nothing; [pressesOnKey] false keeps every cap still.
/// While a person types in a focused text field, with no Command, Control, or
/// Alt down, no cap sinks.
///
/// ## Use when
///
/// - A menu item, tooltip, or command palette entry shows its shortcut
/// - A hint sits on a dark or brand-colored surface, even for a single key;
///   set [onColor]
///
/// ## Don't use when
///
/// - One key stands alone on a regular surface, or it is Escape beside a
///   close control; use [StratumShortcut] instead
/// - The shortcut is the main thing being taught; use
///   [StratumLargeShortcutGroup] instead
///
/// ## Content
///
/// - Order the keys by platform convention and end with the action key
/// - Show Command on macOS and Control on Windows and Linux
/// - Use the [StratumShortcutStyle.subtle] style in dense rows such as menu
///   items, so the hint does not compete with the label
/// - List only the keys to show: a gap reads as a missing key
///
/// ## Accessibility
///
/// - Reads one phrase of the key names joined by spaces, such as
///   "Command Shift P"; [semanticLabel] replaces it, and a key's own label
///   replaces its name; the pressed look is never announced
/// - The caps are display-only: they take no focus and no tap
/// - An empty [semanticLabel] asserts in debug builds; wrap the widget in
///   [ExcludeSemantics] for no screen-reader node
/// - Never handles a key event: the app's shortcuts and a focused field get
///   every key while the caps listen
class StratumShortcutGroup extends StratumStatelessWidget {
  const new({
    super.key,
    required this.keys,
    this.onColor = false,
    this.pressesOnKey = true,
    this.semanticLabel,
    this.style = StratumShortcutStyle.button,
    super.size,
    super.customWidth,
    super.customHeight,
    this.customStyle,
    this.metrics,
    this.shortcutMetrics,
  }) : assert(
         semanticLabel == null || semanticLabel.length > 0,
         'semanticLabel must not be empty; wrap the widget in '
         'ExcludeSemantics to drop its semantics node.',
       );

  /// The keys, one cap each, in reading order; must not be empty.
  final List<StratumKey> keys;

  final StratumShortcutStyle style;

  /// True: the caps take the look drawn for a dark or brand surface.
  final bool onColor;

  /// True, the default: each raised cap sinks while its key is down, unless it
  /// is dimmed; in a group with a modifier, any other cap also waits for every
  /// modifier. False keeps them still and adds no keyboard handler.
  final bool pressesOnKey;

  /// What a screen reader reads in place of the joined key names.
  final String? semanticLabel;

  /// Laid over the row box; the caps keep the theme look.
  final WidgetStyle? customStyle;

  /// The group's own lengths, the gap between the caps, in place of its
  /// step's; null draws the step's own.
  final StratumShortcutGroupMetrics? metrics;

  /// The lengths every cap draws in place of its step's; null draws the
  /// step's own.
  final StratumShortcutMetrics? shortcutMetrics;

  /// The steps the caps draw.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  @override
  Widget build(BuildContext context) {
    assert(keys.isNotEmpty, 'StratumShortcutGroup needs at least one key.');
    if (keys.isEmpty) return const ContainerLayout();
    final fit = resolveBoxSize(
      context,
      boxOf: (step) {
        final own = StratumShortcutMetrics.of(step);
        return own.side + own.depth;
      },
      steps: _steps,
      bounds: customStyle,
    );
    final labels = builtInLabelsOf(context);
    final rowStyle = resolveStyle(context, const WidgetStyle(), customStyle);
    final customWidth = fit.width;
    final modifiers = [
      for (final key in keys)
        if (key.isModifier) key,
    ];
    return Semantics(
      container: true,
      label:
          semanticLabel ?? keys.map((key) => key.spokenName(labels)).join(' '),
      child: ShortcutTextScale(
        // The instance style's width wins over the custom width, and the
        // widest cap floors both.
        child: ShortcutRowFloor(
          width: customWidth == null
              ? null
              : shortcutRowWidth(
                  rowStyle.hasWindowOverrides
                      ? rowStyle.resolve(resolveWindowSize(context))
                      : rowStyle,
                  customWidth,
                ),
          // Caps that do not fit the width wrap onto the next line, as text
          // does, rather than shrink below their drawn size.
          child: WrapLayout(
            style: customWidth == null
                ? rowStyle
                : shortcutWithoutWidthFields(rowStyle),
            alignment: customWidth == null
                ? WrapAlignment.start
                : WrapAlignment.center,
            gap: (metrics ?? StratumShortcutGroupMetrics.of(fit.step)).gap,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final key in keys)
                ShortcutRowCap(
                  child: ShortcutCap(
                    keyboardKey: key,
                    modifiers: modifiers,
                    metrics:
                        shortcutMetrics ?? StratumShortcutMetrics.of(fit.step),
                    style: style,
                    size: fit.step,
                    layoutHeight: fit.height,
                    onColor: onColor,
                    pressesOnKey: pressesOnKey,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
