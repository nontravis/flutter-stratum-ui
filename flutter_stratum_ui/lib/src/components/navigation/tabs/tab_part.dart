import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/indexed_stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_icon_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/navigation/item_tap_surface.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_close_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_outline_radius.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_trailing_flow.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs_indicator.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// One tab of a tab bar: its label, an optional badge and close glyph, and
/// the fill of its [state].
///
/// The selected fill, border, and underline come from the indicator around
/// the part; the part adds the hover and press fills over them.
/// Library-internal: the barrel never exports it; tests read it.
class TabPart extends StatelessWidget {
  const new({
    super.key,
    required this.label,
    required this.step,
    required this.tabsStyle,
    this.iconPosition = StratumTabIconPosition.start,
    this.direction = StratumTabsDirection.horizontal,
    required this.index,
    required this.count,
    required this.positionLabel,
    this.height,
    this.selected = false,
    this.focused = false,
    this.closable = false,
    this.showLabel = true,
    this.semanticsLabel,
    this.badge,
    this.icon,
    this.closeLabel = '',
    this.state = FullWidgetState.normal,
    this.onTap,
    this.onClose,
    required this.metrics,
  });

  /// The text of the tab.
  final String label;

  /// The size step whose text, padding, and radius the tab draws.
  final WidgetSize step;

  /// The style of the bar.
  final StratumTabsStyle tabsStyle;

  /// The lengths of [step], unless the bar overrides them.
  final StratumTabsMetrics metrics;

  /// Where the tab draws its icon: before the label or above it.
  final StratumTabIconPosition iconPosition;

  /// The axis of the bar: along a vertical bar an outline tab rounds its top
  /// or bottom corners, and a tab with its icon before the label takes the
  /// vertical look.
  final StratumTabsDirection direction;

  /// The place of the tab in the bar, from 0.
  final int index;

  /// The number of tabs in the bar.
  final int count;

  /// What a screen reader reads for the tab's place in the bar, after
  /// [label].
  final String positionLabel;

  /// The height in px that replaces `metrics.height`, from a custom height.
  final double? height;

  /// Whether the tab is the selected one.
  final bool selected;

  /// Whether the tab draws the focus ring, at the box the tab paints.
  final bool focused;

  /// Whether the tab draws a close glyph; ignored when the icon sits on top.
  final bool closable;

  /// Whether the tab draws [label]; false leaves the icon alone.
  final bool showLabel;

  /// What a screen reader reads in place of [label], or null to read
  /// [label].
  final String? semanticsLabel;

  /// The widget drawn after the label, or null for none; a counter or a
  /// badge, and ignored when the icon sits on top.
  final Widget? badge;

  /// The icon drawn before the label, sized to `metrics.icon`.
  final Widget? icon;

  /// The state the tab is held in; while it is `normal`, the pointer over
  /// the tab sets the fill, eased on the theme's `fast` level.
  final FullWidgetState state;

  /// Called when the user taps the tab; null leaves it with no tap surface of
  /// its own.
  final VoidCallback? onTap;

  /// Called when the user taps the close glyph; null leaves the glyph with no
  /// tap surface of its own.
  final VoidCallback? onClose;

  /// The screen-reader label of the close glyph.
  final String closeLabel;

  /// The style a bar of [direction] draws for [style]: [style] itself, except
  /// that a vertical bar has no underline and takes filled in its place.
  static StratumTabsStyle styleFor(
    StratumTabsDirection direction,
    StratumTabsStyle style,
  ) =>
      direction == StratumTabsDirection.vertical &&
          style == StratumTabsStyle.underline
      ? StratumTabsStyle.filled
      : style;

  /// Whether a bar of [direction] with its icons at [iconPosition] draws the
  /// vertical look of icons before the labels, which takes the padding of the
  /// vertical tab; every vertical bar is a column that its tabs fill.
  static bool drawsVerticalLook(
    StratumTabsDirection direction,
    StratumTabIconPosition iconPosition,
  ) =>
      direction == StratumTabsDirection.vertical &&
      iconPosition == StratumTabIconPosition.start;

