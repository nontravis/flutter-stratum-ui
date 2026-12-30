/// @docImport 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
library;

import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/button_bar_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ring_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_pointer_states.dart';
import 'package:flutter_stratum_ui/src/components/control/media_button_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/bar_frame.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip_container.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The Figma icon-button body that [StratumIconButton] and the small buttons
/// built on it share: the box, its look, hover and press tracking, forced
/// states, busy mark, bevel, and motion, around a `content` the caller draws.
/// A look with no fill and no border, the ghost one, draws its backdrop blur
/// while it paints a fill. On a media ground, a button with no opaque fill, its
/// `customStyle.background` included, takes the ground's look.
///
/// Package-internal: the host widget owns the disabled wrapper, so the frame
/// reads `size`, `state`, `disabled`, `loading`, and `themeMode` from [host].
/// A `customStyle.foreground` wins over both glyph colors.
class IconButtonFrame extends StatefulWidget {
  const new({
    super.key,
    required this.host,
    required this.steps,
    required this.metricsOf,
    required this.semanticLabel,
    this.semanticValue,
    this.tooltip,
    this.tooltipSide = StratumOverlaySide.top,
    required this.look,
    required this.isShaded,
    this.activeLook,
    this.restForeground,
    this.activeForeground,
    required this.content,
    this.contentHasOwnColors = false,
    this.badge,
    this.borderRadius,
    this.width,
    this.tapTargetSize,
    this.compactTarget = false,
    this.disabledNode = false,
    this.focusNode,
    this.canRequestFocus = true,
    this.mouseCursor,
    this.loadingLabel,
    this.progress,
    this.busyForeground,
    this.onPressed,
    this.customStyle,
    this.metrics,
    this.spinnerMetrics,
    this.progressBarMetrics,
  });

  /// The widget whose size, state, disabled, loading, and theme mode the
  /// frame draws.
  final StratumStatefulWidget host;

  /// The steps [metricsOf] draws, ascending.
  final List<WidgetSize> steps;

  /// The metrics of a step.
  final StratumIconButtonMetrics Function(WidgetSize step) metricsOf;

  /// The host's own metrics, over the step's.
  final StratumIconButtonMetrics? metrics;

  /// The name a screen reader reads.
  final String semanticLabel;

  /// What a screen reader reads after the name.
  final String? semanticValue;

  /// The text the tooltip shows; null shows [semanticLabel], and an empty
  /// text shows no tooltip.
  final String? tooltip;

  /// The side of the box the tooltip takes.
  final StratumOverlaySide tooltipSide;

  /// The look drawn at rest.
  final StratumButtonLook look;

  /// Whether [look] is the shaded style's, which takes a media ground's look
  /// whatever its own fill.
  final bool isShaded;

  /// The look drawn while hovered or pressed; null keeps [look].
  final StratumButtonLook? activeLook;

  /// The glyph color at rest; null takes [look]'s foreground.
  final Color? restForeground;

  /// The glyph color while hovered or pressed; null takes the active look's
  /// foreground.
  final Color? activeForeground;

  /// Draws the glyph at `foreground`, `glyphSide` square.
  final Widget Function(
    BuildContext context,
    Color foreground,
    double glyphSide,
  )
  content;

  /// Whether [content] draws colors of its own in place of `foreground`.
  final bool contentHasOwnColors;

  /// A mark laid off the top end corner of the glyph, outside the glyph's
  /// layout and its busy swap, so it may overflow the box and follows the box
  /// while the box animates; it takes no pointer and no screen reader node.
  final Widget? badge;

  /// The corner radius; null takes the step's.
  final BorderRadiusGeometry? borderRadius;

  /// The box's width in logical px; null draws a square box.
  final double? width;

  /// How far the tap surface grows toward the platform minimum; null takes
  /// the rule of the [ButtonBarScope] above, else the platform's.
  final TapTargetSize? tapTargetSize;

  /// Whether the box is its own target while it spans [minimumTarget] px each
  /// way, whatever the scope above says; a smaller box takes the platform's
  /// minimum, so the target never falls under [minimumTarget]. A given
  /// [tapTargetSize] wins.
  final bool compactTarget;

  /// The least side in px of a target, the WCAG 2.5.8 minimum.
  static const double minimumTarget = 24;

  /// Whether a null [onPressed] reads as a disabled button: drawn at the
  /// theme's disabled opacity, with one disabled button node and no input.
  final bool disabledNode;

  /// The focus node of the tap surface.
  final FocusNode? focusNode;

  /// Whether the tap surface takes keyboard focus; false drops it from the
  /// Tab order and from the focusable semantics flag.
  final bool canRequestFocus;

