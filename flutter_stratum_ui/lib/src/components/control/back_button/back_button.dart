/// @docImport 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_glyph_colors.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Moves the user one step back in a flow or screen stack, as an arrow alone
/// or as an arrow beside the previous page's title.
///
/// Draws the Figma BackButton: the arrow in the medium IconButton box on a
/// watch or a phone, and, on a tablet or a desktop with a [previousTitle], the
/// arrow and the title in a [StratumButton]. With no title it draws the arrow
/// alone at every window size. A given `windowSize` picks the layout, else
/// the ambient window size does. The arrow mirrors under right-to-left text.
/// It takes one of three [StratumButtonStyle]s; the arrow keeps the primary
/// icon color at rest, hovered, and pressed in both layouts, and the title
/// keeps the button's own label color. A boxed style draws an 8 px space on the
/// trailing side; the `ghost` style draws none. A tap, Enter, or Space runs
/// [onPressed]. A window resized across the breakpoint swaps the layout and
/// keeps the focus.
///
/// ## Use when
///
/// - A multi-step flow, wizard, or pushed screen needs a way back to the
///   previous step
///
/// ## Don't use when
///
/// - The user steps both ways, as in a carousel or a paged view; use
///   [StratumBackForwardButton] instead
/// - The press closes or dismisses an overlay; use [StratumCloseButton] or
///   [StratumModalCloseButton] instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as the name of its one button node in both
///   layouts, with its enabled, disabled, and focused states; name the
///   destination, such as "Back to cart"
/// - Shows [semanticLabel] as its tooltip on a pointer rest, keyboard focus,
///   or a long press, even while disabled, when it draws the arrow alone; the
///   arrow-and-title layout shows none. [tooltip] replaces the text, and an
///   empty one shows none
/// - Wraps a long title at a larger text size and grows taller, never cutting
///   it with an ellipsis; the arrow keeps its side
/// - Binds no key but Enter and Space; the screen or dialog it sits in owns
///   Escape, and while its tooltip shows the first Escape closes only the
///   tooltip
/// - Honors reduced motion by jumping the hover and press change
class StratumBackButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.semanticLabel,
    this.previousTitle,
    this.tooltip,
    this.titleCustomStyle,
    super.windowSize,
    this.style = StratumButtonStyle.ghost,
    double? customSize,
    super.state,
    super.disabled,
    super.themeMode,
    this.onPressed,
    this.customStyle,
    this.metrics,
    this.titleMetrics,
  }) : assert(
         semanticLabel != '',
         'StratumBackButton.semanticLabel must not be empty.',
       ),
       assert(
         previousTitle != '',
         'StratumBackButton.previousTitle must not be empty; pass null to '
         'draw the arrow alone.',
       ),
       assert(
         style == StratumButtonStyle.ghost ||
             style == StratumButtonStyle.outline ||
             style == StratumButtonStyle.shaded,
         'StratumBackButton.style takes ghost, outline, or shaded, the three '
         'styles its Figma set draws.',
       ),
       super(
         size: WidgetSize.medium,
         customWidth: customSize,
         customHeight: customSize,
       );

  /// The destination it goes back to, read by a screen reader as the
  /// button's name in both layouts. Must not be empty: a debug build asserts.
  final String semanticLabel;

  /// The previous page's title, drawn beside the arrow on a tablet, a
  /// desktop, or a big desktop; null draws the arrow alone at every window
  /// size. Must not be empty: a debug build asserts.
  final String? previousTitle;

  /// The text the arrow-alone layout's tooltip shows in place of
  /// [semanticLabel], read after the name; null shows the name, and an empty
  /// text turns the tooltip off. The arrow-and-title layout shows none.
  final String? tooltip;

  /// The Figma look: `ghost`, `outline`, or `shaded`; any other style asserts
  /// in a debug build.
  final StratumButtonStyle style;

  /// Runs on a tap, Enter, or Space; null leaves the button inert.
  final VoidCallback? onPressed;

  /// The arrow-alone layout's own side, glyph side, padding, radius, and
  /// colors, over the theme's; null draws the style.
  final StratumIconButtonCustomStyle? customStyle;

  /// The arrow-alone layout's own side, glyph side, and padding, over the
  /// medium step's; null draws the step. A custom size sets the box over it,
  /// and a [customStyle] value wins over both.
  final StratumIconButtonMetrics? metrics;

  /// The arrow-and-title layout's own height, icon side, padding, radius, and
  /// colors, over the theme's; null draws the style. Its `foreground` colors
  /// the arrow and the title as one.
  final StratumButtonCustomStyle? titleCustomStyle;

  /// The arrow-and-title layout's own lengths over the medium step's; null
  /// draws the step. A custom size sets its height over it, and a
  /// [titleCustomStyle] value wins over both.
  final StratumButtonMetrics? titleMetrics;

  @override
  State<StratumBackButton> createState() => _StratumBackButtonState();
}

/// The back arrow, mirrored by the icon under right-to-left text; the glyph
/// of `PhosphorIconsRegular.arrowBack`, which does not mirror itself.
const IconData _backArrow = IconData(
  0xE026,
  fontFamily: 'PhosphorRegular',
  fontPackage: 'flutter_stratum_ui',
  matchTextDirection: true,
);

class _StratumBackButtonState extends State<StratumBackButton> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'StratumBackButton');

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = StratumTheme.of(context, themeMode: widget.themeMode);
    final glyph = tokens.color.icon.defaults.primary;
    final title = widget.previousTitle;
    final wide =
        title != null && _showsTitle(widget.resolveWindowSize(context));
    return spacedButton(
      button: wide ? _titled(title, glyph) : _arrowAlone(tokens, glyph),
      style: widget.style,
      theme: tokens,
      start: false,
      end: true,
    );
  }

  static bool _showsTitle(WindowSize size) => switch (size) {
    WindowSize.watch || WindowSize.mobile => false,
    WindowSize.tablet || WindowSize.desktop || WindowSize.bigDesktop => true,
  };

  Widget _arrowAlone(StratumTheme tokens, Color glyph) => IconButtonFrame(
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
        Icon(_backArrow, size: glyphSide, color: foreground),
    focusNode: _focusNode,
    onPressed: widget.onPressed,
    customStyle: widget.customStyle,
  );

  Widget _titled(String title, Color glyph) => ButtonFocusNode(
    focusNode: _focusNode,
    child: ButtonGlyphColors(
      rest: glyph,
      active: glyph,
      child: StratumButton(
        label: title,
        semanticLabel: widget.semanticLabel,
        style: widget.style,
        size: WidgetSize.medium,
        customHeight: widget.customHeight,
        leadingIcon: _backArrow,
        state: widget.state,
        themeMode: widget.themeMode,
        onPressed: widget.onPressed,
        customStyle: widget.titleCustomStyle,
        metrics: widget.titleMetrics,
      ),
    ),
  );
}