  /// Whether a tab with its icon at [iconPosition] draws a badge and a close
  /// button; an icon-on-top tab draws neither.
  static bool takesBadgeAndClose(StratumTabIconPosition iconPosition) =>
      iconPosition != StratumTabIconPosition.top;

  /// The index the Delete key closes, or null when it closes nothing: the tab
  /// at [selected] closes only when it is closable and enabled, the bar has an
  /// `onClose` ([hasOnClose]), and the icons are not on top.
  static int? closeTargetOf(
    List<StratumTabItem> items,
    int selected,
    StratumTabIconPosition iconPosition, {
    required bool hasOnClose,
  }) {
    final item = items[selected];
    final closes =
        hasOnClose &&
        takesBadgeAndClose(iconPosition) &&
        item.closable &&
        !item.disabled;
    return closes ? selected : null;
  }

  /// The style of a tab at [step]: its box, padding, corners, and the fill of
  /// [state], plus the border of an unselected outline tab.
  static WidgetStyle styleOf(
    StratumTheme theme, {
    required StratumTabsStyle tabsStyle,
    required WidgetSize step,
    required StratumTabsMetrics metrics,
    required int index,
    required int count,
    StratumTabIconPosition iconPosition = StratumTabIconPosition.start,
    StratumTabsDirection direction = StratumTabsDirection.horizontal,
    double? height,
    bool selected = false,
    FullWidgetState state = FullWidgetState.normal,
  }) => WidgetStyle(
    minHeight:
        height ??
        (direction == StratumTabsDirection.vertical
            ? metrics.verticalTabHeight
            : null) ??
        metrics.height,
    minWidth: metrics.minWidth > 0 ? metrics.minWidth : null,
    padding: _paddingOf(
      theme,
      tabsStyle,
      step,
      iconPosition,
      verticalLook: drawsVerticalLook(direction, iconPosition),
    ),
    borderRadius: radiusOf(
      theme,
      tabsStyle: tabsStyle,
      step: step,
      index: index,
      count: count,
      direction: direction,
    ),
    border: tabsStyle == StratumTabsStyle.outline && !selected
        ? outsideBorder(theme.color.border.defaults.normal)
        : null,
    backgroundColor: _fillOf(theme, tabsStyle, selected, state),
  );

  /// A 1 px border of [color] drawn outside the tab's box, so two outline tabs
  /// a pixel apart share one line.
  static Border outsideBorder(Color color) =>
      Border.all(color: color, strokeAlign: BorderSide.strokeAlignOutside);

  /// The corners of the tab at [index] of [count] in a bar along
  /// [direction]: the style's radius on every corner, except an outline tab,
  /// which rounds only the outer corners of the strip.
  static BorderRadiusGeometry radiusOf(
    StratumTheme theme, {
    required StratumTabsStyle tabsStyle,
    required WidgetSize step,
    required int index,
    required int count,
    StratumTabsDirection direction = StratumTabsDirection.horizontal,
  }) {
    if (tabsStyle == StratumTabsStyle.underline) return BorderRadius.zero;
    final radius = Radius.circular(
      _drawnStep(step) == WidgetSize.small ? theme.radius.sm : theme.radius.md,
    );
    if (tabsStyle != StratumTabsStyle.outline) {
      return BorderRadiusDirectional.all(radius);
    }
    return outlineTabRadius(
      direction: direction,
      index: index,
      count: count,
      corner: radius,
    );
  }

  /// The label type of [step]: 16 px at large, 14 px at medium, 12 px at
  /// small; medium weight when [selected].
  static StratumTextStyle labelOf(WidgetSize step, {required bool selected}) {
    final text = switch (_drawnStep(step)) {
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => StratumTextStyle.body.s16,
      WidgetSize.medium => StratumTextStyle.body.s14,
      WidgetSize.small ||
      WidgetSize.tiny ||
      WidgetSize.extraTiny => StratumTextStyle.body.s12,
    };
    return selected ? text.medium : text;
  }

  /// The space before the close glyph: the theme's `space.4xs` for an
  /// underline tab at medium or large, else `metrics.closeGap`.
  double _closeGapOf(StratumTheme theme) =>
      tabsStyle == StratumTabsStyle.underline &&
          _drawnStep(step) != WidgetSize.small
      ? theme.space.xs4
      : metrics.closeGap;

