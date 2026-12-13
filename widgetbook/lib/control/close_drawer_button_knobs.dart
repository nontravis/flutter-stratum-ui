import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/close_drawer_button/stratum_drawer_edge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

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
    required this.tooltip,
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
  final Preset<String> tooltip;
  final StratumButtonStyle style;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumIconButtonCustomStyle> customStyle;
  final Preset<StratumIconButtonMetrics> metrics;
}
