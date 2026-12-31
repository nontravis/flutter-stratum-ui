/// @docImport 'package:flutter_stratum_ui/src/components/feedback/list_skeleton/list_skeleton.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_icon.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_wrap.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A compact empty state for a panel, list, sidebar, or modal body that has
/// nothing to show yet.
///
/// It draws an icon, not an illustration, so it fits a small container. The
/// icon is decorative: the title carries the message for a screen reader.
///
/// ## Use when
///
/// - A list, panel, or sidebar has no items yet, such as an empty inbox
///
/// ## Don't use when
///
/// - The empty, error, or success state fills a page or a main section
/// - Content is still loading; use [StratumListSkeleton] instead
class StratumEmptyStateSection extends StratumStatelessWidget {
  const new({
    super.key,
    required this.title,
    required this.description,
    this.icon,
    this.center = true,
    this.accent = StratumEmptyStateSectionAccent.strong,
    this.stateKind = StratumStateKind.brand,
    this.stateIconColor,
    this.brandMark,
    this.actions,
    super.size,
    super.customWidth,
    super.customHeight,
    super.themeMode,
    this.customStyle,
  }) : assert(title != '', 'A StratumEmptyStateSection needs a title.'),
       assert(
         description != '',
         'A StratumEmptyStateSection needs a description.',
       );

  /// The short plain words that name what is missing, such as "No files yet".
  final String title;

  /// One sentence at most, for a reason that is not obvious.
  final String description;

  /// Replaces the kind's mark, the brand mark, and the magnifier.
  ///
  /// An [Icon] with no size or color takes the section's; any other widget
  /// keeps its look inside the glyph's box. Hidden from a screen reader.
  final Widget? icon;

  /// Whether the icon sits above the text and both center, instead of the
  /// icon sitting before the text.
  ///
  /// Also seats actions with no position at the center. Defaults to true.
  final bool center;

  /// How strongly the section stands out.
  final StratumEmptyStateSectionAccent accent;

  /// What the state icon says, drawn where the state icon shows: the strong
  /// accent at the large and medium sizes.
  final StratumStateKind stateKind;

  /// The state icon's color, which wins over the kind's colors; the mark stays
  /// the kind's. Null draws the kind's colors.
  final Color? stateIconColor;

  /// This instance's mark wherever the section draws the logo: the brand
  /// kind's state icon and the standalone logo part. Null draws the theme's
  /// logo, else the Stratum logo.
  final Widget? brandMark;

  /// The buttons or the one widget under the text; null draws no action row.
  final StratumStateActions? actions;

  /// The section's own colors over the theme's, field by field.
  final StratumEmptyStateSectionCustomStyle? customStyle;

  static const double _textInset = 2;

  StratumEmptyStateSectionMetrics _metricsOf(WidgetSize size) =>
      StratumEmptyStateSectionMetrics.of(size, accent: accent);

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
    final isStrong = accent == StratumEmptyStateSectionAccent.strong;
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
        child: center
            ? ColumnLayout(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                gap: step.gap(theme, accent),
                children: [
                  Center(child: graphic),
                  content,
                ],
              )
            : StateWrap(
                graphic: graphic,
                content: content,
                gap: step.gap(theme, accent),
                contentMinWidth: metrics.minWidth,
              ),
      ),
    );
  }

  Color _textColor(StratumTheme theme) {
    final text = theme.color.text.defaults;
    return switch (accent) {
      StratumEmptyStateSectionAccent.light => text.tertiary,
      StratumEmptyStateSectionAccent.medium => text.secondary,
      StratumEmptyStateSectionAccent.strong => text.primary,
    };
  }

  Color _iconColor(StratumTheme theme) {
    final icon = theme.color.icon.defaults;
    return switch (accent) {
      StratumEmptyStateSectionAccent.light => icon.tertiary,
      StratumEmptyStateSectionAccent.medium => icon.secondary,
      StratumEmptyStateSectionAccent.strong => icon.primary,
    };
  }

  Widget _text(
    BuildContext context,
    _Step step,
    StratumEmptyStateSectionMetrics metrics, {
    required Color titleColor,
    required Color descriptionColor,
  }) {
    final align = center ? TextAlign.center : TextAlign.start;
    final inset = accent == StratumEmptyStateSectionAccent.light
        ? EdgeInsets.zero
        : const EdgeInsets.symmetric(horizontal: _textInset);
    return Padding(
      padding: inset,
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

  Widget _graphic(
    StratumTheme theme,
    _Step step,
    StratumEmptyStateSectionMetrics metrics,
  ) {
    final side = metrics.iconSide;
    final custom = icon;
    final hasStateIcon =
        accent == StratumEmptyStateSectionAccent.strong && step != _Step.small;
    if (custom != null && !hasStateIcon) {
      return StateCustomIcon(
        icon: custom,
        size: side,
        color: customStyle?.iconColor ?? _iconColor(theme),
      );
    }
    return switch (accent) {
      StratumEmptyStateSectionAccent.light => ExcludeSemantics(
        child: Icon(
          PhosphorIconsRegular.magnifyingGlass,
          size: side,
          color: customStyle?.iconColor ?? theme.color.icon.defaults.tertiary,
        ),
      ),
      StratumEmptyStateSectionAccent.strong when step != _Step.small =>
        StateIcon(
          kind: stateKind,
          color: stateIconColor,
          brandMark: brandMark,
          icon: icon,
          themeMode: themeMode,
        ),
      StratumEmptyStateSectionAccent.medium ||
      StratumEmptyStateSectionAccent.strong => StateLogo(
        brandMark: brandMark,
        placeholderColor: accent == StratumEmptyStateSectionAccent.strong
            ? theme.color.icon.color.brand
            : theme.color.icon.defaults.secondary,
        size: side,
      ),
    };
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

  /// The space between the icon and the text.
  double gap(StratumTheme theme, StratumEmptyStateSectionAccent accent) {
    final space = theme.space;
    if (this == small) return space.xs3;
    if (accent == StratumEmptyStateSectionAccent.strong) return space.xl;
    return this == large ? space.md : space.sm;
  }

  StratumTextStyle title(StratumEmptyStateSectionAccent accent) =>
      switch (this) {
        large => StratumTextStyle.header.s18,
        medium when accent == StratumEmptyStateSectionAccent.light =>
          StratumTextStyle.body.s14.semiBold,
        medium => StratumTextStyle.body.s16.semiBold,
        small => StratumTextStyle.body.s12.semiBold,
      };

  StratumTextStyle get description => this == large
      ? StratumTextStyle.paragraph.s14.regular
      : StratumTextStyle.body.s12.regular;
}
