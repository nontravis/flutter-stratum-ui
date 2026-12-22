import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumProgressBar` constructor param, the `argsType` of
/// its stories.
///
/// `value` starts at 0.4: a bar with no value animates on, which the
/// catalog's preset guard, which settles every story, never sees end.
class ProgressBarKnobs {
  const ProgressBarKnobs({
    this.value = 0.4,
    this.label = 'Uploading',
    this.showLabel = false,
    this.helperText,
    this.errorMessage = 'Upload failed',
    this.successMessage = 'Uploaded',
    this.showErrorText = true,
    this.showSuccessText = true,
    this.colored = false,
    this.feedbackState,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.themeMode,
    required this.metrics,
  });

  final double? value;
  final String? label;
  final bool showLabel;
  final String? helperText;
  final String? errorMessage;
  final String? successMessage;
  final bool showErrorText;
  final bool showSuccessText;
  final bool colored;
  final FeedbackState? feedbackState;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final ThemeMode? themeMode;
  final Preset<StratumProgressBarMetrics> metrics;
}
