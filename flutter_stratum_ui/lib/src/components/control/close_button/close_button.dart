/// @docImport 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/close_drawer_button/close_drawer_button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/delete_button/delete_button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Dismisses a floating surface when the user chooses to exit, such as a
/// bottom sheet, a toast, or a full-screen overlay. Closing saves or confirms
/// nothing.
///
/// Draws the Figma CloseButton: the X glyph in the medium IconButton box, or
/// in the 24 px tiny one, in one of four [StratumButtonStyle]s. A widget size
/// the two lack takes the nearer one, the smaller on a tie. The glyph is pale
/// at rest and darker while hovered or pressed, over the style's hover or press
/// fill and its bevel. A boxed style draws an 8 px space on the leading side,
/// and on the trailing side when asked; the `ghost` style draws none. A tap,
/// Enter, or Space runs [onPressed]; the surface the button sits in owns
/// Escape.
///
/// A `customSize` sets the box side over the size and draws with the medium
/// step's glyph and radius.
///
/// ## Use when
///
/// - A filter panel, media viewer, or video overlay needs an always-visible
///   way out
///
/// ## Don't use when
///
/// - The surface is a modal dialog with a header; use
///   [StratumModalCloseButton] instead
/// - The user returns to the previous step of a flow; use
///   [StratumBackButton] instead
/// - A side drawer collapses to the screen edge; use
///   [StratumCloseDrawerButton] instead
/// - The press removes an item and its data; use
///   [StratumDeleteButton] instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as the name of its one button node, with its
///   enabled, disabled, and focused states; name what it closes, such as
///   "Close filters", since no text shows
/// - Shows [semanticLabel] as its tooltip on a pointer rest, keyboard focus,
///   or a long press, even while disabled; [tooltip] replaces the text, and an
///   empty one shows none
/// - Keeps its drawn size at any text scale, since it holds no text
/// - Grows the target to the platform minimum around the drawn box
/// - Binds no key: the surface it sits in returns focus to the control that
///   opened it
/// - Honors reduced motion by jumping the hover and press change
class StratumCloseButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.semanticLabel,
    this.showLeadingSpace = true,
    this.showTrailingSpace = false,
    this.tooltip,
    this.style = StratumButtonStyle.ghost,
    WidgetSize super.size = WidgetSize.medium,
    double? customSize,
    super.state,
    super.disabled,
    super.themeMode,
    this.onPressed,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel != '',
         'StratumCloseButton.semanticLabel must not be empty.',
       ),
       assert(
         style == StratumButtonStyle.ghost ||
             style == StratumButtonStyle.outline ||
             style == StratumButtonStyle.shaded ||
             style == StratumButtonStyle.destructive,
         'StratumCloseButton.style takes ghost, outline, shaded, or '
         'destructive, the four styles its Figma set draws.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The exact surface it closes, read by a screen reader as the button's
  /// name. Must not be empty: a debug build asserts.
  final String semanticLabel;

  /// Whether a boxed style draws its 8 px space on the leading side.
  final bool showLeadingSpace;

  /// Whether a boxed style draws its 8 px space on the trailing side.
  final bool showTrailingSpace;

  /// The text the tooltip shows in place of [semanticLabel], read after the
  /// name; null shows the name, and an empty text turns the tooltip off.
  final String? tooltip;

  /// The Figma look: `ghost`, `outline`, `shaded`, or `destructive`; any
  /// other style asserts in a debug build.
  final StratumButtonStyle style;

  /// Runs on a tap, Enter, or Space; null leaves the button inert.
  final VoidCallback? onPressed;

  /// This button's own side, glyph side, padding, radius, and colors, over
  /// the theme's; null draws the style.
  final StratumIconButtonCustomStyle? customStyle;

  /// This button's own side, glyph side, and padding, over the step's; null
  /// draws the step. A custom size sets the box over it, and a [customStyle]
  /// value wins over both.
  final StratumIconButtonMetrics? metrics;

  @override
  State<StratumCloseButton> createState() => _StratumCloseButtonState();
}

class _StratumCloseButtonState extends State<StratumCloseButton> {
  /// The steps the Figma set draws, ascending.
  static const List<WidgetSize> _steps = [WidgetSize.tiny, WidgetSize.medium];

  /// The only step a custom size draws with: it picks the box, not the step.
  static const List<WidgetSize> _customSizeSteps = [WidgetSize.medium];

  /// The metrics of the drawn step nearest [size], the smaller on a tie.
  static StratumIconButtonMetrics _metricsOf(WidgetSize size) =>
      StratumIconButtonMetrics.of(
        size <= WidgetSize.small ? WidgetSize.tiny : WidgetSize.medium,
      );

  @override
  Widget build(BuildContext context) {
    final tokens = StratumTheme.of(context, themeMode: widget.themeMode);
    final glyph = smallGlyphOf(widget.style, tokens);
    final hasCustomSize = widget.customHeight != null;
    return spacedButton(
      button: IconButtonFrame(
        host: widget,
        steps: hasCustomSize ? _customSizeSteps : _steps,
        metricsOf: hasCustomSize ? StratumIconButtonMetrics.of : _metricsOf,
        metrics: widget.metrics,
        semanticLabel: widget.semanticLabel,
        tooltip: widget.tooltip,
        look: buttonLookOf(widget.style, tokens),
        isShaded: widget.style == StratumButtonStyle.shaded,
        restForeground: glyph.rest,
        activeForeground: glyph.active,
        content: (context, foreground, glyphSide) =>
            Icon(PhosphorIconsRegular.x, size: glyphSide, color: foreground),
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