  /// The inset of [step] in [tabsStyle] for tabs with their icon at
  /// [iconPosition], read from the theme's space tokens; the tabs of a
  /// [verticalLook] filled bar take a larger inset.
  static EdgeInsetsDirectional _paddingOf(
    StratumTheme theme,
    StratumTabsStyle tabsStyle,
    WidgetSize step,
    StratumTabIconPosition iconPosition, {
    bool verticalLook = false,
  }) {
    final space = theme.space;
    final drawn = _drawnStep(step);
    final large = drawn == WidgetSize.large;
    if (iconPosition == StratumTabIconPosition.top) {
      if (tabsStyle == StratumTabsStyle.underline) {
        return EdgeInsetsDirectional.only(
          start: space.xs4,
          end: space.xs4,
          top: space.xs3,
          bottom: large ? space.xs2 : space.xs3,
        );
      }
      return switch (drawn) {
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => EdgeInsetsDirectional.symmetric(
          vertical: space.xs,
          horizontal: space.md,
        ),
        WidgetSize.medium => EdgeInsetsDirectional.symmetric(
          vertical: space.xs2,
          horizontal: space.sm,
        ),
        WidgetSize.small ||
        WidgetSize.tiny ||
        WidgetSize.extraTiny => EdgeInsetsDirectional.all(space.xs2),
      };
    }
    final (vertical, horizontal) = switch (tabsStyle) {
      StratumTabsStyle.underline => (large ? space.sm : space.xs2, space.xs3),
      StratumTabsStyle.filled when verticalLook => switch (drawn) {
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => (space.sm, space.md),
        WidgetSize.medium => (space.xs, space.xs2),
        WidgetSize.small ||
        WidgetSize.tiny ||
        WidgetSize.extraTiny => (space.xs2, space.xs2),
      },
      StratumTabsStyle.filled =>
        large ? (space.xs2, space.md) : (space.xs4, space.xs2),
      _ => large ? (space.sm, space.md) : (space.xs2, space.xs),
    };
    return EdgeInsetsDirectional.symmetric(
      vertical: vertical,
      horizontal: horizontal,
    );
  }

  /// The space between the icon and the label: `space.2xs` before the label,
  /// and above it the step's gap of the style.
  double _iconGapOf(StratumTheme theme) {
    final space = theme.space;
    if (iconPosition != StratumTabIconPosition.top) return space.xs2;
    final drawn = _drawnStep(step);
    if (tabsStyle == StratumTabsStyle.underline) {
      return switch (drawn) {
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => space.xs5,
        WidgetSize.medium => space.zero,
        WidgetSize.small ||
        WidgetSize.tiny ||
        WidgetSize.extraTiny => space.xs4,
      };
    }
    return drawn == WidgetSize.small ? space.xs5 : space.zero;
  }

  /// The state fill over the indicator: hover or press light, and under it
  /// the tab fill of an outline tab that is not selected, unless disabled.
  static Color? _fillOf(
    StratumTheme theme,
    StratumTabsStyle tabsStyle,
    bool selected,
    FullWidgetState state,
  ) {
    final overlay = switch (state) {
      FullWidgetState.hovered => theme.color.state.hoverLight,
      FullWidgetState.pressed => theme.color.state.pressLight,
      _ => null,
    };
    final hasBase =
        tabsStyle == StratumTabsStyle.outline &&
        !selected &&
        state != FullWidgetState.disabled;
    if (!hasBase) return overlay;
    final base = theme.color.background.control.tab;
    return overlay == null ? base : Color.alphaBlend(overlay, base);
  }

