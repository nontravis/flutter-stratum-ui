/// @docImport 'package:flutter_stratum_ui/src/components/feedback/list_skeleton/list_skeleton.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/state/empty_state_section.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/illustration_tint.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_icon.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_wrap.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A state that fills a page or a main area: a graphic, a headline, and body
/// copy.
///
/// The graphic is the caller's [illustration] or an icon, by [type]. The
/// graphic is decorative: the title carries the message for a screen reader.
///
/// ## Use when
///
/// - A page or main area has no results, failed to load, or has no content
///   before first use
///
/// ## Don't use when
///
/// - The state sits in a small panel, list, sidebar, or modal; use
///   [StratumEmptyStateSection] instead
/// - Content is still loading; use [StratumListSkeleton] instead
class StratumStateSection extends StratumStatelessWidget {
  const new({
    super.key,
    required this.title,
    required this.description,
    this.illustration,
    this.icon,
    this.center = true,
    this.accent = StratumStateSectionAccent.strong,
    this.stateKind = StratumStateKind.positive,
    this.stateIconColor,
    this.brandMark,
    this.actions,
    this.type = StratumStateSectionType.illustration,
    super.size,
    super.customWidth,
    super.customHeight,
    super.themeMode,
    this.customStyle,
  }) : assert(title != '', 'A StratumStateSection needs a title.'),
       assert(description != '', 'A StratumStateSection needs a description.');

  /// The headline: active voice, naming the situation, such as "Nothing here
  /// yet".
  final String title;

  /// One or two sentences on what happened and what the user can do.
  final String description;

  /// The artwork drawn when [type] is [StratumStateSectionType.illustration];
  /// ignored for the icon type. It is drawn in a box that sets its size. A
  /// [StratumIllustration], also one wrapped in another widget, draws in the
  /// accent's icon color at 95% opacity; any other widget keeps its own
  /// colors. Null draws no graphic.
  final Widget? illustration;

  /// Replaces the kind's mark, the brand mark, and the plain magnifier.
  ///
  /// An [Icon] with no size or color takes the section's; any other widget
  /// keeps its look inside the glyph's box. Hidden from a screen reader; the
  /// illustration type ignores it.
  final Widget? icon;

  /// Whether the graphic sits above the text and both center, instead of the
  /// graphic sitting before the text.
  ///
  /// A centered strong illustration sits beside the text, both centered, once
  /// the text keeps its least width there and the row stands no taller than
  /// the stack.
  ///
  /// Also seats actions with no position at the center. Defaults to true.
  final bool center;

  /// Whether the graphic is the [illustration] or an icon.
  final StratumStateSectionType type;

  /// How strongly the section stands out.
  final StratumStateSectionAccent accent;

  /// What the state icon says, drawn where the state icon shows: the icon
  /// type at the strong accent and the large and medium sizes.
  final StratumStateKind stateKind;

  /// The state icon's color, which wins over the kind's colors; the mark stays
  /// the kind's. Null draws the kind's colors.
  final Color? stateIconColor;

  /// This instance's mark for the brand kind's state icon. Null draws the
  /// theme's logo, else the Stratum logo.
  final Widget? brandMark;

  /// The buttons or the one widget under the text; null draws no action row.
  final StratumStateActions? actions;

  /// The section's own colors over the theme's, field by field.
  final StratumStateSectionCustomStyle? customStyle;

  static const double _textInset = 2;

  /// The layer opacity Figma draws the illustration vector at, over its color.
  static const double _illustrationOpacity = 0.95;

