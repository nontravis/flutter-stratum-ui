/// @docImport 'package:flutter_stratum_ui/src/components/control/button/button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
library;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/target_split_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ink_tween.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ring_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_button/stratum_split_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_button/stratum_split_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_content.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/media_button_look.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/bar_frame.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/given_theme_mode.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Runs one main action named by a short text label, and hands the app a
/// caret beside it to ask for the action's alternatives.
///
/// Draws the Figma SplitButton: a main part and a caret part in one of six
/// [StratumButtonStyle]s at the four sizes [StratumSplitButtonMetrics] holds.
/// Each part has its own tap surface, so it shows its own hover and press
/// look, focus ring, and Tab stop. The package opens no menu: a tap, click,
/// Enter, Space, or Down Arrow on the caret calls [onMenuPressed], and the app
/// shows its own. The button is as wide as its parts in a parent that gives no
/// tight width, and fills a tight width with the main part, its content
/// centered. A [label] that does not fit, or a larger text scale, wraps onto
/// more lines between words and grows both parts taller. In a width too
/// narrow for the caret's full tap target and the longest word, the caret
/// keeps that target and the label shrinks to one line cut with an ellipsis. A
/// [customWidth] sets the width of both parts together, and a [customHeight]
/// sets their least height with the label, icons, and caret of the largest
/// step that fits, each over the size step. A hovered part draws its style's
/// hover fill and the inner bevel of the theme's hover shadow level that its
/// Figma frame binds. A forced `state`
/// shows on the main part.
///
/// ## Use when
///
/// - One main action has related alternatives the user may want instead, such
///   as "Save" beside "Save as" and "Save a copy"
///
/// ## Don't use when
///
/// - The action has no alternatives; use [StratumButton] instead
/// - One recognizable glyph names the action; use [StratumIconButton] instead
///
/// ## Accessibility
///
/// - Reads two button nodes: the main part named by [semanticLabel] when set,
///   else [label], followed by [badgeText] ([badgeIcon] adds no word), and the
///   caret part named by [menuLabel], each with its enabled, disabled, and
///   focused states
/// - Holds two Tab stops, the main part then the caret; a part whose callback
///   is null takes no stop and reads as no activatable button
/// - While [loading], keeps its size, both parts' focus and Tab stops, but
///   runs nothing on a tap, Enter, Space, or Down Arrow; shows one spinner or
///   bar across the whole button, and reads [loadingLabel] or the built-in
///   loading label, or the percent once [progress] shows
/// - Scales the label with the text size and wraps it; both parts grow taller,
///   and in a tight width the screen reader still reads the whole label
/// - Honors reduced motion by jumping the hover and press change and stopping
///   the spinner on a still frame
class StratumSplitButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.label,
    required this.menuLabel,
    this.semanticLabel,
    this.leadingIcon,
    this.trailingIcon,
    this.badgeText,
    this.badgeIcon,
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
    this.onMenuPressed,
    this.customStyle,
    this.metrics,
    this.spinnerMetrics,
    this.progressBarMetrics,
  }) : assert(label != '', 'StratumSplitButton.label must not be empty.'),
       assert(
         menuLabel != '',
         'StratumSplitButton.menuLabel must not be empty: a screen reader '
         'reads it as the name of the caret.',
       ),
       assert(
         semanticLabel != '',
         'StratumSplitButton.semanticLabel must not be empty; pass null to '
         'name the main part by its label.',
       ),
       assert(
         loadingLabel != '',
         'StratumSplitButton.loadingLabel must not be empty; pass null for '
         'the built-in loading label.',
       );

  /// The text that names the main action, in sentence case; one to three
  /// words. Must not be empty: a debug build asserts.
  final String label;

  /// What a screen reader reads as the name of the caret, after the main
  /// action, such as "More save options". Must not be empty: a debug build
  /// asserts.
  final String menuLabel;

  /// What a screen reader reads as the main part's name in place of [label];
  /// null names it by [label]. Must not be empty: a debug build asserts.
  final String? semanticLabel;

  /// The Figma look of the fill, border, label, and icon colors.
  final StratumButtonStyle style;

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

  /// What a screen reader reads after the name while [loading] shows no
  /// progress; null stands for the built-in loading label. Never shows on
  /// screen. Must not be empty: a debug build asserts.
  final String? loadingLabel;

  /// The fraction the busy bar fills while [loading] is true, drawn clamped
  /// to 0 to 1; null or not a number keeps the spinner.
  final double? progress;

  /// Runs on a tap, click, Enter, or Space on the main part; null leaves that
  /// part inert.
  final VoidCallback? onPressed;

  /// Runs on a tap, click, Enter, Space, or Down Arrow on the caret; the app
  /// opens its own menu here. Null leaves the caret inert.
  final VoidCallback? onMenuPressed;

  /// This button's own height, icon side, padding, radius, and colors, over
  /// the theme's; null draws the step.
  final StratumSplitButtonCustomStyle? customStyle;

  /// This button's own lengths over the step's; null draws the step. A
  /// [customHeight] or [customStyle] value wins over its height, and a
  /// [customStyle] value over the rest.
  final StratumSplitButtonMetrics? metrics;

  /// The stroke and inset of the busy spinner, whose box stays the step's
  /// spinner side; null draws the spinner's step of that side.
  final StratumSpinnerMetrics? spinnerMetrics;

  /// The thickness of the busy bar; null draws the small progress bar step.
  final StratumProgressBarMetrics? progressBarMetrics;

  @override
  State<StratumSplitButton> createState() => _StratumSplitButtonState();
}

