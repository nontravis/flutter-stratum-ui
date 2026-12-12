import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The actions under the text of a state section: up to three buttons at a
/// position, or the caller's one widget.
///
/// Each button's look follows its slot and the section's accent, and its size
/// the section's step. A row for no actions is never built, so the section
/// draws neither the row nor the gap above it.
class StateActionRow extends StatelessWidget {
  const new _({
    required this.actions,
    required this.isStrong,
    required this.size,
    required this.theme,
    required this.themeMode,
  });

  /// The row for [actions]; null when there is nothing to draw: no actions,
  /// or buttons with no action passed.
  ///
  /// [size] is the section's step, [WidgetSize.small], [WidgetSize.medium], or
  /// [WidgetSize.large]. [isStrong] is true for the strong accent.
  static StateActionRow? maybe({
    required StratumStateActions? actions,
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
    final buttons = [
      if (actions.primary case final action?)
        _button(
          action,
          isStrong
              ? StratumButtonStyle.filledBrand
              : StratumButtonStyle.outline,
        ),
      if (actions.secondary case final action?)
        _button(
          action,
          isStrong ? StratumButtonStyle.outline : StratumButtonStyle.ghost,
        ),
      if (actions.tertiary case final action?)
        _button(action, StratumButtonStyle.ghost),
    ];
    final gap = theme.space.md;
    return switch (actions.position) {
      StratumStateActionsPosition.start => _wrap(
        buttons,
        WrapAlignment.start,
        gap,
      ),
      StratumStateActionsPosition.end => _wrap(buttons, WrapAlignment.end, gap),
      StratumStateActionsPosition.center => _wrap(
        buttons,
        WrapAlignment.center,
        gap,
      ),
      StratumStateActionsPosition.fullWidth => RowLayout(
        gap: gap,
        children: [for (final button in buttons) Expanded(child: button)],
      ),
      StratumStateActionsPosition.fullWidthStacked => ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: theme.space.sm,
        children: buttons,
      ),
    };
  }

  Widget _wrap(List<Widget> buttons, WrapAlignment alignment, double gap) =>
      WrapLayout(
        alignment: alignment,
        gap: gap,
        runGap: gap,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: buttons,
      );

  Widget _button(StratumFeedbackAction action, StratumButtonStyle style) =>
      StratumButton(
        label: action.label,
        onPressed: action.onPressed,
        style: style,
        size: size,
        themeMode: themeMode,
      );
}
