import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumPieChart` constructor param, the `argsType` of its
/// stories.
class PieChartKnobs {
  const PieChartKnobs({
    required this.slices,
    required this.loadingLabel,
    required this.noDataLabel,
    required this.chartTypeLabel,
    required this.semanticsLabel,
    required this.customSize,
    this.loading = false,
    required this.customStyle,
  });

  final RequiredPreset<List<StratumPieSlice>> slices;
  final Preset<String> loadingLabel;
  final Preset<String> noDataLabel;
  final Preset<String> chartTypeLabel;
  final Preset<String> semanticsLabel;
  final Preset<double> customSize;
  final bool loading;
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

/// The `chartTypeLabel` presets of the pie chart: `None`, then a sample for the
/// word that opens the summary in place of the built-in one.
final pieChartChartTypeLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Graph'),
];

/// The `semanticsLabel` presets of the pie chart: `None`, then a sample for the
/// whole summary a screen reader reads in place of the built-in one.
final pieChartSemanticsLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Weekly trend summary'),
];
