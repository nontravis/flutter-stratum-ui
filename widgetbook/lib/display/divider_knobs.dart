import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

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
