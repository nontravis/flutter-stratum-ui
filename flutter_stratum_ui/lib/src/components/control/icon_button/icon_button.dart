/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/button/button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/emoji_button/emoji_button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/vertical_button/vertical_button.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// Performs one action shown by a glyph alone, for dense surfaces where a
/// text label would crowd the layout.
///
/// Draws the Figma IconButton: one of six [StratumButtonStyle]s at the
/// four sizes [StratumIconButtonMetrics] holds, the glyph centered. A widget
/// size the four lack takes the nearest step, the smaller on a tie. A hovered
/// button draws its style's hover fill and the inner bevel of the theme's
/// hover shadow level that its Figma frame binds. A tap, Enter, or Space runs
/// [onPressed] through the tap surface of [StratumInkWell], which brings the
/// focus ring, the hover and press overlay where the style paints no fill of
/// its own, and a target grown to the platform minimum around the drawn
/// size; a tiny size's 24 px box is its own target, and a box drawn under
/// 24 px keeps the platform's.
///
/// Inside a [MediaGround], a button with no opaque fill, and every shaded one,
/// takes the look of the picture under it; a [customStyle] color wins, and an
/// opaque background there takes none of the look.
///
/// ## Use when
///
/// - A standard action such as edit, delete, share, or favorite sits in a
///   toolbar, a table row, or a card
///
/// ## Don't use when
///
/// - The glyph could be misread, or the action is the main one on the
///   screen; use [StratumButton] instead
/// - The action needs a glyph above a short label, or the tap opens a menu
///   for the element beside it; use [StratumVerticalButton] or the
///   planned DropdownButton instead
/// - A single emoji carries the action, as in reactions; use
///   [StratumEmojiButton] instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as the name of its one button node, with its
///   enabled, disabled, and focused states; give the exact action, such as
///   "Delete comment", since no text shows
/// - Shows [semanticLabel] as its tooltip on a pointer rest, keyboard focus,
///   or a long press, even while disabled or [loading]; [tooltip] replaces
///   the text, and an empty one shows none
/// - Keeps its drawn size at any text scale, since it holds no text
/// - While [loading], keeps its place, size, focus, and Tab stop but runs
///   nothing on a tap, Enter, or Space; reads the name, then [loadingLabel]
///   or the built-in loading label, or the percent once [progress] shows
/// - Honors reduced motion by jumping the hover and press change and
///   stopping the spinner on a still frame
class StratumIconButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.loadingLabel,
    this.progress,
    this.tooltip,
    @internal this.canRequestFocus = true,
    @internal this.focusNode,
    @internal this.mouseCursor,
    @internal this.width,
    @internal this.tapTargetSize,
    @internal this.iconFade,
    this.style = StratumButtonStyle.filledBrand,
    super.size,
    this.customSize,
    super.state,
    super.disabled,
    super.loading,
    super.themeMode,
    this.onPressed,
    this.customStyle,
    this.metrics,
    this.spinnerMetrics,
    this.progressBarMetrics,
  }) : assert(
         semanticLabel != '',
         'StratumIconButton.semanticLabel must not be empty.',
       ),
       assert(
         loadingLabel != '',
         'StratumIconButton.loadingLabel must not be empty; pass null for '
         'the built-in loading label.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The side in logical px of both axes; null draws the step.
  final double? customSize;

  /// The glyph, a `PhosphorIcons<Weight>` member.
  final IconData icon;

  /// The exact action in words, read by a screen reader as the button's name.
  /// Must not be empty: a debug build asserts.
  final String semanticLabel;

  /// What a screen reader reads after the name while [loading] shows no
  /// progress; null stands for the built-in loading label. Never shows on
  /// screen. Must not be empty: a debug build asserts.
  final String? loadingLabel;

  /// The Figma look of the fill, border, and glyph colors.
  final StratumButtonStyle style;

  /// Whether the button takes keyboard focus; the field's clear button
  /// passes false so it is no Tab stop and reads as not focusable.
  @internal
  final bool canRequestFocus;

  /// The focus node of the button's tap surface, so a host can move focus to
  /// the button; null leaves the surface its own.
  @internal
  final FocusNode? focusNode;

  /// The cursor the enabled button shows instead of the tap cursor; null
  /// keeps the tap cursor. While [loading] the basic cursor wins, and while
  /// disabled the forbidden cursor stays.
  @internal
  final MouseCursor? mouseCursor;

  /// The box's width in logical px, so a host draws a narrow box; null draws
  /// a square box.
  @internal
  final double? width;

  /// How far the tap surface grows toward the platform minimum, for a host
  /// that sizes its own tap target; null lets the tiny size take its own
  /// 24 px target and every other size the scope's rule.
  @internal
  final TapTargetSize? tapTargetSize;

  /// How a new [icon] fades in over the one it replaces; null swaps it at once.
  @internal
  final AnimationStyle? iconFade;

  /// The fraction the busy bar fills while [loading] is true, drawn clamped
  /// to 0 to 1; null or not a number keeps the spinner.
  final double? progress;

  /// The text the tooltip shows in place of [semanticLabel], read after the
  /// name; null shows the name, and an empty text turns the tooltip off.
  final String? tooltip;

  /// Runs on a tap, Enter, or Space; null leaves the button inert.
  final VoidCallback? onPressed;

  /// This button's own side, glyph side, and padding, over the step's; null
  /// draws the step. A [customSize] sets the box over it, and a
  /// [customStyle] value wins over both.
  final StratumIconButtonMetrics? metrics;

  /// The stroke and inset of the busy spinner, whose box stays the glyph
  /// side; null draws the spinner's step of that side.
  final StratumSpinnerMetrics? spinnerMetrics;

  /// The thickness of the busy bar, whose width stays the glyph box; null
  /// draws the small progress bar step.
  final StratumProgressBarMetrics? progressBarMetrics;

  /// This button's own size, radius, padding, and colors, over the theme's.
  final StratumIconButtonCustomStyle? customStyle;

  @override
  State<StratumIconButton> createState() => _StratumIconButtonState();
}

