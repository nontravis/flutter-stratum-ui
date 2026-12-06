import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumSteps` constructor param, the `argsType` of its
/// stories; `steps` counts the steps, and the fields after `customStyle` set
/// the props of the generated `StratumStep`s.
class StepsKnobs {
  const StepsKnobs({
    this.axis = Axis.horizontal,
    this.colored = true,
    this.steps = 3,
    this.style,
    this.size,
    required this.customSize,
    required this.customStyle,
    this.currentStep = 2,
    this.disableAfterCurrent = false,
    this.title = 'Title',
    this.showSubtitle = false,
    this.subtitle = 'Subtitle',
    this.showDescription = true,
    this.description = 'Description',
    this.showIcon = false,
    this.loading = false,
    this.feedbackState,
    this.showContent = false,
    this.pressable = false,
  });

  final Axis axis;
  final bool colored;
  final int steps;
  final StratumStepStyle? style;
  final WidgetSize? size;
  final Preset<double> customSize;
  final Preset<WidgetStyle> customStyle;

  /// The 1-based step that is current; the ones before it are completed and
  /// the ones after it incomplete.
  final int currentStep;

  /// Whether the steps after the current one are disabled.
  final bool disableAfterCurrent;
  final String title;
  final bool showSubtitle;
  final String subtitle;
  final bool showDescription;
  final String description;
  final bool showIcon;

  /// Whether the current step is loading.
  final bool loading;

  /// The feedback state of the current step.
  final FeedbackState? feedbackState;
  final bool showContent;

  /// Whether the completed steps take a press.
  final bool pressable;
}

/// The `customSize` presets of the steps page: `None`, then 12, 30, 56 px.
///
/// One sits under the larger steps, one between steps, and one above the
/// largest.
final stepsCustomSizePresets = customSizePresets(const [12.0, 30.0, 56.0]);
