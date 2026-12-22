import 'package:flutter_stratum_ui/src/components/common/layout/split_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_setting/widget_setting_key.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../kit/preset.dart';

/// One field per `SplitLayout` constructor param, the `argsType` of its
/// stories; `panes` counts the slot placeholders.
class SplitLayoutKnobs {
  const SplitLayoutKnobs({
    this.panes = 2,
    this.axis = Axis.horizontal,
    this.resizable = true,
    required this.controller,
    required this.dividerLabel,
    required this.dividerBuilder,
    required this.dividerThickness,
    required this.dividerPaintedThickness,
    required this.setting,
    required this.customStyle,
  });

  final int panes;
  final Axis axis;
  final bool resizable;
  final Preset<SplitLayoutController> controller;
  final Preset<String> dividerLabel;
  final Preset<SplitDividerBuilder> dividerBuilder;
  final RequiredPreset<double> dividerThickness;
  final Preset<double> dividerPaintedThickness;
  final Preset<WidgetSettingKey> setting;
  final Preset<SplitLayoutStyle> customStyle;
}
