import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

import 'loading_range_knob.dart';

/// One field per `StratumBufferingBar` constructor param, the `argsType` of
/// its stories.
///
/// `animated` is no constructor param: false holds the stripes still, as the
/// app's reduced-motion flag does, so a story can stop the loop.
///
/// `cycle` is in milliseconds; the story passes it to the bar as a `Duration`.
class BufferingBarKnobs {
  const BufferingBarKnobs({
    this.size,
    required this.customHeight,
    required this.customWidth,
    this.themeMode,
    required this.metrics,
    this.cycle = defaultBufferingCycleMilliseconds,
    this.value = 0.4,
    this.label = 'Loading the video',
    this.showLabel = false,
    this.helperText,
    this.errorMessage = 'Loading failed',
    this.successMessage = 'Loaded',
    this.showErrorText = true,
    this.showSuccessText = true,
    this.colored = false,
    this.feedbackState,
    this.animated = true,
  });

  final WidgetSize? size;
  final Preset<double> customHeight;
  final Preset<double> customWidth;
  final ThemeMode? themeMode;
  final Preset<StratumProgressBarMetrics> metrics;
  final int cycle;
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
  final bool animated;
}
