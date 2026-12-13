import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumBackForwardButton` constructor param, the `argsType`
/// of its stories.
///
/// `onPreviousPressed` and `onNextPressed` have no field: the story passes
/// callbacks that report `onPreviousPressed called` and `onNextPressed called`.
class BackForwardButtonKnobs {
  const BackForwardButtonKnobs({
    this.previousSemanticLabel = 'Previous month',
    this.nextSemanticLabel = 'Next month',
    required this.previousTooltip,
    required this.nextTooltip,
    this.style = StratumButtonStyle.ghost,
    required this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
  });

  final String previousSemanticLabel;
  final String nextSemanticLabel;
  final Preset<String> previousTooltip;
  final Preset<String> nextTooltip;
  final StratumButtonStyle style;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumIconButtonCustomStyle> customStyle;
  final Preset<StratumIconButtonMetrics> metrics;
}
