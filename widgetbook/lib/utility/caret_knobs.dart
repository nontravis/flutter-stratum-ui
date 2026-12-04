import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumCaret` constructor param, the `argsType` of its
/// stories.
class CaretKnobs {
  const CaretKnobs({
    this.style = StratumCaretGlyph.regular,
    this.direction = StratumCaretDirection.down,
    this.size,
    required this.customSize,
    this.color,
    this.customColor,
    this.themeMode,
    this.disabled = false,
    required this.customStyle,
    required this.metrics,
  });

  final StratumCaretGlyph style;
  final StratumCaretDirection direction;
  final WidgetSize? size;
  final Preset<double> customSize;
  final ColorEnum? color;
  final Color? customColor;
  final ThemeMode? themeMode;
  final bool disabled;
  final Preset<StratumCaretStyle> customStyle;
  final Preset<StratumCaretMetrics> metrics;
}

/// The `customSize` presets of the caret: `None`, then 6, 12, 28, 40 px.
///
/// One sits under the smallest step, two between steps, and one above the
/// largest.
final caretCustomSizePresets = customSizePresets(const [6.0, 12.0, 28.0, 40.0]);
