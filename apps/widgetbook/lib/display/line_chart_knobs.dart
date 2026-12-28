import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_curve.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `StratumLineChart` constructor param, the `argsType` of its
/// stories.
class LineChartKnobs {
  const LineChartKnobs({
    required this.series,
    required this.from,
    required this.to,
    required this.loadingLabel,
    required this.noDataLabel,
    this.curve = StratumLineCurve.linear,
    this.showDots = false,
    this.layout = StratumChartLayout.full,
    this.showNumbers = true,
    this.showGridRows = true,
    this.showBaseRow = true,
    this.showTopDates = true,
    this.showBottomDates = true,
    required this.today,
    required this.todayLabel,
    required this.threshold,
    required this.thresholdLabel,
    this.showDiff = false,
    required this.compareValue,
    required this.formatValue,
    required this.chartTypeLabel,
    required this.semanticsLabel,
    required this.upLabel,
    required this.downLabel,
    required this.customHeight,
    this.loading = false,
    required this.customStyle,
  });

  final RequiredPreset<List<StratumLineSeries>> series;
  final RequiredPreset<DateTime> from;
  final RequiredPreset<DateTime> to;
  final Preset<String> loadingLabel;
  final Preset<String> noDataLabel;
  final StratumLineCurve curve;
  final bool showDots;
  final StratumChartLayout layout;
  final bool showNumbers;
  final bool showGridRows;
  final bool showBaseRow;
  final bool showTopDates;
  final bool showBottomDates;
  final Preset<DateTime> today;
  final Preset<String> todayLabel;
  final Preset<StratumChartThreshold> threshold;
  final Preset<String> thresholdLabel;
  final bool showDiff;
  final Preset<num> compareValue;
  final Preset<String Function(num value)> formatValue;
  final Preset<String> chartTypeLabel;
  final Preset<String> semanticsLabel;
  final Preset<String> upLabel;
  final Preset<String> downLabel;
  final Preset<double> customHeight;
  final bool loading;
  final Preset<WidgetStyle> customStyle;
}

/// The `customHeight` presets of the line chart: `None`, then 60, 120, 200,
/// 320 px.
final lineChartCustomHeightPresets = customSizePresets(const [
  60.0,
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

/// The `chartTypeLabel` presets of the line chart: `None`, then a sample for
/// the word that opens the summary in place of the built-in one.
final lineChartChartTypeLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Graph'),
];

/// The `semanticsLabel` presets of the line chart: `None`, then a sample for
/// the whole summary a screen reader reads in place of the built-in one.
final lineChartSemanticsLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Weekly trend summary'),
];

/// The `upLabel` presets of the line chart: `None`, then a sample for the
/// phrase read for a rise in place of the built-in one.
final lineChartUpLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Rising'),
];

/// The `downLabel` presets of the line chart: `None`, then a sample for the
/// phrase read for a fall in place of the built-in one.
final lineChartDownLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample word', (context) => 'Falling'),
];

/// The `threshold` presets: `None`, then a warning and a goal.
final lineChartThresholdPresets = <Preset<StratumChartThreshold>>[
  const Preset.none(),
  Preset(
    'Warning',
    (context) => StratumChartThreshold(
      value: 25,
      label: const SampleText(th: 'เพดาน 25', en: 'Limit at 25').of(context),
    ),
  ),
  Preset(
    'Goal',
    (context) => StratumChartThreshold(
      value: 50,
      label: const SampleText(th: 'เป้าหมาย 50', en: 'Goal 50').of(context),
      color: StratumChartThresholdColor.positive,
    ),
  ),
];

/// The `thresholdLabel` presets: `None`, then a sample word.
final lineChartThresholdLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset(
    'Sample word',
    (context) => const SampleText(th: 'เพดาน', en: 'Limit').of(context),
  ),
];
