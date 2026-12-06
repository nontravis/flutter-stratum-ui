import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumLineChart` constructor param, the `argsType` of its
/// stories.
class LineChartKnobs {
  const LineChartKnobs({
    required this.series,
    required this.from,
    required this.to,
    this.loading = false,
    required this.loadingLabel,
    required this.noDataLabel,
    this.layout = StratumChartLayout.full,
    this.showNumbers = true,
    this.showGridRows = true,
    this.showBaseRow = true,
    this.showDates = true,
    required this.today,
    required this.todayLabel,
    required this.compareValue,
    required this.formatValue,
    required this.customHeight,
    required this.customStyle,
  });

  final RequiredPreset<List<StratumLineSeries>> series;
  final RequiredPreset<DateTime> from;
  final RequiredPreset<DateTime> to;
  final bool loading;
  final Preset<String> loadingLabel;
  final Preset<String> noDataLabel;
  final StratumChartLayout layout;
  final bool showNumbers;
  final bool showGridRows;
  final bool showBaseRow;
  final bool showDates;
  final Preset<DateTime> today;
  final Preset<String> todayLabel;
  final Preset<num> compareValue;
  final Preset<String Function(num value)> formatValue;
  final Preset<double> customHeight;
  final Preset<WidgetStyle> customStyle;
}

/// The `customHeight` presets of the line chart: `None`, then 120, 200, 320
/// px.
final lineChartCustomHeightPresets = customSizePresets(const [
  120.0,
  200.0,
  320.0,
]);

/// The `compareValue` presets of the line chart: `None`, then one below the
/// sample series' last value (a rise) and one above it (a fall).
final lineChartCompareValuePresets = <Preset<num>>[
  const Preset.none(),
  Preset('Below the last value', (context) => 30),
  Preset('Above the last value', (context) => 70),
];

/// The `formatValue` presets of the line chart: `None`, then a unit after each
/// value.
final lineChartFormatValuePresets = <Preset<String Function(num value)>>[
  const Preset.none(),
  Preset(
    'With a unit',
    (context) =>
        (value) => '${value.round()} users',
  ),
];

/// The `today` presets of the line chart: `None`, then a day inside the
/// sample period.
final lineChartTodayPresets = <Preset<DateTime>>[
  const Preset.none(),
  Preset('Inside the period', (context) => DateTime(2026, 1, 4)),
];

/// The `todayLabel` presets of the line chart: `None`, then a word to put
/// on the today node in place of the built-in one.
final lineChartTodayLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Now'),
];

/// The `loadingLabel` presets of the line chart: `None`, then a word to read
/// in place of the built-in one.
final lineChartLoadingLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Please wait'),
];

/// The `noDataLabel` presets of the line chart: `None`, then a word to read
/// in place of the built-in one.
final lineChartNoDataLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Nothing to show'),
];
