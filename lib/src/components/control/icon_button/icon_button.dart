/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
library;

import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/bar_frame.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Performs one action shown by a glyph alone, for dense surfaces where a
/// text label would crowd the layout.
///
/// Draws the Figma IconButton: one of six [StratumIconButtonStyle]s at the
/// four sizes [StratumIconButtonMetrics] holds, the glyph centered. A widget
/// size the four lack takes the nearest step, the smaller on a tie. A tap,
/// Enter, or Space runs [onPressed] through the tap surface of
/// [StratumInkWell], which brings the focus ring, the hover and press
/// overlay, and a target grown to the platform minimum around the drawn
/// size.
///
/// ## Use when
///
/// - A standard action such as edit, delete, share, or favorite sits in a
///   toolbar, a table row, or a card
///
/// ## Don't use when
///
/// - The glyph could be misread, or the action is the main one on the
///   screen; use the planned Button instead
/// - The action needs a glyph above a short label, or the tap opens a menu
///   for the element beside it; use the planned VerticalButton or
///   DropdownButton instead
/// - A single emoji carries the action, as in reactions; use the planned
///   EmojiButton instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as the name of its one button node, with its
///   enabled, disabled, and focused states; give the exact action, such as
///   "Delete comment", since no text shows
/// - Shows no tooltip while the Tooltip component is not built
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
    this.style = StratumIconButtonStyle.filledBrand,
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

  /// The glyph, a `StratumIcons` member.
  final IconData icon;

  /// The exact action in words, read by a screen reader as the button's name.
  /// Must not be empty: a debug build asserts.
  final String semanticLabel;

  /// What a screen reader reads after the name while [loading] shows no
  /// progress; null stands for the built-in loading label. Never shows on
  /// screen. Must not be empty: a debug build asserts.
  final String? loadingLabel;

  /// The Figma look of the fill, border, and glyph colors.
  final StratumIconButtonStyle style;

  /// The fraction the busy bar fills while [loading] is true, drawn clamped
  /// to 0 to 1; null or not a number keeps the spinner.
  final double? progress;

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
  late final WidgetStatesController _states = WidgetStatesController(
    _forcedStates,
  );

  /// The steps [StratumIconButtonMetrics] draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
    WidgetSize.extraHuge,
  ];

  bool _hovered = false;
  bool _pressed = false;

  /// The states the `state` prop forces: the tap surface shows them as its
  /// overlay until the pointer's own value of one changes.
  Set<WidgetState> get _forcedStates => {
    if (widget.state == FullWidgetState.hovered) WidgetState.hovered,
    if (widget.state == FullWidgetState.pressed) WidgetState.pressed,
  };

  @override
  void didUpdateWidget(StratumIconButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final (forced, state) in [
      (FullWidgetState.hovered, WidgetState.hovered),
      (FullWidgetState.pressed, WidgetState.pressed),
    ]) {
      final was = oldWidget.state == forced;
      final now = widget.state == forced;
      if (was != now) _states.update(state, now);
    }
  }

  /// Whether the button draws its own hover and press fill: the ghost style
  /// without a custom background, which would hide that fill.
  bool get _drawsOwnFill =>
      widget.style == StratumIconButtonStyle.ghost &&
      widget.customStyle?.background == null;

  /// Records the pointer's hover and press, always, so the ghost fill is
  /// right the moment it starts to draw; rebuilds only while it draws.
  void _track({bool? hovered, bool? pressed}) {
    _hovered = hovered ?? _hovered;
    _pressed = pressed ?? _pressed;
    if (_drawsOwnFill) setState(() {});
  }

  /// The fraction the busy bar draws: [StratumIconButton.progress] clamped to
  /// 0 to 1, or null, the spinner, for none or a value that is not a number.
  double? get _drawnProgress => loadingFraction(widget.progress);

  /// The tap of a busy button: the tap surface keeps its focus, Tab stop, and
  /// button role only while an activation callback is set, so this stays set
  /// and runs nothing.
  void _ignoreTap() {}

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.resolveTheme(context);
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumIconButtonMetrics.of(step).side,
      steps: _steps,
    );
    final step = fit.step;
    final metrics = widget.metrics ?? StratumIconButtonMetrics.of(step);
    final tokens = StratumTheme.of(context, themeMode: widget.themeMode);
    final custom = widget.customStyle;
    final look = _look(theme.color);
    final borderColor = custom?.borderColor ?? look.border;
    final glyphSide = custom?.glyphSide ?? metrics.glyphSide;
    final box = fit.height;
    final side =
        custom?.side ?? (box == null ? metrics.side : math.max(box, glyphSide));
    final stepPadding =
        (box ?? double.infinity) < StratumIconButtonMetrics.of(step).side
        ? EdgeInsets.zero
        : EdgeInsets.all(metrics.padding ?? _spaceOf(tokens, step));
    final ownFill = _drawsOwnFill;
    final loading = widget.loading;
    return ContainerLayout(
      style: WidgetStyle(
        width: side,
        height: side,
        padding: custom?.padding ?? stepPadding,
        alignment: Alignment.center,
        borderRadius:
            custom?.borderRadius ??
            BorderRadius.circular(_radiusOf(tokens, step)),
        backgroundColor: custom?.background ?? look.fill,
        border: borderColor == null
            ? null
            : Border.all(color: borderColor, width: theme.border.md),
        animationStyle: context.reducesMotion
            ? AnimationStyle.noAnimation
            : null,
      ),
      interaction: Interaction(
        onTap: loading && widget.onPressed != null
            ? _ignoreTap
            : widget.onPressed,
        disabled: widget.disabled,
        statesController: _states,
        themeMode: widget.themeMode,
        // The ghost fill is its hover and press look, and a busy button has
        // none; the overlay would darken the first twice and show the second.
        disabledPressAnimation: ownFill || loading,
        enableFeedback: !loading,
        mouseCursor: loading ? SystemMouseCursors.basic : null,
        onHover: (hovered) => _track(hovered: hovered),
        onHighlightChanged: (pressed) => _track(pressed: pressed),
      ),
      semantics: SemanticsProperties(label: widget.semanticLabel),
      child: loading
          ? _busy(context, glyphSide)
          : Icon(
              widget.icon,
              size: glyphSide,
              color: custom?.foreground ?? look.glyph,
            ),
    );
  }

  /// The padding of [step] when the metrics name none: the theme's `space`
  /// token the design binds, 14 px at the extra huge step, which binds none.
  double _spaceOf(StratumTheme theme, WidgetSize step) => switch (step) {
    WidgetSize.extraTiny => theme.space.xs2,
    WidgetSize.tiny => theme.space.xs2,
    WidgetSize.small => theme.space.xs2,
    WidgetSize.medium => theme.space.xs,
    WidgetSize.large => theme.space.sm,
    WidgetSize.huge => theme.space.sm,
    WidgetSize.extraHuge => 14,
  };

  /// The corner radius of [step]: the theme's `radius.sm` at the small step,
  /// its `radius.md` at every larger one.
  double _radiusOf(StratumTheme theme, WidgetSize step) => switch (step) {
    WidgetSize.extraTiny => theme.radius.sm,
    WidgetSize.tiny => theme.radius.sm,
    WidgetSize.small => theme.radius.sm,
    WidgetSize.medium => theme.radius.md,
    WidgetSize.large => theme.radius.md,
    WidgetSize.huge => theme.radius.md,
    WidgetSize.extraHuge => theme.radius.md,
  };

  /// The busy mark, `glyphSide` square: the bar at [_drawnProgress], else
  /// the spinner, under one busy node that reads the percent, or
  /// [StratumIconButton.loadingLabel] else the built-in loading label.
  Widget _busy(BuildContext context, double glyphSide) {
    final fraction = _drawnProgress;
    return Semantics(
      container: true,
      role: SemanticsRole.loadingSpinner,
      label: fraction == null
          ? (widget.loadingLabel ?? builtInLabelsOf(context).loadingLabel)
          : null,
      value: loadingPercent(fraction),
      child: SizedBox.square(
        dimension: glyphSide,
        child: Center(
          child: fraction == null
              ? _spinner(glyphSide)
              : _bar(context, fraction),
        ),
      ),
    );
  }

  /// The arc at [glyphSide]; none while that side is not positive, since the
  /// spinner takes only a positive side.
  Widget _spinner(double glyphSide) => glyphSide > 0
      ? StratumSpinnerIndeterminate(
          customSize: glyphSide,
          metrics: widget.spinnerMetrics,
          themeMode: widget.themeMode,
        )
      : const SizedBox.shrink();

  /// The bar at [fraction], the small bar step high unless
  /// [StratumIconButton.progressBarMetrics] names another, on the default
  /// border track; the destructive style fills it half-opaque in its
  /// on-color red.
  Widget _bar(BuildContext context, double fraction) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final destructive = widget.style == StratumIconButtonStyle.destructive;
    return linearBarFill(
      context: context,
      theme: theme,
      size: WidgetSize.small,
      metrics: widget.progressBarMetrics,
      color: destructive
          ? theme.color.icon.color.negativeOnColor.withValues(alpha: 0.5)
          : barFillColor(theme, null, colored: false),
      trackColor: theme.color.border.defaults.normal,
      value: fraction,
    );
  }

  /// The fill, border, and glyph colors of [StratumIconButton.style].
  ({Color? fill, Color? border, Color glyph}) _look(StratumColorTokens color) {
    final look = _idleLook(color);
    if (!widget.loading) return look;
    return (fill: _busyFill(color), border: look.border, glyph: look.glyph);
  }

  /// The fill of a busy button: subtle gray, subtle negative on the
  /// destructive style, none on the ghost and the outline's own input fill.
  Color? _busyFill(StratumColorTokens color) => switch (widget.style) {
    StratumIconButtonStyle.ghost => null,
    StratumIconButtonStyle.outline => color.background.control.input,
    StratumIconButtonStyle.destructive => color.background.subtle.negative,
    _ => color.background.subtle.gray,
  };

  ({Color? fill, Color? border, Color glyph}) _idleLook(
    StratumColorTokens color,
  ) => switch (widget.style) {
    StratumIconButtonStyle.filledBrand => (
      fill: color.button.primary.normal,
      border: color.border.control.solid,
      glyph: color.icon.defaults.primaryOnColor,
    ),
    StratumIconButtonStyle.outline => (
      fill: color.background.control.input,
      border: color.border.defaults.normal,
      glyph: color.icon.defaults.primary,
    ),
    StratumIconButtonStyle.ghost => (
      fill: _ghostFill(color.state),
      border: null,
      glyph: color.icon.defaults.primary,
    ),
    StratumIconButtonStyle.shaded => (
      fill: color.button.shaded.normal,
      border: color.border.control.shaded,
      glyph: color.icon.defaults.primary,
    ),
    StratumIconButtonStyle.filled => (
      fill: color.button.filled.normal,
      border: color.border.control.solid,
      glyph: color.icon.defaults.primaryInverse,
    ),
    StratumIconButtonStyle.destructive => (
      fill: color.button.destructive.normal,
      border: color.border.control.destructive,
      glyph: color.icon.color.negativeOnColor,
    ),
  };

  /// The ghost button's fill: none while idle, the light press color while
  /// pressed, the light hover color while hovered, from the pointer or the
  /// forced `state`.
  Color? _ghostFill(StratumColorStateTokens state) {
    if (widget.disabled || widget.loading) return null;
    final forced = widget.state;
    if (_pressed || forced == FullWidgetState.pressed) return state.pressLight;
    if (_hovered || forced == FullWidgetState.hovered) return state.hoverLight;
    return null;
  }
}
