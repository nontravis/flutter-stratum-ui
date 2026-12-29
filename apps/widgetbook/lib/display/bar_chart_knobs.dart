import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../kit/custom_size_presets.dart';
import '../layout/layout_page.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import 'line_chart_knobs.dart' show chartTooltipPresets;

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
    required this.threshold,
    required this.thresholdLabel,
    required this.maxBarWidth,
    required this.seriesLabel,
    required this.downSeriesLabel,
    this.downColor = ColorEnum.red,
    required this.formatValue,
    required this.chartTypeLabel,
    required this.semanticsLabel,
    required this.readerLabel,
    required this.controller,
    this.showHover = true,
    required this.tooltip,
    this.color = ColorEnum.brand,
    required this.customHeight,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
    this.selectable = false,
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
  final Preset<StratumChartThreshold> threshold;
  final Preset<String> thresholdLabel;
  final RequiredPreset<double> maxBarWidth;
  final Preset<String> seriesLabel;
  final Preset<String> downSeriesLabel;
  final ColorEnum downColor;
  final Preset<String Function(num value)> formatValue;
  final Preset<String> chartTypeLabel;
  final Preset<String> semanticsLabel;
  final Preset<String> readerLabel;
  final Preset<StratumChartController> controller;
  final bool showHover;
  final Preset<StratumChartTooltip> tooltip;
  final ColorEnum color;
  final Preset<double> customHeight;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<WidgetStyle> customStyle;

  /// Sets `onSelectionChanged`, which lets a tap or Enter pick.
  final bool selectable;
}

/// The `tooltip` presets of the bar chart: the shared ones without `Own
/// words`, whose two formats a bar card never calls.
final barChartTooltipPresets = [
  for (final preset in chartTooltipPresets)
    if (preset.name != 'Own words') preset,
];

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

/// The `readerLabel` presets of the bar chart: `None`, then a sample name for
/// the node a screen reader steps through the bars with.
final barChartReaderLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset(
    'Sample word',
    (context) => const SampleText(th: 'อ่านค่า', en: 'Values').of(context),
  ),
];

/// The `controller` presets of the bar chart: `None`, then one the story holds
/// that starts with a bar read.
final barChartControllerPresets = <Preset<StratumChartController>>[
  const Preset.none(),
  Preset(
    'Reads the second bar',
    (context) => LayoutStoryScope.held(
      context,
      () =>
          StratumChartController()
            ..highlighted = const StratumChartPlace.bar(1),
    ),
  ),
];

/// The `threshold` presets: `None`, then a warning and a goal.
final barChartThresholdPresets = <Preset<StratumChartThreshold>>[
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
final barChartThresholdLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset(
    'Sample word',
    (context) => const SampleText(th: 'เพดาน', en: 'Limit').of(context),
  ),
];

/// The `maxBarWidth` presets: the default 40 px, then two narrower ones.
final barChartMaxBarWidthPresets = <RequiredPreset<double>>[
  for (final width in const [40.0, 24.0, 12.0])
    RequiredPreset('${width.round()}', (context) => width),
];

/// The `seriesLabel` presets: `None`, then a sample word.
final barChartSeriesLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset(
    'Sample word',
    (context) => const SampleText(th: 'รายรับ', en: 'Income').of(context),
  ),
];

/// The `downSeriesLabel` presets: `None`, then a sample word.
final barChartDownSeriesLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset(
    'Sample word',
    (context) => const SampleText(th: 'รายจ่าย', en: 'Expense').of(context),
  ),
];
