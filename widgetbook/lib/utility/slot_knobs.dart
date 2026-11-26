import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumSlot` constructor param, the `argsType` of its
/// stories.
class SlotKnobs {
  const SlotKnobs({
    this.height,
    this.width,
    required this.padding,
    this.name = 'Slot',
  });

  final double? height;
  final double? width;
  final Preset<EdgeInsets> padding;
  final String name;
}
