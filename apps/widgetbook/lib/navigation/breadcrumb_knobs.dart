import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumBreadcrumb` constructor param, the `argsType` of its
/// stories.
class BreadcrumbKnobs {
  const BreadcrumbKnobs({
    required this.items,
    required this.separator,
    this.semanticsLabel,
    this.currentPageLabel,
    this.size,
    required this.customWidth,
    required this.customHeight,
    required this.metrics,
    this.endsAtParent = false,
    this.showLabel = true,
    this.showIcon = false,
    this.showDisabled = false,
  });

  final RequiredPreset<List<StratumBreadcrumbItem>> items;
  final RequiredPreset<StratumBreadcrumbSeparator> separator;

  /// The name a screen reader gives the region; empty reads the built-in one.
  final String? semanticsLabel;

  /// What a screen reader adds after the last section; empty reads the
  /// built-in marker.
  final String? currentPageLabel;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final Preset<StratumBreadcrumbMetrics> metrics;

  /// Whether the last section is a parent link, not the page shown.
  final bool endsAtParent;

  /// Whether every section draws its label; off draws each icon alone, with
  /// the label as its semantic label.
  final bool showLabel;

  /// Whether every section carries an icon before its label.
  final bool showIcon;

  /// Whether the second section is disabled.
  final bool showDisabled;
}

/// The `customHeight` presets of the breadcrumb: `None`, then 24, 32, 40 px.
final breadcrumbCustomHeightPresets = customSizePresets(const [
  24.0,
  32.0,
  40.0,
]);

/// The `customWidth` presets of the breadcrumb: `None`, then 160, 240, 360 px.
final breadcrumbCustomWidthPresets = customSizePresets(const [
  160.0,
  240.0,
  360.0,
]);

/// `None`, which leaves the breadcrumb on its Figma step, then the small step,
/// and a medium step with larger icons set further from their labels.
final breadcrumbMetricsPresets = <Preset<StratumBreadcrumbMetrics>>[
  const Preset.none(),
  Preset(
    'Small step',
    (context) => StratumBreadcrumbMetrics.of(WidgetSize.small),
  ),
  Preset(
    'Large icons',
    (context) =>
        StratumBreadcrumbMetrics.of(WidgetSize.medium)
            .copyWith(icon: 24, gap: 8),
  ),
];
