import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumSegmentedBar` constructor param, the `argsType` of
/// its stories.
class SegmentedBarKnobs {
  const SegmentedBarKnobs({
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
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.themeMode,
    required this.metrics,
  });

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
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final ThemeMode? themeMode;
  final Preset<StratumProgressBarMetrics> metrics;
}
