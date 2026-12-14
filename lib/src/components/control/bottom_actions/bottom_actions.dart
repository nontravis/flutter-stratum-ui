/// @docImport 'package:flutter_stratum_ui/src/components/control/button/button.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart'
    show StratumBoxSize;
import 'package:flutter_stratum_ui/src/components/common/button_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions_run.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

const double _leastWidth = 100;
const double _maxVerticalWidth = 400;

/// The button sizes a bar can push down, ascending.
const List<WidgetSize> _buttonSteps = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
];

enum _Role { negative, tertiary, secondary, primary }

const List<_Role> _forwardOrder = [
  _Role.negative,
  _Role.tertiary,
  _Role.secondary,
  _Role.primary,
];
const List<_Role> _reversedOrder = [
  _Role.primary,
  _Role.secondary,
  _Role.tertiary,
  _Role.negative,
];

class _Action {
  const new(this.role, this.widget);

  final _Role role;
  final Widget widget;

  /// Whether the action shares the row width its row leaves.
  bool get fills => role == _Role.secondary || role == _Role.primary;
}

/// Anchors the main and supporting actions of a flow step at the bottom of a
/// screen or sheet.
///
/// Draws the Figma BottomActions: one to four action widgets, each a button
/// the Developer builds with its own style, in a bar as wide as its parent
/// and as tall as its content. The bar takes the buttons as widgets and
/// builds none, so each keeps its own look, states, and motion; it draws no
/// background, border, shadow, or blur of its own. It pads its content on
/// start, end, and bottom by the theme's page space and on top by 0.
///
/// [size] picks the gaps between the actions and, when set, the size of every
/// [StratumButton] that sets none of its own. A null [size] draws the gaps of
/// `large` and leaves each button to its own size. A [customHeight] takes the
/// place of [size] with the largest button size whose height fits it, and a
/// [customWidth] sets the width of the bar, its padding included, in place of
/// its parent's.
///
/// [position] picks the layout. A `horizontal` bar orders the actions
/// negative, tertiary, secondary, primary from the leading edge; the
/// secondary and primary actions share the width the others leave, the others
/// hug their content, none is narrower than 100 px, and actions that do not
/// fit one row wrap onto the next. Actions on a row sit the theme's `space.md`
/// apart and wrapped rows `space.sm` apart at the sizes `huge` and `large`,
/// `space.sm` and `space.xs2` apart at `medium` and `small`. A `vertical` bar
/// stacks them in the same order from the top, `space.sm` apart at every size,
/// in a column at most 400 px wide centred in the bar. A `slot` bar shows
/// [slot] at the full inner width and ignores the role props. [reverse] flips
/// the order.
///
/// A role prop that is null leaves its action out and takes no space. Each
/// action must answer intrinsic width queries, as a button does; a
/// `LayoutBuilder` cannot, and a debug build asserts.
///
/// ## Use when
///
/// - A screen or bottom sheet has one to four actions that commit, cancel, or
///   branch the current step
///
/// ## Don't use when
///
/// - The actions belong in the top bar
/// - A single action can sit inline with the content; use [StratumButton]
///   instead
///
/// ## Accessibility
///
/// - Adds no screen-reader node of its own while enabled; each action reads as
///   its own button, in the order it shows on screen
/// - Tab moves through the actions in that on-screen order; a horizontal bar
///   mirrors under right-to-left text and a vertical bar does not
/// - Wraps the actions onto further rows at large text sizes, so no label is
///   cut off
/// - While [disabled], fades the content, refuses input to every action, and
///   reads as one disabled node above them
/// - Shows each action's own target size, contrast, and motion
class StratumBottomActions extends StratumStatelessWidget {
  const new({
    super.key,
    this.primaryButton,
    this.secondaryButton,
    this.tertiaryButton,
    this.negativeButton,
    this.slot,
    this.position = StratumBottomActionsPosition.horizontal,
    this.reverse = false,
    this.safeArea = false,
    super.windowSize,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    super.themeMode,
    this.customStyle,
  });

  /// The main action, shown by a `horizontal` or `vertical` bar; null leaves
  /// it out. Place a filled brand button here.
  final Widget? primaryButton;

  /// The supporting action, shown by a `horizontal` or `vertical` bar; null
  /// leaves it out.
  final Widget? secondaryButton;

  /// The least prominent action, shown by a `horizontal` or `vertical` bar;
  /// null leaves it out.
  final Widget? tertiaryButton;

