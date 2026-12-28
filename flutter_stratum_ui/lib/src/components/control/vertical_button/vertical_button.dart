/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/button/button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/split_button/split_button.dart';
library;

import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ink_tween.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ring_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/vertical_button/stratum_vertical_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/vertical_button/stratum_vertical_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_content.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_pointer_states.dart';
import 'package:flutter_stratum_ui/src/components/control/media_button_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/bar_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Performs one action named by a short text label under an icon that shows
/// what the action is about.
///
/// Draws the Figma VerticalButton: an icon above a label in one of six
/// [StratumButtonStyle]s at the three sizes [StratumVerticalButtonMetrics]
/// holds; a larger size takes large and a smaller one small. The button is as
/// wide as its content in a parent that gives no tight width, and fills a
/// tight width with its content centered. A [label] that does not fit, or a
/// larger text scale, wraps onto more lines and grows the button taller; it is
/// never cut with an ellipsis. A [customWidth] sets the box width, and a
/// [customHeight] sets its least height with the icon and label of the
/// largest step that fits, each over the size step. A hovered button draws its
/// style's hover fill and the inner bevel of the theme's hover shadow level
/// that its Figma frame binds. A tap, Enter, or Space runs [onPressed] through
/// the tap surface of [StratumInkWell], which brings the focus ring, the hover
/// and press overlay where the style paints no fill of its own, and a target
/// grown to the platform minimum around the drawn size.
///
/// ## Use when
///
/// - An action reads best as an icon over one or two short words, as in a tab
///   bar, an action grid, or a toolbar of equal choices
///
/// ## Don't use when
///
/// - A text label alone names the action, or it needs a badge, a shortcut
///   hint, or a second icon; use [StratumButton] instead
/// - One recognizable glyph names the action and no text is wanted; use
///   [StratumIconButton] instead
/// - One main action has related alternatives in a menu beside it; use
///   [StratumSplitButton] instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] when set, else [label], as the name of its one
///   button node, with its enabled, disabled, and focused states; the icon
///   adds no node of its own
/// - While [loading], keeps its size, label, focus, and Tab stop but runs
///   nothing on a tap, Enter, or Space; reads the name, then [loadingLabel]
///   or the built-in loading label, or the percent once [progress] shows
/// - Scales the label with the text size and wraps it; the button grows taller
/// - Honors reduced motion by jumping the hover and press change and stopping
///   the spinner on a still frame
class StratumVerticalButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.icon,
    required this.label,
    this.semanticLabel,
    this.loadingLabel,
    this.progress,
    this.style = StratumButtonStyle.filledBrand,
    super.size,
    super.customWidth,
    super.customHeight,
    super.state,
    super.disabled,
    super.loading,
    super.themeMode,
    this.onPressed,
    this.customStyle,
    this.metrics,
    this.spinnerMetrics,
    this.progressBarMetrics,
  }) : assert(label != '', 'StratumVerticalButton.label must not be empty.'),
       assert(
         semanticLabel != '',
         'StratumVerticalButton.semanticLabel must not be empty; pass null to '
         'name the button by its label.',
       ),
       assert(
         loadingLabel != '',
         'StratumVerticalButton.loadingLabel must not be empty; pass null for '
         'the built-in loading label.',
       );

  /// The glyph above the label, a Phosphor glyph; while [loading] the
  /// busy mark takes its place.
  final IconData icon;

  /// The one or two short words under the icon, in sentence case. Must not be
  /// empty: a debug build asserts.
  final String label;

  /// What a screen reader reads as the button's name in place of [label];
  /// null names the button by [label]. Must not be empty: a debug build
  /// asserts.
  final String? semanticLabel;

  /// The Figma look of the fill, border, label, and icon colors.
  final StratumButtonStyle style;

  /// What a screen reader reads after the name while [loading] shows no
  /// progress; null stands for the built-in loading label. Never shows on
  /// screen. Must not be empty: a debug build asserts.
  final String? loadingLabel;

  /// The fraction the busy bar fills while [loading] is true, drawn clamped
  /// to 0 to 1; null or not a number keeps the spinner.
  final double? progress;

  /// Runs on a tap, Enter, or Space; null leaves the button inert.
  final VoidCallback? onPressed;

  /// This button's own height, icon side, padding, radius, and colors, over
  /// the theme's; null draws the step.
  final StratumVerticalButtonCustomStyle? customStyle;

  /// This button's own lengths over the step's; null draws the step. A
  /// [customHeight] or [customStyle] value wins over its height, and a
  /// [customStyle] value over the rest.
  final StratumVerticalButtonMetrics? metrics;

  /// The stroke and inset of the busy spinner, whose box stays the icon's;
  /// null draws the spinner's step of that side.
  final StratumSpinnerMetrics? spinnerMetrics;

  /// The thickness of the busy bar; null draws the small progress bar step.
  final StratumProgressBarMetrics? progressBarMetrics;

  @override
  State<StratumVerticalButton> createState() => _StratumVerticalButtonState();
}

