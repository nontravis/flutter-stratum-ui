import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumAccordionGroup` constructor param, the `argsType` of
/// its stories.
class AccordionGroupKnobs {
  const AccordionGroupKnobs({
    required this.children,
    this.windowSize,
    this.style,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
    this.themeMode,
  });

  final RequiredPreset<List<StratumAccordion>> children;
  final WindowSize? windowSize;
  final StratumAccordionStyle? style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final ThemeMode? themeMode;
}

/// The `customWidth` presets of the accordion group: `None`, then 240, 320,
/// 480 px.
///
/// The first wraps the header texts, the last gives the bodies room.
final accordionGroupCustomWidthPresets = customSizePresets(const [
  240.0,
  320.0,
  480.0,
]);

/// The `customHeight` presets of the accordion group: `None`, then 30, 48,
/// 60, 80 px.
///
/// One sits under the small header, the rest between the steps and above the
/// largest.
final accordionGroupCustomHeightPresets = customSizePresets(const [
  30.0,
  48.0,
  60.0,
  80.0,
]);
