import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumSideDivider` constructor param, the `argsType` of
/// its stories.
class SideDividerKnobs {
  const SideDividerKnobs({
    this.handle = StratumSideDividerHandle.center,
    required this.customStyle,
  });

  final StratumSideDividerHandle handle;
  final Preset<WidgetStyle> customStyle;
}