  /// The cursor the tap surface shows while enabled; null keeps its own.
  final MouseCursor? mouseCursor;

  /// Runs on a tap, Enter, or Space.
  final VoidCallback? onPressed;

  /// What a screen reader reads while busy with no progress.
  final String? loadingLabel;

  /// The fraction the busy bar fills; null keeps the spinner.
  final double? progress;

  /// The host's own size, radius, padding, and colors.
  final StratumIconButtonCustomStyle? customStyle;

  /// The color of the busy arc and bar fill; null keeps their defaults.
  final Color? busyForeground;

  /// The busy spinner's stroke and inset.
  final StratumSpinnerMetrics? spinnerMetrics;

  /// The busy bar's thickness.
  final StratumProgressBarMetrics? progressBarMetrics;

  /// The small, medium, and large steps a three-size Figma set draws.
  static const List<WidgetSize> threeSteps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  /// The metrics of [size] among [threeSteps]; an undrawn size takes the
  /// nearest, the smaller on a tie.
  static StratumIconButtonMetrics threeStepMetricsOf(WidgetSize size) =>
      StratumIconButtonMetrics.of(switch (size) {
        WidgetSize.extraTiny ||
        WidgetSize.tiny ||
        WidgetSize.small => WidgetSize.small,
        WidgetSize.medium => WidgetSize.medium,
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => WidgetSize.large,
      });

  /// How far a [badge]'s top and end edges stand past the glyph's top end
  /// corner at the small glyph, as the Figma set draws it.
  static const double _smallGlyphBadgeReach = 13;

  /// The same reach at every larger glyph.
  static const double _glyphBadgeReach = 12;

  /// The glyph side up to which the small reach applies.
  static const double _smallGlyphSide = 16;

  /// The side of the box a frame draws: the custom style's own side, else the
  /// fitted [box] height (never under the glyph), else the metrics' side.
  static double boxSide(
    StratumIconButtonMetrics metrics,
    StratumIconButtonCustomStyle? custom,
    double? box,
  ) =>
      custom?.side ??
      (box == null
          ? metrics.side
          : math.max(box, custom?.glyphSide ?? metrics.glyphSide));

  @override
  State<IconButtonFrame> createState() => _IconButtonFrameState();
}

