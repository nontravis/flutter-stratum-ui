import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumSegmentedBar` constructor param, the `argsType` of
/// its stories.
class SegmentedBarKnobs {
  const SegmentedBarKnobs({
    this.size,
    required this.customHeight,
    required this.customWidth,
    this.themeMode,
    required this.metrics,
    this.segmentCount = 6,
    this.completedCount = 2,
    this.label = 'Setting up',
    this.showLabel = false,
    this.helperText,
    this.errorMessage = 'Setup failed',
    this.successMessage = 'Setup complete',
    this.showErrorText = true,
    this.showSuccessText = true,
    this.colored = false,
    required this.progressCountLabel,
    this.feedbackState,
  });

  final WidgetSize? size;
  final Preset<double> customHeight;
  final Preset<double> customWidth;
  final ThemeMode? themeMode;
  final Preset<StratumProgressBarMetrics> metrics;
  final int segmentCount;
  final int? completedCount;
  final String? label;
  final bool showLabel;
  final String? helperText;
  final String? errorMessage;
  final String? successMessage;
  final bool showErrorText;
  final bool showSuccessText;
  final bool colored;
  final Preset<String Function(int completed, int total)> progressCountLabel;
  final FeedbackState? feedbackState;
}
