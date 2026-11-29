import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumShortcut` constructor param, the `argsType` of its
/// stories.
class ShortcutKnobs {
  const ShortcutKnobs({
    required this.keyboardKey,
    this.style = StratumShortcutStyle.button,
    this.size,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.pressesOnKey = false,
    this.onPressed = false,
    required this.semanticLabel,
    required this.customStyle,
  });

  final RequiredPreset<StratumKey> keyboardKey;
  final StratumShortcutStyle style;
  final WidgetSize? size;
  final FullWidgetState state;
  final bool disabled;
  final bool pressesOnKey;

  /// Whether the cap reports each press.
  final bool onPressed;
  final Preset<String> semanticLabel;
  final Preset<WidgetStyle> customStyle;
}
