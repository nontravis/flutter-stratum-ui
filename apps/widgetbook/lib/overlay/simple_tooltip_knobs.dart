import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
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
    required this.shortcut,
    this.tailSide,
    this.tailOffset = 0.5,
    this.themeMode,
  });

  final Preset<String> text;
  final Preset<StratumKeyboardShortcut> shortcut;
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

/// The bold shortcut the bubble's presets, scenes, and variants show.
final simpleTooltipBoldShortcut = StratumKeyboardShortcut(
  id: 'bold',
  keys: const [StratumKey.primary(), StratumKey.character('B')],
  onInvoked: _noop,
);

/// The palette shortcut, three keys long.
final simpleTooltipPaletteShortcut = StratumKeyboardShortcut(
  id: 'palette',
  keys: const [
    StratumKey.primary(),
    StratumKey.shift(),
    StratumKey.character('P'),
  ],
  onInvoked: _noop,
);

/// The shortcut of the bubble: `None`, one modifier and a letter, then three
/// keys; a scope above the bubble declares both.
final simpleTooltipShortcutPresets = <Preset<StratumKeyboardShortcut>>[
  const Preset.none(),
  Preset('Primary B', (_) => simpleTooltipBoldShortcut),
  Preset('Primary Shift P', (_) => simpleTooltipPaletteShortcut),
];

/// Every shortcut the bubble's presets name.
final simpleTooltipShortcuts = [
  simpleTooltipBoldShortcut,
  simpleTooltipPaletteShortcut,
];

/// [child] under a scope that declares [simpleTooltipShortcuts], which run nothing.
Widget inSimpleTooltipShortcutScope(Widget child) =>
    StratumShortcutScope(shortcuts: simpleTooltipShortcuts, child: child);

void _noop() {}

/// The texts the bubble's presets and scenes share, in Thai and English.
abstract final class SimpleTooltipTexts {
  static const name = SampleText(th: 'ลบ', en: 'Delete');
  static const hint = SampleText(th: 'เปิดเมนู', en: 'Open the menu');
}