class _StratumIconButtonState extends State<StratumIconButton> {
  /// The steps [StratumIconButtonMetrics] draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.tiny,
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
    WidgetSize.huge,
  ];

  /// Whether the size is tiny, whose box is its own target: 24 px at least.
  bool _isTiny(BuildContext context) {
    if (widget.customSize != null) return false;
    return switch (widget.resolveDefaultSize(context)) {
      WidgetSize.tiny || WidgetSize.extraTiny => true,
      _ => false,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = StratumTheme.of(context, themeMode: widget.themeMode);
    final look = buttonLookOf(widget.style, tokens);
    return IconButtonFrame(
      host: widget,
      steps: _steps,
      tapTargetSize: widget.tapTargetSize,
      compactTarget: _isTiny(context),
      metricsOf: StratumIconButtonMetrics.of,
      metrics: widget.metrics,
      semanticLabel: widget.semanticLabel,
      tooltip: widget.tooltip,
      look: look,
      isShaded: widget.style == StratumButtonStyle.shaded,
      content: (context, foreground, glyphSide) =>
          _glyph(foreground, glyphSide),
      onPressed: widget.onPressed,
      canRequestFocus: widget.canRequestFocus,
      focusNode: widget.focusNode,
      mouseCursor: widget.mouseCursor,
      width: widget.width,
      loadingLabel: widget.loadingLabel,
      progress: widget.progress,
      customStyle: widget.customStyle,
      busyForeground: widget.style == StratumButtonStyle.destructive
          ? tokens.color.icon.color.negativeOnColor.withValues(alpha: 0.5)
          : null,
      spinnerMetrics: widget.spinnerMetrics,
      progressBarMetrics: widget.progressBarMetrics,
    );
  }

  Widget _glyph(Color foreground, double side) {
    final glyph = Icon(widget.icon, size: side, color: foreground);
    final fade = widget.iconFade;
    if (fade == null) return glyph;
    return AnimatedSwitcher(
      duration: fade.duration!,
      reverseDuration: fade.reverseDuration,
      switchInCurve: fade.curve!,
      switchOutCurve: fade.curve!,
      child: KeyedSubtree(key: ValueKey(widget.icon), child: glyph),
    );
  }
}
