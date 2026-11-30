import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumLargeShortcutGroup` constructor param, the `argsType` of
/// its stories.
class LargeShortcutGroupKnobs {
  const LargeShortcutGroupKnobs({
    required this.keys,
    this.showBackground = true,
    this.darkKeys = false,
    this.pressesOnKey = false,
    required this.semanticLabel,
    required this.customStyle,
  });

  final RequiredPreset<List<StratumKey>> keys;
  final bool showBackground;
  final bool darkKeys;
  final bool pressesOnKey;
  final Preset<String> semanticLabel;
  final Preset<WidgetStyle> customStyle;
}
