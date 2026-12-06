import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumPieChart` constructor param, the `argsType` of its
/// stories.
class PieChartKnobs {
  const PieChartKnobs({
    required this.slices,
    required this.customSize,
    this.loading = false,
    required this.loadingLabel,
    required this.noDataLabel,
    required this.customStyle,
  });

  final RequiredPreset<List<StratumPieSlice>> slices;
  final Preset<double> customSize;
  final bool loading;
  final Preset<String> loadingLabel;
  final Preset<String> noDataLabel;
  final Preset<WidgetStyle> customStyle;
}

/// The `customSize` presets of the pie chart: `None`, then 120, 200, 320 px.
final pieChartCustomSizePresets = customSizePresets(const [
  120.0,
  200.0,
  320.0,
]);

/// The `loadingLabel` presets of the pie chart: `None`, then a word to read
/// in place of the built-in one.
final pieChartLoadingLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Please wait'),
];

/// The `noDataLabel` presets of the pie chart: `None`, then a word to read in
/// place of the built-in one.
final pieChartNoDataLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Nothing to show'),
];
