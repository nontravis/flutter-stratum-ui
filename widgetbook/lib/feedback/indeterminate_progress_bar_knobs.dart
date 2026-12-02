import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

import 'loading_range_knob.dart';

/// One field per `StratumIndeterminateProgressBar` constructor param, the
/// `argsType` of its stories.
///
/// `cycle` is no constructor param: it sets the theme's
/// `indeterminate-progress-bar.cycle`, in milliseconds, for the story.
class IndeterminateProgressBarKnobs {
  const IndeterminateProgressBarKnobs({
    this.size,
    required this.customHeight,
    required this.customWidth,
    this.themeMode,
    this.label = 'Scanning files',
    this.showLabel = false,
    this.helperText,
    this.errorMessage = 'Scan failed',
    this.successMessage = 'Scan complete',
    this.showErrorText = true,
    this.showSuccessText = true,
    this.colored = false,
    this.feedbackState,
    this.cycle = defaultIndeterminateCycleMilliseconds,
  });

  final WidgetSize? size;
  final Preset<double> customHeight;
  final Preset<double> customWidth;
  final ThemeMode? themeMode;
  final String? label;
  final bool showLabel;
  final String? helperText;
  final String? errorMessage;
  final String? successMessage;
  final bool showErrorText;
  final bool showSuccessText;
  final bool colored;
  final FeedbackState? feedbackState;
  final int cycle;
}