  StratumStateSectionMetrics _metricsOf(WidgetSize size) =>
      StratumStateSectionMetrics.of(size, type: type, accent: accent);

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final box = resolveBoxSize(
      context,
      boxOf: (step) => _metricsOf(step).height,
      steps: const [WidgetSize.small, WidgetSize.medium, WidgetSize.large],
    );
    final step = _Step.of(box.step);
    final metrics = _metricsOf(box.step);
    final custom = customStyle;
    final textColor = _textColor(theme);
    final text = _text(
      context,
      step,
      metrics,
      titleColor: custom?.titleColor ?? textColor,
      descriptionColor: custom?.descriptionColor ?? textColor,
    );
    final graphic = _graphic(theme, step, metrics);
    final isStrong = accent == StratumStateSectionAccent.strong;
    final actionRow = StateActionRow.maybe(
      actions: actions,
      center: center,
      isStrong: isStrong,
      size: box.step,
      theme: theme,
      themeMode: themeMode,
    );
    final content = actionRow == null
        ? text
        : ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            gap: StateActionRow.contentGap(theme, box.step, isStrong: isStrong),
            children: [text, actionRow],
          );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: ContainerLayout(
        style: WidgetStyle(
          width: box.width ?? double.infinity,
          minWidth: metrics.minWidth,
          minHeight: box.height,
        ),
        child: graphic == null
            ? content
            : _arrange(
                graphic,
                content,
                gap: step.gap(theme, type, accent),
                metrics: metrics,
                step: step,
              ),
      ),
    );
  }

  /// The graphic and [content]: beside each other while the text keeps its
  /// least width and the row stands no taller, else the graphic above;
  /// centered, only a strong illustration sits beside. Beside, an
  /// illustration above the small step and the text center on each other,
  /// and every other graphic sits at the top with the text.
  Widget _arrange(
    Widget graphic,
    Widget content, {
    required double gap,
    required StratumStateSectionMetrics metrics,
    required _Step step,
  }) {
    final isIllustration = type == StratumStateSectionType.illustration;
    if (!center ||
        (isIllustration && accent == StratumStateSectionAccent.strong)) {
      return StateWrap(
        graphic: graphic,
        content: content,
        gap: gap,
        contentMinWidth: metrics.minWidth,
        center: center,
        centerVertically: isIllustration && step != _Step.small,
        graphicMinWidth: center ? metrics.illustrationWidth : 0,
      );
    }
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: gap,
      children: [
        if (isIllustration) graphic else Center(child: graphic),
        content,
      ],
    );
  }

  Color _textColor(StratumTheme theme) {
    final text = theme.color.text.defaults;
    return switch (accent) {
      StratumStateSectionAccent.light => text.tertiary,
      StratumStateSectionAccent.medium => text.secondary,
      StratumStateSectionAccent.strong => text.primary,
    };
  }

  Color _iconColor(StratumTheme theme) {
    final icon = theme.color.icon.defaults;
    return customStyle?.iconColor ??
        switch (accent) {
          StratumStateSectionAccent.light => icon.tertiary,
          StratumStateSectionAccent.medium => icon.secondary,
          StratumStateSectionAccent.strong => icon.primary,
        };
  }

  Widget _text(
    BuildContext context,
    _Step step,
    StratumStateSectionMetrics metrics, {
    required Color titleColor,
    required Color descriptionColor,
  }) {
    final align = center ? TextAlign.center : TextAlign.start;
    final inset = step.hasTextInset(type, accent, center) ? _textInset : 0.0;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: metrics.textGap,
        children: [
          Semantics(
            container: true,
            header: true,
            child: Text(
              title,
              textAlign: align,
              style: step.title(accent).color(titleColor).build(context),
            ),
          ),
          Text(
            description,
            textAlign: align,
            style: step.description.color(descriptionColor).build(context),
          ),
        ],
      ),
    );
  }

  Widget? _graphic(
    StratumTheme theme,
    _Step step,
    StratumStateSectionMetrics metrics,
  ) {
    if (type == StratumStateSectionType.illustration) {
      return _illustrationBox(theme, metrics);
    }
    if (accent == StratumStateSectionAccent.strong && step != _Step.small) {
      return StateIcon(
        kind: stateKind,
        color: stateIconColor,
        brandMark: brandMark,
        icon: icon,
        themeMode: themeMode,
      );
    }
    final custom = icon;
    if (custom != null) {
      return StateCustomIcon(
        icon: custom,
        size: metrics.iconSide,
        color: _iconColor(theme),
      );
    }
    return ExcludeSemantics(
      child: Icon(
        PhosphorIconsRegular.magnifyingGlass,
        size: metrics.iconSide,
        color: _iconColor(theme),
      ),
    );
  }

  Widget? _illustrationBox(
    StratumTheme theme,
    StratumStateSectionMetrics metrics,
  ) {
    final artwork = illustration;
    if (artwork == null) return null;
    final box = SizedBox(
      width: center ? null : metrics.illustrationWidth,
      height: metrics.illustrationHeight,
      child: artwork,
    );
    final color = _iconColor(theme);
    // Under the srcIn tint, the tint's alpha times the layer opacity draws
    // what an opacity layer over the tinted art would, with no extra layer.
    final tint = color.withValues(alpha: color.a * _illustrationOpacity);
    return ExcludeSemantics(
      child: IllustrationTint(color: tint, child: box),
    );
  }
}

/// The three Figma steps, which [WidgetSize.small] and below, medium, and
/// [WidgetSize.large] and above draw.
enum _Step {
  small,
  medium,
  large;

  static _Step of(WidgetSize size) {
    if (size <= WidgetSize.small) return small;
    return size == WidgetSize.medium ? medium : large;
  }

  /// The space between the graphic and the text.
  double gap(
    StratumTheme theme,
    StratumStateSectionType type,
    StratumStateSectionAccent accent,
  ) {
    final space = theme.space;
    final illustration = type == StratumStateSectionType.illustration;
    final strong = accent == StratumStateSectionAccent.strong;
    if (this == small) return illustration && strong ? space.xs4 : space.xs3;
    if (!strong) return this == large ? space.md : space.sm;
    if (!illustration) return space.xl;
    return this == large ? space.lg : space.xs2;
  }

  /// Whether the text keeps a small space at each side.
  bool hasTextInset(
    StratumStateSectionType type,
    StratumStateSectionAccent accent,
    bool center,
  ) => switch (accent) {
    StratumStateSectionAccent.light => false,
    StratumStateSectionAccent.medium =>
      !(type == StratumStateSectionType.icon && this == small && !center),
    StratumStateSectionAccent.strong => true,
  };

  StratumTextStyle title(StratumStateSectionAccent accent) => switch (this) {
    large => StratumTextStyle.header.s18,
    medium when accent == StratumStateSectionAccent.light =>
      StratumTextStyle.body.s14.semiBold,
    medium => StratumTextStyle.body.s16.semiBold,
    small => StratumTextStyle.body.s12.semiBold,
  };

  StratumTextStyle get description => this == large
      ? StratumTextStyle.paragraph.s14.regular
      : StratumTextStyle.body.s12.regular;
}
