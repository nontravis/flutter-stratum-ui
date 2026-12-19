import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_addon.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumDivider` constructor param, the `argsType` of its
/// stories.
class DividerKnobs {
  const DividerKnobs({
    this.axis = Axis.horizontal,
    required this.addon,
    required this.customStyle,
  });

  final Axis axis;
  final Preset<StratumDividerAddon> addon;
  final Preset<WidgetStyle> customStyle;
}
