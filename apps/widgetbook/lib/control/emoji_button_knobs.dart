import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumEmojiButton` constructor param, the `argsType` of its
/// stories.
///
/// `onPressed` has no field: the story passes a callback that reports
/// `onPressed called`.
class EmojiButtonKnobs {
  const EmojiButtonKnobs({
    this.emoji = '👍',
    this.semanticLabel = 'React with thumbs up',
    required this.loadingLabel,
    this.progress,
    required this.tooltip,
    this.style = StratumButtonStyle.outline,
    this.size,
    required this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
    required this.spinnerMetrics,
    required this.progressBarMetrics,
  });

  final String emoji;
  final String semanticLabel;
  final Preset<String> loadingLabel;
  final double? progress;
  final Preset<String> tooltip;
  final StratumButtonStyle style;
  final WidgetSize? size;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<StratumIconButtonCustomStyle> customStyle;
  final Preset<StratumIconButtonMetrics> metrics;
  final Preset<StratumSpinnerMetrics> spinnerMetrics;
  final Preset<StratumProgressBarMetrics> progressBarMetrics;
}

/// `None`, which leaves a button on the step its size picks, then two models
/// built by `copyWith` on the medium step: a larger emoji with no padding, and
/// a wider box.
final emojiButtonMetricsPresets = <Preset<StratumIconButtonMetrics>>[
  const Preset.none(),
  Preset(
    'Larger emoji',
    (context) =>
        StratumIconButtonMetrics.of(WidgetSize.medium)
            .copyWith(glyphSide: 28, padding: 6),
  ),
  Preset(
    'Wider box',
    (context) =>
        StratumIconButtonMetrics.of(WidgetSize.medium).copyWith(side: 56),
  ),
];

/// `None`, which leaves the busy arc on the step its emoji side picks, then
/// one model built by `copyWith` on the medium step with a 4 px stroke; the
/// arc's box stays the emoji side.
final emojiButtonSpinnerMetricsPresets = <Preset<StratumSpinnerMetrics>>[
  const Preset.none(),
  Preset(
    'Thick arc',
    (context) =>
        StratumSpinnerMetrics.of(WidgetSize.medium).copyWith(stroke: 4),
  ),
];

/// `None`, which leaves the busy bar on the small step, then one model built
/// by `copyWith` on the small step at 6 px; the bar's width stays the emoji
/// box.
final emojiButtonBarMetricsPresets = <Preset<StratumProgressBarMetrics>>[
  const Preset.none(),
  Preset(
    'Thick track',
    (context) =>
        StratumProgressBarMetrics.of(WidgetSize.small).copyWith(thickness: 6),
  ),
];

/// The `customSize` presets of the emoji button: `None`, then 28, 36, 52, 64 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final emojiButtonCustomSizePresets = customSizePresets(const [
  28.0,
  36.0,
  52.0,
  64.0,
]);
