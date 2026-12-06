import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumSpinner` constructor param, the `argsType` of its
/// stories.
///
/// `label` is a plain text knob, not a preset: the catalog's preset guard
/// settles every story, which a spinner that spins on never does.
class SpinnerKnobs {
  const SpinnerKnobs({
    this.value = 0.4,
    this.label = 'Saving',
    this.showLabel = false,
    this.colored = false,
    this.feedbackState,
    this.successMessage,
    this.errorMessage,
    this.type = StratumSpinnerType.indeterminate,
    this.size,
    required this.customSize,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
  });

  final double? value;
  final String? label;
  final bool showLabel;
  final bool colored;
  final FeedbackState? feedbackState;
  final String? successMessage;
  final String? errorMessage;
  final StratumSpinnerType type;
  final WidgetSize? size;
  final Preset<double> customSize;
  final ThemeMode? themeMode;
  final Preset<WidgetStyle> customStyle;
  final Preset<StratumSpinnerMetrics> metrics;
}
