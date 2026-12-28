/// @docImport 'package:flutter_stratum_ui/src/components/control/social_button/social_button.dart';
library;

import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ink_tween.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ring_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_hover_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_mark_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/brand_button/brand_artwork.dart';
import 'package:flutter_stratum_ui/src/components/control/brand_button/brand_button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_content.dart';
import 'package:flutter_stratum_ui/src/components/control/button_pointer_states.dart';
import 'package:flutter_stratum_ui/src/components/control/media_button_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The Figma body of a brand button that [StratumSocialButton] and the other
/// brand buttons share: the box, its look, hover and press tracking, forced
/// states, busy spinner, bevel, and motion, around a leading brand mark and a
/// label centered in the space after it.
///
/// Package-internal: the host widget owns the disabled wrapper, so the frame
/// reads `size`, `state`, `disabled`, `loading`, `customHeight`, and
/// `themeMode` from [host], and treats a null [onPressed] as disabled too.
class BrandButtonFrame extends StatefulWidget {
  const new({
    super.key,
    required this.host,
    required this.label,
    required this.semanticLabel,
    this.loadingLabel,
    this.showLabel = true,
    required this.mark,
    required this.filledBackground,
    required this.filledForeground,
    required this.filledHoverTone,
    this.mediumHorizontalSpace = _socialMediumHorizontalSpace,
    required this.style,
    this.onPressed,
    this.customStyle,
    this.metrics,
    this.spinnerMetrics,
  });

  /// The widget whose size, state, disabled, loading, custom height, and theme
  /// mode the frame draws.
  final StratumStatefulWidget host;

  /// The text drawn beside the mark.
  final String label;

  /// The name a screen reader reads; it names the button when [showLabel] is
  /// false too.
  final String semanticLabel;

  /// What a screen reader reads after the name while busy; null stands for
  /// the built-in loading label.
  final String? loadingLabel;

  /// Whether the label draws; false draws the mark alone in a square.
  final bool showLabel;

  /// The mark layers of the drawn style.
  final List<StratumBrandMarkLayer> mark;

  /// The filled style's fill; null takes the theme's filled button fill.
  final Color? filledBackground;

  /// The filled style's label color; null takes the theme's filled label.
  final Color? filledForeground;

  /// The hover and press tier the filled style lays over its fill.
  final StratumBrandHoverTone filledHoverTone;

  /// The theme space the medium step pads its start and end with, where its
  /// Figma set binds one; the other steps take their own.
  final double Function(StratumTheme theme) mediumHorizontalSpace;

  static double _socialMediumHorizontalSpace(StratumTheme theme) =>
      theme.space.sm;

  /// The look of the fill, border, label, and mark colors.
  final StratumBrandButtonStyle style;

  /// Runs on a tap, Enter, or Space.
  final VoidCallback? onPressed;

  /// The host's own height, mark side, padding, radius, and colors.
  final StratumBrandButtonCustomStyle? customStyle;

  /// The host's own lengths over the step's.
  final StratumBrandButtonMetrics? metrics;

  /// The busy spinner's stroke and inset.
  final StratumSpinnerMetrics? spinnerMetrics;

  @override
  State<BrandButtonFrame> createState() => _BrandButtonFrameState();
}

