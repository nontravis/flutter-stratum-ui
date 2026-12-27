import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_expand_button_mode.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_view_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_host_focus.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart';
import 'package:flutter_stratum_ui/src/components/navigation/item_tap_surface.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_expand_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_level_space.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/stratum_text.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// One row of a tree view: the level space, then one top-aligned flow of the
/// start slot, the label with its bottom caption, and a trailing caption.
///
/// The start slot holds the chevron, the icon, or both stacked, one shown at a
/// time; a button that always shows has the icon in a column of its own after
/// the slot.
///
/// Library-internal: the barrel never exports it; tests read it.
class TreeViewRow extends StatelessWidget {
  const new({
    super.key,
    required this.label,
    required this.depth,
    required this.step,
    required this.height,
    this.levelCap = double.infinity,
    this.showGuideLines = false,
    this.expandable = false,
    this.expanded = false,
    this.selected = false,
    this.focused = false,
    this.showsRing = true,
    this.inList = false,
    this.loadingLabel,
    this.levelLabel,
    this.positionLabel,
    this.stateLabel,
    this.icon,
    this.trailingCaption,
    this.bottomCaption,
    required this.showExpandButton,
    required this.treeHasIcon,
    this.state = FullWidgetState.normal,
    this.loading = false,
    this.onTap,
    this.onExpandTap,
    required this.metrics,
  });

  /// The text of the row.
  final String label;

  /// How many levels the row sits below the top of the tree.
  final int depth;

  /// The size step whose text, padding, gap, and radius the row draws.
  final WidgetSize step;

  /// The lengths of [step], unless the tree overrides them.
  final StratumTreeViewMetrics metrics;

  /// The mode the tree resolved for this platform, never the raw option.
  final StratumTreeExpandButtonMode showExpandButton;

  /// Whether any row of the tree has an icon, so the slots of all rows are
  /// wide enough for one.
  final bool treeHasIcon;

  /// The height in px the row draws at.
  final double height;

  /// The widest the level space grows, the same for every row of a tree; see
  /// [levelCapOf].
  final double levelCap;

  /// Whether a guide line paints in each level of the level space.
  final bool showGuideLines;

  /// Whether the row can open, by the chevron in its start slot.
  final bool expandable;

  /// Whether the row is open.
  final bool expanded;

  /// Whether the row is the selected one.
  final bool selected;

  /// Whether the row is the one the keyboard tracks while the tree holds
  /// focus; a screen reader reads it focused, and it draws the focus ring
  /// while [showsRing] holds.
  final bool focused;

  /// Whether a focused row draws its ring; false after a pointer press.
  final bool showsRing;

  /// Whether the row shows a spinner at its end.
  final bool loading;

  /// Whether the row sits directly in a semantics list and reads as one of
  /// its items.
  final bool inList;

  /// What a screen reader reads for a [loading] row besides [label].
  final String? loadingLabel;

  /// What a screen reader reads for the row's level, after the captions.
  final String? levelLabel;

  /// What a screen reader reads for the row's place among its siblings.
  final String? positionLabel;

  /// What a screen reader reads for an [expandable] row's open state.
  final String? stateLabel;

  /// Called when the user taps the row; null leaves the row with no tap
  /// surface of its own.
  final VoidCallback? onTap;

  /// Called when the user taps the chevron, or asks a screen reader to open
  /// or close the row; null leaves the chevron with no tap surface of its
  /// own and the row with no open or close action.
  final VoidCallback? onExpandTap;

  /// The state the row is held in; while it is `normal`, the pointer over
  /// the row sets the fill, eased on the theme's `fast` level.
  final FullWidgetState state;

  /// The icon drawn before [label], sized to `metrics.icon`.
  final Widget? icon;

  /// The caption at the end of the row.
  final String? trailingCaption;

  /// The caption under [label].
  final String? bottomCaption;

  /// The gap between the flow's children at small, where the design binds
  /// no token.
  static const _smallContentGap = 6.0;

  /// The opacity of a disabled row, icon and text together.
  static const _disabledOpacity = 0.4;

