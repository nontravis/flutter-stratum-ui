import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_label.dart';
import 'package:flutter_stratum_ui/src/components/navigation/item_tap_surface.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// One section link of a breadcrumb: its label, an optional icon before it,
/// and the fill of its [state]. With no label, the icon draws alone.
///
/// Library-internal: the barrel never exports it; tests read it.
class BreadcrumbSection extends StatelessWidget {
  const new({
    super.key,
    this.label,
    this.semanticLabel,
    required this.step,
    this.height,
    this.icon,
    this.isCurrent = false,
    this.currentPageMarker,
    this.state = FullWidgetState.normal,
    this.onPressed,
    required this.metrics,
  }) : assert(
         !isCurrent || currentPageMarker != null,
         'BreadcrumbSection.currentPageMarker is required for the current '
         'section.',
       ),
       assert(
         label != null || (icon != null && semanticLabel != null),
         'BreadcrumbSection needs a label, or an icon with a semanticLabel.',
       );

  /// The text of the link; null draws the [icon] alone.
  final String? label;

  /// The name a screen reader reads when [label] is null.
  final String? semanticLabel;

  /// The size step whose text, padding, radius, and gap the link draws.
  final WidgetSize step;

  /// The lengths of [step], unless the breadcrumb overrides them.
  final StratumBreadcrumbMetrics metrics;

  /// The height in px that replaces `metrics.height`, from a custom height.
  final double? height;

  /// The icon drawn before [label], sized to `metrics.icon`.
  final Widget? icon;

  /// Called when the link is activated; null draws plain text, not a link.
  final VoidCallback? onPressed;

  /// The state the link is held in; while it is `normal`, the pointer over
  /// the link sets the fill, eased on the theme's `fast` level.
  final FullWidgetState state;

  /// Whether this section is the page shown: plain text with no tap surface,
  /// no focus, and no link flag, drawn in the full-strength text color.
  final bool isCurrent;

  /// What the current section's semantics label adds after [label]; required
  /// while [isCurrent].
  final String? currentPageMarker;

  /// The opacity of a disabled link, icon and label together.
  static const _disabledOpacity = 0.5;

  /// The style of a link at [step]: its box, radius, padding, the fill of
  /// [state], and the dim of a disabled one.
  static WidgetStyle styleOf(
    StratumTheme theme, {
    required WidgetSize step,
    required StratumBreadcrumbMetrics metrics,
    double? height,
    FullWidgetState state = FullWidgetState.normal,
  }) => WidgetStyle(
    minHeight: height ?? metrics.height,
    padding: _paddingOf(theme, step),
    borderRadius: BorderRadius.circular(_radiusOf(theme, step)),
    opacity: state == FullWidgetState.disabled ? _disabledOpacity : null,
    backgroundColor: switch (state) {
      FullWidgetState.hovered => theme.color.state.hoverLight,
      FullWidgetState.pressed => theme.color.state.pressLight,
      _ => null,
    },
  );

  /// The inset of [step]: the theme's `space.3xs` above and below and
  /// `space.xs` at each side at large, `space.4xs` and `space.2xs` at medium,
  /// `space.4xs` and `space.3xs` at small.
  static EdgeInsetsDirectional _paddingOf(StratumTheme theme, WidgetSize step) {
    final (vertical, horizontal) = switch (_drawnStep(step)) {
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => (theme.space.xs3, theme.space.xs),
      WidgetSize.medium => (theme.space.xs4, theme.space.xs2),
      WidgetSize.small ||
      WidgetSize.tiny ||
      WidgetSize.extraTiny => (theme.space.xs4, theme.space.xs3),
    };
    return EdgeInsetsDirectional.symmetric(
      horizontal: horizontal,
      vertical: vertical,
    );
  }

  /// The corner radius of [step]: the theme's `radius.md` at large, `radius.sm`
  /// at medium, and `radius.xs` at small.
  static double _radiusOf(StratumTheme theme, WidgetSize step) =>
      switch (_drawnStep(step)) {
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => theme.radius.md,
        WidgetSize.medium => theme.radius.sm,
        WidgetSize.small ||
        WidgetSize.tiny ||
        WidgetSize.extraTiny => theme.radius.xs,
      };

