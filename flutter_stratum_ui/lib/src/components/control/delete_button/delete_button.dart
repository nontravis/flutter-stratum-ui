/// @docImport 'package:flutter_stratum_ui/src/components/control/button/button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/delete_button/stratum_delete_button_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Deletes the one item it sits beside, such as a list row, an uploaded file,
/// or a saved card. Deleting removes data; it never only hides a surface.
///
/// Draws the Figma DeleteButton: a trash can or a cross in an IconButton
/// box, medium unless `size` says otherwise, in one of four
/// [StratumButtonStyle]s. The glyph is pale at rest and turns negative while
/// hovered or pressed, over the destructive hover or press fill and its bevel,
/// whatever the style. A boxed style draws an 8 px space on the leading side,
/// and on the trailing side when asked; the `ghost` style draws none. A tap,
/// Enter, or Space runs [onPressed].
///
/// The button moves no focus and announces nothing: the screen that removes
/// the item moves focus to the next item, or to its list after the last one,
/// and announces the removal.
///
/// ## Use when
///
/// - A table row, file list, or card needs a compact delete action next to
///   the item it removes
///
/// ## Don't use when
///
/// - The press only exits or hides a surface; use [StratumCloseButton]
///   instead
/// - The user clears a filter or selection shown as a badge or tag; use
///   the close control of that badge or tag instead
/// - Deleting is the main action of a screen or dialog; use [StratumButton]
///   instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as the name of its one button node, with its
///   enabled, disabled, and focused states; name the item it deletes, such
///   as "Delete comment", since no text shows
/// - Shows [semanticLabel] as its tooltip on a pointer rest, keyboard focus,
///   or a long press, even while disabled; [tooltip] replaces the text, and an
///   empty one shows none
/// - Keeps its drawn size at any text scale, since it holds no text
/// - Binds no key but Enter and Space; follow the delete with an Undo or a
///   confirmation when the item cannot be recreated easily
/// - Honors reduced motion by jumping the hover and press change
class StratumDeleteButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.semanticLabel,
    this.showLeadingSpace = true,
    this.showTrailingSpace = false,
    this.tooltip,
    this.style = StratumButtonStyle.ghost,
    this.type = StratumDeleteButtonType.trash,
    WidgetSize? size,
    double? customSize,
    super.state,
    super.disabled,
    super.themeMode,
    this.onPressed,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel != '',
         'StratumDeleteButton.semanticLabel must not be empty.',
       ),
       assert(
         style == StratumButtonStyle.ghost ||
             style == StratumButtonStyle.outline ||
             style == StratumButtonStyle.shaded ||
             style == StratumButtonStyle.destructive,
         'StratumDeleteButton.style takes ghost, outline, shaded, or '
         'destructive, the four styles its Figma set draws.',
       ),
       super(
         size: size ?? WidgetSize.medium,
         customWidth: customSize,
         customHeight: customSize,
       );

  /// The item it deletes, read by a screen reader as the button's name. Must
  /// not be empty: a debug build asserts.
  final String semanticLabel;

  /// The glyph: the trash can, or the cross.
  final StratumDeleteButtonType type;

  /// The Figma look: `ghost`, `outline`, `shaded`, or `destructive`; any
  /// other style asserts in a debug build.
  final StratumButtonStyle style;

  /// Whether a boxed style draws its 8 px space on the leading side.
  final bool showLeadingSpace;

  /// Whether a boxed style draws its 8 px space on the trailing side.
  final bool showTrailingSpace;

  /// The text the tooltip shows in place of [semanticLabel], read after the
  /// name; null shows the name, and an empty text turns the tooltip off.
  final String? tooltip;

  /// Runs on a tap, Enter, or Space; null leaves the button inert.
  final VoidCallback? onPressed;

  /// This button's own side, glyph side, padding, radius, and colors, over
  /// the theme's; null draws the style.
  final StratumIconButtonCustomStyle? customStyle;

  /// This button's own side, glyph side, and padding, over the step of
  /// `size`, medium when it is null; null draws the step. A custom size sets
  /// the box over it, and a [customStyle] value wins over both.
  final StratumIconButtonMetrics? metrics;

  @override
  State<StratumDeleteButton> createState() => _StratumDeleteButtonState();
}

class _StratumDeleteButtonState extends State<StratumDeleteButton> {
  @override
  Widget build(BuildContext context) {
    final tokens = StratumTheme.of(context, themeMode: widget.themeMode);
    return spacedButton(
      button: IconButtonFrame(
        host: widget,
        steps: const [
          WidgetSize.tiny,
          WidgetSize.small,
          WidgetSize.medium,
          WidgetSize.large,
          WidgetSize.huge,
        ],
        metricsOf: StratumIconButtonMetrics.of,
        metrics: widget.metrics,
        semanticLabel: widget.semanticLabel,
        tooltip: widget.tooltip,
        look: buttonLookOf(widget.style, tokens),
        isShaded: widget.style == StratumButtonStyle.shaded,
        activeLook: buttonLookOf(StratumButtonStyle.destructive, tokens),
        restForeground: smallGlyphOf(widget.style, tokens).rest,
        activeForeground: smallGlyphOf(
          StratumButtonStyle.destructive,
          tokens,
        ).active,
        content: (context, foreground, glyphSide) => Icon(
          switch (widget.type) {
            StratumDeleteButtonType.trash => PhosphorIconsRegular.trash,
            StratumDeleteButtonType.cross => PhosphorIconsRegular.x,
          },
          size: glyphSide,
          color: foreground,
        ),
        onPressed: widget.onPressed,
        customStyle: widget.customStyle,
      ),
      style: widget.style,
      theme: tokens,
      start: widget.showLeadingSpace,
      end: widget.showTrailingSpace,
    );
  }
}
