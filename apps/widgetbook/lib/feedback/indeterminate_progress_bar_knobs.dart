import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import 'loading_range_knob.dart';

/// One field per `StratumIndeterminateProgressBar` constructor param, the
/// `argsType` of its stories.
///
/// `cycle` is in milliseconds; the story passes it to the bar as a `Duration`.
class IndeterminateProgressBarKnobs {
  const IndeterminateProgressBarKnobs({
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
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.themeMode,
    required this.metrics,
  });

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
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final ThemeMode? themeMode;
  final Preset<StratumProgressBarMetrics> metrics;
}