  /// The color of the icon: the secondary icon color on an underline tab
  /// that is neither selected nor disabled, else the primary.
  static Color _iconColorOf(
    StratumTheme theme, {
    required StratumTabsStyle tabsStyle,
    required bool selected,
    required FullWidgetState state,
  }) {
    final dimmed =
        tabsStyle == StratumTabsStyle.underline &&
        !selected &&
        state != FullWidgetState.disabled;
    return dimmed
        ? theme.color.icon.defaults.secondary
        : theme.color.icon.defaults.primary;
  }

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

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final animation = itemFillAnimationOf(context);
    return ContainerLayout(
      style: WidgetStyle(
        borderRadius: radiusOf(
          theme,
          tabsStyle: tabsStyle,
          step: step,
          index: index,
          count: count,
          direction: direction,
        ),
      ),
      interaction: itemInteractionOf(
        state,
        onTap: onTap,
        canRequestFocus: false,
      ),
      // A tab reads as a tab only while the bar can select it: the platform
      // needs a tap action on every enabled tab, and a read-only bar has none.
      semantics: SemanticsProperties(
        role: onTap == null ? SemanticsRole.none : SemanticsRole.tab,
        label: '${semanticsLabel ?? label}, $positionLabel',
        selected: selected,
        enabled: state == FullWidgetState.disabled ? false : null,
      ),
      builder: (context, surface) {
        final fillState = itemFillStateOf(state, surface);
        final style = styleOf(
          theme,
          tabsStyle: tabsStyle,
          step: step,
          metrics: metrics,
          index: index,
          count: count,
          iconPosition: iconPosition,
          direction: direction,
          height: height,
          selected: selected,
          state: fillState,
        );
        return TabPainted(
          child: StratumFocusBorder(
            insideEdge: true,
            borderRadius: radiusOf(
              theme,
              tabsStyle: tabsStyle,
              step: step,
              index: index,
              count: count,
              direction: direction,
            ),
            state: focused ? FullWidgetState.focused : FullWidgetState.normal,
            child: _TabFace(
              tabsStyle: tabsStyle,
              selected: selected,
              style: style,
              animation: animation,
              child: itemAlignedInMinHeight(
                alignment: _contentAlignment,
                child: _content(context, theme, fillState),
              ),
            ),
          ),
        );
      },
    );
  }

  /// A vertical tab starts its content at the start edge, except with the
  /// icon on top, which stays centered; a horizontal tab hugs its content.
  AlignmentGeometry get _contentAlignment =>
      direction == StratumTabsDirection.vertical &&
          iconPosition != StratumTabIconPosition.top
      ? AlignmentDirectional.centerStart
      : AlignmentDirectional.center;

  Widget _content(
    BuildContext context,
    StratumTheme theme,
    FullWidgetState fillState,
  ) {
    final takesParts = takesBadgeAndClose(iconPosition);
    final badge = takesParts ? this.badge : null;
    final closable = takesParts && this.closable;
    final icon = this.icon;
    // Only a tab whose icon position is `start` takes an inset round its label.
    final inset =
        tabsStyle == StratumTabsStyle.underline ||
            iconPosition == StratumTabIconPosition.top
        ? null
        : theme.space.xs4;
    final vertical = direction == StratumTabsDirection.vertical;
    final disabled = fillState == FullWidgetState.disabled;
    final iconSlot = icon == null
        ? null
        : ExcludeSemantics(
            child: ContainerLayout(
              style: WidgetStyle(width: metrics.icon, height: metrics.icon),
              child: IconTheme(
                data: IconThemeData(
                  size: metrics.icon,
                  color: _iconColorOf(
                    theme,
                    tabsStyle: tabsStyle,
                    selected: selected,
                    state: fillState,
                  ),
                ),
                child: icon,
              ),
            ),
          );
    final closeButton = closable
        ? TabCloseButton(
            metrics: metrics,
            label: closeLabel,
            onTap: onClose,
            state: disabled ? FullWidgetState.disabled : FullWidgetState.normal,
          )
        : null;
    if (vertical && (badge != null || closeButton != null)) {
      return _flowContent(
        context,
        theme,
        inset: inset ?? 0,
        disabled: disabled,
        iconSlot: iconSlot,
        badge: badge,
        closeButton: closeButton,
      );
    }
    Widget inRow(Widget child) => vertical ? Flexible(child: child) : child;
    return RowLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: closable ? _closeGapOf(theme) : null,
      children: [
        inRow(
          ContainerLayout(
            style: WidgetStyle(
              padding: inset == null
                  ? null
                  : EdgeInsetsDirectional.symmetric(horizontal: inset),
              opacity: disabled ? 0.5 : null,
            ),
            child: _face(
              gap: icon == null && badge == null ? null : _iconGapOf(theme),
              children: [
                ?iconSlot,
                if (showLabel) _labelOf(context, theme),
                ?badge,
              ],
            ),
          ),
        ),
        ?closeButton,
      ],
    );
  }

  /// The content of a vertical tab with a badge or a close button: the icon
  /// and label, and the badge and close button beside them while they fit
  /// beside the label's narrowest wrap, else under them, centered.
  Widget _flowContent(
    BuildContext context,
    StratumTheme theme, {
    required double inset,
    required bool disabled,
    required Widget? iconSlot,
    required Widget? badge,
    required Widget? closeButton,
  }) {
    final dimmed = WidgetStyle(opacity: disabled ? 0.5 : null);
    final afterBadge = inset + _closeGapOf(theme);
    return TabTrailingFlow(
      gap: badge == null ? afterBadge : _iconGapOf(theme),
      besideEndInset: closeButton == null ? inset : 0,
      stackedEndInset: inset,
      lead: ContainerLayout(
        style: dimmed.copyWith(
          padding: EdgeInsetsDirectional.only(start: inset),
        ),
        child: _face(
          gap: iconSlot == null ? null : _iconGapOf(theme),
          children: [?iconSlot, if (showLabel) _labelOf(context, theme)],
        ),
      ),
      trail: RowLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        gap: afterBadge,
        children: [
          // The badge gives way before the close button does, so the trail
          // never outgrows the column.
          if (badge != null)
            Flexible(
              child: ContainerLayout(style: dimmed, child: badge),
            ),
          ?closeButton,
        ],
      ),
    );
  }

  /// The label, silent to a screen reader; in a vertical bar with the icon
  /// before it the label wraps within the row, and with the icon above it the
  /// label wraps within the column, centered.
  ///
  /// It takes the room of its selected text, selected or not, so a selection
  /// moves no tab: that text lies unshown behind the drawn one.
  Widget _labelOf(BuildContext context, StratumTheme theme) {
    final above = iconPosition == StratumTabIconPosition.top;
    Widget textOf({required bool selected}) => Text(
      label,
      textAlign: above ? TextAlign.center : null,
      style: labelOf(
        step,
        selected: selected,
      ).color(theme.color.text.defaults.primary).build(context),
    );
    final text = ExcludeSemantics(
      child: IndexedStackLayout(
        alignment: above
            ? AlignmentDirectional.topCenter
            : AlignmentDirectional.centerStart,
        children: [
          textOf(selected: selected),
          SelectionContainer.disabled(child: textOf(selected: true)),
        ],
      ),
    );
    final wraps = direction == StratumTabsDirection.vertical && !above;
    return wraps ? Flexible(child: text) : text;
  }

  /// The icon, label, and badge, in a row, or in a column when the icon sits
  /// on top.
  Widget _face({required double? gap, required List<Widget> children}) =>
      iconPosition == StratumTabIconPosition.top
      ? ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: gap,
          children: children,
        )
      : RowLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: gap,
          children: children,
        );
}

/// The painted box of a tab, which eases each change of [style] on
/// [animation], except a change of [selected] in an outline bar.
class _TabFace extends StatefulWidget {
  const new({
    required this.tabsStyle,
    required this.selected,
    required this.style,
    required this.animation,
    required this.child,
  });

  final StratumTabsStyle tabsStyle;
  final bool selected;
  final WidgetStyle style;
  final AnimationStyle animation;
  final Widget child;

  @override
  State<_TabFace> createState() => _TabFaceState();
}

class _TabFaceState extends State<_TabFace> {
  bool _isAtOnce = false;

  @override
  void didUpdateWidget(_TabFace oldWidget) {
    super.didUpdateWidget(oldWidget);
    // An outline tab's own fill and border mark the selection, as its mark
    // under the tabs jumps.
    _isAtOnce =
        widget.tabsStyle == StratumTabsStyle.outline &&
        oldWidget.selected != widget.selected;
  }

  @override
  Widget build(BuildContext context) => ContainerLayout(
    style: _isAtOnce
        ? widget.style
        : widget.style.copyWith(animationStyle: widget.animation),
    child: widget.child,
  );
}
