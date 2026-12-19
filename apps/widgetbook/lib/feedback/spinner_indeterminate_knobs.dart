import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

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
