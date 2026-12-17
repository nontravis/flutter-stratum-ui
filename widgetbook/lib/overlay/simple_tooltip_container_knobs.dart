import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `StratumSimpleTooltipContainer` constructor param that takes
/// a knob, the `argsType` of its stories.
///
/// The `controller` param has no field: a story owns no controller.
class SimpleTooltipContainerKnobs {
  const SimpleTooltipContainerKnobs({
    required this.child,
    required this.triggerLabel,
    required this.text,
    required this.shortcut,
    this.side = StratumOverlaySide.top,
    this.touchTrigger = StratumTouchTrigger.longPress,
    this.themeMode,
  });

  final RequiredPreset<Widget> child;
  final RequiredPreset<String> triggerLabel;
  final Preset<String> text;
  final Preset<StratumKeyboardShortcut> shortcut;
  final StratumOverlaySide side;
  final StratumTouchTrigger touchTrigger;
  final ThemeMode? themeMode;
}

/// The texts the container's presets and scenes share, in Thai and English.
abstract final class SimpleTooltipContainerTexts {
  static const name = SampleText(th: 'ลบ', en: 'Delete');
  static const detail = SampleText(
    th: 'ลบบันทึกนี้ถาวร',
    en: 'Delete this note for good',
  );
  static const rename = SampleText(th: 'เปลี่ยนชื่อ', en: 'Rename');
}

/// The control the tooltip points at: a text button, then one with a leading
/// icon. An icon-only button shows its own name as a tooltip, so it needs no
/// container for a name.
final simpleTooltipContainerChildPresets = <RequiredPreset<Widget>>[
  RequiredPreset(
    'Text button',
    (context) => StratumButton(
      label: SimpleTooltipContainerTexts.rename.of(context),
      onPressed: _noop,
    ),
  ),
  RequiredPreset(
    'Button with icon',
    (context) => StratumButton(
      label: SimpleTooltipContainerTexts.name.of(context),
      leadingIcon: PhosphorIconsRegular.trash,
      onPressed: _noop,
    ),
  ),
];

/// The name a screen reader reads for the trigger.
final simpleTooltipContainerTriggerLabelPresets = <RequiredPreset<String>>[
  RequiredPreset(
    'Delete',
    (context) => SimpleTooltipContainerTexts.name.of(context),
  ),
  RequiredPreset(
    'Rename',
    (context) => SimpleTooltipContainerTexts.rename.of(context),
  ),
];

/// The hint of the bubble: the trigger's own name, which adds no description,
/// a hint that adds detail, an empty text that shows nothing, then `None`,
/// which passes null and shows nothing.
final simpleTooltipContainerTextPresets = <Preset<String>>[
  Preset(
    'Same as the name',
    (context) => SimpleTooltipContainerTexts.name.of(context),
  ),
  Preset(
    'Adds detail',
    (context) => SimpleTooltipContainerTexts.detail.of(context),
  ),
  Preset('Empty', (_) => ''),
  const Preset.none(),
];

void _noop() {}
