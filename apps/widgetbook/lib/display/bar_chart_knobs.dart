import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumBarChart` constructor param, the `argsType` of its
/// stories.
class BarChartKnobs {
  const BarChartKnobs({
    required this.bars,
    required this.from,
    required this.to,
    required this.loadingLabel,
    required this.noDataLabel,
    this.layout = StratumChartLayout.full,
    this.showNumbers = true,
    this.showGridRows = true,
    this.showBaseRow = true,
    this.showBackground = false,
    this.showTopDates = true,
    this.showBottomDates = true,
    required this.today,
    required this.todayLabel,
    required this.formatValue,
    required this.chartTypeLabel,
    required this.semanticsLabel,
    this.color = ColorEnum.brand,
    required this.customHeight,
    this.loading = false,
    required this.customStyle,
  });

  final RequiredPreset<List<StratumBar>> bars;
  final RequiredPreset<DateTime> from;
  final RequiredPreset<DateTime> to;
  final Preset<String> loadingLabel;
  final Preset<String> noDataLabel;
  final StratumChartLayout layout;
  final bool showNumbers;
  final bool showGridRows;
  final bool showBaseRow;
  final bool showBackground;
  final bool showTopDates;
  final bool showBottomDates;
  final Preset<DateTime> today;
  final Preset<String> todayLabel;
  final Preset<String Function(num value)> formatValue;
  final Preset<String> chartTypeLabel;
  final Preset<String> semanticsLabel;
  final ColorEnum color;
  final Preset<double> customHeight;
  final bool loading;
  final Preset<WidgetStyle> customStyle;
}

/// The `customHeight` presets of the bar chart: `None`, then 120, 200, 320
/// px.
final barChartCustomHeightPresets = customSizePresets(const [
  120.0,
  200.0,
  320.0,
]);

/// The `formatValue` presets of the bar chart: `None`, then a unit after each
/// value.
final barChartFormatValuePresets = <Preset<String Function(num value)>>[
  const Preset.none(),
  Preset(
    'With a unit',
    (context) =>
        (value) => '${value.round()} users',
  ),
];

/// The `today` presets of the bar chart: `None`, then a day inside the
/// sample period.
final barChartTodayPresets = <Preset<DateTime>>[
  const Preset.none(),
  Preset('Inside the period', (context) => DateTime(2026, 1, 4)),
];

/// The `todayLabel` presets of the bar chart: `None`, then a word to put
/// on the today node in place of the built-in one.
final barChartTodayLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Now'),
];

/// The `loadingLabel` presets of the bar chart: `None`, then a word to read
/// in place of the built-in one.
final barChartLoadingLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Please wait'),
];

/// The `noDataLabel` presets of the bar chart: `None`, then a word to read
/// in place of the built-in one.
final barChartNoDataLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Nothing to show'),
];

/// The `chartTypeLabel` presets of the bar chart: `None`, then a sample for the
/// word that opens the summary in place of the built-in one.
final barChartChartTypeLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Graph'),
];

/// The `semanticsLabel` presets of the bar chart: `None`, then a sample for the
/// whole summary a screen reader reads in place of the built-in one.
final barChartSemanticsLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Weekly trend summary'),
];
