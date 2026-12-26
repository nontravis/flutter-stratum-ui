import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/sample_text.dart';
import 'rich_tooltip_knobs.dart' show RichTooltipTexts, sampleRichTooltipImage;

/// One field per `StratumRichTooltipContainer` constructor param that takes a
/// knob, the `argsType` of its stories.
///
/// The `controller` param has no field: a story owns no controller.
class RichTooltipContainerKnobs {
  const RichTooltipContainerKnobs({
    required this.child,
    required this.triggerLabel,
    required this.tooltip,
    this.side = StratumOverlaySide.top,
    this.touchTrigger = StratumTouchTrigger.longPress,
    this.themeMode,
  });

  final RequiredPreset<Widget> child;
  final RequiredPreset<String> triggerLabel;
  final RequiredPreset<StratumRichTooltip> tooltip;
  final StratumOverlaySide side;
  final StratumTouchTrigger touchTrigger;
  final ThemeMode? themeMode;
}

/// The texts the container's presets and scenes share, in Thai and English.
abstract final class RichTooltipContainerTexts {
  static const share = SampleText(th: 'แชร์', en: 'Share');
  static const filters = SampleText(th: 'ตัวกรอง', en: 'Filters');
}

/// The control the tooltip points at: a text button, then one with a leading
/// icon. An icon-only button shows its own name as a tooltip, so a bubble
/// that adds a title or an action belongs on a labelled button.
final richTooltipContainerChildPresets = <RequiredPreset<Widget>>[
  RequiredPreset(
    'Text button',
    (context) => StratumButton(
      label: RichTooltipContainerTexts.filters.of(context),
      onPressed: _noop,
    ),
  ),
  RequiredPreset(
    'Button with icon',
    (context) => StratumButton(
      label: RichTooltipContainerTexts.share.of(context),
      leadingIcon: PhosphorIconsRegular.shareNetwork,
      onPressed: _noop,
    ),
  ),
];

/// The name a screen reader reads for the trigger.
final richTooltipContainerTriggerLabelPresets = <RequiredPreset<String>>[
  RequiredPreset(
    'Share',
    (context) => RichTooltipContainerTexts.share.of(context),
  ),
  RequiredPreset(
    'Filters',
    (context) => RichTooltipContainerTexts.filters.of(context),
  ),
];

/// The bubble: a hint with a title and a body, a bubble with one action, one
/// with two, then a picture that opens the viewer.
final richTooltipContainerTooltipPresets = <RequiredPreset<StratumRichTooltip>>[
  RequiredPreset(
    'Hint',
    (context) => StratumRichTooltip(
      title: RichTooltipTexts.title.of(context),
      description: RichTooltipTexts.description.of(context),
    ),
  ),
  RequiredPreset(
    'One action',
    (context) => StratumRichTooltip(
      title: RichTooltipTexts.title.of(context),
      description: RichTooltipTexts.description.of(context),
      primaryActionLabel: RichTooltipTexts.primaryAction.of(context),
      onPrimaryPressed: _noop,
    ),
  ),
  RequiredPreset(
    'Two actions',
    (context) => StratumRichTooltip(
      title: RichTooltipTexts.title.of(context),
      description: RichTooltipTexts.description.of(context),
      primaryActionLabel: RichTooltipTexts.primaryAction.of(context),
      secondaryActionLabel: RichTooltipTexts.secondaryAction.of(context),
      onPrimaryPressed: _noop,
      onSecondaryPressed: _noop,
    ),
  ),
  RequiredPreset(
    'Picture that opens',
    (context) => StratumRichTooltip(
      title: RichTooltipTexts.title.of(context),
      description: RichTooltipTexts.description.of(context),
      image: sampleRichTooltipImage(context),
    ),
  ),
];

void _noop() {}
