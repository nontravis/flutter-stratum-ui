import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_mark.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../kit/preset.dart';

/// One field per `StratumTrendText` constructor param, the `argsType` of its
/// stories.
class TrendTextKnobs {
  const TrendTextKnobs({
    required this.number,
    required this.values,
    this.mark = StratumTrendMark.line,
    required this.note,
    required this.semanticsLabel,
    this.trendColor = StratumTrendColor.positive,
    required this.fontSize,
    this.style = StratumTrendTextStyle.ghost,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
  });

  final RequiredPreset<StratumNumberText> number;
  final RequiredPreset<List<num>> values;
  final StratumTrendMark mark;
  final Preset<String> note;
  final Preset<String> semanticsLabel;
  final StratumTrendColor trendColor;

  /// A preset, since the component draws three of the sizes only.
  final RequiredPreset<FontSize> fontSize;

  final StratumTrendTextStyle style;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<WidgetStyle> customStyle;
}