  /// The destructive action, shown by a `horizontal` or `vertical` bar; null
  /// leaves it out. Keep it out of the primary action's place.
  final Widget? negativeButton;

  /// The content of a `slot` bar, at the full inner width; a `horizontal` or
  /// `vertical` bar ignores it.
  final Widget? slot;

  /// Where the bar places its actions; changing it rebuilds the actions, so
  /// their state starts fresh.
  final StratumBottomActionsPosition position;

  /// Whether the bar flips its actions' order, as Figma's reverse does.
  final bool reverse;

  /// Whether the bar adds the device's bottom system inset below its bottom
  /// padding, such as a home indicator; a page footer that already took the
  /// inset leaves nothing to add.
  final bool safeArea;

  /// Replaces, for this bar only, the padding, the gaps, and the vertical
  /// column's greatest width; an unset field keeps the theme's value.
  final StratumBottomActionsStyle? customStyle;

  /// Large when [size] is null, whatever the theme's default size.
  @override
  WidgetSize resolveDefaultSize(BuildContext context) =>
      size ?? WidgetSize.large;

  List<_Action> _actions() {
    final order = switch ((position, reverse)) {
      (StratumBottomActionsPosition.slot, _) => const <_Role>[],
      (_, false) => _forwardOrder,
      (_, true) => _reversedOrder,
    };
    return [
      for (final role in order)
        if (_widgetOf(role) case final widget?)
          _Action(role, KeyedSubtree(key: ValueKey(role), child: widget)),
    ];
  }

  Widget? _widgetOf(_Role role) => switch (role) {
    _Role.negative => negativeButton,
    _Role.tertiary => tertiaryButton,
    _Role.secondary => secondaryButton,
    _Role.primary => primaryButton,
  };

  EdgeInsetsGeometry _padding(BuildContext context) {
    final padding = customStyle?.padding ?? _themePadding(context);
    return safeArea
        ? padding.add(
            EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
          )
        : padding;
  }

  EdgeInsetsGeometry _themePadding(BuildContext context) {
    final space = StratumTheme.of(
      context,
      themeMode: themeMode,
    ).space.pageSpace;
    return EdgeInsetsDirectional.only(start: space, end: space, bottom: space);
  }

  Widget _sized(WidgetSize? step, Widget actions) =>
      ButtonSizeScope(size: step, child: actions);

  Widget? _content(BuildContext context, WidgetSize? step) {
    final style = customStyle;
    switch (position) {
      case StratumBottomActionsPosition.horizontal:
        final actions = _actions();
        if (actions.isEmpty) return null;
        final space = StratumTheme.of(context, themeMode: themeMode).space;
        final compact = (step ?? WidgetSize.large) <= WidgetSize.medium;
        return _sized(
          step,
          BottomActionsRun(
            fills: [for (final action in actions) action.fills],
            spacing: style?.spacing ?? (compact ? space.sm : space.md),
            runSpacing: style?.runSpacing ?? (compact ? space.xs2 : space.sm),
            leastWidth: _leastWidth,
            children: [for (final action in actions) action.widget],
          ),
        );
      case StratumBottomActionsPosition.vertical:
        final actions = _actions();
        if (actions.isEmpty) return null;
        final space = StratumTheme.of(context, themeMode: themeMode).space;
        return _sized(
          step,
          Align(
            heightFactor: 1,
            alignment: Alignment.topCenter,
            child: ContainerLayout(
              style: WidgetStyle(
                maxWidth: style?.maxVerticalWidth ?? _maxVerticalWidth,
              ),
              child: _column(style?.verticalSpacing ?? space.sm, [
                for (final action in actions) action.widget,
              ]),
            ),
          ),
        );
      case StratumBottomActionsPosition.slot:
        final slot = this.slot;
        return slot == null ? null : _sized(step, _column(0, [slot]));
    }
  }

  Widget _column(double gap, List<Widget> children) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    gap: gap,
    children: children,
  );

  @override
  Widget build(BuildContext context) {
    final fit = _fit(context);
    return ContainerLayout(
      style: WidgetStyle(width: fit.width, padding: _padding(context)),
      child: _content(context, fit.height == null ? size : fit.step),
    );
  }

  StratumBoxSize _fit(BuildContext context) => resolveBoxSize(
    context,
    boxOf: (step) => StratumButtonMetrics.of(step).height,
    steps: _buttonSteps,
  );
}
