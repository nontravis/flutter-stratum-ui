/// @docImport 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/close_drawer_button/stratum_drawer_edge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Collapses a side drawer back into the screen edge it came from.
///
/// Draws the Figma CloseDrawerButton: a double caret in the medium
/// IconButton box, in one of three [StratumButtonStyle]s. The caret points
/// toward [edge], so `end` draws it pointing right under left-to-right text,
/// and the caret mirrors under right-to-left text. It keeps the primary
/// icon color at rest, hovered, and pressed; hover and press change only the
/// box, over the style's hover or press fill and its bevel. A boxed style
/// draws an 8 px space on the end side; the `ghost` style draws none. A tap,
/// Enter, or Space runs [onPressed]; the drawer owns Escape.
///
/// ## Use when
///
/// - A side drawer collapses back to the screen edge and needs an
///   always-visible control to do it
///
/// ## Don't use when
///
/// - The surface is a floating panel, sheet, or overlay; use
///   [StratumCloseButton] instead
/// - The surface is a modal dialog with a header; use
///   [StratumModalCloseButton] instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as the name of its one button node, with its
///   enabled, disabled, and focused states; name the drawer, such as
///   "Collapse filters", since no text shows
/// - Shows [semanticLabel] as its tooltip on a pointer rest, keyboard focus,
///   or a long press, even while disabled; [tooltip] replaces the text, and an
///   empty one shows none
/// - Keeps its drawn size at any text scale, since it holds no text
/// - Binds no key: the drawer returns focus to the control that opened it
/// - Honors reduced motion by jumping the hover and press change
class StratumCloseDrawerButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.semanticLabel,
    this.edge = StratumDrawerEdge.end,
    this.tooltip,
    this.style = StratumButtonStyle.ghost,
    double? customSize,
    super.state,
    super.disabled,
    super.themeMode,
    this.onPressed,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel != '',
         'StratumCloseDrawerButton.semanticLabel must not be empty.',
       ),
       assert(
         style == StratumButtonStyle.ghost ||
             style == StratumButtonStyle.outline ||
             style == StratumButtonStyle.shaded,
         'StratumCloseDrawerButton.style takes ghost, outline, or shaded, '
         'the three styles its Figma set draws.',
       ),
       super(
         size: WidgetSize.medium,
         customWidth: customSize,
         customHeight: customSize,
       );

  /// The drawer it collapses, read by a screen reader as the button's name.
  /// Must not be empty: a debug build asserts.
  final String semanticLabel;

  /// The screen edge the drawer collapses into; the caret points toward it.
  final StratumDrawerEdge edge;

  /// The text the tooltip shows in place of [semanticLabel], read after the
  /// name; null shows the name, and an empty text turns the tooltip off.
  final String? tooltip;

  /// The Figma look: `ghost`, `outline`, or `shaded`; any other style
  /// asserts in a debug build.
  final StratumButtonStyle style;

  /// Runs on a tap, Enter, or Space; null leaves the button inert.
  final VoidCallback? onPressed;

  /// This button's own side, glyph side, padding, radius, and colors, over
  /// the theme's; null draws the style.
  final StratumIconButtonCustomStyle? customStyle;

  /// This button's own side, glyph side, and padding, over the medium step's;
  /// null draws the step. A custom size sets the box over it, and a
  /// [customStyle] value wins over both.
  final StratumIconButtonMetrics? metrics;

  @override
  State<StratumCloseDrawerButton> createState() =>
      _StratumCloseDrawerButtonState();
}

class _StratumCloseDrawerButtonState extends State<StratumCloseDrawerButton> {
  @override
  Widget build(BuildContext context) {
    final tokens = StratumTheme.of(context, themeMode: widget.themeMode);
    final glyph = tokens.color.icon.defaults.primary;
    final caret = switch (widget.edge) {
      StratumDrawerEdge.start => PhosphorIconsRegular.caretDoubleLeft,
      StratumDrawerEdge.end => PhosphorIconsRegular.caretDoubleRight,
    };
    return spacedButton(
      button: IconButtonFrame(
        host: widget,
        steps: const [WidgetSize.medium],
        metricsOf: StratumIconButtonMetrics.of,
        metrics: widget.metrics,
        semanticLabel: widget.semanticLabel,
        tooltip: widget.tooltip,
        look: buttonLookOf(widget.style, tokens),
        isShaded: widget.style == StratumButtonStyle.shaded,
        restForeground: glyph,
        activeForeground: glyph,
        content: (context, foreground, glyphSide) =>
            Icon(caret, size: glyphSide, color: foreground),
        onPressed: widget.onPressed,
        customStyle: widget.customStyle,
      ),
      style: widget.style,
      theme: tokens,
      start: false,
      end: true,
    );
  }
}