  /// The style of a row at [step]: its height, radius, the fill of [state]
  /// over the selected fill, and the dim of a disabled row.
  static WidgetStyle styleOf(
    StratumTheme theme, {
    required WidgetSize step,
    required double height,
    bool selected = false,
    FullWidgetState state = FullWidgetState.normal,
  }) => WidgetStyle(
    height: height,
    borderRadius: BorderRadius.circular(_radiusOf(theme, step)),
    opacity: state == FullWidgetState.disabled ? _disabledOpacity : null,
    backgroundColor: _fillOf(theme, selected: selected, state: state),
  );

  static Color? _fillOf(
    StratumTheme theme, {
    required bool selected,
    required FullWidgetState state,
  }) {
    final hover = theme.color.state.hoverLight;
    final press = theme.color.state.pressLight;
    return switch (state) {
      FullWidgetState.hovered when selected => Color.alphaBlend(hover, press),
      FullWidgetState.hovered => hover,
      FullWidgetState.pressed when selected => Color.alphaBlend(press, press),
      FullWidgetState.pressed => press,
      _ => selected ? press : null,
    };
  }

  /// The corner radius of [step]: the theme's `radius.md` at large and
  /// medium, `radius.sm` at small.
  static double _radiusOf(StratumTheme theme, WidgetSize step) =>
      switch (_drawnStep(step)) {
        WidgetSize.small ||
        WidgetSize.tiny ||
        WidgetSize.extraTiny => theme.radius.sm,
        WidgetSize.medium ||
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => theme.radius.md,
      };

  /// The label type of [step]: 16 px regular at large, 14 px at medium, 12 px
  /// at small.
  static StratumTextStyle _labelOf(WidgetSize step) =>
      switch (_drawnStep(step)) {
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => StratumTextStyle.body.s16,
        WidgetSize.medium => StratumTextStyle.body.s14,
        WidgetSize.small ||
        WidgetSize.tiny ||
        WidgetSize.extraTiny => StratumTextStyle.body.s12,
      };

  /// The trailing caption type of [step]: 14 px table at large and medium,
  /// 12 px at small.
  static StratumTextStyle _trailingOf(WidgetSize step) =>
      switch (_drawnStep(step)) {
        WidgetSize.small ||
        WidgetSize.tiny ||
        WidgetSize.extraTiny => StratumTextStyle.table.s12,
        WidgetSize.medium ||
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => StratumTextStyle.table.s14,
      };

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

  /// The content's padding above and below: the theme's `space.sm` at large,
  /// `space.2xs` at medium and small.
  static double _contentPaddingOf(StratumTheme theme, WidgetSize step) =>
      switch (_drawnStep(step)) {
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => theme.space.sm,
        WidgetSize.small ||
        WidgetSize.medium ||
        WidgetSize.tiny ||
        WidgetSize.extraTiny => theme.space.xs2,
      };

  /// The inset at the end of the row: `space.sm` at large, `space.2xs` at
  /// medium, `space.3xs` at small.
  static double _endInsetOf(StratumTheme theme, WidgetSize step) =>
      switch (_drawnStep(step)) {
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => theme.space.sm,
        WidgetSize.medium => theme.space.xs2,
        WidgetSize.small ||
        WidgetSize.tiny ||
        WidgetSize.extraTiny => theme.space.xs3,
      };

  /// The gap between the flow's children: `space.2xs` at large and medium, a
  /// constant at small.
  static double _gapOf(StratumTheme theme, WidgetSize step) =>
      switch (_drawnStep(step)) {
        WidgetSize.small ||
        WidgetSize.tiny ||
        WidgetSize.extraTiny => _smallContentGap,
        WidgetSize.medium ||
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => theme.space.xs2,
      };

  /// The extent a row at [step] takes: [height], or its content when that is
  /// taller, which is twice the content padding plus the label line, never
  /// shorter than the chevron slot, and, with [hasBottomCaption], the caption
  /// line. Both lines grow with the ambient text scale.
  static double extentOf(
    BuildContext context, {
    required WidgetSize step,
    required StratumTreeViewMetrics metrics,
    required double height,
    required bool hasBottomCaption,
  }) {
    final theme = StratumTheme.of(context);
    final label = math.max(
      metrics.chevronSlotSize.height,
      _lineOf(context, _labelOf(step)),
    );
    final caption = hasBottomCaption
        ? _lineOf(context, StratumTextStyle.body.s12)
        : 0.0;
    return math.max(
      height,
      2 * _contentPaddingOf(theme, step) + label + caption,
    );
  }

