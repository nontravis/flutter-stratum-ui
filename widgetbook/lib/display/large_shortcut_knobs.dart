import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumLargeShortcut` constructor param, the `argsType` of
/// its stories.
class LargeShortcutKnobs {
  const LargeShortcutKnobs({
    required this.keyboardKey,
    this.darkKeys = false,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.pressesOnKey = false,
    this.onPressed = false,
    required this.semanticLabel,
    required this.customStyle,
  });

  final RequiredPreset<StratumKey> keyboardKey;
  final bool darkKeys;
  final FullWidgetState state;
  final bool disabled;
  final bool pressesOnKey;

  /// Whether the cap reports each press.
  final bool onPressed;
  final Preset<String> semanticLabel;
  final Preset<WidgetStyle> customStyle;
}
