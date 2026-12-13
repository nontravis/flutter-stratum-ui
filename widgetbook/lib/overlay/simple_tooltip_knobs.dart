import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `StratumSimpleTooltip` constructor param, the `argsType` of
/// its stories.
class SimpleTooltipKnobs {
  const SimpleTooltipKnobs({
    required this.text,
    required this.shortcutKeys,
    this.tailSide,
    this.tailOffset = 0.5,
    this.themeMode,
  });

  final Preset<String> text;
  final Preset<List<StratumKey>> shortcutKeys;
  final StratumOverlaySide? tailSide;
  final double tailOffset;
  final ThemeMode? themeMode;
}

/// The hint of the bubble: a short name, a one-phrase hint, an empty text
/// that draws nothing, then `None`, which passes null and draws nothing.
final simpleTooltipTextPresets = <Preset<String>>[
  Preset('Short name', (context) => SimpleTooltipTexts.name.of(context)),
  Preset('One-phrase hint', (context) => SimpleTooltipTexts.hint.of(context)),
  Preset('Empty', (_) => ''),
  const Preset.none(),
];

/// The shortcut of the bubble: `None`, one modifier and a letter, then three
/// keys.
final simpleTooltipShortcutKeysPresets = <Preset<List<StratumKey>>>[
  const Preset.none(),
  Preset(
    'Command B',
    (_) => const [StratumKey.command(), StratumKey.character('B')],
  ),
  Preset(
    'Command Shift P',
    (_) => const [
      StratumKey.command(),
      StratumKey.shift(),
      StratumKey.character('P'),
    ],
  ),
];

/// The texts the bubble's presets and scenes share, in Thai and English.
abstract final class SimpleTooltipTexts {
  static const name = SampleText(th: 'ลบ', en: 'Delete');
  static const hint = SampleText(th: 'เปิดเมนู', en: 'Open the menu');
}
