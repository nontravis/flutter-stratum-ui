import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `StratumBasePopover` constructor param, the `argsType` of
/// its stories.
class BasePopoverKnobs {
  const BasePopoverKnobs({
    required this.child,
    this.tailSide,
    this.tailOffset = 0.5,
    required this.customWidth,
    this.themeMode,
  });

  final RequiredPreset<Widget> child;
  final StratumOverlaySide? tailSide;
  final double tailOffset;
  final Preset<double> customWidth;
  final ThemeMode? themeMode;
}

/// A content block of the shell: [child] inside the theme's medium space,
/// the padding a popover's own content brings.
Widget basePopoverContent(BuildContext context, Widget child) =>
    ContainerLayout(
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      child: child,
    );

/// The shell's content: a short text, a long text that wraps, then a slot
/// that stands for a picker.
final basePopoverChildPresets = <RequiredPreset<Widget>>[
  RequiredPreset(
    'Short text',
    (context) =>
        basePopoverContent(context, Text(SampleTexts.label.of(context))),
  ),
  RequiredPreset(
    'Long text',
    (context) => basePopoverContent(
      context,
      ContainerLayout(
        style: const WidgetStyle(width: 240),
        child: Text(SampleTexts.message.of(context)),
      ),
    ),
  ),
  RequiredPreset(
    'Slot',
    (context) => basePopoverContent(
      context,
      const StratumSlot(name: 'content', width: 240, height: 120),
    ),
  ),
];

/// The `customWidth` presets of the shell: `None`, then 200, 320 px.
final basePopoverCustomWidthPresets = customSizePresets(const [200.0, 320.0]);