class _StratumVerticalButtonState extends State<StratumVerticalButton>
    with ButtonPointerStates<StratumVerticalButton> {
  /// The steps [StratumVerticalButtonMetrics] draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  /// The space between the busy arc and the edge of its box.
  static const double _spinnerInset = 4;

  @override
  FullWidgetState get forcedState => widget.state;

  @override
  void didUpdateWidget(StratumVerticalButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncForcedState(oldWidget.state);
  }

  /// The fraction the busy bar draws: [StratumVerticalButton.progress]
  /// clamped to 0 to 1, or null, the spinner, for none or a value that is not
  /// a number.
  double? get _drawnProgress => loadingFraction(widget.progress);

  /// The tap of a busy button: the tap surface keeps its focus, Tab stop, and
  /// button role only while an activation callback is set, so this stays set
  /// and runs nothing.
  void _ignoreTap() {}

  @override
  Widget build(BuildContext context) {
    final theme = widget.resolveTheme(context);
    final tokens = StratumTheme.of(context, themeMode: widget.themeMode);
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumVerticalButtonMetrics.of(step).height,
      steps: _steps,
    );
    final step = fit.step;
    final stepMetrics = StratumVerticalButtonMetrics.of(step);
    final metrics = widget.metrics ?? stepMetrics;
    final custom = widget.customStyle;
    final styleLook = buttonLookOf(widget.style, tokens);
    final media = mediaButtonLookOf(
      context,
      styleLook,
      theme,
      isShaded: widget.style == StratumButtonStyle.shaded,
      ownFill: custom?.background,
    );
    final look = onMedia(styleLook, media);
    final borderColor = custom?.borderColor ?? look.border;
    final foreground = custom?.foreground;
    final loading = widget.loading;
    final active = !widget.disabled && !loading && widget.onPressed != null;
    final pressed =
        active && (this.pressed || widget.state == FullWidgetState.pressed);
    final hovered =
        active &&
        !pressed &&
        (this.hovered || widget.state == FullWidgetState.hovered);
    final ownFill = look.hoverFill != null && custom?.background == null;
    Color? fillOf(StratumButtonLook drawn) => buttonFillOf(
      drawn,
      custom: custom?.background,
      loading: loading,
      hovered: hovered,
      pressed: pressed,
    );
    final background = fillOf(look);
    // The blur follows the style's own fill, so a ground adds none.
    final styleFill = fillOf(styleLook);
    final iconSide = custom?.iconSide ?? metrics.iconSide;
    final horizontal =
        metrics.horizontalPadding ?? _horizontalSpaceOf(tokens, step);
    final belowSmallestStep =
        (fit.height ?? double.infinity) < stepMetrics.height;
    Widget parts(Color labelColor, Color iconColor) => _parts(
      context,
      metrics: metrics,
      iconSide: iconSide,
      labelColor: labelColor,
      iconColor: iconColor,
    );
    return MediaRingScope(
      child: ContainerLayout(
        style: WidgetStyle(
          width: fit.width,
          minHeight: custom?.height ?? fit.height ?? metrics.height,
          padding:
              custom?.padding ??
              EdgeInsets.fromLTRB(
                horizontal,
                belowSmallestStep
                    ? 0
                    : metrics.topPadding ?? _topSpaceOf(tokens, step),
                horizontal,
                belowSmallestStep
                    ? 0
                    : metrics.bottomPadding ?? _bottomSpaceOf(tokens, step),
              ),
          borderRadius:
              custom?.borderRadius ??
              BorderRadius.circular(_radiusOf(tokens, step)),
          backgroundColor: background,
          backgroundBlur:
              widget.style == StratumButtonStyle.ghost &&
                  ghostBlursBehind(styleFill)
              ? ghostBlur(theme.blur)
              : null,
          dropShadow: hovered ? look.hoverBevel : const [],
          border: borderColor == null
              ? null
              : Border.all(color: borderColor, width: theme.border.md),
          animationStyle: skipsLookFade(context)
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
          statesController: states,
          themeMode: widget.themeMode,
          // A style that paints its own hover and press fill needs no overlay,
          // which would darken it twice, and a busy button shows neither.
          disabledPressAnimation: ownFill || loading,
          enableFeedback: !loading,
          mouseCursor: loading ? SystemMouseCursors.basic : null,
          onHover: (hovered) => trackPointer(hovered: hovered),
          onHighlightChanged: (pressed) => trackPointer(pressed: pressed),
        ),
        semantics: SemanticsProperties(
          label: widget.semanticLabel ?? widget.label,
        ),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: StackLayout(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              ExcludeSemantics(
                child: media == null
                    ? parts(
                        foreground ??
                            (loading
                                ? _busyLabelColorOf(tokens)
                                : _labelColorOf(tokens)),
                        foreground ?? look.foreground,
                      )
                    : MediaInkFade(
                        color: foreground ?? media.content,
                        builder: (context, color) => parts(color, color),
                      ),
              ),
              if (loading)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: iconSide,
                  child: fadedOnMedia(
                    media == null ? null : foreground ?? media.content,
                    (context, color) => _busy(context, iconSide, color),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The label color the Figma frame of the style binds.
  Color _labelColorOf(StratumTheme tokens) {
    final text = tokens.color.text;
    return switch (widget.style) {
      StratumButtonStyle.filledBrand => text.defaults.primaryOnColor,
      StratumButtonStyle.outline ||
      StratumButtonStyle.ghost ||
      StratumButtonStyle.shaded => text.defaults.primary,
      StratumButtonStyle.filled => text.defaults.primaryInverse,
      StratumButtonStyle.destructive => text.color.negativeOnColor,
    };
  }

  /// The label color of the busy frames: the secondary text, and for the
  /// destructive style its on-color red at half opacity.
  Color _busyLabelColorOf(StratumTheme tokens) =>
      widget.style == StratumButtonStyle.destructive
      ? tokens.color.text.color.negativeOnColor.withValues(alpha: 0.5)
      : tokens.color.text.defaults.secondary;

  /// The horizontal padding of [step]: the theme's `space.md` at the large
  /// step and `sm` at the medium and small ones.
  double _horizontalSpaceOf(StratumTheme theme, WidgetSize step) =>
      switch (step) {
        WidgetSize.extraTiny => theme.space.sm,
        WidgetSize.tiny => theme.space.sm,
        WidgetSize.small => theme.space.sm,
        WidgetSize.medium => theme.space.sm,
        WidgetSize.large => theme.space.md,
        WidgetSize.huge => theme.space.md,
        WidgetSize.extraHuge => theme.space.md,
      };

  /// The padding above the icon: the theme's `space.sm` at the large step and
  /// `2xs` at the medium and small ones.
  double _topSpaceOf(StratumTheme theme, WidgetSize step) => switch (step) {
    WidgetSize.extraTiny => theme.space.xs2,
    WidgetSize.tiny => theme.space.xs2,
    WidgetSize.small => theme.space.xs2,
    WidgetSize.medium => theme.space.xs2,
    WidgetSize.large => theme.space.sm,
    WidgetSize.huge => theme.space.sm,
    WidgetSize.extraHuge => theme.space.sm,
  };

  /// The padding under the label: the theme's `space.xs` at the large step,
  /// `4xs` at medium, and `3xs` at small.
  double _bottomSpaceOf(StratumTheme theme, WidgetSize step) => switch (step) {
    WidgetSize.extraTiny => theme.space.xs3,
    WidgetSize.tiny => theme.space.xs3,
    WidgetSize.small => theme.space.xs3,
    WidgetSize.medium => theme.space.xs4,
    WidgetSize.large => theme.space.xs,
    WidgetSize.huge => theme.space.xs,
    WidgetSize.extraHuge => theme.space.xs,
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

  /// The icon over the label. The icon sits in a box as tall as the glyph plus
  /// the metrics gap, so a negative gap pulls the label up under it, and stays
  /// in the tree, unseen, while busy so the button keeps its width; a width
  /// narrower than the icon clips the icon at the content's edge.
  Widget _parts(
    BuildContext context, {
    required StratumVerticalButtonMetrics metrics,
    required double iconSide,
    required Color labelColor,
    required Color iconColor,
  }) {
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ButtonContentBox(
          child: SizedBox(
            width: iconSide,
            height: math.max(0, iconSide + metrics.gap),
            child: OverflowBox(
              alignment: Alignment.topCenter,
              minWidth: iconSide,
              maxWidth: iconSide,
              minHeight: iconSide,
              maxHeight: iconSide,
              child: Opacity(
                opacity: widget.loading ? 0 : 1,
                child: Icon(widget.icon, size: iconSide, color: iconColor),
              ),
            ),
          ),
        ),
        Text(
          widget.label,
          textAlign: TextAlign.center,
          style: StratumTextStyle.body
              .size(metrics.labelSize.value)
              .semiBold
              .color(labelColor)
              .build(context),
        ),
      ],
    );
  }

  /// The busy mark in the icon's box: the bar at [_drawnProgress], as wide as
  /// the content, else the spinner, under one busy node that reads the
  /// percent, or [StratumVerticalButton.loadingLabel] else the built-in
  /// loading label.
  Widget _busy(BuildContext context, double iconSide, Color? mediaColor) {
    final fraction = _drawnProgress;
    return Semantics(
      container: true,
      role: SemanticsRole.loadingSpinner,
      label: fraction == null
          ? (widget.loadingLabel ?? builtInLabelsOf(context).loadingLabel)
          : null,
      value: loadingPercent(fraction),
      child: Center(
        child: fraction == null
            ? _spinner(context, iconSide, mediaColor)
            : _bar(context, fraction, mediaColor),
      ),
    );
  }

  /// The arc at [side]; none while that side is not positive, since the
  /// spinner takes only a positive side. Its inset is 4 px at every step, as
  /// the Figma VerticalButton draws it, so the arc is 8 px in the 16 px box of
  /// the small step, where a standalone arc insets 2 px.
  /// The destructive style draws its arc in the on-color red at half opacity.
  Widget _spinner(BuildContext context, double side, Color? mediaColor) =>
      side > 0
      ? StratumSpinnerIndeterminate(
          customSize: side,
          metrics:
              widget.spinnerMetrics ??
              StratumSpinnerMetrics.of(WidgetSize.tiny)
                  .copyWith(inset: _spinnerInset),
          customStyle: mediaColor != null
              ? WidgetStyle(foregroundColor: mediaColor)
              : widget.style == StratumButtonStyle.destructive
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
  /// [StratumVerticalButton.progressBarMetrics] names another, on the default
  /// border track; the destructive style fills it half-opaque in its on-color
  /// red.
  Widget _bar(BuildContext context, double fraction, Color? mediaColor) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final destructive = widget.style == StratumButtonStyle.destructive;
    return linearBarFill(
      context: context,
      theme: theme,
      size: WidgetSize.small,
      metrics: widget.progressBarMetrics,
      color:
          mediaColor ??
          (destructive
              ? theme.color.icon.color.negativeOnColor.withValues(alpha: 0.5)
              : barFillColor(theme, null, colored: false)),
      trackColor: mediaColor == null
          ? theme.color.border.defaults.normal
          : mediaLineColorOf(mediaColor, theme.data),
      value: fraction,
    );
  }
}
