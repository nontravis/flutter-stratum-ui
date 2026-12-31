/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/split_button/split_button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/vertical_button/vertical_button.dart';
library;

import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/common/button_bar_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/button_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/feedback_slot_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_hint.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shown_shortcuts.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ring_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_content.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_glyph_colors.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_pointer_states.dart';
import 'package:flutter_stratum_ui/src/components/control/media_button_look.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/bar_frame.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/given_theme_mode.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Performs one action named by a short text label, with an optional icon
/// before or after it, a badge count, and a keyboard shortcut hint.
///
/// Draws the Figma Button: one of six [StratumButtonStyle]s at the five sizes
/// [StratumButtonMetrics] holds. The extra tiny size draws the small step, and
/// the extra huge size the huge one. The button is as wide as its content
/// in a parent that gives no tight width, and fills a tight width with its
/// content centered. A [label] that does not fit, or a larger text scale,
/// wraps onto more lines and grows the button taller; it is never cut with an
/// ellipsis. A [customWidth] sets the box width, and a [customHeight] sets
/// its least height with the label and icon of the largest step that fits,
/// each over the size step. A hovered button draws its style's hover fill and
/// the inner bevel of the theme's hover shadow level that its Figma frame
/// binds. A tap, Enter, or Space runs [onPressed] through the tap surface of
/// [StratumInkWell], which brings the focus ring, the hover and press overlay
/// where the style paints no fill of its own, and a target grown to the
/// platform minimum around the drawn size.
///
/// ## Use when
///
/// - An action has a clear, nameable outcome, such as "Save", "Continue", or
///   "Delete", and the label states what will happen
///
/// ## Don't use when
///
/// - One recognizable glyph names the action; use [StratumIconButton] instead
/// - The action needs an icon above a short label, as in a tab bar or an
///   action grid; use [StratumVerticalButton] instead
/// - One main action has related alternatives in a menu beside it; use
///   [StratumSplitButton] instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] when set, else [label], as the name of its one
///   button node, followed by [badgeText] and, after a comma, the key names
///   of [shortcut] while its caps show, with its enabled, disabled, and
///   focused states; add the object to the name when one label repeats on a
///   screen, such as "Edit address"
/// - Hides the label, icons, badge, and shortcut caps from the screen reader
///   so the name is read once; the button binds no key of [shortcut]
/// - While [loading], keeps its size, focus, and Tab stop but runs nothing on
///   a tap, Enter, or Space; reads the name, then [loadingLabel] or the
///   built-in loading label, or the percent once [progress] shows
/// - Scales the label with the text size and wraps it; the button grows taller
/// - Honors reduced motion by jumping the hover and press change and stopping
///   the spinner on a still frame
class StratumButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.label,
    this.semanticLabel,
    this.leadingIcon,
    this.trailingIcon,
    this.badgeText,
    this.badgeIcon,
    this.shortcut,
    this.loadingLabel,
    this.progress,
    this.style,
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
  }) : assert(label != '', 'StratumButton.label must not be empty.'),
       assert(
         semanticLabel != '',
         'StratumButton.semanticLabel must not be empty; pass null to name '
         'the button by its label.',
       ),
       assert(
         loadingLabel != '',
         'StratumButton.loadingLabel must not be empty; pass null for the '
         'built-in loading label.',
       );

  /// The text that names the action, in sentence case; one to three words.
  /// Must not be empty: a debug build asserts.
  final String label;

  /// What a screen reader reads as the button's name in place of [label];
  /// null names the button by [label]. Must not be empty: a debug build
  /// asserts.
  final String? semanticLabel;

  /// The Figma look of the fill, border, label, and icon colors; null takes
  /// the style of the feedback surface around the button, else filled brand.
  final StratumButtonStyle? style;

  /// A glyph before the label, a Phosphor glyph; null draws none.
  final IconData? leadingIcon;

  /// A glyph after the label, a Phosphor glyph; null draws none.
  final IconData? trailingIcon;

  /// A short count or word in a small badge after the label; a screen reader
  /// reads it after the name. Null draws no badge.
  final String? badgeText;

  /// A glyph before the badge text, a Phosphor glyph; the badge sizes and
  /// colors it. Null draws none, and with no [badgeText] no badge draws.
  final IconData? badgeIcon;

  /// The shortcut whose resolved keys draw after the label as a subtle small
  /// group while the hint visibility shows them; a scope above declares and
  /// runs it, and the button binds no key itself. Null draws none.
  ///
  /// With no [onPressed], a tap runs the shortcut; one that cannot run dims
  /// the button and leaves it inert.
  final StratumKeyboardShortcut? shortcut;

  /// What a screen reader reads after the name while [loading] shows no
  /// progress; null stands for the built-in loading label. Never shows on
  /// screen. Must not be empty: a debug build asserts.
  final String? loadingLabel;

  /// The fraction the busy bar fills while [loading] is true, drawn clamped
  /// to 0 to 1; null or not a number keeps the spinner.
  final double? progress;

  /// Runs on a tap, Enter, or Space; null runs [shortcut], else leaves the
  /// button inert.
  final VoidCallback? onPressed;

  /// This button's own height, icon side, padding, radius, and colors, over
  /// the theme's; null draws the step.
  final StratumButtonCustomStyle? customStyle;

  /// This button's own lengths over the step's; null draws the step. A
  /// [customHeight] or [customStyle] value wins over its height, and a
  /// [customStyle] value over the rest.
  final StratumButtonMetrics? metrics;

  /// The stroke and inset of the busy spinner, whose box stays the step's
  /// spinner side; null draws the spinner's step of that side.
  final StratumSpinnerMetrics? spinnerMetrics;

  /// The thickness of the busy bar; null draws the small progress bar step.
  final StratumProgressBarMetrics? progressBarMetrics;

  @override
  State<StratumButton> createState() => _StratumButtonState();
}

