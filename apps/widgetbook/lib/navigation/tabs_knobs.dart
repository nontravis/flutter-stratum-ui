import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_icon_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumTabs` constructor param, the `argsType` of its
/// stories.
///
/// `onSelected` and `onClose` have no field: the story always passes
/// callbacks that report them.
class TabsKnobs {
  const TabsKnobs({
    required this.items,
    this.selectedIndex = 0,
    this.direction = StratumTabsDirection.horizontal,
    this.iconPosition = StratumTabIconPosition.start,
    this.closeButtonLabel,
    required this.positionLabel,
    this.equalWidth = false,
    this.style = StratumTabsStyle.filled,
    this.size,
    required this.customWidth,
    required this.customHeight,
    required this.metrics,
    this.showBadge = false,
    this.showIcon = false,
    this.showDisabled = false,
    this.showLabel = true,
    this.semanticsLabel,
  });

  final RequiredPreset<List<StratumTabItem>> items;
  final int selectedIndex;
  final StratumTabsDirection direction;
  final StratumTabIconPosition iconPosition;

  /// What a screen reader reads for each close button; empty reads the
  /// built-in label.
  final String? closeButtonLabel;

  /// What a screen reader reads for a tab's place among the tabs; `None`
  /// reads the built-in text.
  final Preset<String Function(int position, int count)> positionLabel;
  final bool equalWidth;
  final StratumTabsStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final Preset<StratumTabsMetrics> metrics;

  /// Whether the first tab carries a counter in its badge slot.
  final bool showBadge;

  /// Whether every tab carries an icon before its label.
  final bool showIcon;

  /// Whether the last tab is disabled.
  final bool showDisabled;

  /// Whether every tab draws its label text; off, a tab reads its
  /// `semanticsLabel`, or its label when that is empty.
  final bool showLabel;

  /// What a screen reader reads for each tab in place of its label; empty
  /// reads the label.
  final String? semanticsLabel;
}

/// The `customHeight` presets of the tabs: `None`, then 32, 40, 48 px.
final tabsCustomHeightPresets = customSizePresets(const [32.0, 40.0, 48.0]);

/// The `customWidth` presets of the tabs: `None`, then 240, 360, 480 px.
final tabsCustomWidthPresets = customSizePresets(const [240.0, 360.0, 480.0]);

/// `None`, which leaves the bar on its Figma step, then the small filled step,
/// and a medium filled step whose tabs are at least 120 px wide.
final tabsMetricsPresets = <Preset<StratumTabsMetrics>>[
  const Preset.none(),
  Preset(
    'Small step',
    (context) => StratumTabsMetrics.of(
      WidgetSize.small,
      StratumTabsStyle.filled,
      StratumTabIconPosition.start,
    ),
  ),
  Preset(
    'Wide tabs',
    (context) => StratumTabsMetrics.of(
      WidgetSize.medium,
      StratumTabsStyle.filled,
      StratumTabIconPosition.start,
    ).copyWith(minWidth: 120),
  ),
];

/// The position labels the tabs page offers: the built-in one, then one in
/// the caller's own words.
final tabsPositionLabelPresets =
    <Preset<String Function(int position, int count)>>[
      const Preset.none(),
      Preset(
        'Page of total',
        (context) =>
            (position, count) => 'page $position of $count',
      ),
    ];
