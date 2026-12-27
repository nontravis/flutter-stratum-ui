import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/sample_text.dart';
import 'popover_knobs.dart' show PopoverTexts, samplePopoverPreview;

/// One field per `StratumPopoverContainer` constructor param that takes a
/// knob, the `argsType` of its stories.
///
/// The `controller` param has no field: a story owns no controller.
class PopoverContainerKnobs {
  const PopoverContainerKnobs({
    required this.child,
    required this.triggerLabel,
    required this.popover,
    this.side = StratumOverlaySide.bottom,
    this.touchTrigger = StratumTouchTrigger.tap,
    this.disabled = false,
    this.themeMode,
  });

  final RequiredPreset<Widget> child;
  final RequiredPreset<String> triggerLabel;
  final RequiredPreset<StratumPopover> popover;
  final StratumOverlaySide side;
  final StratumTouchTrigger touchTrigger;
  final bool disabled;
  final ThemeMode? themeMode;
}

/// The texts the container's presets and scenes share, in Thai and English.
abstract final class PopoverContainerTexts {
  static const filters = SampleText(th: 'ตัวกรอง', en: 'Filters');
  static const share = SampleText(th: 'แชร์', en: 'Share');
}

/// The control the popover points at: a text button that has a name of its
/// own, then an icon-only button.
final popoverContainerChildPresets = <RequiredPreset<Widget>>[
  RequiredPreset(
    'Text button',
    (context) => StratumButton(
      label: PopoverContainerTexts.filters.of(context),
      onPressed: _noop,
    ),
  ),
  RequiredPreset(
    'Icon button',
    (context) => StratumIconButton(
      icon: PhosphorIconsRegular.funnel,
      semanticLabel: PopoverContainerTexts.filters.of(context),
      onPressed: _noop,
    ),
  ),
];

/// The name a screen reader reads for the trigger.
final popoverContainerTriggerLabelPresets = <RequiredPreset<String>>[
  RequiredPreset(
    'Filters',
    (context) => PopoverContainerTexts.filters.of(context),
  ),
  RequiredPreset('Share', (context) => PopoverContainerTexts.share.of(context)),
];

/// The panel: text with two buttons, a title and a body alone, two buttons
/// that keep it open, buttons with no title, which the trigger's name then
/// names, then a picture that opens the viewer.
final popoverContainerPopoverPresets = <RequiredPreset<StratumPopover>>[
  RequiredPreset(
    'Text and two buttons',
    (context) => StratumPopover(
      title: PopoverTexts.title.of(context),
      description: PopoverTexts.description.of(context),
      primaryLabel: PopoverTexts.primary.of(context),
      secondaryLabel: PopoverTexts.secondary.of(context),
      onPrimaryPressed: _noop,
      onSecondaryPressed: _noop,
    ),
  ),
  RequiredPreset(
    'Title and body',
    (context) => StratumPopover(
      title: PopoverTexts.title.of(context),
      description: PopoverTexts.description.of(context),
    ),
  ),
  RequiredPreset(
    'Buttons keep it open',
    (context) => StratumPopover(
      title: PopoverTexts.title.of(context),
      primaryLabel: PopoverTexts.primary.of(context),
      secondaryLabel: PopoverTexts.secondary.of(context),
      primaryClosesPopover: false,
      secondaryClosesPopover: false,
      onPrimaryPressed: _noop,
      onSecondaryPressed: _noop,
    ),
  ),
  RequiredPreset(
    'No title',
    (context) => StratumPopover(
      description: PopoverTexts.description.of(context),
      primaryLabel: PopoverTexts.primary.of(context),
      onPrimaryPressed: _noop,
    ),
  ),
  RequiredPreset(
    'Picture that opens',
    (context) => StratumPopover(
      title: PopoverTexts.title.of(context),
      description: PopoverTexts.description.of(context),
      image: samplePopoverPreview(context),
    ),
  ),
];

void _noop() {}
