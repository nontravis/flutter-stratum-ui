import 'package:flutter_stratum_ui/src/components/common/model/caret/stratum_caret_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/caret/stratum_caret_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumCaret` constructor param, the `argsType` of its
/// stories.
class CaretKnobs {
  const CaretKnobs({
    this.direction = StratumCaretDirection.down,
    this.customColor,
    this.style = StratumCaretGlyph.regular,
    this.color,
    this.size,
    required this.customSize,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
  });

  final StratumCaretDirection direction;
  final Color? customColor;
  final StratumCaretGlyph style;
  final ColorEnum? color;
  final WidgetSize? size;
  final Preset<double> customSize;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumCaretStyle> customStyle;
  final Preset<StratumCaretMetrics> metrics;
}

/// The `customSize` presets of the caret: `None`, then 6, 12, 28, 40 px.
///
/// One sits under the smallest step, two between steps, and one above the
/// largest.
final caretCustomSizePresets = customSizePresets(const [6.0, 12.0, 28.0, 40.0]);