  /// The line height of [text] under the ambient text scale.
  static double _lineOf(BuildContext context, StratumTextStyle text) {
    final style = text.colorPrimary.build(context);
    return MediaQuery.textScalerOf(context).scale(style.fontSize!) *
        (style.height ?? 1);
  }

  /// The characters of reference text a row keeps in view before its level
  /// space stops growing.
  static const _levelCapReference = 'mmm';

  /// The width of the start slot, one for every row of a tree, so that labels
  /// of one level align.
  static double slotWidthOf(
    StratumTreeViewMetrics metrics, {
    required StratumTreeExpandButtonMode showExpandButton,
    required bool treeHasIcon,
  }) => showExpandButton == StratumTreeExpandButtonMode.onHover && treeHasIcon
      ? math.max(metrics.chevronSlotSize.width, metrics.icon)
      : metrics.chevronSlotSize.width;

  /// Resolves under [context] all that [levelCapOf] reads, for a tree
  /// [rowWidth] wide.
  static TreeLevelCapInputs levelCapInputsOf(
    BuildContext context, {
    required WidgetSize step,
    required StratumTreeViewMetrics metrics,
    required double rowWidth,
    required bool hasIcon,
    required StratumTreeExpandButtonMode showExpandButton,
    Set<String> trailingCaptions = const {},
  }) {
    final theme = StratumTheme.of(context);
    return TreeLevelCapInputs(
      metrics: metrics,
      rowWidth: rowWidth,
      gap: _gapOf(theme, step),
      endInset: _endInsetOf(theme, step),
      labelStyle: _labelOf(step).colorPrimary.build(context),
      captionStyle: _trailingOf(step).colorPrimary.build(context),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
      hasIcon: hasIcon,
      showExpandButton: showExpandButton,
      trailingCaptions: trailingCaptions,
    );
  }

  /// The widest a row's level space may grow, one for every row of a tree:
  /// what is left of the row width once the start slot, the icon column when
  /// there are icons and the button always shows, the spinner, the widest
  /// trailing caption measured in the caption style, the gaps, the end inset,
  /// and three reference characters are taken out, snapped down to a level
  /// boundary, never below the base. Unbounded when the row width is.
  static double levelCapOf(TreeLevelCapInputs inputs) {
    final TreeLevelCapInputs(
      :metrics,
      :rowWidth,
      :gap,
      :hasIcon,
      :showExpandButton,
      :trailingCaptions,
    ) = inputs;
    if (!rowWidth.isFinite) return double.infinity;
    double widthOf(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: inputs.textDirection,
        textScaler: inputs.textScaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final widest = trailingCaptions
        .map((caption) => widthOf(caption, inputs.captionStyle))
        .fold(0.0, math.max);
    final trailingPart = trailingCaptions.isEmpty ? 0.0 : gap + widest;
    final hasIconColumn =
        hasIcon && showExpandButton == StratumTreeExpandButtonMode.always;
    final parts =
        slotWidthOf(
          metrics,
          showExpandButton: showExpandButton,
          treeHasIcon: hasIcon,
        ) +
        (hasIconColumn ? gap + metrics.icon : 0) +
        gap +
        widthOf(_levelCapReference, inputs.labelStyle) +
        gap +
        metrics.spinner +
        trailingPart +
        inputs.endInset;
    final levels =
        ((rowWidth - parts - metrics.levelSpaceBase) / metrics.levelSpaceStep)
            .floor();
    return metrics.levelSpaceBase +
        math.max(0, levels) * metrics.levelSpaceStep;
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final animation = itemFillAnimationOf(context);
    final radius = BorderRadius.circular(_radiusOf(theme, step));
    return CloseHitRedirect(
      child: StackLayout(
        clipBehavior: Clip.none,
        children: [
          // The surface paints at the row's own height and sits centered in
          // the footprint the tap size pads the row to.
          Align(child: _surface(context, theme, animation, radius)),
          // Guide lines span the footprint, so the lines of two rows join.
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            child: IgnorePointer(
              child: TreeLevelSpace(
                depth: depth,
                base: metrics.levelSpaceBase,
                step: metrics.levelSpaceStep,
                guideOffset: _slotWidth / 2,
                maxWidth: levelCap,
                showGuideLines: showGuideLines,
              ),
            ),
          ),
        ],
      ),
    );
  }

