import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumReorderHandle` constructor param, the `argsType` of
/// its stories.
///
/// The handle has no callback param, so no field stands for one.
class ReorderHandleKnobs {
  const ReorderHandleKnobs({
    required this.semanticLabel,
    this.style = StratumButtonStyle.ghost,
    this.size,
    required this.customSize,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
  });

  final Preset<String> semanticLabel;
  final StratumButtonStyle style;
  final WidgetSize? size;
  final Preset<double> customSize;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumIconButtonCustomStyle> customStyle;
  final Preset<StratumIconButtonMetrics> metrics;
}
