import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

import 'loading_range_knob.dart';

/// One field per `StratumIndeterminateProgressBar` constructor param, the
/// `argsType` of its stories.
///
/// `cycle` is in milliseconds; the story passes it to the bar as a `Duration`.
class IndeterminateProgressBarKnobs {
  const IndeterminateProgressBarKnobs({
    this.size,
    required this.customHeight,
    required this.customWidth,
    this.themeMode,
    required this.metrics,
    this.cycle = defaultIndeterminateCycleMilliseconds,
    this.label = 'Scanning files',
    this.showLabel = false,
    this.helperText,
    this.errorMessage = 'Scan failed',
    this.successMessage = 'Scan complete',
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
  final int cycle;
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