  /// The label type of [step]: 14 px regular, 12 px at small.
  static StratumTextStyle _textOf(WidgetSize step) =>
      switch (_drawnStep(step)) {
        WidgetSize.small ||
        WidgetSize.tiny ||
        WidgetSize.extraTiny => StratumTextStyle.body.s12,
        WidgetSize.medium ||
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => StratumTextStyle.body.s14,
      };

  /// The label style of [step], as the link paints it.
  static TextStyle labelStyleOf(BuildContext context, WidgetSize step) =>
      _textOf(step).colorPrimary.build(context);

  /// The width of a link at [step] outside its label: the inset at both sides
  /// and, with an icon, the icon and, while a label draws, its gap.
  static double fixedWidthOf(
    StratumTheme theme, {
    required WidgetSize step,
    required StratumBreadcrumbMetrics metrics,
    required bool hasIcon,
    bool hasLabel = true,
  }) =>
      _paddingOf(theme, step).horizontal +
      (hasIcon ? metrics.icon + (hasLabel ? metrics.gap : 0) : 0);

  /// The step Figma draws for [step]; the undrawn sizes take the nearest.
  static WidgetSize _drawnStep(WidgetSize step) => switch (step) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => WidgetSize.small,
    WidgetSize.medium => WidgetSize.medium,
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => WidgetSize.large,
  };

  /// Whether the section is a link: a page other than the current one that
  /// has an action. Any other section is plain text, with no tap surface, no
  /// focus, no link flag, and no hover or press fill.
  bool get isLink => !isCurrent && onPressed != null;

  /// What a screen reader reads for the section, before any marker.
  String get _name => label ?? semanticLabel!;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final radius = BorderRadius.circular(_radiusOf(theme, step));
    final animation = itemFillAnimationOf(context);
    // The page shown is no control, so it is never held disabled.
    final held = isCurrent ? FullWidgetState.normal : state;
    final section = ContainerLayout(
      style: WidgetStyle(borderRadius: radius),
      interaction: isLink
          ? itemInteractionOf(
              state,
              onTap: onPressed,
            ).copyWith(mouseCursor: SystemMouseCursors.click)
          : null,
      semantics: isLink
          ? SemanticsProperties(link: true, label: _name)
          : held == FullWidgetState.disabled
          // A plain section reads disabled with no link flag, tap, or focus.
          ? const SemanticsProperties(enabled: false)
          : null,
      builder: (context, surface) {
        final style = styleOf(
          theme,
          step: step,
          metrics: metrics,
          height: height,
          state: itemFillStateOf(held, surface),
        );
        return ContainerLayout(
          style: style.copyWith(animationStyle: animation),
          child: itemAlignedInMinHeight(
            alignment: AlignmentDirectional.centerStart,
            // The link node and the current-page node read the full label;
            // their text adds no second one. A plain section is its text.
            child: ExcludeSemantics(
              excluding: isLink || isCurrent,
              child: _content(context, theme),
            ),
          ),
        );
      },
    );
    if (!isCurrent) {
      // An icon-only plain section has no text to read, so it names itself.
      if (isLink || label != null) return section;
      return Semantics(container: true, label: _name, child: section);
    }
    // The current page is plain text whose own node reads the label and the
    // marker, with no link flag and no action.
    return Semantics(
      container: true,
      label: '$_name, $currentPageMarker',
      child: section,
    );
  }

  Widget _content(BuildContext context, StratumTheme theme) {
    final icon = this.icon;
    final label = this.label;
    final foreground = isCurrent
        ? theme.color.transparent.p100Inverse
        : theme.color.text.defaults.primary;
    return RowLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: icon == null || label == null ? null : metrics.gap,
      children: [
        if (icon != null)
          ExcludeSemantics(
            child: ContainerLayout(
              style: WidgetStyle(width: metrics.icon, height: metrics.icon),
              child: IconTheme(
                data: IconThemeData(
                  size: metrics.icon,
                  color: theme.color.icon.defaults.primary,
                ),
                child: icon,
              ),
            ),
          ),
        if (label != null) _label(context, label, foreground),
      ],
    );
  }

  /// The label takes the width the link is given, up to its natural width, and
  /// ends in an ellipsis, with its full text in a tooltip, where it is
  /// narrower.
  Widget _label(BuildContext context, String label, Color foreground) =>
      Flexible(
        child: BreadcrumbLabel(
          label: label,
          style: _textOf(step).color(foreground).build(context),
        ),
      );
}
