import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/theme_toggle_button/next_theme_mode.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Chooses the app's color theme: light, dark, or the system setting.
///
/// Draws the Figma ThemeToggleButton: the glyph of the current [mode], a sun
/// for light, a moon for dark, and a half moon with a sun for system, in the
/// IconButton box at small, medium, or large, in the `ghost`, `outline`, or
/// `shaded` style. The glyph is pale at rest and darkens while hovered or
/// pressed. A boxed style draws an 8 px space on the leading side; the
/// `ghost` style draws none. A tap, Enter, or Space calls [onChanged] with the
/// next mode, in the order light, dark, system, then light again.
///
/// The button holds no mode and saves nothing: it draws the [mode] the caller
/// passes, so the glyph changes when the caller rebuilds it with the mode
/// [onChanged] received, and the app keeps the choice.
///
/// ## Use when
///
/// - A settings screen, preferences panel, or app header lets the user choose
///   how the app looks
/// - The app supports all three choices: light, dark, and system
///
/// ## Don't use when
///
/// - Only two choices exist; use a switch instead
/// - The change is temporary for one view rather than a saved choice
///
/// ## Accessibility
///
/// - Reads one button node named "Theme" ("ธีม" in Thai), or [semanticLabel],
///   with the current mode as its value: "Light", "Dark", or "System", each
///   replaced by its own [lightModeLabel], [darkModeLabel], or
///   [systemModeLabel] when set
/// - Shows each mode by the shape of its glyph, never by color alone
/// - Shows the name, never the mode, as its tooltip on a pointer rest,
///   keyboard focus, or a long press, even while disabled; [tooltip] replaces
///   the text and reads after the name, and an empty one shows none
/// - Keeps its drawn size at any text scale, since it holds no text
/// - Keeps keyboard focus when the caller rebuilds it with the next mode
/// - Binds no key but Enter and Space, and while its tooltip shows the first
///   Escape closes only the tooltip
/// - Honors reduced motion by jumping the glyph swap and the hover and press
///   change
class StratumThemeToggleButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.mode,
    this.semanticLabel,
    this.lightModeLabel,
    this.darkModeLabel,
    this.systemModeLabel,
    this.tooltip,
    this.style = StratumButtonStyle.ghost,
    super.size,
    double? customSize,
    super.state,
    super.disabled,
    super.themeMode,
    required this.onChanged,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel != '',
         'StratumThemeToggleButton.semanticLabel must not be empty.',
       ),
       assert(
         lightModeLabel != '',
         'StratumThemeToggleButton.lightModeLabel must not be empty.',
       ),
       assert(
         darkModeLabel != '',
         'StratumThemeToggleButton.darkModeLabel must not be empty.',
       ),
       assert(
         systemModeLabel != '',
         'StratumThemeToggleButton.systemModeLabel must not be empty.',
       ),
       assert(
         style == StratumButtonStyle.ghost ||
             style == StratumButtonStyle.outline ||
             style == StratumButtonStyle.shaded,
         'StratumThemeToggleButton.style takes ghost, outline, or shaded, '
         'the three styles its Figma set draws.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The mode the app is in, which decides the glyph and the value a screen
  /// reader reads. Named apart from the base's `themeMode`, which picks the
  /// theme the button draws in.
  final ThemeMode mode;

  /// The name a screen reader reads; null reads the built-in "Theme". Must not
  /// be empty: a debug build asserts.
  final String? semanticLabel;

  /// The value a screen reader reads in the light mode; null reads the
  /// built-in "Light". Must not be empty: a debug build asserts.
  final String? lightModeLabel;

  /// The value a screen reader reads in the dark mode; null reads the
  /// built-in "Dark". Must not be empty: a debug build asserts.
  final String? darkModeLabel;

  /// The value a screen reader reads in the system mode; null reads the
  /// built-in "System". Must not be empty: a debug build asserts.
  final String? systemModeLabel;

  /// The text the tooltip shows in place of the name, read after the name;
  /// null shows the name, and an empty text turns the tooltip off.
  final String? tooltip;

  /// The Figma look: `ghost`, `outline`, or `shaded`; any other style asserts
  /// in a debug build.
  final StratumButtonStyle style;

  /// Runs on a tap, Enter, or Space with the mode after [mode]; null leaves
  /// the button inert.
  final ValueChanged<ThemeMode>? onChanged;

  /// This button's own side, glyph side, padding, radius, and colors, over
  /// the theme's; null draws the style.
  final StratumIconButtonCustomStyle? customStyle;

  /// This button's own side, glyph side, and padding, over the step's; null
  /// draws the step. A custom size sets the box over it, and a [customStyle]
  /// value wins over both.
  final StratumIconButtonMetrics? metrics;

  @override
  State<StratumThemeToggleButton> createState() =>
      _StratumThemeToggleButtonState();
}

class _StratumThemeToggleButtonState extends State<StratumThemeToggleButton> {
  static IconData _glyphOf(ThemeMode mode) => switch (mode) {
    ThemeMode.light => PhosphorIconsRegular.sunDim,
    ThemeMode.dark => PhosphorIconsRegular.moon,
    ThemeMode.system => PhosphorIconsRegular.moonSunAuto,
  };

  /// What a screen reader reads as the value: the caller's name of the mode,
  /// else the built-in one.
  String _valueOf(StratumLabels labels) => switch (widget.mode) {
    ThemeMode.light => widget.lightModeLabel ?? labels.lightModeName,
    ThemeMode.dark => widget.darkModeLabel ?? labels.darkModeName,
    ThemeMode.system => widget.systemModeLabel ?? labels.systemModeName,
  };

  void _change() => widget.onChanged?.call(nextThemeMode(widget.mode));

  @override
  Widget build(BuildContext context) {
    final tokens = StratumTheme.of(context, themeMode: widget.themeMode);
    final labels = builtInLabelsOf(context);
    final glyphs = smallGlyphOf(widget.style, tokens);
    final motion = context.reducesMotion
        ? Duration.zero
        : tokens.animation.fast.duration ?? Duration.zero;
    return spacedButton(
      button: IconButtonFrame(
        host: widget,
        steps: IconButtonFrame.threeSteps,
        metricsOf: IconButtonFrame.threeStepMetricsOf,
        metrics: widget.metrics,
        semanticLabel: widget.semanticLabel ?? labels.themeToggleLabel,
        semanticValue: _valueOf(labels),
        tooltip: widget.tooltip,
        look: buttonLookOf(widget.style, tokens),
        isShaded: widget.style == StratumButtonStyle.shaded,
        restForeground: glyphs.rest,
        activeForeground: glyphs.active,
        content: (context, foreground, glyphSide) => AnimatedSwitcher(
          duration: motion,
          switchInCurve: Curves.easeInOutSine,
          switchOutCurve: Curves.easeInOutSine,
          child: Icon(
            _glyphOf(widget.mode),
            key: ValueKey(widget.mode),
            size: glyphSide,
            color: foreground,
          ),
        ),
        onPressed: widget.onChanged == null ? null : _change,
        customStyle: widget.customStyle,
      ),
      style: widget.style,
      theme: tokens,
      start: true,
      end: false,
    );
  }
}