class _BrandButtonFrameState extends State<BrandButtonFrame>
    with ButtonPointerStates<BrandButtonFrame> {
  /// The steps [StratumBrandButtonMetrics] draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
    WidgetSize.huge,
  ];

  @override
  FullWidgetState get forcedState => widget.host.state;

  @override
  void didUpdateWidget(BrandButtonFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncForcedState(oldWidget.host.state);
  }

  /// The tap of a busy button: the tap surface keeps its focus, Tab stop, and
  /// button role only while an activation callback is set, so this stays set
  /// and runs nothing.
  void _ignoreTap() {}

  @override
  Widget build(BuildContext context) {
    final host = widget.host;
    final theme = host.resolveTheme(context);
    final tokens = StratumTheme.of(context, themeMode: host.themeMode);
    final fit = host.resolveBoxSize(
      context,
      boxOf: (step) => StratumBrandButtonMetrics.of(step).height,
      steps: _steps,
    );
    final step = fit.step;
    final stepMetrics = StratumBrandButtonMetrics.of(step);
    final metrics = widget.metrics ?? stepMetrics;
    final custom = widget.customStyle;
    final styleLook = brandButtonLookOf(
      widget.style,
      widget.filledBackground,
      widget.filledForeground,
      widget.filledHoverTone,
      tokens,
    );
    final media = mediaButtonLookOf(
      context,
      styleLook,
      theme,
      isShaded: widget.style == StratumBrandButtonStyle.shaded,
      ownFill: custom?.background,
    );
    final look = onMedia(styleLook, media);
    final loading = host.loading;
    final disabled = host.disabled || widget.onPressed == null;
    final active = !disabled && !loading;
    final pressed =
        active && (this.pressed || host.state == FullWidgetState.pressed);
    final hovered =
        active &&
        !pressed &&
        (this.hovered || host.state == FullWidgetState.hovered);
    final ownFill = look.hoverFill != null && custom?.background == null;
    final idleFill = loading ? look.busyFill : look.fill;
    final tierFill = pressed
        ? look.pressFill
        : (hovered ? look.hoverFill : null);
    final borderColor = custom?.borderColor ?? look.border;
    final height = custom?.height ?? fit.height ?? metrics.height;
    final belowSmallestStep =
        (fit.height ?? double.infinity) < stepMetrics.height;
    final markSide = custom?.markSide ?? metrics.markSide;
    final labelColor =
        custom?.foreground ??
        media?.content ??
        brandButtonLabelColorOf(widget.style, widget.filledForeground, tokens);
    final markColor = custom?.foreground ?? look.foreground;
    final titled = widget.showLabel;
    final stepPadding = titled
        ? custom?.padding ??
              metrics.padding ??
              stepMetrics.padding ??
              _paddingOf(
                tokens,
                step: step,
                verticalPadding:
                    metrics.verticalPadding ?? stepMetrics.verticalPadding,
                belowSmallestStep: belowSmallestStep,
              )
        : EdgeInsets.zero;
    Widget parts(Color markColor, Color labelColor) => _parts(
      context,
      metrics: metrics,
      markSide: markSide,
      markColor: markColor,
      labelColor: labelColor,
      media: media,
      step: step,
    );
    return MediaRingScope(
      child: ContainerLayout(
        style: WidgetStyle(
          width: titled ? null : height,
          height: titled ? null : height,
          minHeight: titled ? height : null,
          padding: stepPadding,
          borderRadius:
              custom?.borderRadius ?? BorderRadius.circular(tokens.radius.md),
          backgroundColor:
              custom?.background ?? (ownFill ? tierFill : null) ?? idleFill,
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
          onTap: loading || widget.onPressed == null
              ? _ignoreTap
              : widget.onPressed,
          disabled: disabled,
          statesController: states,
          themeMode: host.themeMode,
          // The brand looks paint their own hover and press fill, which an
          // overlay would darken twice, and a busy button shows neither.
          disabledPressAnimation: ownFill || loading,
          enableFeedback: !loading,
          mouseCursor: loading ? SystemMouseCursors.basic : null,
          onHover: (hovered) => trackPointer(hovered: hovered),
          onHighlightChanged: (pressed) => trackPointer(pressed: pressed),
        ),
        semantics: SemanticsProperties(label: widget.semanticLabel),
        child: Align(
          widthFactor: titled ? null : 1,
          heightFactor: 1,
          child: StackLayout(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              ExcludeSemantics(
                child: Opacity(
                  opacity: loading ? 0 : 1,
                  child: media == null
                      ? parts(markColor, labelColor)
                      : MediaInkFade(
                          color: labelColor,
                          builder: (context, color) => parts(color, color),
                        ),
                ),
              ),
              if (loading)
                Positioned.fill(
                  child: fadedOnMedia(
                    media == null ? null : markColor,
                    (context, color) => _busy(context, markSide, color),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The idle content: the mark at the leading edge and the label centered in
  /// the space after it, or the mark alone. The label wraps in a bounded width,
  /// and the content hugs the label in an unbounded one.
  Widget _parts(
    BuildContext context, {
    required StratumBrandButtonMetrics metrics,
    required double markSide,
    required Color markColor,
    required Color labelColor,
    required MediaGroundLook? media,
    required WidgetSize step,
  }) {
    final artwork = BrandArtwork(
      layers: [
        for (final layer in widget.mark)
          (
            artwork: layer.artwork,
            tint: layer.followsForeground ? markColor : null,
          ),
      ],
      width: markSide,
      height: markSide,
    );
    // A layer in the brand's own colors fades with no color of the look.
    final mark = widget.mark.every((layer) => layer.followsForeground)
        ? artwork
        : seenWithLook(media, artwork);
    if (!widget.showLabel) return mark;
    return StackLayout(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(start: markSide + metrics.gap),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: markSide),
            child: Align(
              heightFactor: 1,
              child: ButtonLabel(
                text: widget.label,
                style: StratumTextStyle.body
                    .size(_labelSizeOf(step).value)
                    .semiBold
                    .color(labelColor)
                    .build(context),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          child: Center(widthFactor: 1, child: mark),
        ),
      ],
    );
  }

  /// The label size of [step], which is any widget size: 12, 14, 16, or 18.
  static FontSize _labelSizeOf(WidgetSize step) => switch (step) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => FontSize.s12,
    WidgetSize.medium => FontSize.s14,
    WidgetSize.large => FontSize.s16,
    WidgetSize.huge || WidgetSize.extraHuge => FontSize.s18,
  };

  /// The busy spinner, centered over the hidden idle content, under one busy
  /// node that reads [BrandButtonFrame.loadingLabel] else the built-in
  /// loading label.
  Widget _busy(BuildContext context, double side, Color? mediaColor) {
    return Semantics(
      container: true,
      role: SemanticsRole.loadingSpinner,
      label: widget.loadingLabel ?? builtInLabelsOf(context).loadingLabel,
      child: Center(
        child: StratumSpinnerIndeterminate(
          customSize: side,
          metrics: widget.spinnerMetrics,
          customStyle: mediaColor == null
              ? null
              : WidgetStyle(foregroundColor: mediaColor),
          themeMode: widget.host.themeMode,
        ),
      ),
    );
  }

  /// The padding of [step]: small `xs` and `3xs`, medium its own horizontal
  /// space and `2xs`, large `md` and `sm`, huge `lg` and `sm`; a non-null
  /// [verticalPadding] replaces the step's vertical value, and under the least
  /// step none is drawn above and below.
  EdgeInsets _paddingOf(
    StratumTheme theme, {
    required WidgetSize step,
    required double? verticalPadding,
    required bool belowSmallestStep,
  }) {
    final (horizontal, vertical) = switch (step) {
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.small => (theme.space.xs, theme.space.xs3),
      WidgetSize.medium => (
        widget.mediumHorizontalSpace(theme),
        theme.space.xs2,
      ),
      WidgetSize.large => (theme.space.md, theme.space.sm),
      WidgetSize.huge ||
      WidgetSize.extraHuge => (theme.space.lg, theme.space.sm),
    };
    return EdgeInsets.symmetric(
      horizontal: horizontal,
      vertical: belowSmallestStep ? 0 : verticalPadding ?? vertical,
    );
  }
}