class _IconButtonFrameState extends State<IconButtonFrame>
    with ButtonPointerStates<IconButtonFrame> {
  @override
  FullWidgetState get forcedState => widget.host.state;

  @override
  void didUpdateWidget(IconButtonFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncForcedState(oldWidget.host.state);
  }

  /// The fraction the busy bar draws: [IconButtonFrame.progress] clamped to
  /// 0 to 1, or null, the spinner, for none or a value that is not a number.
  double? get _drawnProgress => loadingFraction(widget.progress);

  /// The tap of a busy button: the tap surface keeps its focus, Tab stop, and
  /// button role only while an activation callback is set, so this stays set
  /// and runs nothing.
  void _ignoreTap() {}

  /// The target rule: the given one, else a compact box's own box once it
  /// spans [IconButtonFrame.minimumTarget] px, else the platform's, else the
  /// scope's.
  TapTargetSize _tapTargetOf(BuildContext context, double side) {
    final given = widget.tapTargetSize;
    if (given != null) return given;
    if (!widget.compactTarget) return ButtonBarScope.tapTargetSizeOf(context);
    final spansMinimum =
        math.min(widget.width ?? side, side) >= IconButtonFrame.minimumTarget;
    return spansMinimum ? TapTargetSize.shrinkWrap : TapTargetSize.platform;
  }

  @override
  Widget build(BuildContext context) {
    final host = widget.host;
    final theme = host.resolveTheme(context);
    final fit = host.resolveBoxSize(
      context,
      boxOf: (step) => widget.metricsOf(step).side,
      steps: widget.steps,
    );
    final step = fit.step;
    final drawn = _nearestStep(widget.steps, step);
    final stepMetrics = widget.metricsOf(step);
    final metrics = widget.metrics ?? stepMetrics;
    final tokens = StratumTheme.of(context, themeMode: host.themeMode);
    final custom = widget.customStyle;
    final loading = host.loading;
    final active = !host.disabled && !loading && widget.onPressed != null;
    final pressed =
        active && (this.pressed || host.state == FullWidgetState.pressed);
    final hovered =
        active &&
        !pressed &&
        (this.hovered || host.state == FullWidgetState.hovered);
    final isActive = pressed || hovered;
    final media = mediaButtonLookOf(
      context,
      widget.look,
      theme,
      isShaded: widget.isShaded,
      ownFill: custom?.background,
    );
    final rest = onMedia(widget.look, media);
    final tiers = onMedia(widget.activeLook ?? widget.look, media);
    final shown = isActive ? tiers : rest;
    final borderColor = custom?.borderColor ?? shown.border;
    final glyphSide = custom?.glyphSide ?? metrics.glyphSide;
    final box = fit.height;
    final side = IconButtonFrame.boxSide(metrics, custom, box);
    final stepPadding = (box ?? double.infinity) < stepMetrics.side
        ? EdgeInsets.zero
        : EdgeInsets.all(
            metrics.padding ?? stepMetrics.padding ?? _spaceOf(tokens, drawn),
          );
    final ownFill = tiers.hoverFill != null && custom?.background == null;
    Color? fillOf(StratumButtonLook drawn) => buttonFillOf(
      drawn,
      custom: custom?.background,
      loading: loading,
      hovered: hovered,
      pressed: pressed,
    );
    final background = fillOf(shown);
    // The blur follows the style's own fill, so a ground adds none.
    final styleFill = fillOf(
      isActive ? (widget.activeLook ?? widget.look) : widget.look,
    );
    final foreground =
        custom?.foreground ??
        media?.content ??
        ButtonBarScope.iconForegroundOf(context) ??
        (isActive
            ? (widget.activeForeground ?? shown.foreground)
            : (widget.restForeground ?? shown.foreground));
    final surface = ContainerLayout(
      style: WidgetStyle(
        width: widget.width ?? side,
        height: side,
        padding: custom?.padding ?? stepPadding,
        alignment: Alignment.center,
        borderRadius:
            custom?.borderRadius ??
            widget.borderRadius ??
            BorderRadius.circular(_radiusOf(tokens, drawn)),
        backgroundColor: background,
        backgroundBlur:
            widget.look.fill == null &&
                widget.look.border == null &&
                ghostBlursBehind(styleFill) &&
                ButtonBarScope.ghostBlursOf(context)
            ? ghostBlur(theme.blur)
            : null,
        dropShadow: hovered ? tiers.hoverBevel : const [],
        border: borderColor == null
            ? null
            : Border.all(color: borderColor, width: theme.border.md),
        animationStyle: skipsButtonFade(context, media)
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
        disabled:
            host.disabled || (widget.disabledNode && widget.onPressed == null),
        statesController: states,
        themeMode: host.themeMode,
        tapTargetSize: _tapTargetOf(context, side),
        focusNode: widget.focusNode,
        canRequestFocus: widget.canRequestFocus,
        // A style that paints its own hover and press fill needs no overlay,
        // which would darken it twice, and a busy button shows neither.
        disabledPressAnimation: ownFill || loading,
        enableFeedback: !loading,
        mouseCursor: loading
            ? SystemMouseCursors.basic
            : (active ? widget.mouseCursor : null),
        onHover: (hovered) => trackPointer(hovered: hovered),
        onHighlightChanged: (pressed) => trackPointer(pressed: pressed),
      ),
      semantics: SemanticsProperties(
        label: widget.semanticLabel,
        value: widget.semanticValue,
      ),
      child: _withBadge(
        loading
            ? fadedOnMedia(
                media == null ? null : custom?.foreground ?? media.content,
                (context, color) => _busy(context, glyphSide, color),
              )
            : media == null
            ? widget.content(context, foreground, glyphSide)
            : widget.contentHasOwnColors
            ? seenWithLook(
                media,
                Builder(
                  builder: (context) =>
                      widget.content(context, foreground, glyphSide),
                ),
              )
            : MediaInkFade(
                color: foreground,
                builder: (context, color) =>
                    widget.content(context, color, glyphSide),
              ),
        glyphSide,
        media,
      ),
    );
    return StratumSimpleTooltipContainer(
      triggerLabel: widget.semanticLabel,
      text: widget.tooltip ?? widget.semanticLabel,
      side: widget.tooltipSide,
      themeMode: host.themeMode,
      child: MediaRingScope(child: _withBlockedNode(surface)),
    );
  }

  /// [glyph] with the [IconButtonFrame.badge] laid off its top end corner; the
  /// stack takes the glyph's size, so the badge follows the glyph, which the
  /// box centers.
  Widget _withBadge(Widget glyph, double glyphSide, MediaGroundLook? media) {
    final badge = widget.badge;
    if (badge == null) return glyph;
    final reach = glyphSide <= IconButtonFrame._smallGlyphSide
        ? IconButtonFrame._smallGlyphBadgeReach
        : IconButtonFrame._glyphBadgeReach;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        glyph,
        PositionedDirectional(
          top: -reach,
          end: -reach,
          child: IgnorePointer(
            child: ExcludeSemantics(child: seenWithLook(media, badge)),
          ),
        ),
      ],
    );
  }

  /// Whether the frame stands for a disabled button of its own: it takes a
  /// [IconButtonFrame.disabledNode] read and no callback, while the host is
  /// not disabled itself, whose wrapper already dims and reads it.
  bool get _blocked =>
      widget.disabledNode && widget.onPressed == null && !widget.host.disabled;

  /// [surface] under the wrapper every frame keeps, so the surface never
  /// remounts: while [_blocked], at the theme's disabled opacity under one
  /// disabled button node, since the tap surface drops the button role while
  /// no callback is set; otherwise the wrapper adds nothing.
  Widget _withBlockedNode(Widget surface) => StratumDisabled(
    disabled: _blocked,
    contributesSemantics: false,
    child: Semantics(
      button: _blocked ? true : null,
      enabled: _blocked ? false : null,
      child: surface,
    ),
  );

  /// The entry of [steps] (ascending) nearest [step] in size, the smaller on a
  /// tie; a step the list holds maps to itself.
  static WidgetSize _nearestStep(List<WidgetSize> steps, WidgetSize step) {
    var nearest = steps.first;
    var gap = (nearest.index - step.index).abs();
    for (final candidate in steps.skip(1)) {
      final distance = (candidate.index - step.index).abs();
      if (distance < gap) {
        nearest = candidate;
        gap = distance;
      }
    }
    return nearest;
  }

  /// The padding of [step] when neither the metrics nor the step's own metrics
  /// name one: the theme's `space` token the design binds. The huge arms only
  /// complete the switch; the step's metrics hold its 14 px.
  double _spaceOf(StratumTheme theme, WidgetSize step) => switch (step) {
    WidgetSize.extraTiny => theme.space.xs4,
    WidgetSize.tiny => theme.space.xs4,
    WidgetSize.small => theme.space.xs2,
    WidgetSize.medium => theme.space.xs,
    WidgetSize.large => theme.space.sm,
    WidgetSize.huge => theme.space.sm,
    WidgetSize.extraHuge => theme.space.sm,
  };

  /// The corner radius of [step]: the theme's `radius.xs` at the tiny step,
  /// `radius.sm` at the small step, and `radius.md` at every larger one.
  double _radiusOf(StratumTheme theme, WidgetSize step) => switch (step) {
    WidgetSize.extraTiny => theme.radius.xs,
    WidgetSize.tiny => theme.radius.xs,
    WidgetSize.small => theme.radius.sm,
    WidgetSize.medium => theme.radius.md,
    WidgetSize.large => theme.radius.md,
    WidgetSize.huge => theme.radius.md,
    WidgetSize.extraHuge => theme.radius.md,
  };

  /// The busy mark, `glyphSide` square: the bar at [_drawnProgress], else
  /// the spinner, under one busy node that reads the percent, or
  /// [IconButtonFrame.loadingLabel] else the built-in loading label.
  Widget _busy(BuildContext context, double glyphSide, Color? mediaColor) {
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
              ? _spinner(glyphSide, mediaColor ?? widget.busyForeground)
              : _bar(context, fraction, mediaColor),
        ),
      ),
    );
  }

  /// The arc at [glyphSide]; none while that side is not positive, since the
  /// spinner takes only a positive side, in [color] when set.
  Widget _spinner(double glyphSide, Color? color) => glyphSide > 0
      ? StratumSpinnerIndeterminate(
          customSize: glyphSide,
          metrics: widget.spinnerMetrics,
          customStyle: color == null
              ? null
              : WidgetStyle(foregroundColor: color),
          themeMode: widget.host.themeMode,
        )
      : const SizedBox.shrink();

  /// The bar at [fraction], the small bar step high unless
  /// [IconButtonFrame.progressBarMetrics] names another, on the default
  /// border track, filled in [IconButtonFrame.busyForeground] when set; on a
  /// ground, both take [mediaColor].
  Widget _bar(BuildContext context, double fraction, Color? mediaColor) {
    final theme = StratumTheme.of(context, themeMode: widget.host.themeMode);
    return linearBarFill(
      context: context,
      theme: theme,
      size: WidgetSize.small,
      metrics: widget.progressBarMetrics,
      color:
          mediaColor ??
          widget.busyForeground ??
          barFillColor(theme, null, colored: false),
      trackColor: mediaColor == null
          ? theme.color.border.defaults.normal
          : mediaLineColorOf(mediaColor, theme.data),
      value: fraction,
    );
  }
}