  double get _slotWidth => slotWidthOf(
    metrics,
    showExpandButton: showExpandButton,
    treeHasIcon: treeHasIcon,
  );

  /// What a screen reader reads: the text, the captions, the level, the
  /// position, the open state, then the loading label.
  String get _announcement => [
    label,
    trailingCaption,
    bottomCaption,
    levelLabel,
    positionLabel,
    if (expandable) stateLabel,
    if (loading) loadingLabel,
  ].nonNulls.join(', ');

  SemanticsProperties get _semantics {
    final toggle = expandable && state != FullWidgetState.disabled
        ? onExpandTap
        : null;
    return SemanticsProperties(
      label: _announcement,
      role: inList ? SemanticsRole.listItem : null,
      selected: selected ? true : null,
      focused: focused ? true : null,
      onExpand: expanded ? null : toggle,
      onCollapse: expanded ? toggle : null,
    );
  }

  Widget _surface(
    BuildContext context,
    StratumTheme theme,
    AnimationStyle animation,
    BorderRadius radius,
  ) {
    return ContainerLayout(
      style: WidgetStyle(borderRadius: radius),
      interaction: itemInteractionOf(
        state,
        onTap: onTap,
        canRequestFocus: false,
      ),
      semantics: _semantics,
      builder: (context, surface) {
        final fillState = itemFillStateOf(state, surface);
        final style = styleOf(
          theme,
          step: step,
          height: height,
          selected: selected,
          state: fillState,
        );
        // Held tight, so a change of height lands at once and does not
        // animate through a height that is too short for the content.
        return SizedBox(
          height: height,
          child: StratumFocusBorder(
            state: focused && showsRing
                ? FullWidgetState.focused
                : FullWidgetState.normal,
            insideEdge: true,
            borderRadius: radius,
            child: ContainerLayout(
              style: style.copyWith(animationStyle: animation),
              // The row's node reads the whole announcement; the parts add
              // none.
              child: ExcludeSemantics(
                child: _content(context, theme, fillState),
              ),
            ),
          ),
        );
      },
    );
  }

  /// How far down the chevron's hit area moves to stay inside the row's
  /// footprint: the amount by which it would start above the row's top, or
  /// less, negative, the amount by which it would end below the row's bottom.
  double _spillShiftOf(BuildContext context, StratumTheme theme) {
    final minimum = TapTargetSize.currentMinimum.height;
    final footprint = math.max(height, minimum);
    final slot = metrics.chevronSlotSize.height;
    final content = extentOf(
      context,
      step: step,
      metrics: metrics,
      height: 0,
      hasBottomCaption: bottomCaption != null,
    );
    final center =
        (footprint - height) / 2 +
        (height - content) / 2 +
        _contentPaddingOf(theme, step) +
        slot / 2;
    final reach = math.max(TreeExpandButton.boxSideOf(metrics), minimum) / 2;
    if (center - reach < 0) return reach - center;
    if (center + reach > footprint) return footprint - center - reach;
    return 0;
  }

  Widget _iconBox(StratumTheme theme, Widget icon) => IconTheme(
    data: IconThemeData(
      size: metrics.icon,
      color: theme.color.icon.defaults.primary,
    ),
    child: icon,
  );

  Widget _expandButton(
    StratumTheme theme,
    TreeExpandButtonStyle style,
    double spillShift, [
    ValueChanged<bool>? onPressChanged,
  ]) => TreeExpandButton(
    expanded: expanded,
    metrics: metrics,
    style: style,
    disabled: state == FullWidgetState.disabled,
    onTap: onExpandTap,
    onPressChanged: onPressChanged,
    spillShift: spillShift,
  );