/// What one part's tap surface reports: the states it is forced into, the
/// pointer's hover and press, and its focus.
class _PartInput {
  new(Set<WidgetState> forced) : controller = WidgetStatesController(forced);

  final WidgetStatesController controller;
  bool hovered = false;
  bool pressed = false;
  bool focused = false;
}

class _StratumSplitButtonState extends State<StratumSplitButton> {
  /// The steps [StratumSplitButtonMetrics] draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
    WidgetSize.huge,
  ];

  /// The space between the busy arc and the edge of its box.
  static const double _spinnerInset = 4;

  /// The width of the divider line at the caret part's start edge.
  static const double _dividerWidth = 1;

  late final _PartInput _main = _PartInput(_forcedStates);
  final _PartInput _menu = _PartInput(const {});

  /// The states the `state` prop forces on the main part: the tap surface
  /// shows them as its overlay until the pointer's own value of one changes.
  Set<WidgetState> get _forcedStates => {
    if (widget.state == FullWidgetState.hovered) WidgetState.hovered,
    if (widget.state == FullWidgetState.pressed) WidgetState.pressed,
  };

  @override
  void didUpdateWidget(StratumSplitButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final (forced, state) in [
      (FullWidgetState.hovered, WidgetState.hovered),
      (FullWidgetState.pressed, WidgetState.pressed),
    ]) {
      final was = oldWidget.state == forced;
      final now = widget.state == forced;
      if (was != now) _main.controller.update(state, now);
    }
  }

  /// Records the pointer's hover and press and the focus on [part] and
  /// rebuilds on a change, so the hover fill, the bevel, and the part painted
  /// on top follow them.
  void _track(_PartInput part, {bool? hovered, bool? pressed, bool? focused}) {
    final nextHovered = hovered ?? part.hovered;
    final nextPressed = pressed ?? part.pressed;
    final nextFocused = focused ?? part.focused;
    if (nextHovered == part.hovered &&
        nextPressed == part.pressed &&
        nextFocused == part.focused) {
      return;
    }
    setState(() {
      part
        ..hovered = nextHovered
        ..pressed = nextPressed
        ..focused = nextFocused;
    });
  }

  /// The fraction the busy bar draws: [StratumSplitButton.progress] clamped
  /// to 0 to 1, or null, the spinner, for none or a value that is not a
  /// number.
  double? get _drawnProgress => loadingFraction(widget.progress);

  /// The tap of a busy part: the tap surface keeps its focus, Tab stop, and
  /// button role only while an activation callback is set, so this stays set
  /// and runs nothing.
  void _ignoreTap() {}

  @override
  void dispose() {
    _main.controller.dispose();
    _menu.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.resolveTheme(context);
    final tokens = StratumTheme.of(context, themeMode: widget.themeMode);
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumSplitButtonMetrics.of(step).height,
      steps: _steps,
    );
    final step = fit.step;
    final stepMetrics = StratumSplitButtonMetrics.of(step);
    final metrics = widget.metrics ?? stepMetrics;
    final startPadding =
        metrics.startPadding ??
        stepMetrics.startPadding ??
        _startSpaceOf(tokens, step);
    final endPadding =
        metrics.endPadding ??
        stepMetrics.endPadding ??
        _endSpaceOf(tokens, step);
    final belowSmallestStep =
        (fit.height ?? double.infinity) < stepMetrics.height;
    final verticalPadding = belowSmallestStep
        ? 0.0
        : metrics.verticalPadding ??
              stepMetrics.verticalPadding ??
              _verticalSpaceOf(tokens, step);
    final caretPadding =
        metrics.caretPadding ??
        stepMetrics.caretPadding ??
        _caretSpaceOf(tokens, step);
    final custom = widget.customStyle;
    final styleLook = buttonLookOf(widget.style, tokens);
    // Once for the whole button, so its halves never take two looks.
    final media = mediaButtonLookOf(
      context,
      styleLook,
      theme,
      isShaded: widget.style == StratumButtonStyle.shaded,
      ownFill: custom?.background,
    );
    final look = onMedia(styleLook, media);
    final borderColor = custom?.borderColor ?? look.border;
    final radius =
        (custom?.borderRadius ?? BorderRadius.circular(_radiusOf(tokens, step)))
            .resolve(Directionality.of(context));
    final loading = widget.loading;
    final foreground = custom?.foreground;
    final content = foreground ?? media?.content;
    final iconColor = content ?? _iconColorOf(tokens, look);
    final direction = Directionality.of(context);
    final border = borderColor == null
        ? null
        : Border.all(color: borderColor, width: theme.border.md);
    final drawnHeight = custom?.height ?? fit.height ?? metrics.height;
    final menuWidth = metrics.caretSide + 2 * caretPadding;
    // The main part's box ends where the caret part's box starts, the width of
    // one border under it, so the two borders draw one seam.
    final seam = theme.border.md;
    final mainPadding =
        custom?.padding ??
        EdgeInsetsDirectional.fromSTEB(
          startPadding,
          verticalPadding,
          endPadding,
          verticalPadding,
        );
    Widget mainContent(Color labelColor, Color iconColor) => _mainContent(
      context,
      metrics: metrics,
      iconSide: custom?.iconSide ?? metrics.iconSide,
      labelColor: labelColor,
      iconColor: iconColor,
      shadows: _labelShadowsOf(theme),
      isContentLight: media == null || custom?.background != null
          ? null
          : media.content.computeLuminance() > 0.5,
      media: media,
    );
    Widget caret(Color color) => SizedBox.square(
      dimension: metrics.caretSide,
      child: StratumCaret(
        customSize: metrics.caretSide,
        customColor: color,
        themeMode: widget.themeMode,
      ),
    );
    final mainPart = _part(
      context,
      input: _main,
      callback: widget.onPressed,
      forcedHovered: widget.state == FullWidgetState.hovered,
      forcedPressed: widget.state == FullWidgetState.pressed,
      radius: _mainRadius(radius, direction),
      padding: mainPadding,
      minHeight: drawnHeight,
      border: border,
      look: look,
      styleLook: styleLook,
      theme: theme,
      tokens: tokens,
      semanticLabel: _nameOf(widget),
      content: media == null
          ? mainContent(foreground ?? _labelColorOf(tokens), iconColor)
          : MediaInkFade(
              color: iconColor,
              builder: (context, color) => mainContent(color, color),
            ),
    );
    final menuPart = _part(
      context,
      input: _menu,
      callback: widget.onMenuPressed,
      shortcuts: {
        if (widget.onMenuPressed != null && !widget.disabled && !loading)
          const SingleActivator(LogicalKeyboardKey.arrowDown):
              widget.onMenuPressed!,
      },
      forcedHovered: false,
      forcedPressed: false,
      radius: _menuRadius(radius, direction),
      padding: EdgeInsets.symmetric(horizontal: caretPadding),
      border: border,
      look: look,
      styleLook: styleLook,
      theme: theme,
      tokens: tokens,
      semanticLabel: widget.menuLabel,
      content: media == null
          ? caret(foreground ?? _caretColorOf(tokens, look))
          : MediaInkFade(
              color: iconColor,
              builder: (context, color) => caret(color),
            ),
    );
    // Each part draws at its own size and the layout grows only its target to
    // the platform minimum, so the border and the fills hug what is drawn.
    return TargetSplitLayout(
      main: mainPart,
      menu: menuPart,
      divider: loading
          ? null
          : fadedOnMedia(
              content == null || media == null
                  ? null
                  : mediaLineColorOf(content, theme),
              (context, color) => _divider(
                context,
                height: metrics.dividerHeight,
                color: color ?? _dividerColorOf(tokens),
                shown: _dividerShown,
              ),
            ),
      overlay: loading
          ? IgnorePointer(
              child: fadedOnMedia(
                media == null ? null : content,
                (context, color) => _busy(context, metrics, color),
              ),
            )
          : null,
      menuWidth: menuWidth,
      seam: seam,
      minimumTarget: TapTargetSize.currentMinimum,
      textDirection: direction,
      mainOnTop: _main.focused,
      menuKeepsTarget: true,
      drawnWidth: fit.width,
    );
  }

  /// Whether [part] shows its hover or press tier: it takes input and the
  /// pointer, or a forced state, is on it.
  bool _showsTier(
    _PartInput part,
    VoidCallback? callback, {
    bool forced = false,
  }) =>
      callback != null &&
      !widget.disabled &&
      !widget.loading &&
      (part.hovered || part.pressed || forced);

  /// Whether the divider shows: the Figma frames of every style but the
  /// outline draw none while a part is hovered or pressed.
  bool get _dividerShown =>
      widget.style == StratumButtonStyle.outline ||
      !(_showsTier(_main, widget.onPressed, forced: _forcedStates.isNotEmpty) ||
          _showsTier(_menu, widget.onMenuPressed));

  /// One part: its box, tap surface, and semantics node around [content].
  Widget _part(
    BuildContext context, {
    required _PartInput input,
    required VoidCallback? callback,
    required bool forcedHovered,
    required bool forcedPressed,
    required BorderRadius radius,
    required EdgeInsetsGeometry padding,
    required Border? border,
    required StratumButtonLook look,
    required StratumButtonLook styleLook,
    required StratumThemeData theme,
    required StratumTheme tokens,
    required String semanticLabel,
    required Widget content,
    Map<ShortcutActivator, VoidCallback> shortcuts = const {},
    double? minHeight,
  }) {
    final loading = widget.loading;
    final custom = widget.customStyle;
    final active = !widget.disabled && !loading && callback != null;
    final pressed = active && (input.pressed || forcedPressed);
    final hovered = active && !pressed && (input.hovered || forcedHovered);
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
    return MediaRingScope(
      child: ContainerLayout(
        style: WidgetStyle(
          minHeight: minHeight,
          padding: padding,
          border: border,
          borderRadius: radius,
          backgroundColor: background,
          backgroundBlur:
              widget.style == StratumButtonStyle.ghost &&
                  ghostBlursBehind(styleFill)
              ? ghostBlur(theme.blur)
              : null,
          dropShadow: hovered ? look.hoverBevel : const [],
          animationStyle: skipsLookFade(context)
              ? AnimationStyle.noAnimation
              : tokens.animation.fast.copyWith(
                  curve: Curves.easeInOutSine,
                  reverseCurve: Curves.easeInOutSine,
                ),
        ),
        interaction: Interaction(
          onTap: loading && callback != null ? _ignoreTap : callback,
          disabled: widget.disabled,
          statesController: input.controller,
          themeMode: widget.themeMode,
          // A style that paints its own hover and press fill needs no overlay,
          // which would darken it twice, and a busy part shows neither.
          disabledPressAnimation: ownFill || loading,
          enableFeedback: !loading,
          tapTargetSize: TapTargetSize.shrinkWrap,
          mouseCursor: loading ? SystemMouseCursors.basic : null,
          onHover: (hovered) => _track(input, hovered: hovered),
          onHighlightChanged: (pressed) => _track(input, pressed: pressed),
          onFocusChange: (focused) => _track(input, focused: focused),
          shortcuts: shortcuts,
        ),
        semantics: SemanticsProperties(label: semanticLabel),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: ExcludeSemantics(
            child: Opacity(opacity: loading ? 0 : 1, child: content),
          ),
        ),
      ),
    );
  }

  /// What a screen reader reads as the main part's name: the semantic label,
  /// else the label, then the badge text.
  static String _nameOf(StratumSplitButton button) =>
      [button.semanticLabel ?? button.label, ?button.badgeText].join(' ');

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

  /// The side icon color the Figma frame of the style binds: the shared
  /// look's, except the destructive style, whose frame binds
  /// `icon.color.negative`.
  Color _iconColorOf(StratumTheme tokens, StratumButtonLook look) =>
      widget.style == StratumButtonStyle.destructive
      ? tokens.color.icon.color.negative
      : look.foreground;

  /// The caret color the Figma frame of the style binds: the shared look's,
  /// except the destructive style, whose frame binds
  /// `icon.color.negative-on-color`.
  Color _caretColorOf(StratumTheme tokens, StratumButtonLook look) =>
      widget.style == StratumButtonStyle.destructive
      ? tokens.color.icon.color.negativeOnColor
      : look.foreground;

  /// The divider color the Figma frame of the style binds.
  Color _dividerColorOf(StratumTheme tokens) {
    final border = tokens.color.border.defaults;
    return switch (widget.style) {
      StratumButtonStyle.filledBrand ||
      StratumButtonStyle.destructive => border.onColor,
      StratumButtonStyle.filled => border.inverse,
      StratumButtonStyle.outline ||
      StratumButtonStyle.ghost ||
      StratumButtonStyle.shaded => border.normal,
    };
  }

  /// The theme text shadow, drawn under the label of the destructive style
  /// only, as its Figma frames do.
  List<Shadow>? _labelShadowsOf(StratumThemeData theme) =>
      widget.style == StratumButtonStyle.destructive ? theme.shadow.text : null;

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

  /// The padding before the main part's content at [step]: the theme's
  /// `space.xs` at the small step, `sm` at medium and large, and `md` at
  /// huge.
  double _startSpaceOf(StratumTheme theme, WidgetSize step) => switch (step) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => theme.space.xs,
    WidgetSize.medium || WidgetSize.large => theme.space.sm,
    WidgetSize.huge || WidgetSize.extraHuge => theme.space.md,
  };

  /// The padding after the main part's content at [step]: the theme's
  /// `space.2xs` at the small step and `xs` at every larger one.
  double _endSpaceOf(StratumTheme theme, WidgetSize step) => switch (step) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => theme.space.xs2,
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => theme.space.xs,
  };

  /// The padding above and below the main part's content at [step]: the
  /// theme's `space.2xs` at the small and medium steps and `sm` at large. The
  /// huge arms only complete the switch; the huge step's metrics hold its
  /// 14 px.
  double _verticalSpaceOf(StratumTheme theme, WidgetSize step) =>
      switch (step) {
        WidgetSize.extraTiny ||
        WidgetSize.tiny ||
        WidgetSize.small ||
        WidgetSize.medium => theme.space.xs2,
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => theme.space.sm,
      };

  /// The padding on each side of the caret glyph at [step]: the theme's
  /// `space.4xs` at the small step, `2xs` at medium, and `sm` at large. The
  /// huge arms only complete the switch; the huge step's metrics hold its
  /// 12 px.
  double _caretSpaceOf(StratumTheme theme, WidgetSize step) => switch (step) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => theme.space.xs4,
    WidgetSize.medium => theme.space.xs2,
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => theme.space.sm,
  };

  /// The corners of the main part: the button's corners on the side the text
  /// starts, square on the side the caret part meets.
  BorderRadius _mainRadius(BorderRadius radius, TextDirection direction) =>
      direction == TextDirection.ltr
      ? BorderRadius.only(
          topLeft: radius.topLeft,
          bottomLeft: radius.bottomLeft,
        )
      : BorderRadius.only(
          topRight: radius.topRight,
          bottomRight: radius.bottomRight,
        );

  /// The corners of the caret part: the button's corners on the side the text
  /// ends, square on the side the main part meets.
  BorderRadius _menuRadius(BorderRadius radius, TextDirection direction) =>
      direction == TextDirection.ltr
      ? BorderRadius.only(
          topRight: radius.topRight,
          bottomRight: radius.bottomRight,
        )
      : BorderRadius.only(
          topLeft: radius.topLeft,
          bottomLeft: radius.bottomLeft,
        );

  /// The idle content of the main part: the icons, the label, and the badge
  /// in one row. The label shrinks to the width it is given, so it wraps in a
  /// bounded width and takes the width it asks for in an unbounded one; below
  /// its longest word it draws one line with an ellipsis, and a width
  /// narrower than the other parts clips the row at its edge.
  Widget _mainContent(
    BuildContext context, {
    required StratumSplitButtonMetrics metrics,
    required double iconSide,
    required Color labelColor,
    required Color iconColor,
    required List<Shadow>? shadows,
    required bool? isContentLight,
    required MediaGroundLook? media,
  }) {
    final spacing = EdgeInsetsDirectional.symmetric(
      horizontal: metrics.labelPadding,
    );
    final tail = EdgeInsetsDirectional.only(end: metrics.labelPadding);
    final label = Padding(
      padding: spacing,
      child: ButtonLabel(
        text: widget.label,
        truncatesWhenSqueezed: true,
        style: StratumTextStyle.body
            .size(metrics.labelSize.value)
            .semiBold
            .color(labelColor)
            .copyWith(textShadows: shadows)
            .build(context),
      ),
    );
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
              child: seenWithLook(media, _badge(isContentLight)),
            ),
          ?_icon(widget.trailingIcon, iconSide, iconColor),
        ],
      ),
    );
  }

  /// The divider line the layout lays on the seam, fading out while [shown]
  /// is false.
  Widget _divider(
    BuildContext context, {
    required double height,
    required Color color,
    required bool shown,
  }) {
    final animation = StratumTheme.of(
      context,
      themeMode: widget.themeMode,
    ).animation.fast;
    return AnimatedOpacity(
      opacity: shown ? 1 : 0,
      duration: context.reducesMotion
          ? Duration.zero
          : (animation.duration ?? Duration.zero),
      curve: Curves.easeInOutSine,
      child: SizedBox(
        width: _dividerWidth,
        height: height,
        child: ColoredBox(color: color),
      ),
    );
  }

  /// The badge, in the black or white look its content color asks for on a
  /// ground.
  Widget _badge(bool? isContentLight) {
    final badge = StratumBadge(
      label: widget.badgeText!,
      icon: widget.badgeIcon == null ? null : Icon(widget.badgeIcon),
      variant: isContentLight == null
          ? _badgeVariantOf(widget.style)
          : StratumBadgeVariant.subtle,
      color: switch (isContentLight) {
        null => _badgeColorOf(widget.style),
        true => StratumBadgeColor.white,
        false => StratumBadgeColor.black,
      },
      size: WidgetSize.small,
      customStyle: mediaBadgeStyleOf(context, isContentLight: isContentLight),
    );
    // The light theme draws black content, also in a dark theme.
    return isContentLight == false
        ? GivenThemeMode(mode: ThemeMode.light, child: badge)
        : badge;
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

  /// The busy mark, centered over both hidden parts: the bar at
  /// [_drawnProgress], else the spinner, under one busy node that reads the
  /// percent, or [StratumSplitButton.loadingLabel] else the built-in loading
  /// label.
  Widget _busy(
    BuildContext context,
    StratumSplitButtonMetrics metrics,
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
            ? _spinner(metrics.spinnerSide, mediaColor)
            : Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: metrics.labelPadding,
                ),
                child: _bar(context, fraction, mediaColor),
              ),
      ),
    );
  }

  /// The arc at [side]; none while that side is not positive, since the
  /// spinner takes only a positive side. Its inset is 4 px at every step, as
  /// the Figma SplitButton draws it, so the arc is 8 px in the 16 px box of
  /// the small step, where a standalone arc insets 2 px.
  /// The destructive style draws its arc in the on-color red at half opacity.
  Widget _spinner(double side, Color? mediaColor) => side > 0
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
  /// [StratumSplitButton.progressBarMetrics] names another, on the default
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