class _StratumButtonState extends State<StratumButton>
    with ButtonPointerStates<StratumButton> {
  /// The steps [StratumButtonMetrics] draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.tiny,
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
    WidgetSize.huge,
  ];

  /// The space between the busy arc and the edge of its box.
  static const double _spinnerInset = 4;

  /// Keeps the box's state while an inert button's dimming wrapper comes and
  /// goes.
  final GlobalKey _boxKey = GlobalKey();

  @override
  FullWidgetState get forcedState => widget.state;

  @override
  void didUpdateWidget(StratumButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncForcedState(oldWidget.state);
  }

  /// The fraction the busy bar draws: [StratumButton.progress] clamped to 0
  /// to 1, or null, the spinner, for none or a value that is not a number.
  double? get _drawnProgress => loadingFraction(widget.progress);

  /// The tap of a busy button: the tap surface keeps its focus, Tab stop, and
  /// button role only while an activation callback is set, so this stays set
  /// and runs nothing.
  void _ignoreTap() {}

  @override
  Widget build(BuildContext context) {
    final resolved = _Resolved(
      widget,
      FeedbackSlotScope.maybeOf(context, slot: widget),
    );
    final style = resolved.style;
    final theme = context.themeData(resolved.mode);
    final tokens = StratumTheme.of(context, themeMode: resolved.mode);
    final fit = resolved.boxSize(
      context,
      theme,
      boxOf: (step) => StratumButtonMetrics.of(step).height,
      steps: _steps,
    );
    final step = fit.step;
    final stepMetrics = StratumButtonMetrics.of(step);
    final metrics = widget.metrics ?? stepMetrics;
    final custom = widget.customStyle;
    final styleLook = _lookOf(style, tokens);
    final media = mediaButtonLookOf(
      context,
      styleLook,
      theme,
      isShaded: style == StratumButtonStyle.shaded,
      ownFill: custom?.background,
    );
    final look = onMedia(styleLook, media);
    final borderColor = custom?.borderColor ?? look.border;
    final foreground = custom?.foreground;
    final loading = widget.loading;
    final hint = ShortcutHint.of(
      context,
      widget.shortcut,
      componentDisabled: widget.disabled,
      ownAction: widget.onPressed,
    );
    final active = !widget.disabled && !loading && hint.tap != null;
    final dimsInert = hint.isInert && !loading && !widget.disabled;
    final keyPressed = active && hint.isPressed;
    syncKeyPress(isPressed: keyPressed);
    final pressed =
        keyPressed ||
        active && (this.pressed || widget.state == FullWidgetState.pressed);
    final hovered =
        active &&
        !pressed &&
        (this.hovered || widget.state == FullWidgetState.hovered);
    final ownFill = look.hoverFill != null && custom?.background == null;
    final iconSide = custom?.iconSide ?? metrics.iconSide;
    final belowSmallestStep =
        (fit.height ?? double.infinity) < stepMetrics.height;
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
    final hasAction = widget.onPressed != null || hint.tap != null;
    // A tap surface shows the forbidden cursor only while it holds an action,
    // so a disabled button hands it the one it would run and the surface
    // refuses it.
    final tap = resolved.withAfterPress(
      widget.disabled ? hint.action : hint.tap,
    );
    // Which of black and white the look's content is, as the fill under the
    // badge and the caps asks; null where the look's fill is not under them.
    final isContentLight = media == null || custom?.background != null
        ? null
        : media.content.computeLuminance() > 0.5;
    Widget parts(Color labelColor, Color iconColor) => _parts(
      context,
      resolved,
      hint,
      metrics: metrics,
      iconSide: iconSide,
      labelColor: labelColor,
      iconColor: iconColor,
      shadows: _labelShadowsOf(style, theme),
      isContentLight: isContentLight,
      media: media,
    );
    final box = ContainerLayout(
      key: _boxKey,
      style: WidgetStyle(
        width: fit.width,
        minHeight: custom?.height ?? fit.height ?? metrics.height,
        padding:
            custom?.padding ??
            EdgeInsets.symmetric(
              horizontal:
                  metrics.horizontalPadding ??
                  stepMetrics.horizontalPadding ??
                  _horizontalSpaceOf(tokens, step),
              vertical: belowSmallestStep
                  ? 0
                  : metrics.verticalPadding ??
                        stepMetrics.verticalPadding ??
                        _verticalSpaceOf(tokens, step),
            ),
        borderRadius:
            custom?.borderRadius ??
            BorderRadius.circular(_radiusOf(tokens, step)),
        backgroundColor: background,
        // The Figma hovered ghost Button binds no blur under its hover fill,
        // unlike its rest and pressed frames; a custom fill never changes.
        backgroundBlur:
            style == StratumButtonStyle.ghost &&
                !(hovered && ownFill) &&
                ghostBlursBehind(styleFill) &&
                ButtonBarScope.ghostBlursOf(context)
            ? ghostBlur(theme.blur)
            : null,
        dropShadow: hovered ? look.hoverBevel : const [],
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
        onTap: loading && hasAction ? _ignoreTap : tap,
        disabled: widget.disabled || dimsInert,
        statesController: states,
        themeMode: resolved.mode,
        focusNode: ButtonFocusNode.maybeOf(context),
        tapTargetSize: ButtonBarScope.tapTargetSizeOf(context),
        // A style that paints its own hover and press fill needs no overlay,
        // which would darken it twice, and a busy button shows neither.
        disabledPressAnimation: ownFill || loading,
        enableFeedback: !loading,
        mouseCursor: dimsInert
            ? SystemMouseCursors.forbidden
            : (loading ? SystemMouseCursors.basic : null),
        onHover: (hovered) => trackPointer(hovered: hovered),
        onHighlightChanged: (pressed) => trackPointer(pressed: pressed),
      ),
      semantics: SemanticsProperties(label: _nameOf(widget, hint)),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: StackLayout(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            ExcludeSemantics(
              child: Opacity(
                opacity: loading ? 0 : 1,
                child: media == null
                    ? parts(
                        foreground ?? _labelColorOf(style, tokens),
                        foreground ??
                            _iconColorOf(
                              context,
                              style,
                              tokens,
                              look,
                              highlighted: hovered || pressed,
                            ),
                      )
                    : MediaInkFade(
                        color: foreground ?? media.content,
                        builder: (context, color) => parts(color, color),
                      ),
              ),
            ),
            if (loading)
              Positioned.fill(
                child: fadedOnMedia(
                  media == null ? null : foreground ?? media.content,
                  (context, color) => _busy(
                    context,
                    resolved,
                    metrics.spinnerSide,
                    metrics,
                    color,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return ShownShortcutReporter(
      id: hint.shownId,
      keyPhrase: hint.keyPhrase,
      child: MediaRingScope(
        child: dimsInert ? StratumDisabled(disabled: true, child: box) : box,
      ),
    );
  }

  /// What a screen reader reads as the button's name: the semantic label,
  /// else the label, then the badge text and the shortcut's key names.
  static String _nameOf(StratumButton button, ShortcutHint hint) =>
      '${[button.semanticLabel ?? button.label, ?button.badgeText].join(' ')}'
      '${hint.nameSuffix ?? ''}';

  /// The look of [style], with the strong hover and press tiers the Figma
  /// Button binds on its brand fill where the icon button binds the plain
  /// ones.
  StratumButtonLook _lookOf(StratumButtonStyle style, StratumTheme tokens) {
    final look = buttonLookOf(style, tokens);
    final fill = look.fill;
    if (style != StratumButtonStyle.filledBrand || fill == null) return look;
    final state = tokens.color.state;
    return (
      fill: fill,
      border: look.border,
      foreground: look.foreground,
      hoverFill: Color.alphaBlend(state.hoverStrong, fill),
      pressFill: Color.alphaBlend(state.pressStrong, fill),
      hoverBevel: look.hoverBevel,
      busyFill: look.busyFill,
    );
  }

  /// The label color the Figma frame of the style binds.
  Color _labelColorOf(StratumButtonStyle style, StratumTheme tokens) {
    final text = tokens.color.text;
    return switch (style) {
      StratumButtonStyle.filledBrand => text.defaults.primaryOnColor,
      StratumButtonStyle.outline ||
      StratumButtonStyle.ghost ||
      StratumButtonStyle.shaded => text.defaults.primary,
      StratumButtonStyle.filled => text.defaults.primaryInverse,
      StratumButtonStyle.destructive => text.color.negativeOnColor,
    };
  }

  /// The icon color a [ButtonGlyphColors] above sets, `active` while
  /// [highlighted] and `rest` otherwise; with none, the one the Figma frame
  /// of the style binds: the shared look's, except the destructive style,
  /// whose frame binds `icon.color.negative`.
  Color _iconColorOf(
    BuildContext context,
    StratumButtonStyle style,
    StratumTheme tokens,
    StratumButtonLook look, {
    required bool highlighted,
  }) {
    final glyphs = ButtonGlyphColors.maybeOf(context);
    if (glyphs != null) return highlighted ? glyphs.active : glyphs.rest;
    return style == StratumButtonStyle.destructive
        ? tokens.color.icon.color.negative
        : look.foreground;
  }

  /// The theme text shadow, drawn under the label of the destructive style
  /// only, as its Figma frames do.
  List<Shadow>? _labelShadowsOf(
    StratumButtonStyle style,
    StratumThemeData theme,
  ) => style == StratumButtonStyle.destructive ? theme.shadow.text : null;

  /// The horizontal padding of [step]: the theme's `space.lg` at the huge
  /// step, `md` at large, `sm` at medium, `xs` at small, and `xs3` at
  /// tiny.
  double _horizontalSpaceOf(StratumTheme theme, WidgetSize step) =>
      switch (step) {
        WidgetSize.extraTiny => theme.space.xs,
        WidgetSize.tiny => theme.space.xs3,
        WidgetSize.small => theme.space.xs,
        WidgetSize.medium => theme.space.sm,
        WidgetSize.large => theme.space.md,
        WidgetSize.huge => theme.space.lg,
        WidgetSize.extraHuge => theme.space.lg,
      };

  /// The vertical padding of [step]: the theme's `space.sm` at the large
  /// step, `xs2` at the small and medium ones, and `xs4` at tiny. The huge
  /// arms only complete the switch; the huge step's metrics hold its 14 px.
  double _verticalSpaceOf(StratumTheme theme, WidgetSize step) =>
      switch (step) {
        WidgetSize.extraTiny => theme.space.xs2,
        WidgetSize.tiny => theme.space.xs4,
        WidgetSize.small => theme.space.xs2,
        WidgetSize.medium => theme.space.xs2,
        WidgetSize.large => theme.space.sm,
        WidgetSize.huge => theme.space.sm,
        WidgetSize.extraHuge => theme.space.sm,
      };

  /// The corner radius of [step]: the theme's `radius.xs` at the tiny step,
  /// `radius.sm` at the small step, and `radius.md` at every larger one.
  double _radiusOf(StratumTheme theme, WidgetSize step) => switch (step) {
    WidgetSize.extraTiny => theme.radius.sm,
    WidgetSize.tiny => theme.radius.xs,
    WidgetSize.small => theme.radius.sm,
    WidgetSize.medium => theme.radius.md,
    WidgetSize.large => theme.radius.md,
    WidgetSize.huge => theme.radius.md,
    WidgetSize.extraHuge => theme.radius.md,
  };

  /// [child] drawn in [mode], else in the mode around the button.
  Widget _inMode(ThemeMode? mode, Widget child) =>
      mode == null ? child : GivenThemeMode(mode: mode, child: child);

  /// The idle content: the icons, the label, the badge, and the shortcut keys
  /// in one row. The label shrinks to the width it is given, so it wraps in a
  /// bounded width and takes the width it asks for in an unbounded one; a
  /// width narrower than the other parts clips the row at its edge.
  Widget _parts(
    BuildContext context,
    _Resolved resolved,
    ShortcutHint hint, {
    required StratumButtonMetrics metrics,
    required double iconSide,
    required Color labelColor,
    required Color iconColor,
    required List<Shadow>? shadows,
    required bool? isContentLight,
    required MediaGroundLook? media,
  }) {
    // The light theme draws black content, also in a dark theme.
    final extrasMode = isContentLight == false
        ? ThemeMode.light
        : resolved.mode;
    final spacing = EdgeInsetsDirectional.symmetric(
      horizontal: metrics.labelPadding,
    );
    final tail = EdgeInsetsDirectional.only(end: metrics.labelPadding);
    final label = Padding(
      padding: spacing,
      child: ButtonLabel(
        text: widget.label,
        style: StratumTextStyle.body
            .size(metrics.labelSize.value)
            .semiBold
            .color(labelColor)
            .copyWith(textShadows: shadows)
            .build(context),
      ),
    );
    final caps = hint.capsKeys;
    return ButtonContentBox(
      child: RowLayout(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ?_icon(widget.leadingIcon, iconSide, iconColor),
          Flexible(child: label),
          if (widget.badgeText != null)
            Padding(
              padding: tail,
              child: seenWithLook(
                media,
                _inMode(
                  extrasMode,
                  StratumBadge(
                    label: widget.badgeText!,
                    icon: widget.badgeIcon == null
                        ? null
                        : Icon(widget.badgeIcon),
                    variant: isContentLight == null
                        ? _badgeVariantOf(resolved.style)
                        : StratumBadgeVariant.subtle,
                    color: switch (isContentLight) {
                      null => _badgeColorOf(resolved.style),
                      true => StratumBadgeColor.white,
                      false => StratumBadgeColor.black,
                    },
                    size: WidgetSize.small,
                    customStyle: mediaBadgeStyleOf(
                      context,
                      isContentLight: isContentLight,
                    ),
                  ),
                ),
              ),
            ),
          if (caps != null)
            Padding(
              padding: tail,
              child: seenWithLook(
                media,
                _inMode(
                  extrasMode,
                  StratumDisabled(
                    disabled: hint.capsDimmed,
                    child: StratumShortcutGroup(
                      keys: caps,
                      style: StratumShortcutStyle.subtle,
                      size: WidgetSize.small,
                      onColor:
                          isContentLight ?? _shortcutOnColorOf(resolved.style),
                    ),
                  ),
                ),
              ),
            ),
          ?_icon(widget.trailingIcon, iconSide, iconColor),
        ],
      ),
    );
  }

  Widget? _icon(IconData? icon, double side, Color color) =>
      icon == null ? null : Icon(icon, size: side, color: color);

  /// The badge look the Figma frame of [style] binds: tinted on the neutral
  /// and brand fills, solid on the filled and destructive ones.
  StratumBadgeVariant _badgeVariantOf(StratumButtonStyle style) =>
      switch (style) {
        StratumButtonStyle.filledBrand ||
        StratumButtonStyle.outline ||
        StratumButtonStyle.ghost ||
        StratumButtonStyle.shaded => StratumBadgeVariant.subtle,
        StratumButtonStyle.filled ||
        StratumButtonStyle.destructive => StratumBadgeVariant.filled,
      };

  StratumBadgeColor _badgeColorOf(StratumButtonStyle style) => switch (style) {
    StratumButtonStyle.filledBrand => StratumBadgeColor.brand,
    StratumButtonStyle.destructive => StratumBadgeColor.red,
    StratumButtonStyle.outline ||
    StratumButtonStyle.ghost ||
    StratumButtonStyle.shaded ||
    StratumButtonStyle.filled => StratumBadgeColor.black,
  };

  /// Whether the shortcut keys draw for a dark or colored surface: on the
  /// brand and filled fills.
  bool _shortcutOnColorOf(StratumButtonStyle style) =>
      style == StratumButtonStyle.filledBrand ||
      style == StratumButtonStyle.filled;

  /// The busy mark, centered over the hidden idle content: the bar at
  /// [_drawnProgress], else the spinner, under one busy node that reads the
  /// percent, or [StratumButton.loadingLabel] else the built-in loading
  /// label.
  Widget _busy(
    BuildContext context,
    _Resolved resolved,
    double spinnerSide,
    StratumButtonMetrics metrics,
    Color? mediaColor,
  ) {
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
            ? _spinner(resolved, spinnerSide, mediaColor)
            : Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: metrics.labelPadding,
                ),
                child: _bar(context, resolved, fraction, mediaColor),
              ),
      ),
    );
  }

  /// The arc at [side]; none while that side is not positive, since the
  /// spinner takes only a positive side. Its inset is 4 px at every step, as
  /// the Figma Button draws it, so the arc is 8 px in the 16 px box of the
  /// small step, where a standalone arc insets 2 px. The
  /// destructive style draws its arc in the on-color red at half opacity.
  Widget _spinner(_Resolved resolved, double side, Color? mediaColor) =>
      side > 0
      ? StratumSpinnerIndeterminate(
          customSize: side,
          metrics:
              widget.spinnerMetrics ??
              StratumSpinnerMetrics.of(WidgetSize.tiny)
                  .copyWith(inset: _spinnerInset),
          customStyle: mediaColor != null
              ? WidgetStyle(foregroundColor: mediaColor)
              : resolved.style == StratumButtonStyle.destructive
              ? WidgetStyle(
                  foregroundColor: StratumTheme.of(
                    context,
                    themeMode: resolved.mode,
                  ).color.icon.color.negativeOnColor.withValues(alpha: 0.5),
                )
              : null,
          themeMode: resolved.mode,
        )
      : const SizedBox.shrink();

  /// The bar at [fraction], the small bar step high unless
  /// [StratumButton.progressBarMetrics] names another, on the default border
  /// track; the destructive style fills it half-opaque in its on-color red.
  Widget _bar(
    BuildContext context,
    _Resolved resolved,
    double fraction,
    Color? mediaColor,
  ) {
    final theme = StratumTheme.of(context, themeMode: resolved.mode);
    final destructive = resolved.style == StratumButtonStyle.destructive;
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

/// What one build of a [StratumButton] takes from the button and the feedback
/// surface around it.
class _Resolved {
  new(this.button, this.scope)
    : style =
          button.style ?? scope?.buttonStyle ?? StratumButtonStyle.filledBrand,
      mode = button.themeMode ?? scope?.buttonThemeMode;

  final StratumButton button;
  final FeedbackSlotScope? scope;

  /// The button's style, else the surface's, else filled brand.
  final StratumButtonStyle style;

  /// The button's theme mode, else the surface's.
  final ThemeMode? mode;

  /// The box [button] draws and the step its parts read, with a default size
  /// that is the button's own size, else the surface's, else the bar's, else
  /// the default of [theme]; settled only when no custom height picks the
  /// step.
  StratumBoxSize boxSize(
    BuildContext context,
    StratumThemeData theme, {
    required double Function(WidgetSize step) boxOf,
    required List<WidgetSize> steps,
  }) => _BoxProps(
    button,
    () =>
        button.size ??
        scope?.buttonSize ??
        ButtonSizeScope.maybeOf(context) ??
        theme.defaultWidgetSize.valueForWindow(
          () => button.resolveWindowSize(context),
        ),
  ).resolveBoxSize(context, boxOf: boxOf, steps: steps);

  /// [action], then the surface's after-press hook while the button is one
  /// of its slot widgets.
  VoidCallback? withAfterPress(VoidCallback? action) {
    final afterPress = scope?.afterPress;
    final isSlot = scope?.slots?.any((slot) => identical(slot, button));
    if (action == null || afterPress == null || isSlot != true) return action;
    return () {
      action();
      afterPress();
    };
  }
}

/// The props of one button that resolve its box on a default size settled by
/// the caller, so the base default is never read beside it.
class _BoxProps with StratumWidgetProps {
  new(this._button, this._defaultSize);

  final StratumButton _button;
  final WidgetSize Function() _defaultSize;

  @override
  WidgetSize resolveDefaultSize(BuildContext context) => _defaultSize();

  @override
  WidgetSize? get size => _button.size;

  @override
  double? get customWidth => _button.customWidth;

  @override
  double? get customHeight => _button.customHeight;

  @override
  ColorEnum? get color => _button.color;

  @override
  ThemeMode? get themeMode => _button.themeMode;

  @override
  WindowSize? get windowSize => _button.windowSize;

  @override
  FullWidgetState get state => _button.state;

  @override
  FeedbackState? get feedbackState => _button.feedbackState;

  @override
  bool get disabled => _button.disabled;

  @override
  bool get loading => _button.loading;
}
