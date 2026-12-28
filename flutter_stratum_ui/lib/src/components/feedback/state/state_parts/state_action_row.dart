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
/// the section's step. Buttons sit `space.md` apart and wrapped rows
/// `space.sm` at the large step and above, and `space.sm` and `space.xs2`
/// below it; the full-width stack keeps `space.sm`. The row draws and tabs
/// tertiary, secondary, then primary at the end, center, and full width, and
/// primary first at the start and in the full-width stack. A row for no
/// actions is never built, so the section draws neither the row nor the gap
/// above it.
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
    final (gap, runGap) = size >= WidgetSize.large
        ? (theme.space.md, theme.space.sm)
        : (theme.space.sm, theme.space.xs2);
    final position =
        actions.position ??
        (center
            ? StratumStateActionsPosition.center
            : StratumStateActionsPosition.start);
    final ordered = switch (position) {
      StratumStateActionsPosition.start ||
      StratumStateActionsPosition.fullWidthStacked => buttons,
      StratumStateActionsPosition.end ||
      StratumStateActionsPosition.center ||
      StratumStateActionsPosition.fullWidth => buttons.reversed.toList(),
    };
    return switch (position) {
      StratumStateActionsPosition.start => _wrap(
        ordered,
        WrapAlignment.start,
        gap: gap,
        runGap: runGap,
      ),
      StratumStateActionsPosition.end => _wrap(
        ordered,
        WrapAlignment.end,
        gap: gap,
        runGap: runGap,
      ),
      StratumStateActionsPosition.center => _wrap(
        ordered,
        WrapAlignment.center,
        gap: gap,
        runGap: runGap,
      ),
      StratumStateActionsPosition.fullWidth => RowLayout(
        gap: gap,
        children: [for (final button in ordered) Expanded(child: button)],
      ),
      StratumStateActionsPosition.fullWidthStacked => ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: theme.space.sm,
        children: ordered,
      ),
    };
  }

  Widget _wrap(
    List<Widget> buttons,
    WrapAlignment alignment, {
    required double gap,
    required double runGap,
  }) => WrapLayout(
    alignment: alignment,
    gap: gap,
    runGap: runGap,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: buttons,
  );

  Widget _button(StratumFeedbackAction action, StratumButtonStyle style) =>
      StratumButton(
        label: action.label,
        onPressed: action.onPressed,
        style: style,
        // The section draws its small step at tiny too.
        size: size <= WidgetSize.small ? WidgetSize.small : size,
        themeMode: themeMode,
      );
}
