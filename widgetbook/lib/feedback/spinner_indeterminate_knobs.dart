import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumSpinnerIndeterminate` constructor param, the
/// `argsType` of its stories.
///
/// `fill` is no constructor param: true builds the `.fill()` arc, which takes
/// the shorter side of the stage and ignores `size` and `customSize`; it still
/// takes `metrics`.
class SpinnerIndeterminateKnobs {
  const SpinnerIndeterminateKnobs({
    this.colored = false,
    this.size,
    required this.customSize,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
    this.fill = false,
  });

  final bool colored;
  final WidgetSize? size;
  final Preset<double> customSize;
  final ThemeMode? themeMode;
  final Preset<WidgetStyle> customStyle;
  final Preset<StratumSpinnerMetrics> metrics;
  final bool fill;
}
