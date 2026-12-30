import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions_run.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The actions under the text of a state section: up to three buttons at a
/// position, or the caller's one widget.
///
/// Each button's look follows its slot and the section's accent, and its size
/// the section's step. The buttons lie as their position says for any row of
/// actions at that step. The row draws and tabs tertiary, secondary, then
/// primary, but primary first at the start and in the vertical column; a stack
/// puts the primary on top. A row for no actions is never built, so the
/// section draws neither the row nor the gap above it.
class StateActionRow extends StatelessWidget {
  const new _({
    required this.actions,
    required this.center,
    required this.isStrong,
    required this.size,
    required this.theme,
    required this.themeMode,
  });

  /// The row for [actions]; null when there is nothing to draw: no actions,
  /// or buttons with no action passed.
  ///
  /// [size] is the section's step, [WidgetSize.small], [WidgetSize.medium], or
  /// [WidgetSize.large]. [isStrong] is true for the strong accent. [center] is
  /// the section's center value, which seats buttons with no position.
  static StateActionRow? maybe({
    required StratumStateActions? actions,
    required bool center,
    required bool isStrong,
    required WidgetSize size,
    required StratumTheme theme,
    ThemeMode? themeMode,
  }) {
    if (actions == null) return null;
    if (actions case StratumStateButtons(
      primary: null,
      secondary: null,
      tertiary: null,
    )) {
      return null;
    }
    return StateActionRow._(
      actions: actions,
      center: center,
      isStrong: isStrong,
      size: size,
      theme: theme,
      themeMode: themeMode,
    );
  }

  /// The space between the text and the row, by the section's step and
  /// accent: Figma draws it as lengths at the two larger steps and a space
  /// token at the small step.
  static double contentGap(
    StratumTheme theme,
    WidgetSize size, {
    required bool isStrong,
  }) =>
      StratumStateSectionMetrics.actionGapOf(size, isStrong: isStrong) ??
      theme.space.xs2;

  final StratumStateActions actions;
  final bool center;
  final bool isStrong;
  final WidgetSize size;
  final StratumTheme theme;
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) => switch (actions) {
    StratumStateSlot(:final child) => child,
    final StratumStateButtons buttons => _buttons(buttons),
  };

  Widget _buttons(StratumStateButtons actions) {
    final position =
        actions.position ??
        (center
            ? StratumBottomActionsPosition.center
            : StratumBottomActionsPosition.start);
    final primaryFirst =
        position == StratumBottomActionsPosition.start ||
        position == StratumBottomActionsPosition.vertical;
    // Each button with whether it shares a horizontal responsive row.
    final buttons = [
      if (actions.primary case final action?)
        (
          _button(
            'primary',
            action,
            isStrong
                ? StratumButtonStyle.filledBrand
                : StratumButtonStyle.outline,
          ),
          true,
        ),
      if (actions.secondary case final action?)
        (
          _button(
            'secondary',
            action,
            isStrong ? StratumButtonStyle.outline : StratumButtonStyle.ghost,
          ),
          true,
        ),
      if (actions.tertiary case final action?)
        (_button('tertiary', action, StratumButtonStyle.ghost), false),
    ];
    final drawn = primaryFirst ? buttons : buttons.reversed.toList();
    return BottomActionsRun.positioned(
      position: position,
      fills: [for (final (_, fills) in drawn) fills],
      space: theme.space,
      size: size,
      lastOnTop: !primaryFirst,
      children: [for (final (button, _) in drawn) button],
    );
  }

  /// The button of [role], keyed so it keeps its focus and press state when
  /// the drawn order flips or a neighbor comes or goes.
  Widget _button(
    String role,
    StratumFeedbackAction action,
    StratumButtonStyle style,
  ) => StratumButton(
    key: ValueKey(role),
    label: action.label,
    onPressed: action.onPressed,
    style: style,
    // The section draws its small step at tiny too.
    size: size <= WidgetSize.small ? WidgetSize.small : size,
    themeMode: themeMode,
  );
}
