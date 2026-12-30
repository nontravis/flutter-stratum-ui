/// @docImport 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/large_shortcut/stratum_large_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut_cap.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_cap.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows a keyboard shortcut as large key caps, for moments when learning
/// the shortcut is the main point.
///
/// Each modifier cap shows its glyph above its word, such as "command"; a
/// character cap shows its character. [showBackground] draws the plate
/// behind the caps, and [darkKeys] draws black caps with white text. Each cap
/// sinks while its hardware key is down. In a group with a modifier, any
/// other cap sinks only while every modifier of the group is down too, so
/// typing its letter moves nothing; [pressesOnKey] false keeps every cap
/// still.
/// While a person types in a focused text field, with no Command, Control, or
/// Alt down, no cap sinks.
///
/// ## Use when
///
/// - An onboarding step, empty state, or feature callout introduces a
///   shortcut
/// - A shortcut reference panel lists combinations for users to memorize
///
/// ## Don't use when
///
/// - The combination sits beside an action label, as in a menu item or
///   table cell; use [StratumShortcutGroup] instead
/// - One key cap is needed to build your own layout; use
///   [StratumLargeShortcut] instead
///
/// ## Content
///
/// - Keep the combination to five keys or fewer, so it stays readable at a
///   glance
/// - Pair it with text that names the action, such as "Search everything"
///
/// ## Accessibility
///
/// - Reads one phrase of the key names joined by spaces, such as
///   "Command K"; [semanticLabel] replaces it, and a key's own label
///   replaces its name; the pressed look is never announced
/// - The caps are display-only: they take no focus and no tap
/// - An empty [semanticLabel] asserts in debug builds; wrap the widget in
///   [ExcludeSemantics] for no screen-reader node
/// - Never handles a key event: the app's shortcuts and a focused field get
///   every key while the caps listen
class StratumLargeShortcutGroup extends StratumStatelessWidget {
  const new({
    super.key,
    required this.keys,
    this.showBackground = true,
    this.darkKeys = false,
    this.pressesOnKey = true,
    this.semanticLabel,
    super.customWidth,
    super.customHeight,
    this.customStyle,
    this.largeShortcutMetrics,
  }) : assert(
         semanticLabel == null || semanticLabel.length > 0,
         'semanticLabel must not be empty; wrap the widget in '
         'ExcludeSemantics to drop its semantics node.',
       );

  /// The keys, one cap each, in reading order; must not be empty.
  final List<StratumKey> keys;

  /// True, the default: the plate is drawn behind the caps.
  final bool showBackground;

  /// True: black caps with white text; the app's theme mode never picks
  /// this look.
  final bool darkKeys;

  /// True, the default: each cap sinks while its key is down, unless it
  /// is dimmed; in a group with a modifier, any other cap also waits for every
  /// modifier. False keeps them still and adds no keyboard handler.
  final bool pressesOnKey;

  /// What a screen reader reads in place of the joined key names.
  final String? semanticLabel;

  /// Laid over the plate, or over the bare row of caps without
  /// [showBackground]; the caps keep the theme look. With a custom width its
  /// width fields size the row and the plate takes the rest.
  final WidgetStyle? customStyle;

  /// The lengths every cap draws in place of the one step's; null draws the
  /// step's own.
  final StratumLargeShortcutMetrics? largeShortcutMetrics;

  // MARK: - Build

  /// The one step the caps draw.
  static const List<WidgetSize> _steps = [WidgetSize.medium];

  @override
  Widget build(BuildContext context) {
    final keys = this.keys;
    assert(
      keys.isNotEmpty,
      'StratumLargeShortcutGroup needs at least one key.',
    );
    if (keys.isEmpty) return const ContainerLayout();
    // The tokens of the theme resolveTheme reads, with its space and radius
    // resolved for the window size.
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final labels = builtInLabelsOf(context);
    final capMetrics =
        largeShortcutMetrics ?? StratumLargeShortcutMetrics.of(_steps.single);
    final fit = resolveBoxSize(
      context,
      boxOf: (step) {
        final drawn = StratumLargeShortcutMetrics.of(step);
        return drawn.height + drawn.depth;
      },
      steps: _steps,
      bounds: customStyle,
    );
    final style = resolveStyle(
      context,
      showBackground ? _plate(theme) : const WidgetStyle(),
      customStyle,
    );
    final customWidth = fit.width;
    final modifiers = [
      for (final key in keys)
        if (key.isModifier) key,
    ];
    // Caps that do not fit the width wrap onto the next line, as text does,
    // rather than shrink below their drawn size.
    final caps = WrapLayout(
      alignment: customWidth == null
          ? WrapAlignment.start
          : WrapAlignment.center,
      gap: theme.space.xs2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final key in keys)
          ShortcutRowCap(
            child: LargeShortcutCap(
              keyboardKey: key,
              modifiers: modifiers,
              metrics: capMetrics,
              darkKeys: darkKeys,
              layoutHeight: fit.height,
              pressesOnKey: pressesOnKey,
            ),
          ),
      ],
    );
    return Semantics(
      container: true,
      label:
          semanticLabel ?? keys.map((key) => key.spokenName(labels)).join(' '),
      child: ExcludeSemantics(
        child: ShortcutTextScale(
          child: _row(context, style, customWidth, caps),
        ),
      ),
    );
  }

  /// The row, one tree with or without [customWidth], so setting it keeps
  /// the caps mounted. At [customWidth] the width fields of [style]
  /// win over it, the widest cap floors both, and the box takes the rest of
  /// [style]; the plate hugs [caps], centered in the row, so it never draws
  /// an empty band.
  Widget _row(
    BuildContext context,
    WidgetStyle style,
    double? customWidth,
    Widget caps,
  ) => ShortcutRowFloor(
    width: customWidth == null
        ? null
        : shortcutRowWidth(
            style.hasWindowOverrides
                ? style.resolve(resolveWindowSize(context))
                : style,
            customWidth,
          ),
    hugsChild: showBackground,
    child: ContainerLayout(
      style: customWidth == null ? style : shortcutWithoutWidthFields(style),
      child: caps,
    ),
  );

  /// The plate's theme look: a small top inset and a larger one on the other
  /// sides; the caps' depth margin adds to the bottom inset.
  WidgetStyle _plate(StratumTheme theme) {
    final space = theme.space;
    return WidgetStyle(
      padding: SpaceDirectional.insetOnly(
        start: space.xs2,
        top: space.xs4,
        end: space.xs2,
        bottom: space.xs2,
      ),
      backgroundColor: theme.color.background.defaults.surfaceLight,
      border: Border.all(
        color: theme.color.border.defaults.normal,
        width: theme.border.sm,
      ),
      borderRadius: BorderRadius.circular(theme.radius.xl),
    );
  }
}
