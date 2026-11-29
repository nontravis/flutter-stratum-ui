import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumShortcutGroup` constructor param, the `argsType` of
/// its stories.
class ShortcutGroupKnobs {
  const ShortcutGroupKnobs({
    required this.keys,
    this.style = StratumShortcutStyle.button,
    this.size,
    this.onColor = false,
    this.pressesOnKey = false,
    required this.semanticLabel,
    required this.customStyle,
  });

  final RequiredPreset<List<StratumKey>> keys;
  final StratumShortcutStyle style;
  final WidgetSize? size;
  final bool onColor;
  final bool pressesOnKey;
  final Preset<String> semanticLabel;
  final Preset<WidgetStyle> customStyle;
}
