/// @docImport 'package:flutter_stratum_ui/src/components/display/step/step.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/step/steps.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_steps_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The mark style a [StratumSteps] draws at [size]: [style] when Figma draws
/// that pair, else the first style [size] draws.
///
/// Pure: the debug assert on an undrawn pair belongs to the caller, so the
/// release fallback runs under test with asserts on.
StratumStepStyle resolveStepStyle(WidgetSize size, StratumStepStyle? style) {
  final drawn = StratumStepsMetrics.stylesOf(size);
  return style != null && drawn.contains(style) ? style : drawn.first;
}

/// The word a screen reader reads after a step's status: loading first, then
/// warning or error for that feedback; null for no feedback or any other
/// feedback, which a step never draws.
///
/// Pure: a release build strips the assert that keeps info and positive out,
/// so this runs under test with those states.
String? stepStateWord(
  StratumLabels labels, {
  required bool loading,
  FeedbackState? feedback,
}) {
  if (loading) return labels.loadingLabel;
  return switch (feedback) {
    FeedbackState.warning => labels.stepStatusWarning,
    FeedbackState.negative => labels.stepStatusError,
    _ => null,
  };
}

/// The feedback a step's mark shows: [feedback] when it is warning or
/// negative, else null.
///
/// Pure: a release build strips the assert that keeps info and positive out,
/// so this runs under test with those states.
FeedbackState? shownStepFeedback(FeedbackState? feedback) => switch (feedback) {
  FeedbackState.warning || FeedbackState.negative => feedback,
  _ => null,
};

/// Hands one step what its [StratumSteps] knows: the axis, the size, the mark
/// style, the look, and where the step sits in the list.
class StepsScope extends InheritedWidget {
  const new({
    super.key,
    required this.axis,
    required this.colored,
    this.markSide,
    required this.index,
    required this.count,
    required super.child,
    required this.style,
    required this.size,
  });

  /// The direction the steps run.
  final Axis axis;

  /// The size the steps draw at.
  final WidgetSize size;

  /// The mark style the steps draw, already one the size draws.
  final StratumStepStyle style;

  /// Whether the steps take the brand look rather than the neutral one.
  final bool colored;

  /// The side every mark draws, replacing the step's own; null draws the
  /// step's.
  final double? markSide;

  /// The 0-based position of the step this scope wraps.
  final int index;

  /// How many steps the list holds.
  final int count;

  /// Whether the step this scope wraps comes last, and so has no connector
  /// after it.
  bool get isLast => index == count - 1;

  /// The scope above [context]; a [StratumStep] outside a [StratumSteps]
  /// stops a debug build.
  static StepsScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StepsScope>();
    assert(scope != null, 'A StratumStep belongs inside a StratumSteps.');
    return scope!;
  }

  @override
  bool updateShouldNotify(StepsScope oldWidget) =>
      axis != oldWidget.axis ||
      size != oldWidget.size ||
      style != oldWidget.style ||
      colored != oldWidget.colored ||
      markSide != oldWidget.markSide ||
      index != oldWidget.index ||
      count != oldWidget.count;
}
