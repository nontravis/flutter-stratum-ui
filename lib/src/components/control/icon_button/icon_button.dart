import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/bar_frame.dart';
import 'package:flutter_stratum_ui/src/src.dart';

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
///   screen; use [StratumButton] instead
/// - The action needs a glyph above a short label, or the tap opens a menu
///   for the element beside it; use [StratumVerticalButton] or the
///   planned DropdownButton instead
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
    this.style = StratumButtonStyle.filledBrand,
    super.size,
    this.customSize,
    super.state,
    super.disabled,
    super.loading,
    this.loadingLabel,
    super.themeMode,
    this.progress,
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
  final StratumButtonStyle style;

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
    WidgetSize.huge,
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

  /// Records the pointer's hover and press and rebuilds on a change, so the
  /// hover fill and bevel follow the pointer.
  void _track({bool? hovered, bool? pressed}) {
    final nextHovered = hovered ?? _hovered;
    final nextPressed = pressed ?? _pressed;
    if (nextHovered == _hovered && nextPressed == _pressed) return;
    setState(() {
      _hovered = nextHovered;
      _pressed = nextPressed;
    });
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
    final look = buttonLookOf(widget.style, tokens);
    final borderColor = custom?.borderColor ?? look.border;
    final glyphSide = custom?.glyphSide ?? metrics.glyphSide;
    final box = fit.height;
    final side =
        custom?.side ?? (box == null ? metrics.side : math.max(box, glyphSide));
    final stepPadding =
        (box ?? double.infinity) < StratumIconButtonMetrics.of(step).side
        ? EdgeInsets.zero
        : EdgeInsets.all(
            metrics.padding ??
                StratumIconButtonMetrics.of(step).padding ??
                _spaceOf(tokens, step),
          );
    final loading = widget.loading;
    final active = !widget.disabled && !loading && widget.onPressed != null;
    final pressed =
        active && (_pressed || widget.state == FullWidgetState.pressed);
    final hovered =
        active &&
        !pressed &&
        (_hovered || widget.state == FullWidgetState.hovered);
    final ownFill = look.hoverFill != null && custom?.background == null;
    final idleFill = loading ? look.busyFill : look.fill;
    final tierFill = pressed
        ? look.pressFill
        : (hovered ? look.hoverFill : null);
    return ContainerLayout(
      style: WidgetStyle(
        width: side,
        height: side,
        padding: custom?.padding ?? stepPadding,
        alignment: Alignment.center,
        borderRadius:
            custom?.borderRadius ??
            BorderRadius.circular(_radiusOf(tokens, step)),
        backgroundColor:
            custom?.background ?? (ownFill ? tierFill : null) ?? idleFill,
        backgroundBlur: widget.style == StratumButtonStyle.ghost
            ? theme.blur.level3
            : null,
        dropShadow: hovered ? look.hoverBevel : const [],
        border: borderColor == null
            ? null
            : Border.all(color: borderColor, width: theme.border.md),
        animationStyle: context.reducesMotion
            ? AnimationStyle.noAnimation
            : tokens.animation.fast.copyWith(
                curve: Curves.easeInOutSine,
                reverseCurve: Curves.easeInOutSine,
              ),
      ),
      interaction: Interaction(
        onTap: loading && widget.onPressed != null
            ? _ignoreTap
            : widget.onPressed,
        disabled: widget.disabled,
        statesController: _states,
        themeMode: widget.themeMode,
        // A style that paints its own hover and press fill needs no overlay,
        // which would darken it twice, and a busy button shows neither.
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
              color: custom?.foreground ?? look.foreground,
            ),
    );
  }

  /// The padding of [step] when neither the metrics nor the step's own metrics
  /// name one: the theme's `space` token the design binds. The huge arms only
  /// complete the switch; the step's metrics hold its 14 px.
  double _spaceOf(StratumTheme theme, WidgetSize step) => switch (step) {
    WidgetSize.extraTiny => theme.space.xs2,
    WidgetSize.tiny => theme.space.xs2,
    WidgetSize.small => theme.space.xs2,
    WidgetSize.medium => theme.space.xs,
    WidgetSize.large => theme.space.sm,
    WidgetSize.huge => theme.space.sm,
    WidgetSize.extraHuge => theme.space.sm,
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
  /// spinner takes only a positive side. The destructive style draws its arc
  /// in the on-color red at half opacity.
  Widget _spinner(double glyphSide) => glyphSide > 0
      ? StratumSpinnerIndeterminate(
          customSize: glyphSide,
          metrics: widget.spinnerMetrics,
          customStyle: widget.style == StratumButtonStyle.destructive
              ? WidgetStyle(
                  foregroundColor: StratumTheme.of(
                    context,
                    themeMode: widget.themeMode,
                  ).color.icon.color.negativeOnColor.withValues(alpha: 0.5),
                )
              : null,
          themeMode: widget.themeMode,
        )
      : const SizedBox.shrink();

  /// The bar at [fraction], the small bar step high unless
  /// [StratumIconButton.progressBarMetrics] names another, on the default
  /// border track; the destructive style fills it half-opaque in its
  /// on-color red.
  Widget _bar(BuildContext context, double fraction) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final destructive = widget.style == StratumButtonStyle.destructive;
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
}
