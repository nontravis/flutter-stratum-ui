import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumCloseDrawerButton` constructor param, the `argsType`
/// of its stories.
///
/// `onPressed` has no field: the story passes a callback that reports
/// `onPressed called`.
class CloseDrawerButtonKnobs {
  const CloseDrawerButtonKnobs({
    this.semanticLabel = 'Collapse filters',
    this.edge = StratumDrawerEdge.end,
    this.style = StratumButtonStyle.ghost,
    required this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
  });

  final String semanticLabel;
  final StratumDrawerEdge edge;
  final StratumButtonStyle style;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumIconButtonCustomStyle> customStyle;
  final Preset<StratumIconButtonMetrics> metrics;
}
