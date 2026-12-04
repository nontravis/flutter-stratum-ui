import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumProgressBar` constructor param, the `argsType` of
/// its stories.
///
/// `value` starts at 0.4: a bar with no value animates on, which the
/// catalog's preset guard, which settles every story, never sees end.
class ProgressBarKnobs {
  const ProgressBarKnobs({
    this.size,
    required this.customHeight,
    required this.customWidth,
    this.themeMode,
    required this.metrics,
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
  });

  final WidgetSize? size;
  final Preset<double> customHeight;
  final Preset<double> customWidth;
  final ThemeMode? themeMode;
  final Preset<StratumProgressBarMetrics> metrics;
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
}
