import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_center.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_detail.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../layout/layout_page.dart';

/// One field per `StratumPieChart` constructor param, the `argsType` of its
/// stories.
class PieChartKnobs {
  const PieChartKnobs({
    required this.slices,
    required this.periodLabel,
    required this.formatValue,
    required this.loadingLabel,
    required this.noDataLabel,
    required this.chartTypeLabel,
    required this.semanticsLabel,
    required this.readerLabel,
    required this.controller,
    this.showHover = true,
    this.detail = StratumPieDetail.center,
    required this.center,
    required this.tooltip,
    required this.customSize,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
    this.selectable = false,
  });

  final RequiredPreset<List<StratumPieSlice>> slices;
  final Preset<String> periodLabel;
  final Preset<String Function(num value)> formatValue;
  final Preset<String> loadingLabel;
  final Preset<String> noDataLabel;
  final Preset<String> chartTypeLabel;
  final Preset<String> semanticsLabel;
  final Preset<String> readerLabel;
  final Preset<StratumChartController> controller;
  final bool showHover;
  final StratumPieDetail detail;
  final Preset<StratumPieCenter> center;
  final Preset<StratumChartTooltip> tooltip;
  final Preset<double> customSize;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<WidgetStyle> customStyle;

  /// Sets `onSelectionChanged`, which lets a tap or Enter pick.
  final bool selectable;
}

/// The `periodLabel` presets of the pie chart: `None`, then a sample month that
/// heads the card.
final pieChartPeriodLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset(
    'Sample word',
    (context) =>
        const SampleText(th: 'มีนาคม 2569', en: 'March 2026').of(context),
  ),
];

/// The `formatValue` presets of the pie chart: `None`, then a currency sign
/// before each value.
final pieChartFormatValuePresets = <Preset<String Function(num value)>>[
  const Preset.none(),
  Preset(
    'In baht',
    (context) =>
        (value) => '฿${value.round()}',
  ),
];

/// The `readerLabel` presets of the pie chart: `None`, then a sample name for
/// the node a screen reader steps through the slices with.
final pieChartReaderLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset(
    'Sample word',
    (context) => const SampleText(th: 'อ่านค่า', en: 'Values').of(context),
  ),
];

/// The `controller` presets of the pie chart: `None`, then one the story holds
/// that starts with a slice read, and one with a slice selected.
final pieChartControllerPresets = <Preset<StratumChartController>>[
  const Preset.none(),
  Preset(
    'Reads the second slice',
    (context) => LayoutStoryScope.held(
      context,
      () =>
          StratumChartController()
            ..highlighted = const StratumChartPlace.slice(1),
      key: 'read',
    ),
  ),
  Preset(
    'Selects the first slice',
    (context) => LayoutStoryScope.held(
      context,
      () => StratumChartController(selected: const StratumChartPlace.slice(0)),
      key: 'selected',
    ),
  ),
];

/// The `center` presets of the pie chart: the default center, each of its three
/// sizes, a total at rest, no share, and the app's own widget.
final pieChartCenterPresets = <Preset<StratumPieCenter>>[
  Preset('Default', (context) => const StratumPieCenter()),
  Preset('Small', (context) => const StratumPieCenter(size: WidgetSize.small)),
  Preset(
    'Medium',
    (context) => const StratumPieCenter(size: WidgetSize.medium),
  ),
  Preset('Large', (context) => const StratumPieCenter(size: WidgetSize.large)),
  Preset(
    'Total at rest',
    (context) => StratumPieCenter(
      label: const SampleText(th: 'ยอดรวม', en: 'Total').of(context),
      value: 24000,
    ),
  ),
  Preset(
    'Without the share',
    (context) => const StratumPieCenter(showPercent: false),
  ),
  Preset(
    'With a slot',
    (context) =>
        StratumPieCenter(slotBuilder: (context, hit) => const _OwnDetail()),
  ),
];

/// The `tooltip` presets of the pie chart: the default card, one with no
/// period, a widget in its slot, then `None` for no card.
final pieChartTooltipPresets = <Preset<StratumChartTooltip>>[
  Preset('Default', (context) => const StratumChartTooltip()),
  Preset(
    'Without the period',
    (context) => const StratumChartTooltip(showDate: false),
  ),
  Preset(
    'With a slot',
    (context) =>
        StratumChartTooltip(slotBuilder: (context, hit) => const _OwnDetail()),
  ),
  const Preset.none(),
];

/// What an app puts in a slot of the center or the card.
class _OwnDetail extends StatelessWidget {
  const _OwnDetail();

  @override
  Widget build(BuildContext context) => Text(
    const SampleText(
      th: 'รายละเอียดจากแอป',
      en: "The app's own detail",
    ).of(context),
    textAlign: TextAlign.center,
  );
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
