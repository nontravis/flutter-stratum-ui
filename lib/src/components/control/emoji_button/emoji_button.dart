import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/src.dart';

/// Performs one action shown by a single emoji, such as a reaction, where the
/// emoji carries the meaning a glyph would.
///
/// Draws the Figma EmojiButton: the caller's [emoji] centered in the box of
/// an IconButton at small, medium, or large, in the `ghost`, `outline`, or
/// `shaded` style, with the hover, press, busy, and disabled looks of
/// [StratumIconButton]. The emoji draws at the glyph side of its step and does
/// not grow with the text scale. A tap, Enter, or Space runs [onPressed].
///
/// ## Use when
///
/// - One emoji is the whole action, as in a reaction row under a post or a
///   message
///
/// ## Don't use when
///
/// - The action is a standard glyph such as edit or share; use
///   [StratumIconButton] instead
/// - The action needs a text label; use [StratumButton] instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as the name of its one button node, with its
///   enabled, disabled, and focused states; name the reaction, such as
///   "React with thumbs up", since the emoji is hidden from a screen reader
/// - Shows no tooltip while the Tooltip component is not built
/// - Keeps its drawn size and the emoji's side at any text scale
/// - While [loading], keeps its place, size, focus, and Tab stop but runs
///   nothing on a tap, Enter, or Space; reads the name, then [loadingLabel]
///   or the built-in loading label, or the percent once [progress] shows
/// - Honors reduced motion by jumping the hover and press change and
///   stopping the spinner on a still frame
class StratumEmojiButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.emoji,
    required this.semanticLabel,
    this.loadingLabel,
    this.progress,
    this.style = StratumButtonStyle.outline,
    super.size,
    double? customSize,
    super.state,
    super.disabled,
    super.loading,
    super.themeMode,
    this.onPressed,
    this.customStyle,
    this.metrics,
    this.spinnerMetrics,
    this.progressBarMetrics,
  }) : assert(emoji != '', 'StratumEmojiButton.emoji must not be empty.'),
       assert(
         semanticLabel != '',
         'StratumEmojiButton.semanticLabel must not be empty.',
       ),
       assert(
         loadingLabel != '',
         'StratumEmojiButton.loadingLabel must not be empty; pass null for '
         'the built-in loading label.',
       ),
       assert(
         style == StratumButtonStyle.ghost ||
             style == StratumButtonStyle.outline ||
             style == StratumButtonStyle.shaded,
         'StratumEmojiButton.style takes ghost, outline, or shaded, the '
         'three styles its Figma set draws.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The emoji text, such as "👍". Must not be empty: a debug build asserts.
  final String emoji;

  /// The reaction in words, read by a screen reader as the button's name.
  /// Must not be empty: a debug build asserts.
  final String semanticLabel;

  /// What a screen reader reads after the name while [loading] shows no
  /// progress; null stands for the built-in loading label. Never shows on
  /// screen. Must not be empty: a debug build asserts.
  final String? loadingLabel;

  /// The Figma look: `ghost`, `outline`, or `shaded`; any other style asserts
  /// in a debug build.
  final StratumButtonStyle style;

  /// The fraction the busy bar fills while [loading] is true, drawn clamped
  /// to 0 to 1; null or not a number keeps the spinner.
  final double? progress;

  /// Runs on a tap, Enter, or Space; null leaves the button inert.
  final VoidCallback? onPressed;

  /// This button's own side, emoji side, padding, radius, fill, and border
  /// color, over the theme's; null draws the style.
  final StratumIconButtonCustomStyle? customStyle;

  /// This button's own side, emoji side, and padding, over the step's; null
  /// draws the step. A custom size sets the box over it, and a [customStyle]
  /// value wins over both.
  final StratumIconButtonMetrics? metrics;

  /// The stroke and inset of the busy spinner, whose box stays the emoji
  /// side; null draws the spinner's step of that side.
  final StratumSpinnerMetrics? spinnerMetrics;

  /// The thickness of the busy bar, whose width stays the emoji box; null
  /// draws the small progress bar step.
  final StratumProgressBarMetrics? progressBarMetrics;

  @override
  State<StratumEmojiButton> createState() => _StratumEmojiButtonState();
}

class _StratumEmojiButtonState extends State<StratumEmojiButton> {
  /// The Figma letter spacing as a fraction of the emoji side.
  static const double _letterSpacingPerSide = -0.006;

  /// The steps the Figma set draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  /// The step of [size] among the three the Figma set draws; an undrawn size
  /// takes the nearest, the smaller on a tie.
  static StratumIconButtonMetrics _metricsOf(WidgetSize size) =>
      StratumIconButtonMetrics.of(switch (size) {
        WidgetSize.extraTiny => WidgetSize.small,
        WidgetSize.tiny => WidgetSize.small,
        WidgetSize.small => WidgetSize.small,
        WidgetSize.medium => WidgetSize.medium,
        WidgetSize.large => WidgetSize.large,
        WidgetSize.huge => WidgetSize.large,
        WidgetSize.extraHuge => WidgetSize.large,
      });

  @override
  Widget build(BuildContext context) {
    final tokens = StratumTheme.of(context, themeMode: widget.themeMode);
    return IconButtonFrame(
      host: widget,
      steps: _steps,
      metricsOf: _metricsOf,
      metrics: widget.metrics,
      semanticLabel: widget.semanticLabel,
      look: buttonLookOf(widget.style, tokens),
      content: (context, _, glyphSide) => ExcludeSemantics(
        child: Center(
          child: Text(
            widget.emoji,
            maxLines: 1,
            softWrap: false,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontSize: glyphSide,
              height: 1,
              letterSpacing: _letterSpacingPerSide * glyphSide,
            ),
          ),
        ),
      ),
      onPressed: widget.onPressed,
      loadingLabel: widget.loadingLabel,
      progress: widget.progress,
      customStyle: widget.customStyle,
      spinnerMetrics: widget.spinnerMetrics,
      progressBarMetrics: widget.progressBarMetrics,
    );
  }
}
