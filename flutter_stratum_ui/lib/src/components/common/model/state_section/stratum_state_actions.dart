import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_state_actions.freezed.dart';

/// What a state section shows under its text.
@valueModel
sealed class StratumStateActions with _$StratumStateActions {
  /// Up to three buttons at [position]. The section draws each button's look
  /// from its slot and its accent.
  const factory buttons({
    StratumFeedbackAction? primary,
    StratumFeedbackAction? secondary,
    StratumFeedbackAction? tertiary,

    /// Null seats the buttons at the center of a centered section, else at
    /// the start.
    StratumBottomActionsPosition? position,
  }) = StratumStateButtons;

  /// The caller's [child] in place of the buttons, unwrapped; it keeps its
  /// own size, tap, and label.
  ///
  /// Where the graphic can sit beside the text, each layout measures [child]
  /// at the stacked width and at the width beside the graphic, so a child
  /// that picks its widgets by width builds at both.
  const factory slot(Widget child) = StratumStateSlot;
}
