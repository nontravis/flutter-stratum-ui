import 'package:flutter_stratum_ui/src/components/common/model/app_store_button/stratum_app_store_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_app_store.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumAppStoreButton` constructor param, the `argsType` of
/// its stories.
///
/// `onPressed` has no field: the story passes a callback that reports
/// `onPressed called`.
class AppStoreButtonKnobs {
  const AppStoreButtonKnobs({
    this.store = StratumAppStore.googlePlay,
    this.semanticLabel,
    this.style = StratumAppStoreBadgeStyle.brand,
    this.size,
    required this.customHeight,
    this.disabled = false,
    this.themeMode,
    required this.metrics,
  });

  final StratumAppStore store;
  final String? semanticLabel;
  final StratumAppStoreBadgeStyle style;
  final WidgetSize? size;
  final Preset<double> customHeight;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumAppStoreButtonMetrics> metrics;
}

/// `None`, which leaves a badge on the step its size picks, then one model
/// built by `copyWith` on the medium step: a taller badge.
final appStoreButtonMetricsPresets = <Preset<StratumAppStoreButtonMetrics>>[
  const Preset.none(),
  Preset(
    'Taller',
    (context) =>
        StratumAppStoreButtonMetrics.of(WidgetSize.medium).copyWith(height: 64),
  ),
];

/// The `customHeight` presets of the app store button: `None`, then 24, 32,
/// 52, 64 px.
///
/// Two sit under the medium step, one between the large and huge steps, and
/// one above the huge step.
final appStoreButtonCustomHeightPresets = customSizePresets(const [
  24.0,
  32.0,
  52.0,
  64.0,
]);
