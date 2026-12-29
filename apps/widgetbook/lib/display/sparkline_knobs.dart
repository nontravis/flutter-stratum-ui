import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumSparkline` constructor param, the `argsType` of its
/// stories.
class SparklineKnobs {
  const SparklineKnobs({
    required this.values,
    required this.semanticsLabel,
    this.trendColor = StratumTrendColor.neutral,
    this.size,
    required this.customWidth,
    this.themeMode,
    required this.customStyle,
  });

  final RequiredPreset<List<num>> values;
  final Preset<String> semanticsLabel;
  final StratumTrendColor trendColor;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final ThemeMode? themeMode;
  final Preset<WidgetStyle> customStyle;
}

/// The `customWidth` presets: `None`, then 64, 96, 160 px.
final sparklineCustomWidthPresets = customSizePresets(const [
  64.0,
  96.0,
  160.0,
]);