  /// What the start slot holds. A disabled row with an icon never trades it for
  /// a button that would do nothing.
  Widget? _slotContent(
    BuildContext context,
    StratumTheme theme,
    FullWidgetState fillState,
  ) {
    final icon = this.icon;
    if (showExpandButton == StratumTreeExpandButtonMode.always ||
        icon == null) {
      if (!expandable) return null;
      return _expandButton(
        theme,
        TreeExpandButtonStyle.ghost,
        _spillShiftOf(context, theme),
      );
    }
    Widget Function(ValueChanged<bool> onPressChanged)? button;
    if (expandable && state != FullWidgetState.disabled) {
      final spillShift = _spillShiftOf(context, theme);
      button = (onPressChanged) => _expandButton(
        theme,
        TreeExpandButtonStyle.shaded,
        spillShift,
        onPressChanged,
      );
    }
    return _IconSlot(
      icon: TreeRowSlot(
        width: metrics.icon,
        height: metrics.chevronSlotSize.height,
        child: _iconBox(theme, icon),
      ),
      isRowActive:
          fillState == FullWidgetState.hovered ||
          fillState == FullWidgetState.pressed ||
          (focused && showsRing),
      button: button,
    );
  }

  Widget _content(
    BuildContext context,
    StratumTheme theme,
    FullWidgetState fillState,
  ) {
    final padding = _contentPaddingOf(theme, step);
    final gap = _gapOf(theme, step);
    final slot = metrics.chevronSlotSize;
    final slotWidth = _slotWidth;
    final columnIcon = showExpandButton == StratumTreeExpandButtonMode.always
        ? icon
        : null;
    final trailing = trailingCaption;
    final bottom = bottomCaption;
    final secondary = theme.color.text.defaults.secondary;
    final iconWidth = columnIcon == null ? 0.0 : metrics.icon;
    final spinnerWidth = loading ? metrics.spinner : 0.0;
    final childCount =
        2 +
        (columnIcon == null ? 0 : 1) +
        (trailing == null ? 0 : 1) +
        (loading ? 1 : 0);
    return RowLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContainerLayout(
          style: WidgetStyle(
            width: TreeLevelSpace.widthAt(
              depth,
              base: metrics.levelSpaceBase,
              step: metrics.levelSpaceStep,
              maxWidth: levelCap,
            ),
          ),
        ),
        Expanded(
          child: ContainerLayout(
            style: WidgetStyle(
              padding: EdgeInsetsDirectional.only(
                top: padding,
                bottom: padding,
                end: _endInsetOf(theme, step),
              ),
              alignment: AlignmentDirectional.centerStart,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => RowLayout(
                crossAxisAlignment: CrossAxisAlignment.start,
                gap: gap,
                children: [
                  TreeRowSlot(
                    width: slotWidth,
                    height: slot.height,
                    child: _slotContent(context, theme, fillState),
                  ),
                  if (columnIcon != null)
                    TreeRowSlot(
                      width: metrics.icon,
                      height: slot.height,
                      child: _iconBox(theme, columnIcon),
                    ),
                  Expanded(
                    // The tree is one Tab stop, so the row, not a tap surface,
                    // tells its cut texts it holds keyboard focus; the first
                    // cut one opens.
                    child: TooltipHostFocus(
                      hasKeyboardFocus: focused && showsRing,
                      child: ColumnLayout(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StratumText(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            tooltipOnOverflow: true,
                            style: _labelOf(step)
                                .color(theme.color.text.defaults.primary)
                                .build(context),
                          ),
                          if (bottom != null)
                            StratumText(
                              bottom,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              tooltipOnOverflow: true,
                              style: StratumTextStyle.body.s12
                                  .color(secondary)
                                  .build(context),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (trailing != null)
                    // The label shrinks to nothing before the caption
                    // loses width.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: math.max(
                          0,
                          constraints.maxWidth -
                              slotWidth -
                              iconWidth -
                              spinnerWidth -
                              gap * (childCount - 1),
                        ),
                      ),
                      child: TreeRowSlot(
                        height: slot.height,
                        grows: true,
                        child: Text(
                          trailing,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _trailingOf(step)
                              .color(secondary)
                              .build(context),
                        ),
                      ),
                    ),
                  if (loading)
                    TreeRowSlot(
                      width: metrics.spinner,
                      height: slot.height,
                      // The row's own label carries the loading state; the
                      // standalone spinner would announce itself again each
                      // time a lazy row scrolls back in.
                      child: StratumSpinnerIndeterminate(
                        customSize: metrics.spinner,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The start slot of a row with an icon: the icon and, on a row that can
/// open, its button on one center, cross-faded.
///
/// Both stay mounted and the faded button still takes a tap, so a touch
/// pointer, which never hovers, opens the row on its first press.
class _IconSlot extends StatefulWidget {
  const new({
    required this.icon,
    required this.isRowActive,
    required this.button,
  });

  final Widget icon;

  /// Whether the row is hovered, pressed, or shows its focus ring.
  final bool isRowActive;

  /// Builds the button, or null for a row that has none. A press on the button
  /// never presses the row, so the button reports its own.
  final Widget Function(ValueChanged<bool> onPressChanged)? button;

  @override
  State<_IconSlot> createState() => _IconSlotState();
}

class _IconSlotState extends State<_IconSlot> {
  bool _isButtonPressed = false;

  @override
  void didUpdateWidget(_IconSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A button removed under a finger never reports the release.
    if (widget.button == null) _isButtonPressed = false;
  }

  void _onPressChanged(bool isPressed) {
    if (mounted) setState(() => _isButtonPressed = isPressed);
  }

  @override
  Widget build(BuildContext context) {
    final button = widget.button;
    final showsButton =
        button != null && (widget.isRowActive || _isButtonPressed);
    final fill = itemFillAnimationOf(context);
    final duration = context.reducesMotion
        ? Duration.zero
        : fill.duration ?? Duration.zero;
    Widget fade(Widget child, {required bool isShown}) => AnimatedOpacity(
      opacity: isShown ? 1 : 0,
      duration: duration,
      curve: fill.curve!,
      child: child,
    );
    return StackLayout(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        fade(widget.icon, isShown: !showsButton),
        if (button != null) fade(button(_onPressChanged), isShown: showsButton),
      ],
    );
  }
}

/// A box of one content line of a tree row that centers its [child]; with no
/// [width] it hugs the child.
///
/// Library-internal: the barrel never exports it; tests read it.
class TreeRowSlot extends StatelessWidget {
  const new({
    super.key,
    this.width,
    required this.height,
    this.grows = false,
    this.child,
  });

  /// The width in px, or null to hug [child].
  final double? width;

  /// The height in px.
  final double height;

  /// Whether [height] is a minimum that scaled text may outgrow, rather than
  /// a fixed box for an icon or chevron.
  final bool grows;

  /// The content, centered in the slot.
  final Widget? child;

  @override
  Widget build(BuildContext context) => ContainerLayout(
    style: WidgetStyle(
      width: width,
      height: grows ? null : height,
      minHeight: grows ? height : null,
      alignment: grows ? null : Alignment.center,
    ),
    child: grows ? Align(heightFactor: 1, widthFactor: 1, child: child) : child,
  );
}

/// All the level cap of a tree depends on, resolved; two equal inputs give
/// one cap.
@immutable
class TreeLevelCapInputs {
  const new({
    required this.metrics,
    required this.rowWidth,
    required this.gap,
    required this.endInset,
    required this.labelStyle,
    required this.captionStyle,
    required this.textScaler,
    required this.textDirection,
    required this.hasIcon,
    required this.showExpandButton,
    required this.trailingCaptions,
  });

  final StratumTreeViewMetrics metrics;
  final double rowWidth;
  final double gap;
  final double endInset;
  final TextStyle labelStyle;
  final TextStyle captionStyle;
  final TextScaler textScaler;
  final TextDirection textDirection;
  final bool hasIcon;
  final StratumTreeExpandButtonMode showExpandButton;
  final Set<String> trailingCaptions;

  @override
  bool operator ==(Object other) =>
      other is TreeLevelCapInputs &&
      other.metrics == metrics &&
      other.rowWidth == rowWidth &&
      other.gap == gap &&
      other.endInset == endInset &&
      other.labelStyle == labelStyle &&
      other.captionStyle == captionStyle &&
      other.textScaler == textScaler &&
      other.textDirection == textDirection &&
      other.hasIcon == hasIcon &&
      other.showExpandButton == showExpandButton &&
      setEquals(other.trailingCaptions, trailingCaptions);

  @override
  int get hashCode => Object.hash(
    metrics,
    rowWidth,
    gap,
    endInset,
    labelStyle,
    captionStyle,
    textScaler,
    textDirection,
    hasIcon,
    showExpandButton,
  );
}
